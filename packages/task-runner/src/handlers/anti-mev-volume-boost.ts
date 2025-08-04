import { updateTaskResult, updateTaskStatus } from '../db/supabase';
import { Task, TaskHandler } from '../types';
import logger from '../utils/logger';
import { Connection, Keypair, PublicKey, Transaction, VersionedTransaction } from '@solana/web3.js';
import { AnchorProvider, Wallet } from '@coral-xyz/anchor';
import { PumpFunSDK } from '@stardust-labs/sdk/dist/solana/methods/pump_fun';
import { sendBundleWithTxs } from '@stardust-labs/sdk/dist/solana/jito/bundle';
import { SearcherClient } from 'jito-ts/dist/sdk/block-engine/searcher';
import { SearcherServiceClient } from 'jito-ts/dist/gen/block-engine/searcher';
import { credentials } from '@grpc/grpc-js';
import { WalletKeyPairUtils } from '@stardust-labs/shared';
import config from '../config';
import dotenv from 'dotenv';
import { getWalletByAddress } from '../db/wallets';
import bs58 from 'bs58';

// Load environment variables
dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') });

interface AntiMevVolumeBoostConfig {
    // Target token configuration
    target_token: string; // Token address to boost volume for
    
    // Wallet configuration
    wallet_addresses: string[]; // Array of wallet addresses for volume boosting
    
    // Volume boost parameters
    boost_cycles: number; // Number of boost cycles to execute
    trades_per_cycle: number; // Number of buy/sell pairs per cycle
    cycle_interval_ms: number; // Time between cycles (e.g., 60000 = 1 minute)
    
    // Trade size configuration
    min_trade_amount: number; // Minimum SOL amount per trade
    max_trade_amount: number; // Maximum SOL amount per trade
    volume_variance: number; // Variance in trade amounts (0-100%)
    
    // Bundle configuration
    bundle_size: number; // Number of transactions per bundle (max recommended: 5)
    use_jito: boolean; // Whether to use Jito for MEV protection
    
    // MEV protection parameters
    randomize_timing: boolean; // Add random delays between trades
    shuffle_wallets: boolean; // Randomize wallet order
    distribute_across_blocks: boolean; // Spread trades across multiple blocks
    
    // Execution parameters
    slippage: number; // Slippage tolerance in basis points
    priority_fee?: {
        unit_limit: number;
        unit_price: number;
    };
    jito_config?: {
        enabled: boolean;
        tip_lamports: number;
        block_engine: string;
    };
    
    // Safety parameters
    max_total_volume: number; // Maximum total volume to generate
    stop_on_error_count: number; // Stop after this many consecutive errors
    dry_run: boolean; // Execute without actual transactions (testing)
}

interface VolumeBoostState {
    active_wallets: Map<string, WalletInfo>;
    total_volume_generated: number;
    completed_cycles: number;
    successful_bundles: number;
    failed_bundles: number;
    start_time: number;
    last_cycle_time: number;
    error_count: number;
}

interface WalletInfo {
    address: string;
    keypair: Keypair;
    initial_sol_balance: number;
    current_sol_balance: number;
    token_balance: number;
    total_trades: number;
    volume_generated: number;
}

interface BundleTransaction {
    wallet: WalletInfo;
    type: 'buy' | 'sell';
    amount: number;
    transaction: Transaction;
}

/**
 * Handler for anti-mev-volume-boost tasks
 * Executes coordinated buy/sell bundles to boost trading volume while avoiding MEV
 */
export class AntiMevVolumeBoostHandler implements TaskHandler {
    private state: VolumeBoostState | null = null;
    private isRunning = false;
    private stopRequested = false;

    async execute(task: Task): Promise<void> {
        logger.info(`Executing anti-mev-volume-boost task`, { taskId: task.id });

        try {
            // Update status to IN_PROGRESS
            await updateTaskStatus(task.id, 'IN_PROGRESS');

            // Parse configuration
            const config = task.metadata as AntiMevVolumeBoostConfig;
            
            if (!config.target_token) {
                throw new Error('Target token address is required');
            }
            
            if (!config.wallet_addresses || config.wallet_addresses.length < 2) {
                throw new Error('At least 2 wallet addresses are required for volume boosting');
            }

            // Initialize volume boost state
            await this.initializeVolumeBoost(task, config);

            // Start volume boosting
            await this.runVolumeBoost(task, config);

        } catch (error) {
            logger.error(`Anti-MEV volume boost failed`, error as Error, { taskId: task.id });

            // Update task with error
            await updateTaskResult(
                task.id,
                'ERRORED',
                0,
                { success_count: 0, failed_count: 1 },
                { error: (error as Error).message, logs: logger.getLogs() }
            );
        }
    }

