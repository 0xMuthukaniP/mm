import { PublicKey, Connection } from '@solana/web3.js';
import {
    MarketMakerSDK,
    PriorityFeeConfig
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
    fundAddressesBatch, 
    FundingConfig 
} from '@stardust-labs/sdk';
import {
    distributeTokensToBatch,
    executeDistributionStrategy,
    TokenDistributionConfig,
    DistributionStrategy,
    BatchDistributionResult
} from '@stardust-labs/sdk';
import {
    performMassCleanup,
    destroyTokensFromAddresses,
    estimateRecoverableAssets,
    MassCleanupConfig
} from '@stardust-labs/sdk';

const supabase = createClient(config.supabase.url, config.supabase.key);

/**
 * Request payload for address boost distribution operations
 */
export interface AddressBoostDistributionRequestPayload {
    /** Token mint address to distribute */
    target_token: string;
    /** Number of new addresses to create */
    address_count: number;
    /** Amount of tokens to distribute to each address */
    tokens_per_address: number;
    /** Amount of SOL to fund each address with (for rent) */
    sol_per_address?: number;
    /** Source wallet address containing the tokens to distribute */
    source_wallet_address: string;
    /** Whether to use random distribution amounts */
    use_random_amounts?: boolean;
    /** Minimum amount if using random distribution */
    min_random_amount?: number;
    /** Maximum amount if using random distribution */
    max_random_amount?: number;
    /** Whether to add random delays between operations */
    add_delays?: boolean;
    /** Minimum delay in ms */
    min_delay?: number;
    /** Maximum delay in ms */
    max_delay?: number;
    /** Whether to use mnemonic-based address generation */
    use_mnemonic?: boolean;
    /** Custom mnemonic (optional) */
    mnemonic?: string;
    /** Whether to enable cleanup mode (destroy tokens and recover rent) */
    enable_cleanup?: boolean;
    /** Whether to destroy tokens instead of transferring them back during cleanup */
    destroy_tokens_on_cleanup?: boolean;
}

/**
 * Result of address boost distribution operation
 */
export interface AddressBoostDistributionResult {
    success: boolean;
    total_addresses: number;
    successful_distributions: number;
    failed_distributions: number;
    total_tokens_distributed: number;
    generated_addresses: string[];
    distribution_tx_ids: string[];
    cleanup_result?: {
        successful_cleanups: number;
        failed_cleanups: number;
        total_sol_recovered: number;
        total_tokens_recovered: Record<string, number>;
        total_tokens_destroyed: Record<string, number>;
        cleanup_tx_ids: string[];
    };
    errors: string[];
}

/**
 * Handler for address-boost-distribution tasks
 * This implements Method 2: Create addresses → Distribute tokens → Optional cleanup
 */
