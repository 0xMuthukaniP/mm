import { PublicKey, Connection } from '@solana/web3.js';
import {
    MarketMakerSDK,
    PriorityFeeConfig,
    TransactionResult
} from '@stardust-labs/sdk';
import { WalletKeyPairUtils } from '@stardust-labs/shared';
import { createClient } from '@supabase/supabase-js';
import config from '../config';
import { updateTaskResult, updateTaskStatus } from '../db/supabase';
import { Task, TaskHandler, TaskLog } from '../types';
import logger from '../utils/logger';

// Import our new SDK utilities
import { 
    generateAddresses, 
    GeneratedAddress,
    AddressGenerationOptions 
} from '@stardust-labs/sdk';
import { 
    fundAddress, 
    cleanupAddress,
    FundingConfig,
    CleanupConfig 
} from '@stardust-labs/sdk';

const supabase = createClient(config.supabase.url, config.supabase.key);

/**
 * Request payload for address boost buy operations
 */
export interface AddressBoostBuyRequestPayload {
    /** Token mint address to buy */
    target_token: string;
    /** Number of new addresses to create */
    address_count: number;
    /** Amount of SOL to fund each address with */
    sol_per_address: number;
    /** Amount to buy with each address (in SOL) */
    buy_amount_per_address: number;
    /** Slippage tolerance (0.01 = 1%) */
    slippage: number;
    /** Main wallet address to fund addresses and receive recovered funds */
    main_wallet_address: string;
    /** Priority fee configuration */
    priority_fee_config?: PriorityFeeConfig;
    /** Whether to use mnemonic-based address generation */
    use_mnemonic?: boolean;
    /** Custom mnemonic (optional) */
    mnemonic?: string;
    /** Whether to add random delays between operations */
    add_delays?: boolean;
    /** Minimum delay in ms */
    min_delay?: number;
    /** Maximum delay in ms */
    max_delay?: number;
}

/**
 * Result of address boost buy operation
 */
export interface AddressBoostBuyResult {
    success: boolean;
    total_addresses: number;
    successful_buys: number;
    failed_buys: number;
    successful_cleanups: number;
    failed_cleanups: number;
    total_tokens_bought: number;
    total_sol_spent: number;
    total_sol_recovered: number;
    buy_tx_ids: string[];
    cleanup_tx_ids: string[];
    generated_addresses: string[];
    errors: string[];
}

/**
 * Handler for address-boost-buy tasks
 * This implements Method 1: Create addresses → Buy tokens → Transfer funds back → Close accounts
 */
export class AddressBoostBuyHandler implements TaskHandler {
    async execute(task: Task): Promise<void> {
        logger.info(`Executing address-boost-buy task`, { taskId: task.id });

        try {
            logger.setTaskId(task.id);

            // Get parameters from the SUBMITTED state's req field
            const submittedState = task.states.find(state => state.status === 'SUBMITTED');
            if (!submittedState || !submittedState.req) {
                throw new Error('No SUBMITTED state with request parameters found');
            }

            const req = submittedState.req as AddressBoostBuyRequestPayload;
            logger.info(`Address boost buy request`, { req });

            // Validate required parameters
            this.validateRequest(req, task);

            const marketMakerSDK = new MarketMakerSDK('solana', task.metadata.rpc_endpoint!);
            if (req.priority_fee_config) {
                marketMakerSDK.setPriorityFeeConfig(req.priority_fee_config);
            }
            
            // Create connection for address management operations
            const connection = new Connection(task.metadata.rpc_endpoint!);

            // Update initial progress
            await this.addTaskStateWithLogs(
                task.id,
                'IN_PROGRESS',
                process.pid?.toString() || 'unknown',
                { started: true },
                null,
                logger.getLogs()
            );

            const startTime = Date.now();
            const result = await this.executeAddressBoostBuy(task, marketMakerSDK, connection, req);
            const endTime = Date.now();
            const executionTime = endTime - startTime;

            if (result.failed_buys === 0 && result.failed_cleanups === 0) {
                // Complete success
                logger.info(`Address boost buy completed successfully`, {
                    taskId: task.id,
                    result,
                    executionTime
                });

                await this.addTaskStateWithLogs(
                    task.id,
                    'SUCCESS',
                    process.pid?.toString() || 'unknown',
                    null,
                    {
                        success: true,
                        result,
                        execution_time: executionTime
                    },
                    logger.getLogs()
                );

                await updateTaskResult(
                    task.id,
                    'SUCCESS',
                    100,
                    {
                        success_count: result.successful_buys,
                        failed_count: result.failed_buys,
                        tx_ids: [...result.buy_tx_ids, ...result.cleanup_tx_ids],
                        execution_time: executionTime,
                        addresses_created: result.total_addresses,
                        tokens_bought: result.total_tokens_bought,
                        sol_recovered: result.total_sol_recovered
                    },
                    { res: result, logs: [] }
                );
            } else {
                // Partial success or failure
                const errorMessage = result.errors.length > 0 ? result.errors[0] : 'Some operations failed';
                logger.error(`Address boost buy completed with errors`, new Error(errorMessage), {
                    taskId: task.id,
                    result
                });

                await this.addTaskStateWithLogs(
                    task.id,
                    result.successful_buys > 0 ? 'PARTIALLY_COMPLETED' : 'ERRORED',
                    process.pid?.toString() || 'unknown',
                    null,
                    {
                        success: result.successful_buys > 0,
                        result,
                        errors: result.errors,
                        execution_time: executionTime
                    },
                    logger.getLogs()
                );

                await updateTaskResult(
                    task.id,
                    result.successful_buys > 0 ? 'PARTIALLY_COMPLETED' : 'ERRORED',
                    result.successful_buys > 0 ? Math.floor((result.successful_buys / result.total_addresses) * 100) : 0,
                    {
                        success_count: result.successful_buys,
                        failed_count: result.failed_buys,
                        tx_ids: [...result.buy_tx_ids, ...result.cleanup_tx_ids],
                        errors: result.errors
                    },
                    { res: result, logs: [] }
                );
            }

        } catch (error) {
            logger.error(`Address boost buy failed`, error as Error, { taskId: task.id });
            
            // Re-throw the error to let the runner handle status updates consistently
            throw error;
        }
    }