    /**
     * Initialize volume boost with wallet loading and validation
     */
    private async initializeVolumeBoost(task: Task, config: AntiMevVolumeBoostConfig): Promise<void> {
        logger.info('Initializing anti-MEV volume boost', { 
            taskId: task.id,
            walletCount: config.wallet_addresses.length,
            targetToken: config.target_token,
            cycles: config.boost_cycles
        });

        // Initialize state
        this.state = {
            active_wallets: new Map(),
            total_volume_generated: 0,
            completed_cycles: 0,
            successful_bundles: 0,
            failed_bundles: 0,
            start_time: Date.now(),
            last_cycle_time: 0,
            error_count: 0
        };

        // Load and validate wallets
        for (const address of config.wallet_addresses) {
            try {
                const walletData = await getWalletByAddress(address);
                if (!walletData?.encrypted_private_key) {
                    logger.warning(`Wallet ${address} not found or no private key, skipping`);
                    continue;
                }

                const privateKeyBase58 = walletData.encrypted_private_key;
                const keypair = Keypair.fromSecretKey(bs58.decode(privateKeyBase58));

                // Initialize wallet info
                const walletInfo: WalletInfo = {
                    address,
                    keypair,
                    initial_sol_balance: 0,
                    current_sol_balance: 0,
                    token_balance: 0,
                    total_trades: 0,
                    volume_generated: 0
                };

                this.state.active_wallets.set(address, walletInfo);
                logger.info(`Loaded wallet for volume boosting: ${address}`);

            } catch (error) {
                logger.warning(`Failed to load wallet ${address}: ${(error as Error).message}`);
            }
        }

        if (this.state.active_wallets.size < 2) {
            throw new Error('At least 2 valid wallets are required for volume boosting');
        }

        // Update task progress
        await updateTaskResult(
            task.id,
            'IN_PROGRESS',
            10,
            { success_count: 0, failed_count: 0 },
            { 
                status: 'Volume boost initialized',
                active_wallets: this.state.active_wallets.size,
                target_volume: config.max_total_volume,
                logs: logger.getLogs() 
            }
        );

        logger.info(`Volume boost initialized with ${this.state.active_wallets.size} wallets`);
    }

    /**
     * Main volume boosting loop
     */
    private async runVolumeBoost(task: Task, config: AntiMevVolumeBoostConfig): Promise<void> {
        if (!this.state) {
            throw new Error('Volume boost state not initialized');
        }

        this.isRunning = true;
        const rpcUrl = process.env.RPC_URL || 'https://api.devnet.solana.com';
        const connection = new Connection(rpcUrl, 'confirmed');

        // Create SDK instance
        const dummyKeypair = Keypair.generate();
        const anchorWallet = new Wallet(dummyKeypair);
        const provider = new AnchorProvider(connection, anchorWallet, {
            commitment: 'confirmed'
        });
        const sdk = new PumpFunSDK(provider);

        const targetToken = new PublicKey(config.target_token);

        logger.info('Starting volume boost cycles', {
            taskId: task.id,
            totalCycles: config.boost_cycles,
            tradesPerCycle: config.trades_per_cycle,
            cycleInterval: config.cycle_interval_ms
        });

        while (this.isRunning && !this.stopRequested && this.state.completed_cycles < config.boost_cycles) {
            try {
                // Check volume limit
                if (this.state.total_volume_generated >= config.max_total_volume) {
                    logger.info('Maximum volume reached, stopping boost');
                    break;
                }

                // Check error threshold
                if (this.state.error_count >= config.stop_on_error_count) {
                    logger.error('Too many errors, stopping volume boost');
                    break;
                }

                // Execute volume boost cycle
                await this.executeBoostCycle(task, config, sdk, targetToken, connection);

                this.state.completed_cycles++;
                this.state.last_cycle_time = Date.now();

                // Update progress
                const progressPercent = Math.min(95, (this.state.completed_cycles / config.boost_cycles) * 100);

                await updateTaskResult(
                    task.id,
                    'IN_PROGRESS',
                    progressPercent,
                    { 
                        success_count: this.state.successful_bundles, 
                        failed_count: this.state.failed_bundles 
                    },
                    { 
                        status: 'Volume boosting active',
                        completed_cycles: this.state.completed_cycles,
                        total_cycles: config.boost_cycles,
                        volume_generated: this.state.total_volume_generated,
                        successful_bundles: this.state.successful_bundles,
                        failed_bundles: this.state.failed_bundles,
                        logs: logger.getLogs() 
                    }
                );

                // Wait for next cycle
                if (this.state.completed_cycles < config.boost_cycles) {
                    const waitTime = config.randomize_timing 
                        ? config.cycle_interval_ms + (Math.random() * 10000 - 5000) // ±5 second variance
                        : config.cycle_interval_ms;
                    
                    await new Promise(resolve => setTimeout(resolve, Math.max(1000, waitTime)));
                }

            } catch (error) {
                this.state.error_count++;
                logger.error('Error in volume boost cycle', error as Error, { 
                    taskId: task.id,
                    cycle: this.state.completed_cycles,
                    errorCount: this.state.error_count
                });

                // Wait before retrying
                await new Promise(resolve => setTimeout(resolve, 5000));
            }
        }

        // Volume boosting completed
        await this.finalizeVolumeBoost(task, config);
    }