export class AddressBoostDistributionHandler implements TaskHandler {
    async execute(task: Task): Promise<void> {
        logger.info(`Executing address-boost-distribution task`, { taskId: task.id });

        try {
            logger.setTaskId(task.id);

            // Get parameters from the SUBMITTED state's req field
            const submittedState = task.states.find(state => state.status === 'SUBMITTED');
            if (!submittedState || !submittedState.req) {
                throw new Error('No SUBMITTED state with request parameters found');
            }

            const req = submittedState.req as AddressBoostDistributionRequestPayload;
            logger.info(`Address boost distribution request`, { req });

            // Validate required parameters
            this.validateRequest(req, task);

            const marketMakerSDK = new MarketMakerSDK('solana', task.metadata.rpc_endpoint!);
            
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
            const result = await this.executeAddressBoostDistribution(task, marketMakerSDK, connection, req);
            const endTime = Date.now();
            const executionTime = endTime - startTime;

            if (result.failed_distributions === 0 && (!result.cleanup_result || result.cleanup_result.failed_cleanups === 0)) {
                // Complete success
                logger.info(`Address boost distribution completed successfully`, {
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
                        success_count: result.successful_distributions,
                        failed_count: result.failed_distributions,
                        tx_ids: result.distribution_tx_ids.concat(result.cleanup_result?.cleanup_tx_ids || []),
                        execution_time: executionTime,
                        addresses_created: result.total_addresses,
                        tokens_distributed: result.total_tokens_distributed
                    },
                    { res: result, logs: [] }
                );
            } else {
                // Partial success or failure
                const errorMessage = result.errors.length > 0 ? result.errors[0] : 'Some operations failed';
                logger.error(`Address boost distribution completed with errors`, new Error(errorMessage), {
                    taskId: task.id,
                    result
                });

                await this.addTaskStateWithLogs(
                    task.id,
                    result.successful_distributions > 0 ? 'PARTIALLY_COMPLETED' : 'ERRORED',
                    process.pid?.toString() || 'unknown',
                    null,
                    {
                        success: result.successful_distributions > 0,
                        result,
                        errors: result.errors,
                        execution_time: executionTime
                    },
                    logger.getLogs()
                );

                await updateTaskResult(
                    task.id,
                    result.successful_distributions > 0 ? 'PARTIALLY_COMPLETED' : 'ERRORED',
                    result.successful_distributions > 0 ? Math.floor((result.successful_distributions / result.total_addresses) * 100) : 0,
                    {
                        success_count: result.successful_distributions,
                        failed_count: result.failed_distributions,
                        tx_ids: result.distribution_tx_ids.concat(result.cleanup_result?.cleanup_tx_ids || []),
                        errors: result.errors
                    },
                    { res: result, logs: [] }
                );
            }

        } catch (error) {
            logger.error(`Address boost distribution failed`, error as Error, { taskId: task.id });
            
            // Re-throw the error to let the runner handle status updates consistently
            throw error;
        }
    }

    private validateRequest(req: AddressBoostDistributionRequestPayload, task: Task): void {
        if (!task.metadata.rpc_endpoint) {
            throw new Error('RPC endpoint is required');
        }
        if (!req.target_token) {
            throw new Error('Target token is required');
        }
        if (!req.address_count || req.address_count <= 0) {
            throw new Error('Address count must be greater than 0');
        }
        if (!req.tokens_per_address || req.tokens_per_address <= 0) {
            throw new Error('Tokens per address must be greater than 0');
        }
        if (!req.source_wallet_address) {
            throw new Error('Source wallet address is required');
        }
        if (req.use_random_amounts && (!req.min_random_amount || !req.max_random_amount)) {
            throw new Error('Min and max random amounts are required when using random amounts');
        }
    }

