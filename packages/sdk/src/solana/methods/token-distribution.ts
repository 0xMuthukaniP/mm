import {
    Connection,
    Keypair,
    PublicKey,
    Transaction,
    TransactionInstruction,
    sendAndConfirmTransaction,
    LAMPORTS_PER_SOL
} from '@solana/web3.js';
import {
    TOKEN_PROGRAM_ID,
    ASSOCIATED_TOKEN_PROGRAM_ID,
    createAssociatedTokenAccountInstruction,
    createTransferInstruction,
    getAssociatedTokenAddress,
    getMint
} from '@solana/spl-token';
import { GeneratedAddress } from '../utils/address-generation';

/**
 * Configuration for token distribution
 */
export interface TokenDistributionConfig {
    /** Source wallet containing the tokens */
    sourceWallet: Keypair;
    /** Token mint address */
    tokenMint: PublicKey;
    /** Amount of tokens to distribute to each address */
    amountPerAddress: number;
    /** Connection to Solana network */
    connection: Connection;
    /** Whether to create associated token accounts if they don't exist */
    createAssociatedAccounts?: boolean;
    /** Maximum number of recipients per transaction (default: 10) */
    maxRecipientsPerTx?: number;
}

/**
 * Result of token distribution to a single address
 */
export interface DistributionResult {
    success: boolean;
    recipientAddress: string;
    amount: number;
    txSignature?: string;
    error?: string;
    created_ata?: boolean;
}

/**
 * Summary result of batch token distribution
 */
export interface BatchDistributionResult {
    totalRecipients: number;
    successfulDistributions: number;
    failedDistributions: number;
    totalTokensDistributed: number;
    results: DistributionResult[];
    errors: string[];
}

/**
 * Distribute tokens to a single address
 * @param config Token distribution configuration
 * @param recipient Recipient address information
 * @returns Distribution result
 */
export async function distributeTokensToAddress(
    config: TokenDistributionConfig,
    recipient: GeneratedAddress
): Promise<DistributionResult> {
    try {
        const {
            sourceWallet,
            tokenMint,
            amountPerAddress,
            connection,
            createAssociatedAccounts = true
        } = config;

        // Get token mint info to determine decimals
        const mintInfo = await getMint(connection, tokenMint);
        const tokenAmount = BigInt(Math.floor(amountPerAddress * Math.pow(10, mintInfo.decimals)));

        // Get source ATA
        const sourceAta = await getAssociatedTokenAddress(
            tokenMint,
            sourceWallet.publicKey
        );

        // Get recipient ATA
        const recipientAta = await getAssociatedTokenAddress(
            tokenMint,
            recipient.keypair.publicKey
        );

        // Check if recipient ATA exists
        const recipientAtaInfo = await connection.getAccountInfo(recipientAta);
        const instructions: TransactionInstruction[] = [];
        let createdAta = false;

        // Create recipient ATA if it doesn't exist
        if (!recipientAtaInfo && createAssociatedAccounts) {
            instructions.push(
                createAssociatedTokenAccountInstruction(
                    sourceWallet.publicKey, // payer
                    recipientAta,
                    recipient.keypair.publicKey,
                    tokenMint
                )
            );
            createdAta = true;
        } else if (!recipientAtaInfo) {
            throw new Error(`Associated token account does not exist for recipient ${recipient.address}`);
        }

        // Add transfer instruction
        instructions.push(
            createTransferInstruction(
                sourceAta,
                recipientAta,
                sourceWallet.publicKey,
                tokenAmount
            )
        );

        // Create and send transaction
        const transaction = new Transaction().add(...instructions);
        const signature = await sendAndConfirmTransaction(
            connection,
            transaction,
            [sourceWallet],
            { commitment: 'confirmed' }
        );

        return {
            success: true,
            recipientAddress: recipient.address,
            amount: amountPerAddress,
            txSignature: signature,
            created_ata: createdAta
        };
    } catch (error) {
        return {
            success: false,
            recipientAddress: recipient.address,
            amount: config.amountPerAddress,
            error: (error as Error).message
        };
    }
}

/**
 * Distribute tokens to multiple addresses in batches
 * @param config Token distribution configuration
 * @param recipients Array of recipient addresses
 * @returns Batch distribution result
 */