    private validateRequest(req: AddressBoostBuyRequestPayload, task: Task): void {
        if (!task.metadata.rpc_endpoint) {
            throw new Error('RPC endpoint is required');
        }
        if (!req.target_token) {
            throw new Error('Target token is required');
        }
        if (!req.address_count || req.address_count <= 0) {
            throw new Error('Address count must be greater than 0');
        }
        if (!req.sol_per_address || req.sol_per_address <= 0) {
            throw new Error('SOL per address must be greater than 0');
        }
        if (!req.buy_amount_per_address || req.buy_amount_per_address <= 0) {
            throw new Error('Buy amount per address must be greater than 0');
        }
        if (!req.main_wallet_address) {
            throw new Error('Main wallet address is required');
        }
        if (req.slippage < 0 || req.slippage > 1) {
            throw new Error('Slippage must be between 0 and 1');
        }
    }

    private async executeAddressBoostBuy(
        task: Task,
        sdk: MarketMakerSDK,
        connection: Connection,
        req: AddressBoostBuyRequestPayload
    ): Promise<AddressBoostBuyResult> {
        const result: AddressBoostBuyResult = {
            success: false,
            total_addresses: req.address_count,
            successful_buys: 0,
            failed_buys: 0,
            successful_cleanups: 0,
            failed_cleanups: 0,
            total_tokens_bought: 0,
            total_sol_spent: 0,
            total_sol_recovered: 0,
            buy_tx_ids: [],
            cleanup_tx_ids: [],
            generated_addresses: [],
            errors: []
        };

        try {
            // Step 1: Generate new addresses
            logger.info(`Generating ${req.address_count} new addresses`);
            const addresses = generateAddresses({
                count: req.address_count,
                useMnemonic: req.use_mnemonic || false,
                mnemonic: req.mnemonic
            });

            result.generated_addresses = addresses.map(addr => addr.address);
            logger.info(`Generated addresses: ${result.generated_addresses.join(', ')}`);

            // Step 2: Get main wallet keypair
            const mainWalletKeypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([req.main_wallet_address]);
            if (mainWalletKeypairs.length !== 1) {
                throw new Error('Invalid main wallet address');
            }
            const mainWallet = mainWalletKeypairs[0];

            // Step 3: Fund addresses
            logger.info(`Funding ${addresses.length} addresses with ${req.sol_per_address} SOL each`);
            const fundingConfig: FundingConfig = {
                solAmount: req.sol_per_address,
                sourceWallet: mainWallet,
                connection: connection
            };

            let fundedAddresses: GeneratedAddress[] = [];
            for (const address of addresses) {
                const fundingResult = await fundAddress(address, fundingConfig);
                if (fundingResult.success) {
                    fundedAddresses.push(address);
                    logger.info(`Funded address ${address.address} with ${fundingResult.finalBalance} SOL`);
                } else {
                    result.errors.push(`Failed to fund ${address.address}: ${fundingResult.error}`);
                    logger.error(`Failed to fund address ${address.address}:`, new Error(fundingResult.error || 'Unknown error'));
                }

                // Add delay if specified
                if (req.add_delays) {
                    const delay = (req.min_delay || 500) + Math.random() * ((req.max_delay || 2000) - (req.min_delay || 500));
                    await new Promise(resolve => setTimeout(resolve, delay));
                }
            }

            // Step 4: Execute buy operations
            logger.info(`Executing buy operations for ${fundedAddresses.length} addresses`);
            const targetMint = new PublicKey(req.target_token);
            const slippageBasisPoints = Math.floor(req.slippage * 10000);

            for (const address of fundedAddresses) {
                try {
                    logger.info(`Buying tokens for address ${address.address}`);
                    
                    const buyResult = await sdk.buyOnPumpFun(
                        address.keypair,
                        targetMint,
                        Math.floor(req.buy_amount_per_address * 1e9), // Convert SOL to lamports
                        slippageBasisPoints
                    );

                    if (buyResult && buyResult.success && buyResult.signature) {
                        result.successful_buys++;
                        result.buy_tx_ids.push(buyResult.signature);
                        result.total_sol_spent += req.buy_amount_per_address;
                        logger.info(`Successfully bought tokens for ${address.address}, tx: ${buyResult.signature}`);
                    } else {
                        result.failed_buys++;
                        const error = buyResult?.error ? String(buyResult.error) : 'Unknown buy error';
                        result.errors.push(`Buy failed for ${address.address}: ${error}`);
                        logger.error(`Buy failed for ${address.address}:`, new Error(error));
                    }

                } catch (error) {
                    result.failed_buys++;
                    const errorMsg = `Buy error for ${address.address}: ${(error as Error).message}`;
                    result.errors.push(errorMsg);
                    logger.error(`Buy error for ${address.address}:`, error as Error);
                }

                // Add delay if specified
                if (req.add_delays) {
                    const delay = (req.min_delay || 500) + Math.random() * ((req.max_delay || 2000) - (req.min_delay || 500));
                    await new Promise(resolve => setTimeout(resolve, delay));
                }
            }

            // Step 5: Clean up addresses (transfer remaining funds back and close accounts)
            logger.info(`Cleaning up ${fundedAddresses.length} addresses`);
            const cleanupConfig: CleanupConfig = {
                destinationWallet: mainWallet,
                connection: connection,
                closeTokenAccounts: true,
                minRentBalance: 0.001
            };

            for (const address of fundedAddresses) {
                try {
                    const cleanupResult = await cleanupAddress(address, cleanupConfig);
                    
                    if (cleanupResult.success) {
                        result.successful_cleanups++;
                        if (cleanupResult.recoveredSol) {
                            result.total_sol_recovered += cleanupResult.recoveredSol;
                        }
                        if (cleanupResult.txSignatures) {
                            result.cleanup_tx_ids.push(...cleanupResult.txSignatures);
                        }
                        logger.info(`Successfully cleaned up ${address.address}, recovered ${cleanupResult.recoveredSol} SOL`);
                    } else {
                        result.failed_cleanups++;
                        const error = cleanupResult.error || 'Unknown cleanup error';
                        result.errors.push(`Cleanup failed for ${address.address}: ${error}`);
                        logger.error(`Cleanup failed for ${address.address}:`, new Error(error));
                    }

                } catch (error) {
                    result.failed_cleanups++;
                    const errorMsg = `Cleanup error for ${address.address}: ${(error as Error).message}`;
                    result.errors.push(errorMsg);
                    logger.error(`Cleanup error for ${address.address}:`, error as Error);
                }

                // Add delay if specified
                if (req.add_delays) {
                    const delay = (req.min_delay || 500) + Math.random() * ((req.max_delay || 2000) - (req.min_delay || 500));
                    await new Promise(resolve => setTimeout(resolve, delay));
                }
            }

            // Calculate success
            result.success = result.successful_buys > 0;
            result.total_tokens_bought = result.successful_buys; // Each successful buy counts as 1 token holder

            logger.info(`Address boost buy operation completed`, {
                totalAddresses: result.total_addresses,
                successfulBuys: result.successful_buys,
                successfulCleanups: result.successful_cleanups,
                totalSolSpent: result.total_sol_spent,
                totalSolRecovered: result.total_sol_recovered
            });

        } catch (error) {
            result.errors.push(`Execution error: ${(error as Error).message}`);
            logger.error(`Address boost buy execution error:`, error as Error);
        }

        return result;
    }

    private async addTaskStateWithLogs(
        taskId: number,
        status: string,
        executor: string | null,
        req: any | null,
        res: any | null,
        logs: TaskLog[]
    ): Promise<void> {
        try {
            const { data, error } = await supabase.rpc('add_task_state_with_logs', {
                p_task_id: taskId,
                p_status: status,
                p_executor: executor,
                p_req: req,
                p_res: res,
                p_logs: logs
            });

            if (error) {
                console.error('Error adding task state with logs:', error);
                throw error;
            }

            logger.clearLogs();
        } catch (error) {
            console.error('Failed to add task state with logs:', error);
            throw error;
        }
    }
}

export default AddressBoostBuyHandler;
