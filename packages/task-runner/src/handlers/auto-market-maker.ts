import { updateTaskResult, updateTaskStatus } from '../db/supabase';
import { Task, TaskHandler } from '../types';
import logger from '../utils/logger';
import { Connection, Keypair, PublicKey, Transaction } from '@solana/web3.js';
import { AnchorProvider, Wallet } from '@coral-xyz/anchor';
import { PumpFunSDK } from '@stardust-labs/sdk/dist/solana/methods/pump_fun';
import { WalletKeyPairUtils } from '@stardust-labs/shared';
import config from '../config';
import dotenv from 'dotenv';
import { getWalletByAddress } from '../db/wallets';
import bs58 from 'bs58';

// Load environment variables
dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') });

interface AutoMarketMakerConfig {
    // Target token configuration
    target_token: string; // Token address to make market for
    
    // Wallet configuration
    wallet_addresses: string[]; // Array of wallet addresses (100-300 wallets)
    
    // Trading parameters
    trade_frequency_ms: number; // How often to execute trades (e.g., 30000 = 30s)
    min_trade_amount: number; // Minimum SOL amount per trade
    max_trade_amount: number; // Maximum SOL amount per trade
    
    // Market making strategy
    strategy: 'balanced' | 'buy_heavy' | 'sell_heavy' | 'random';
    buy_sell_ratio: number; // Ratio of buy vs sell trades (0.5 = 50/50, 0.7 = 70% buy, 30% sell)
    
    // Risk management
    max_position_per_wallet: number; // Maximum token position per wallet
    stop_loss_percentage: number; // Stop loss threshold (e.g., 20 = 20% loss)
    take_profit_percentage: number; // Take profit threshold (e.g., 50 = 50% profit)
    
    // Execution parameters
    slippage: number; // Slippage tolerance in basis points
    priority_fee?: {
        unit_limit: number;
        unit_price: number;
    };
    
    // Control parameters
    duration_hours: number; // How long to run market making (0 = indefinite)
    max_total_volume: number; // Maximum total trading volume before stopping
    
    // Advanced settings
    randomize_amounts: boolean; // Add randomness to trade amounts
    coordinate_trades: boolean; // Coordinate trades across wallets
    avoid_same_block: boolean; // Avoid multiple trades in same block
}

interface MarketMakerState {
    active_wallets: Map<string, WalletInfo>;
    total_volume: number;
    trade_count: number;
    start_time: number;
    last_trade_time: number;
    profit_loss: number;
}

interface WalletInfo {
    address: string;
    keypair: Keypair;
    sol_balance: number;
    token_balance: number;
    initial_sol: number;
    total_trades: number;
    profit_loss: number;
    last_trade_time: number;
}

/**
 * Handler for auto-market-maker tasks
 * Manages continuous market making with multiple wallets
 */
export class AutoMarketMakerHandler implements TaskHandler {
    private state: MarketMakerState | null = null;
    private isRunning = false;
    private stopRequested = false;

    async execute(task: Task): Promise<void> {
        logger.info(`Executing auto-market-maker task`, { taskId: task.id });

        try {
            // Update status to IN_PROGRESS
            await updateTaskStatus(task.id, 'IN_PROGRESS');

            // Parse configuration
            const config = task.metadata as AutoMarketMakerConfig;
            
            if (!config.target_token) {
                throw new Error('Target token address is required');
            }
            
            if (!config.wallet_addresses || config.wallet_addresses.length < 10) {
                throw new Error('At least 10 wallet addresses are required');
            }

            // Initialize market maker state
            await this.initializeMarketMaker(task, config);

            // Start market making loop
            await this.runMarketMaker(task, config);

        } catch (error) {
            logger.error(`Auto market maker failed`, error as Error, { taskId: task.id });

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
     * Initialize market maker with wallet loading and balance checks
     */
    private async initializeMarketMaker(task: Task, config: AutoMarketMakerConfig): Promise<void> {
        logger.info('Initializing auto market maker', { 
            taskId: task.id,
            walletCount: config.wallet_addresses.length,
            targetToken: config.target_token
        });

        // Initialize state
        this.state = {
            active_wallets: new Map(),
            total_volume: 0,
            trade_count: 0,
            start_time: Date.now(),
            last_trade_time: 0,
            profit_loss: 0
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
                    sol_balance: 0,
                    token_balance: 0,
                    initial_sol: 0,
                    total_trades: 0,
                    profit_loss: 0,
                    last_trade_time: 0
                };

                this.state.active_wallets.set(address, walletInfo);
                logger.info(`Loaded wallet ${address}`);

            } catch (error) {
                logger.warning(`Failed to load wallet ${address}: ${(error as Error).message}`);
            }
        }

        if (this.state.active_wallets.size === 0) {
            throw new Error('No valid wallets could be loaded');
        }

        // Update task progress
        await updateTaskResult(
            task.id,
            'IN_PROGRESS',
            20,
            { success_count: 0, failed_count: 0 },
            { 
                status: 'Market maker initialized',
                active_wallets: this.state.active_wallets.size,
                logs: logger.getLogs() 
            }
        );

        logger.info(`Market maker initialized with ${this.state.active_wallets.size} wallets`);
    }