export async function distributeTokensToBatch(
    config: TokenDistributionConfig,
    recipients: GeneratedAddress[]
): Promise<BatchDistributionResult> {
    const results: DistributionResult[] = [];
    const errors: string[] = [];
    let totalTokensDistributed = 0;
    let successfulDistributions = 0;
    let failedDistributions = 0;

    const batchSize = config.maxRecipientsPerTx || 10;

    // Process recipients in batches
    for (let i = 0; i < recipients.length; i += batchSize) {
        const batch = recipients.slice(i, i + batchSize);
        
        try {
            // Process batch in parallel
            const batchPromises = batch.map(recipient => 
                distributeTokensToAddress(config, recipient)
            );
            
            const batchResults = await Promise.allSettled(batchPromises);
            
            // Process results
            batchResults.forEach((result, index) => {
                if (result.status === 'fulfilled') {
                    const distributionResult = result.value;
                    results.push(distributionResult);
                    
                    if (distributionResult.success) {
                        successfulDistributions++;
                        totalTokensDistributed += distributionResult.amount;
                    } else {
                        failedDistributions++;
                        if (distributionResult.error) {
                            errors.push(`${distributionResult.recipientAddress}: ${distributionResult.error}`);
                        }
                    }
                } else {
                    const recipient = batch[index];
                    failedDistributions++;
                    const errorMsg = `${recipient.address}: ${result.reason?.message || 'Unknown error'}`;
                    errors.push(errorMsg);
                    
                    results.push({
                        success: false,
                        recipientAddress: recipient.address,
                        amount: config.amountPerAddress,
                        error: result.reason?.message || 'Unknown error'
                    });
                }
            });
            
        } catch (batchError) {
            // Handle batch-level errors
            const errorMsg = `Batch ${Math.floor(i / batchSize) + 1} failed: ${(batchError as Error).message}`;
            errors.push(errorMsg);
            
            // Mark all addresses in this batch as failed
            batch.forEach(recipient => {
                failedDistributions++;
                results.push({
                    success: false,
                    recipientAddress: recipient.address,
                    amount: config.amountPerAddress,
                    error: errorMsg
                });
            });
        }
        
        // Add delay between batches to avoid rate limiting
        if (i + batchSize < recipients.length) {
            await new Promise(resolve => setTimeout(resolve, 1000));
        }
    }

    return {
        totalRecipients: recipients.length,
        successfulDistributions,
        failedDistributions,
        totalTokensDistributed,
        results,
        errors
    };
}

/**
 * Create a comprehensive token distribution strategy
 * @param config Token distribution configuration
 * @param recipients Array of recipient addresses
 * @param strategy Distribution strategy options
 * @returns Distribution result with detailed analytics
 */
export interface DistributionStrategy {
    /** Whether to use random amounts (within a range) */
    useRandomAmounts?: boolean;
    /** Minimum amount if using random amounts */
    minAmount?: number;
    /** Maximum amount if using random amounts */
    maxAmount?: number;
    /** Whether to add random delays between transactions */
    addRandomDelays?: boolean;
    /** Minimum delay in ms */
    minDelay?: number;
    /** Maximum delay in ms */
    maxDelay?: number;
}

export async function executeDistributionStrategy(
    config: TokenDistributionConfig,
    recipients: GeneratedAddress[],
    strategy: DistributionStrategy = {}
): Promise<BatchDistributionResult> {
    const {
        useRandomAmounts = false,
        minAmount = config.amountPerAddress * 0.5,
        maxAmount = config.amountPerAddress * 1.5,
        addRandomDelays = false,
        minDelay = 500,
        maxDelay = 2000
    } = strategy;

    const results: DistributionResult[] = [];
    const errors: string[] = [];
    let totalTokensDistributed = 0;
    let successfulDistributions = 0;
    let failedDistributions = 0;

    // Process recipients one by one for better control
    for (const recipient of recipients) {
        try {
            // Calculate amount for this recipient
            const amount = useRandomAmounts 
                ? minAmount + Math.random() * (maxAmount - minAmount)
                : config.amountPerAddress;

            // Create modified config for this recipient
            const recipientConfig = {
                ...config,
                amountPerAddress: amount
            };

            // Distribute to this recipient
            const result = await distributeTokensToAddress(recipientConfig, recipient);
            results.push(result);

            if (result.success) {
                successfulDistributions++;
                totalTokensDistributed += result.amount;
            } else {
                failedDistributions++;
                if (result.error) {
                    errors.push(`${result.recipientAddress}: ${result.error}`);
                }
            }

            // Add random delay if specified
            if (addRandomDelays) {
                const delay = minDelay + Math.random() * (maxDelay - minDelay);
                await new Promise(resolve => setTimeout(resolve, delay));
            }

        } catch (error) {
            failedDistributions++;
            const errorMsg = `${recipient.address}: ${(error as Error).message}`;
            errors.push(errorMsg);
            
            results.push({
                success: false,
                recipientAddress: recipient.address,
                amount: config.amountPerAddress,
                error: (error as Error).message
            });
        }
    }

    return {
        totalRecipients: recipients.length,
        successfulDistributions,
        failedDistributions,
        totalTokensDistributed,
        results,
        errors
    };
}

/**
 * Estimate the cost of token distribution (in SOL for transaction fees and ATA creation)
 * @param config Token distribution configuration
 * @param recipientCount Number of recipients
 * @returns Estimated cost breakdown
 */
export async function estimateDistributionCost(
    config: TokenDistributionConfig,
    recipientCount: number
): Promise<{
    estimatedFees: number; // SOL
    ataCreationCost: number; // SOL (if creating ATAs)
    totalEstimatedCost: number; // SOL
}> {
    const { connection, createAssociatedAccounts = true } = config;
    
    // Get recent blockhash to estimate fees
    const { feeCalculator } = await connection.getRecentBlockhash();
    const baseFeePerSignature = feeCalculator?.lamportsPerSignature || 5000;
    
    // Estimate transaction fees (assuming 1 transaction per recipient for simplicity)
    const estimatedFeesLamports = recipientCount * baseFeePerSignature;
    const estimatedFees = estimatedFeesLamports / LAMPORTS_PER_SOL;
    
    // ATA creation cost (approximately 0.00203928 SOL per ATA)
    const ataCreationCostLamports = createAssociatedAccounts ? recipientCount * 2039280 : 0;
    const ataCreationCost = ataCreationCostLamports / LAMPORTS_PER_SOL;
    
    const totalEstimatedCost = estimatedFees + ataCreationCost;
    
    return {
        estimatedFees,
        ataCreationCost,
        totalEstimatedCost
    };
}