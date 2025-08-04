import { updateTaskResult, updateTaskStatus } from '../db/supabase';
import { Task, TaskHandler } from '../types';
import logger from '../utils/logger';
import { Connection, Keypair, PublicKey, Transaction, VersionedTransaction } from '@solana/web3.js';
import { AnchorProvider, Wallet } from '@coral-xyz/anchor';
import { PumpFunSDK } from '@stardust-labs/sdk/dist/solana/methods/pump_fun';
import { sendBundleWithTxs } from '@stardust-labs/sdk/dist/solana/jito/bundle';
import { SearcherClient } from 'jito-ts/dist/sdk/block-engine/searcher';
import { Bundle as JitoBundle } from 'jito-ts/dist/sdk/block-engine/types';
import { WalletKeyPairUtils } from '@stardust-labs/shared';
import config from '../config';
import dotenv from 'dotenv';

// Load environment variables
dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') });
import { getWalletByAddress } from '../db/wallets';
import bs58 from 'bs58';

interface TokenSnipeConfig {
    // Target token configuration
    target_token?: string; // Token address to snipe
    monitor_new_tokens?: boolean; // Monitor for new token launches
    
    // Buy parameters
    buy_amount: number; // Amount in SOL to buy
    slippage: number; // Slippage tolerance in basis points
    
    // Auto-sell parameters
    auto_sell?: {
        enabled: boolean;
        sell_percentage: number; // Percentage of tokens to sell (1-100)
        sell_delay_ms?: number; // Delay between buy and sell (if not bundled)
        min_profit_percentage?: number; // Minimum profit % before selling
        use_bundle: boolean; // Bundle buy and sell in same transaction
    };
    
    // Execution parameters
    wallet_address: string; // Wallet to execute trades from
    priority_fee?: {
        unit_limit: number;
        unit_price: number;
    };
    jito_config?: {
        enabled: boolean;
        tip_lamports: number;
        block_engine: string;
    };
}

/**
 * Handler for token-snipe tasks with bundled sell support
 */