    /**
     * Execute a single volume boost cycle
     */
    private async executeBoostCycle(
        task: Task,
        config: AntiMevVolumeBoostConfig,
        sdk: PumpFunSDK,
        targetToken: PublicKey,
        connection: Connection
    ): Promise<void> {
        if (!this.state) return;

        logger.info(`Executing volume boost cycle ${this.state.completed_cycles + 1}/${config.boost_cycles}`);

        // Select wallets for this cycle
        const selectedWallets = this.selectWalletsForCycle(config);
        
        if (selectedWallets.length === 0) {
            logger.warning('No wallets available for this cycle');
            return;
        }

        // Generate buy/sell pairs for volume boosting
        const bundleTransactions = await this.generateBundleTransactions(
            config, sdk, targetToken, selectedWallets
        );

        if (bundleTransactions.length === 0) {
            logger.warning('No transactions generated for this cycle');
            return;
        }

        // Execute transactions in bundles
        if (config.use_jito && config.jito_config?.enabled) {
            await this.executeBundledTransactions(task, config, bundleTransactions, connection);
        } else {
            await this.executeSequentialTransactions(task, config, bundleTransactions, connection);
        }
    }

    /**
     * Select wallets for the current cycle
     */
    private selectWalletsForCycle(config: AntiMevVolumeBoostConfig): WalletInfo[] {
        if (!this.state) return [];

        const allWallets = Array.from(this.state.active_wallets.values());
        
        // Filter wallets with sufficient balance
        const availableWallets = allWallets.filter(wallet => 
            wallet.current_sol_balance >= config.min_trade_amount
        );

        if (availableWallets.length === 0) return [];

        // Select wallets for this cycle (limit to trades_per_cycle)
        const walletCount = Math.min(config.trades_per_cycle, availableWallets.length);
        
        if (config.shuffle_wallets) {
            // Randomize wallet order
            const shuffled = [...availableWallets].sort(() => Math.random() - 0.5);
            return shuffled.slice(0, walletCount);
        } else {
            return availableWallets.slice(0, walletCount);
        }
    }