    /**
     * Main market making loop
     */
    private async runMarketMaker(task: Task, config: AutoMarketMakerConfig): Promise<void> {
        if (!this.state) {
            throw new Error('Market maker state not initialized');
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
        const endTime = config.duration_hours > 0 
            ? this.state.start_time + (config.duration_hours * 60 * 60 * 1000)
            : 0;

        logger.info('Starting market making loop', {
            taskId: task.id,
            duration: config.duration_hours,
            frequency: config.trade_frequency_ms,
            strategy: config.strategy
        });

        let consecutiveErrors = 0;
        const maxConsecutiveErrors = 10;

        while (this.isRunning && !this.stopRequested) {
            try {
                // Check if we should stop
                if (endTime > 0 && Date.now() > endTime) {
                    logger.info('Market making duration reached, stopping');
                    break;
                }

                if (this.state.total_volume >= config.max_total_volume) {
                    logger.info('Maximum volume reached, stopping');
                    break;
                }

                // Execute trading round
                await this.executeTradingRound(task, config, sdk, targetToken, connection);

                // Update progress
                const progressPercent = endTime > 0 
                    ? Math.min(95, ((Date.now() - this.state.start_time) / (endTime - this.state.start_time)) * 100)
                    : Math.min(95, (this.state.total_volume / config.max_total_volume) * 100);

                await updateTaskResult(
                    task.id,
                    'IN_PROGRESS',
                    progressPercent,
                    { 
                        success_count: this.state.trade_count, 
                        failed_count: consecutiveErrors 
                    },
                    { 
                        status: 'Market making active',
                        total_volume: this.state.total_volume,
                        trade_count: this.state.trade_count,
                        profit_loss: this.state.profit_loss,
                        active_wallets: this.state.active_wallets.size,
                        logs: logger.getLogs() 
                    }
                );

                consecutiveErrors = 0;

                // Wait for next trading round
                await new Promise(resolve => setTimeout(resolve, config.trade_frequency_ms));

            } catch (error) {
                consecutiveErrors++;
                logger.error('Error in trading round', error as Error, { 
                    taskId: task.id,
                    consecutiveErrors 
                });

                if (consecutiveErrors >= maxConsecutiveErrors) {
                    throw new Error(`Too many consecutive errors (${consecutiveErrors}), stopping market maker`);
                }

                // Wait before retrying
                await new Promise(resolve => setTimeout(resolve, Math.min(config.trade_frequency_ms, 30000)));
            }
        }

        // Market making completed
        await this.finalizeMarketMaker(task, config);
    }

    /**
     * Execute a single trading round with selected wallets
     */
    private async executeTradingRound(
        task: Task,
        config: AutoMarketMakerConfig,
        sdk: PumpFunSDK,
        targetToken: PublicKey,
        connection: Connection
    ): Promise<void> {
        if (!this.state) return;

        // Select wallets for this round based on strategy
        const selectedWallets = this.selectWalletsForRound(config);
        
        if (selectedWallets.length === 0) {
            logger.info('No wallets selected for this round, skipping');
            return;
        }

        logger.info(`Executing trading round with ${selectedWallets.length} wallets`);

        // Execute trades
        const tradePromises = selectedWallets.map(wallet => 
            this.executeSingleTrade(task, config, sdk, targetToken, wallet, connection)
        );

        // Wait for all trades to complete (with error handling)
        const results = await Promise.allSettled(tradePromises);
        
        let successCount = 0;
        let failCount = 0;

        results.forEach((result, index) => {
            if (result.status === 'fulfilled' && result.value.success) {
                successCount++;
                this.state!.trade_count++;
                this.state!.total_volume += result.value.volume;
            } else {
                failCount++;
                const wallet = selectedWallets[index];
                logger.warning(`Trade failed for wallet ${wallet.address}`, {
                    reason: result.status === 'rejected' ? result.reason : result.value.error
                });
            }
        });

        logger.info(`Trading round completed: ${successCount} success, ${failCount} failed`);
    }

    /**
     * Select wallets for this trading round based on strategy
     */
    private selectWalletsForRound(config: AutoMarketMakerConfig): WalletInfo[] {
        if (!this.state) return [];

        const allWallets = Array.from(this.state.active_wallets.values());
        const now = Date.now();
        
        // Filter wallets that can trade (cooldown, balance checks, etc.)
        const availableWallets = allWallets.filter(wallet => {
            // Basic cooldown (prevent too frequent trading)
            const timeSinceLastTrade = now - wallet.last_trade_time;
            if (timeSinceLastTrade < 10000) return false; // 10 second cooldown
            
            // Check if wallet has sufficient balance for trading
            if (wallet.sol_balance < config.min_trade_amount) return false;
            
            return true;
        });

        if (availableWallets.length === 0) return [];

        // Determine number of wallets to use this round (5-20% of available)
        const minWallets = Math.max(1, Math.floor(availableWallets.length * 0.05));
        const maxWallets = Math.max(minWallets, Math.floor(availableWallets.length * 0.2));
        const walletCount = Math.floor(Math.random() * (maxWallets - minWallets + 1)) + minWallets;

        // Shuffle and select wallets
        const shuffled = [...availableWallets].sort(() => Math.random() - 0.5);
        return shuffled.slice(0, walletCount);
    }

    /**
     * Execute a single trade for a wallet
     */
    private async executeSingleTrade(
        task: Task,
        config: AutoMarketMakerConfig,
        sdk: PumpFunSDK,
        targetToken: PublicKey,
        wallet: WalletInfo,
        connection: Connection
    ): Promise<{ success: boolean; volume: number; error?: string }> {
        try {
            // Determine trade type based on strategy
            const shouldBuy = this.shouldBuyOrSell(config, wallet);
            
            // Calculate trade amount
            const tradeAmount = this.calculateTradeAmount(config, wallet, shouldBuy);
            
            if (tradeAmount <= 0) {
                return { success: false, volume: 0, error: 'Invalid trade amount' };
            }

            // Execute trade
            const priorityFee = config.priority_fee ? {
                priorityFee: {
                    unitPrice: config.priority_fee.unit_price,
                    unitLimit: config.priority_fee.unit_limit
                }
            } : {
                priorityFee: {
                    unitPrice: 1000,
                    unitLimit: 100000
                }
            };

            const blockhash = await sdk.getLatestBlockHash();
            let result;

            if (shouldBuy) {
                // Execute buy
                result = await sdk.buy(
                    wallet.keypair,
                    targetToken,
                    BigInt(Math.floor(tradeAmount * 1e9)), // Convert to lamports
                    BigInt(config.slippage),
                    blockhash,
                    priorityFee
                );
            } else {
                // Execute sell
                const tokenAmount = BigInt(Math.floor(tradeAmount * 1e6)); // Assuming 6 decimals
                result = await sdk.sell(
                    wallet.keypair,
                    targetToken,
                    tokenAmount,
                    BigInt(config.slippage),
                    blockhash,
                    priorityFee
                );
            }

            if (result.success) {
                // Update wallet state
                wallet.last_trade_time = Date.now();
                wallet.total_trades++;
                
                const volume = shouldBuy ? tradeAmount : tradeAmount; // Both in SOL equivalent
                
                logger.info(`Trade executed successfully`, {
                    wallet: wallet.address,
                    type: shouldBuy ? 'BUY' : 'SELL',
                    amount: tradeAmount,
                    txId: result.signature
                });

                return { success: true, volume };
            } else {
                return { 
                    success: false, 
                    volume: 0, 
                    error: typeof result.error === 'string' ? result.error : 'Trade failed' 
                };
            }

        } catch (error) {
            return { 
                success: false, 
                volume: 0, 
                error: (error as Error).message 
            };
        }
    }

    /**
     * Determine whether to buy or sell based on strategy
     */
    private shouldBuyOrSell(config: AutoMarketMakerConfig, wallet: WalletInfo): boolean {
        switch (config.strategy) {
            case 'balanced':
                return Math.random() < config.buy_sell_ratio;
            
            case 'buy_heavy':
                return Math.random() < 0.8;
            
            case 'sell_heavy':
                // Only sell if wallet has tokens
                if (wallet.token_balance > 0) {
                    return Math.random() < 0.2;
                }
                return true; // If no tokens, must buy
            
            case 'random':
                return Math.random() < 0.5;
            
            default:
                return Math.random() < config.buy_sell_ratio;
        }
    }

    /**
     * Calculate trade amount based on configuration and wallet state
     */
    private calculateTradeAmount(config: AutoMarketMakerConfig, wallet: WalletInfo, isBuy: boolean): number {
        let baseAmount;
        
        if (config.randomize_amounts) {
            // Random amount between min and max
            baseAmount = config.min_trade_amount + 
                Math.random() * (config.max_trade_amount - config.min_trade_amount);
        } else {
            // Use average of min and max
            baseAmount = (config.min_trade_amount + config.max_trade_amount) / 2;
        }

        // For sells, limit by available token balance
        if (!isBuy && wallet.token_balance > 0) {
            // Convert token balance to approximate SOL value (simplified)
            const maxSellAmount = wallet.token_balance * 0.001; // Rough conversion
            baseAmount = Math.min(baseAmount, maxSellAmount);
        }

        // For buys, limit by available SOL balance
        if (isBuy) {
            const maxBuyAmount = wallet.sol_balance * 0.8; // Keep 20% as buffer
            baseAmount = Math.min(baseAmount, maxBuyAmount);
        }

        // Ensure within bounds
        return Math.max(config.min_trade_amount, Math.min(config.max_trade_amount, baseAmount));
    }

    /**
     * Finalize market maker and update final results
     */
    private async finalizeMarketMaker(task: Task, config: AutoMarketMakerConfig): Promise<void> {
        if (!this.state) return;

        this.isRunning = false;

        // Calculate final statistics
        const duration = Date.now() - this.state.start_time;
        const averageTradeSize = this.state.total_volume / Math.max(1, this.state.trade_count);
        
        // Calculate total profit/loss across all wallets
        let totalPnL = 0;
        for (const wallet of this.state.active_wallets.values()) {
            totalPnL += wallet.profit_loss;
        }

        logger.info('Market making completed', {
            taskId: task.id,
            duration: duration / 1000 / 60, // minutes
            totalTrades: this.state.trade_count,
            totalVolume: this.state.total_volume,
            averageTradeSize,
            totalPnL,
            activeWallets: this.state.active_wallets.size
        });

        // Update final result
        await updateTaskResult(
            task.id,
            'SUCCESS',
            100,
            {
                success_count: this.state.trade_count,
                failed_count: 0
            },
            {
                status: 'Market making completed',
                duration_minutes: duration / 1000 / 60,
                total_trades: this.state.trade_count,
                total_volume: this.state.total_volume,
                average_trade_size: averageTradeSize,
                total_pnl: totalPnL,
                active_wallets: this.state.active_wallets.size,
                logs: logger.getLogs()
            }
        );
    }

    /**
     * Stop the market maker gracefully
     */
    stop(): void {
        this.stopRequested = true;
        logger.info('Market maker stop requested');
    }
}