    private async executeAddressBoostDistribution(
        task: Task,
        sdk: MarketMakerSDK,
        connection: Connection,
        req: AddressBoostDistributionRequestPayload
    ): Promise<AddressBoostDistributionResult> {
        const result: AddressBoostDistributionResult = {
            success: false,
            total_addresses: req.address_count,
            successful_distributions: 0,
            failed_distributions: 0,
            total_tokens_distributed: 0,
            generated_addresses: [],
            distribution_tx_ids: [],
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

            // Step 2: Get source wallet keypair
            const sourceWalletKeypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([req.source_wallet_address]);
            if (sourceWalletKeypairs.length !== 1) {
                throw new Error('Invalid source wallet address');
            }
            const sourceWallet = sourceWalletKeypairs[0];

            // Step 3: Fund addresses with SOL if specified (for transaction fees and rent)
            if (req.sol_per_address && req.sol_per_address > 0) {
                logger.info(`Funding ${addresses.length} addresses with ${req.sol_per_address} SOL each`);
                const fundingConfig: FundingConfig = {
                    solAmount: req.sol_per_address,
                    sourceWallet: sourceWallet,
                    connection: connection
                };

                const fundingResults = await fundAddressesBatch(addresses, fundingConfig, 10);
                const successfulFunds = fundingResults.filter(r => r.success);
                
                if (successfulFunds.length < addresses.length) {
                    const failedFunds = fundingResults.filter(r => !r.success);
                    result.errors.push(`Failed to fund ${failedFunds.length} addresses`);
                    logger.warning(`Failed to fund ${failedFunds.length} out of ${addresses.length} addresses`);
                }
            }

            // Step 4: Distribute tokens to addresses
            logger.info(`Distributing tokens to ${addresses.length} addresses`);
            const tokenMint = new PublicKey(req.target_token);
            
            const distributionConfig: TokenDistributionConfig = {
                sourceWallet: sourceWallet,
                tokenMint: tokenMint,
                amountPerAddress: req.tokens_per_address,
                connection: connection,
                createAssociatedAccounts: true,
                maxRecipientsPerTx: 5
            };

            let distributionResult: BatchDistributionResult;

            if (req.use_random_amounts) {
                // Use distribution strategy with random amounts
                const strategy: DistributionStrategy = {
                    useRandomAmounts: true,
                    minAmount: req.min_random_amount || req.tokens_per_address * 0.5,
                    maxAmount: req.max_random_amount || req.tokens_per_address * 1.5,
                    addRandomDelays: req.add_delays || false,
                    minDelay: req.min_delay || 500,
                    maxDelay: req.max_delay || 2000
                };

                distributionResult = await executeDistributionStrategy(distributionConfig, addresses, strategy);
            } else {
                // Regular batch distribution
                distributionResult = await distributeTokensToBatch(distributionConfig, addresses);
            }

            // Process distribution results
            result.successful_distributions = distributionResult.successfulDistributions;
            result.failed_distributions = distributionResult.failedDistributions;
            result.total_tokens_distributed = distributionResult.totalTokensDistributed;
            result.distribution_tx_ids = distributionResult.results
                .filter(r => r.success && r.txSignature)
                .map(r => r.txSignature!);
            result.errors.push(...distributionResult.errors);

            logger.info(`Token distribution completed`, {
                successful: result.successful_distributions,
                failed: result.failed_distributions,
                totalDistributed: result.total_tokens_distributed
            });

            // Step 5: Optional cleanup (destroy tokens and recover rent)
            if (req.enable_cleanup) {
                logger.info(`Starting cleanup process for ${addresses.length} addresses`);
                
                const cleanupConfig: MassCleanupConfig = {
                    addresses: addresses,
                    destinationWallet: sourceWallet,
                    connection: connection,
                    targetTokenMint: tokenMint,
                    closeAllTokenAccounts: true,
                    transferRemainingSOL: true,
                    minRentBalance: 0.001,
                    batchSize: 5,
                    destroyTokens: req.destroy_tokens_on_cleanup || false
                };

                const cleanupResult = await performMassCleanup(cleanupConfig);

                result.cleanup_result = {
                    successful_cleanups: cleanupResult.successfulCleanups,
                    failed_cleanups: cleanupResult.failedCleanups,
                    total_sol_recovered: cleanupResult.totalSolRecovered,
                    total_tokens_recovered: cleanupResult.totalTokensRecovered,
                    total_tokens_destroyed: cleanupResult.totalTokensDestroyed,
                    cleanup_tx_ids: cleanupResult.results
                        .filter(r => r.success && r.txSignatures)
                        .flatMap(r => r.txSignatures!)
                };

                result.errors.push(...cleanupResult.errors);

                logger.info(`Cleanup completed`, {
                    successful: cleanupResult.successfulCleanups,
                    failed: cleanupResult.failedCleanups,
                    solRecovered: cleanupResult.totalSolRecovered,
                    tokensDestroyed: Object.values(cleanupResult.totalTokensDestroyed).reduce((a, b) => a + b, 0)
                });
            }

            // Calculate overall success
            result.success = result.successful_distributions > 0;

            logger.info(`Address boost distribution operation completed`, {
                totalAddresses: result.total_addresses,
                successfulDistributions: result.successful_distributions,
                totalTokensDistributed: result.total_tokens_distributed,
                cleanupEnabled: req.enable_cleanup
            });

        } catch (error) {
            result.errors.push(`Execution error: ${(error as Error).message}`);
            logger.error(`Address boost distribution execution error:`, error as Error);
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

export default AddressBoostDistributionHandler;