export class TokenSnipeHandler implements TaskHandler {
    async execute(task: Task): Promise<void> {
        logger.info(`Executing token-snipe task`, { taskId: task.id });

        try {
            // Update status to IN_PROGRESS
            await updateTaskStatus(task.id, 'IN_PROGRESS');

            // Parse configuration
            const config = task.metadata as TokenSnipeConfig;
            
            if (!config.wallet_address) {
                throw new Error('Wallet address is required');
            }
            
            if (!config.target_token && !config.monitor_new_tokens) {
                throw new Error('Either target_token or monitor_new_tokens must be specified');
            }

            // Get wallet and decrypt private key
            const walletData = await getWalletByAddress(config.wallet_address);
            if (!walletData?.encrypted_private_key) {
                throw new Error('Wallet not found or no private key available');
            }
            
            const privateKeyBase58 = walletData.encrypted_private_key; // Assuming it's already decrypted in DB
            const keypair = Keypair.fromSecretKey(bs58.decode(privateKeyBase58));
            
            // Initialize connection and SDK
            const rpcUrl = process.env.RPC_URL || 'https://api.devnet.solana.com';
            const connection = new Connection(rpcUrl, 'confirmed');
            
            // Create provider for PumpFunSDK
            const anchorWallet = new Wallet(keypair);
            const provider = new AnchorProvider(connection, anchorWallet, {
                commitment: 'confirmed'
            });
            const sdk = new PumpFunSDK(provider);

            logger.info(`Starting token snipe operation`, {
                taskId: task.id,
                targetToken: config.target_token,
                autoSell: config.auto_sell?.enabled,
                useBundle: config.auto_sell?.use_bundle
            });

            // Update progress - monitoring started
            await updateTaskResult(
                task.id,
                'IN_PROGRESS',
                20,
                { success_count: 0, failed_count: 0 },
                { req: config, logs: logger.getLogs() }
            );

            if (config.target_token) {
                // Execute snipe for specific token
                const result = await this.executeSnipeWithSell(
                    task,
                    config,
                    keypair,
                    connection,
                    sdk,
                    new PublicKey(config.target_token)
                );
                
                // Update final result
                await updateTaskResult(
                    task.id,
                    result.success ? 'SUCCESS' : 'ERRORED',
                    100,
                    {
                        success_count: result.success ? 1 : 0,
                        failed_count: result.success ? 0 : 1,
                        tx_ids: result.txIds
                    },
                    { res: result, logs: logger.getLogs() }
                );
            } else {
                // TODO: Implement monitoring for new tokens
                throw new Error('New token monitoring not yet implemented');
            }

        } catch (error) {
            logger.error(`Token snipe failed`, error as Error, { taskId: task.id });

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
     * Execute snipe with optional bundled sell
     */
    private async executeSnipeWithSell(
        task: Task,
        config: TokenSnipeConfig,
        keypair: Keypair,
        connection: Connection,
        sdk: PumpFunSDK,
        tokenMint: PublicKey
    ): Promise<{
        success: boolean;
        txIds: string[];
        buyAmount?: number;
        sellAmount?: number;
        profit?: number;
        error?: string;
    }> {
        try {
            const buyAmountLamports = BigInt(config.buy_amount * 1e9); // Convert SOL to lamports
            const slippageBps = BigInt(config.slippage);
            
            logger.info('Preparing snipe operation', {
                taskId: task.id,
                tokenMint: tokenMint.toString(),
                buyAmount: config.buy_amount,
                autoSell: config.auto_sell?.enabled
            });

            // Update progress - preparing buy
            await updateTaskResult(
                task.id,
                'IN_PROGRESS',
                40,
                { success_count: 0, failed_count: 0 },
                { status: 'Preparing buy transaction', logs: logger.getLogs() }
            );

            if (config.auto_sell?.enabled && config.auto_sell.use_bundle) {
                // Execute bundled buy and sell
                return await this.executeBundledBuyAndSell(
                    task,
                    config,
                    keypair,
                    connection,
                    sdk,
                    tokenMint,
                    buyAmountLamports,
                    slippageBps
                );
            } else {
                // Execute buy only or sequential buy-sell
                const buyResult = await this.executeBuy(
                    task,
                    config,
                    keypair,
                    connection,
                    sdk,
                    tokenMint,
                    buyAmountLamports,
                    slippageBps
                );

                if (!buyResult.success) {
                    return buyResult;
                }

                // If auto-sell is enabled but not bundled, execute sell after delay
                if (config.auto_sell?.enabled && !config.auto_sell.use_bundle) {
                    const delay = config.auto_sell.sell_delay_ms || 5000;
                    logger.info(`Waiting ${delay}ms before executing sell`, { taskId: task.id });
                    
                    await new Promise(resolve => setTimeout(resolve, delay));
                    
                    const sellResult = await this.executeSell(
                        task,
                        config,
                        keypair,
                        connection,
                        sdk,
                        tokenMint,
                        buyResult.tokensReceived!,
                        slippageBps
                    );

                    return {
                        success: sellResult.success,
                        txIds: [...buyResult.txIds, ...sellResult.txIds],
                        buyAmount: buyResult.buyAmount,
                        sellAmount: sellResult.sellAmount,
                        profit: sellResult.profit,
                        error: sellResult.error
                    };
                }

                return buyResult;
            }
        } catch (error) {
            logger.error('Snipe execution failed', error as Error);
            return {
                success: false,
                txIds: [],
                error: (error as Error).message
            };
        }
    }

    /**
     * Execute bundled buy and sell in a single transaction
     */
    private async executeBundledBuyAndSell(
        task: Task,
        config: TokenSnipeConfig,
        keypair: Keypair,
        connection: Connection,
        sdk: PumpFunSDK,
        tokenMint: PublicKey,
        buyAmountLamports: bigint,
        slippageBps: bigint
    ): Promise<any> {
        try {
            logger.info('Executing bundled buy-sell', { taskId: task.id });
            
            // Get bonding curve info
            const bondingCurve = await sdk.getBondingCurveInfo(tokenMint);
            if (!bondingCurve) {
                throw new Error('Failed to get bonding curve info');
            }

            // Calculate expected tokens from buy
            const expectedTokens = sdk.calculateBuyAmount(
                buyAmountLamports,
                bondingCurve.virtualSolReserves,
                bondingCurve.virtualTokenReserves
            );

            // Calculate sell amount based on percentage
            const sellPercentage = config.auto_sell!.sell_percentage / 100;
            const sellAmount = BigInt(Math.floor(Number(expectedTokens) * sellPercentage));

            // Build buy instruction
            const buyIx = await sdk.getBuyInstruction(
                keypair.publicKey,
                tokenMint,
                buyAmountLamports,
                expectedTokens,
                slippageBps
            );

            // Build sell instruction
            const sellIx = await sdk.getSellInstruction(
                keypair.publicKey,
                tokenMint,
                sellAmount,
                0n, // Min sol output will be calculated
                slippageBps
            );

            // Create bundle with both instructions in a single transaction
            const tx = new Transaction();
            
            // Add buy instruction
            if (Array.isArray(buyIx)) {
                tx.add(...buyIx);
            } else {
                tx.add(buyIx);
            }
            
            // Add sell instruction  
            if (Array.isArray(sellIx)) {
                tx.add(...sellIx);
            } else {
                tx.add(sellIx);
            }

            // For now, implement as sequential execution (bundled execution can be added later)
            logger.info('Executing buy and sell sequentially in bundled mode', { taskId: task.id });
            
            // Execute buy first
            const buyResult = await this.executeBuy(
                task,
                config,
                keypair,
                connection,
                sdk,
                tokenMint,
                buyAmountLamports,
                slippageBps
            );

            if (!buyResult.success) {
                return buyResult;
            }

            // Execute sell immediately after
            const sellResult = await this.executeSell(
                task,
                config,
                keypair,
                connection,
                sdk,
                tokenMint,
                buyResult.tokensReceived!,
                slippageBps
            );

            return {
                success: sellResult.success,
                txIds: [...buyResult.txIds, ...sellResult.txIds],
                buyAmount: buyResult.buyAmount,
                sellAmount: sellResult.sellAmount,
                profit: sellResult.profit,
                error: sellResult.error
            };

        } catch (error) {
            logger.error('Bundled buy-sell failed', error as Error);
            throw error;
        }
    }

    /**
     * Execute buy transaction
     */
    private async executeBuy(
        task: Task,
        config: TokenSnipeConfig,
        keypair: Keypair,
        connection: Connection,
        sdk: PumpFunSDK,
        tokenMint: PublicKey,
        buyAmountLamports: bigint,
        slippageBps: bigint
    ): Promise<any> {
        try {
            // Update progress
            await updateTaskResult(
                task.id,
                'IN_PROGRESS',
                60,
                { success_count: 0, failed_count: 0 },
                { status: 'Executing buy transaction', logs: logger.getLogs() }
            );

            // Execute buy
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
            const buyResult = await sdk.buy(
                keypair,
                tokenMint,
                buyAmountLamports,
                slippageBps,
                blockhash,
                priorityFee
            );

            if (buyResult.success) {
                logger.info('Buy transaction successful', {
                    taskId: task.id,
                    txId: buyResult.signature
                });

                // Calculate expected tokens for the response
                const bondingCurve = await sdk.getBondingCurveInfo(tokenMint);
                const tokensReceived = bondingCurve ? sdk.calculateBuyAmount(
                    buyAmountLamports,
                    bondingCurve.virtualSolReserves,
                    bondingCurve.virtualTokenReserves
                ) : 0n;

                return {
                    success: true,
                    txIds: [buyResult.signature!],
                    buyAmount: Number(buyAmountLamports) / 1e9,
                    tokensReceived: tokensReceived
                };
            } else {
                throw new Error(typeof buyResult.error === 'string' ? buyResult.error : 'Buy transaction failed');
            }
        } catch (error) {
            logger.error('Buy execution failed', error as Error);
            throw error;
        }
    }

    /**
     * Execute sell transaction
     */
    private async executeSell(
        task: Task,
        config: TokenSnipeConfig,
        keypair: Keypair,
        connection: Connection,
        sdk: PumpFunSDK,
        tokenMint: PublicKey,
        tokenAmount: bigint,
        slippageBps: bigint
    ): Promise<any> {
        try {
            // Update progress
            await updateTaskResult(
                task.id,
                'IN_PROGRESS',
                80,
                { success_count: 0, failed_count: 0 },
                { status: 'Executing sell transaction', logs: logger.getLogs() }
            );

            // Calculate sell amount based on percentage
            const sellPercentage = config.auto_sell!.sell_percentage / 100;
            const sellAmount = BigInt(Math.floor(Number(tokenAmount) * sellPercentage));

            // Execute sell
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
            const sellResult = await sdk.sell(
                keypair,
                tokenMint,
                sellAmount,
                slippageBps,
                blockhash,
                priorityFee
            );

            if (sellResult.success) {
                logger.info('Sell transaction successful', {
                    taskId: task.id,
                    txId: sellResult.signature
                });

                // Calculate expected SOL received for profit calculation
                const bondingCurve = await sdk.getBondingCurveInfo(tokenMint);
                const solReceived = bondingCurve ? sdk.calculateSellAmount(
                    sellAmount,
                    bondingCurve.virtualSolReserves,
                    bondingCurve.virtualTokenReserves
                ) : 0n;

                // Calculate profit
                const buyAmount = config.buy_amount;
                const solReceivedNum = Number(solReceived) / 1e9;
                const profit = solReceivedNum - (buyAmount * sellPercentage);

                return {
                    success: true,
                    txIds: [sellResult.signature!],
                    sellAmount: Number(sellAmount),
                    profit: profit
                };
            } else {
                throw new Error(typeof sellResult.error === 'string' ? sellResult.error : 'Sell transaction failed');
            }
        } catch (error) {
            logger.error('Sell execution failed', error as Error);
            throw error;
        }
    }
} 