    /**
     * Generate buy/sell transaction pairs for volume boosting
     */
    private async generateBundleTransactions(
        config: AntiMevVolumeBoostConfig,
        sdk: PumpFunSDK,
        targetToken: PublicKey,
        wallets: WalletInfo[]
    ): Promise<BundleTransaction[]> {
        const transactions: BundleTransaction[] = [];

        try {
            for (const wallet of wallets) {
                // Calculate trade amount with variance
                const baseAmount = config.min_trade_amount + 
                    Math.random() * (config.max_trade_amount - config.min_trade_amount);
                
                const variance = config.volume_variance / 100;
                const varianceMultiplier = 1 + (Math.random() * variance * 2 - variance);
                const tradeAmount = baseAmount * varianceMultiplier;

                // Ensure amount is within bounds and wallet has sufficient balance
                const finalAmount = Math.min(
                    tradeAmount,
                    config.max_trade_amount,
                    wallet.current_sol_balance * 0.8 // Use max 80% of balance
                );

                if (finalAmount < config.min_trade_amount) {
                    continue; // Skip if insufficient balance
                }

                // Create buy transaction
                const buyIx = await sdk.getBuyInstructionsBySolAmount(
                    wallet.keypair.publicKey,
                    targetToken,
                    BigInt(Math.floor(finalAmount * 1e9)), // Convert to lamports
                    BigInt(config.slippage),
                    wallet.keypair.publicKey // creator (not used for existing tokens)
                );

                const buyTx = new Transaction();
                if (Array.isArray(buyIx)) {
                    buyTx.add(...buyIx);
                } else {
                    buyTx.add(buyIx);
                }

                transactions.push({
                    wallet,
                    type: 'buy',
                    amount: finalAmount,
                    transaction: buyTx
                });

                // Create corresponding sell transaction (sell back immediately for volume)
                // Estimate tokens received (simplified calculation)
                const estimatedTokens = BigInt(Math.floor(finalAmount * 1000000)); // Rough estimate

                const sellIx = await sdk.getSellInstructionsByTokenAmount(
                    wallet.keypair.publicKey,
                    targetToken,
                    estimatedTokens,
                    BigInt(config.slippage)
                );

                const sellTx = new Transaction();
                if (Array.isArray(sellIx)) {
                    sellTx.add(...sellIx);
                } else {
                    sellTx.add(sellIx);
                }

                transactions.push({
                    wallet,
                    type: 'sell',
                    amount: finalAmount, // Volume in SOL equivalent
                    transaction: sellTx
                });
            }

        } catch (error) {
            logger.error('Error generating bundle transactions', error as Error);
        }

        return transactions;
    }

    /**
     * Execute transactions using Jito bundles for MEV protection
     */
    private async executeBundledTransactions(
        task: Task,
        config: AntiMevVolumeBoostConfig,
        transactions: BundleTransaction[],
        connection: Connection
    ): Promise<void> {
        if (!this.state || !config.jito_config) return;

        try {
            // Group transactions into bundles of specified size
            const bundles: BundleTransaction[][] = [];
            for (let i = 0; i < transactions.length; i += config.bundle_size) {
                bundles.push(transactions.slice(i, i + config.bundle_size));
            }

            // Create searcher client
            const dummyKeypair = Keypair.generate();
            const grpcClient = new SearcherServiceClient(
                config.jito_config.block_engine,
                credentials.createSsl()
            );
            const searcherClient = new SearcherClient(grpcClient);

            for (const bundle of bundles) {
                try {
                    // Prepare transactions for bundling
                    const { blockhash } = await connection.getLatestBlockhash();
                    const versionedTxs: VersionedTransaction[] = [];

                    for (const bundleTx of bundle) {
                        bundleTx.transaction.recentBlockhash = blockhash;
                        bundleTx.transaction.feePayer = bundleTx.wallet.keypair.publicKey;
                        bundleTx.transaction.sign(bundleTx.wallet.keypair);

                        const versionedTx = VersionedTransaction.deserialize(
                            bundleTx.transaction.serialize()
                        );
                        versionedTxs.push(versionedTx);
                    }

                    // Submit bundle
                    if (!config.dry_run) {
                        const bundleResult = await sendBundleWithTxs(searcherClient, versionedTxs);

                        if (bundleResult) {
                            this.state.successful_bundles++;
                            
                            // Update wallet states and volume
                            for (const bundleTx of bundle) {
                                bundleTx.wallet.total_trades++;
                                bundleTx.wallet.volume_generated += bundleTx.amount;
                                this.state.total_volume_generated += bundleTx.amount;
                            }

                            logger.info('Bundle executed successfully', {
                                bundleId: bundleResult.bundleId,
                                transactionCount: bundle.length,
                                volumeGenerated: bundle.reduce((sum, tx) => sum + tx.amount, 0)
                            });
                        } else {
                            this.state.failed_bundles++;
                            logger.warning('Bundle execution failed');
                        }
                    } else {
                        // Dry run - just log what would happen
                        this.state.successful_bundles++;
                        const volumeGenerated = bundle.reduce((sum, tx) => sum + tx.amount, 0);
                        this.state.total_volume_generated += volumeGenerated;
                        
                        logger.info('Dry run - Bundle would execute', {
                            transactionCount: bundle.length,
                            volumeGenerated
                        });
                    }

                } catch (error) {
                    this.state.failed_bundles++;
                    logger.error('Bundle execution error', error as Error);
                }

                // Add small delay between bundles if distributing across blocks
                if (config.distribute_across_blocks && bundles.length > 1) {
                    await new Promise(resolve => setTimeout(resolve, 500));
                }
            }

        } catch (error) {
            logger.error('Error in bundled transaction execution', error as Error);
            throw error;
        }
    }

    /**
     * Execute transactions sequentially (fallback when not using Jito)
     */
    private async executeSequentialTransactions(
        task: Task,
        config: AntiMevVolumeBoostConfig,
        transactions: BundleTransaction[],
        connection: Connection
    ): Promise<void> {
        if (!this.state) return;

        logger.info('Executing transactions sequentially (no MEV protection)', {
            transactionCount: transactions.length
        });

        for (const bundleTx of transactions) {
            try {
                if (!config.dry_run) {
                    // Execute transaction
                    const { blockhash } = await connection.getLatestBlockhash();
                    bundleTx.transaction.recentBlockhash = blockhash;
                    bundleTx.transaction.feePayer = bundleTx.wallet.keypair.publicKey;
                    bundleTx.transaction.sign(bundleTx.wallet.keypair);

                    const signature = await connection.sendRawTransaction(
                        bundleTx.transaction.serialize()
                    );

                    // Confirm transaction
                    await connection.confirmTransaction(signature, 'confirmed');

                    logger.info('Transaction executed', {
                        signature,
                        type: bundleTx.type,
                        amount: bundleTx.amount,
                        wallet: bundleTx.wallet.address
                    });
                }

                // Update state
                bundleTx.wallet.total_trades++;
                bundleTx.wallet.volume_generated += bundleTx.amount;
                this.state.total_volume_generated += bundleTx.amount;

                // Add small delay to avoid congestion
                if (config.randomize_timing) {
                    const delay = 100 + Math.random() * 400; // 100-500ms
                    await new Promise(resolve => setTimeout(resolve, delay));
                }

            } catch (error) {
                logger.error('Sequential transaction error', error as Error, {
                    type: bundleTx.type,
                    wallet: bundleTx.wallet.address
                });
            }
        }
    }

    /**
     * Finalize volume boost and update final results
     */
    private async finalizeVolumeBoost(task: Task, config: AntiMevVolumeBoostConfig): Promise<void> {
        if (!this.state) return;

        this.isRunning = false;

        // Calculate final statistics
        const duration = Date.now() - this.state.start_time;
        const avgVolumePerCycle = this.state.total_volume_generated / Math.max(1, this.state.completed_cycles);
        const successRate = this.state.successful_bundles / 
            Math.max(1, this.state.successful_bundles + this.state.failed_bundles) * 100;

        logger.info('Volume boost completed', {
            taskId: task.id,
            duration: duration / 1000 / 60, // minutes
            completedCycles: this.state.completed_cycles,
            totalCycles: config.boost_cycles,
            totalVolumeGenerated: this.state.total_volume_generated,
            avgVolumePerCycle,
            successfulBundles: this.state.successful_bundles,
            failedBundles: this.state.failed_bundles,
            successRate: successRate.toFixed(2),
            activeWallets: this.state.active_wallets.size
        });

        // Update final result
        await updateTaskResult(
            task.id,
            'SUCCESS',
            100,
            {
                success_count: this.state.successful_bundles,
                failed_count: this.state.failed_bundles
            },
            {
                status: 'Volume boost completed',
                duration_minutes: duration / 1000 / 60,
                completed_cycles: this.state.completed_cycles,
                total_cycles: config.boost_cycles,
                total_volume_generated: this.state.total_volume_generated,
                average_volume_per_cycle: avgVolumePerCycle,
                successful_bundles: this.state.successful_bundles,
                failed_bundles: this.state.failed_bundles,
                success_rate: parseFloat(successRate.toFixed(2)),
                active_wallets: this.state.active_wallets.size,
                logs: logger.getLogs()
            }
        );
    }

    /**
     * Stop the volume boost gracefully
     */
    stop(): void {
        this.stopRequested = true;
        logger.info('Volume boost stop requested');
    }
}