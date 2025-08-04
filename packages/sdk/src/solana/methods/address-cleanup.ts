import {
    Connection,
    Keypair,
    PublicKey,
    Transaction,
    TransactionInstruction,
    sendAndConfirmTransaction,
    LAMPORTS_PER_SOL,
    SystemProgram
} from '@solana/web3.js';
import {
    TOKEN_PROGRAM_ID,
    ASSOCIATED_TOKEN_PROGRAM_ID,
    createAssociatedTokenAccountInstruction,
    createTransferInstruction,
    createCloseAccountInstruction,
    getAssociatedTokenAddress,
    getMint
} from '@solana/spl-token';
import { GeneratedAddress } from '../utils/address-generation';
import { CleanupResult, cleanupAddress, cleanupAddressesBatch } from '../utils/address-management';

/**
 * Configuration for mass address cleanup operations
 */
export interface MassCleanupConfig {
    /** Source addresses to clean up */
    addresses: GeneratedAddress[];
    /** Destination wallet to receive recovered funds */
    destinationWallet: Keypair;
    /** Connection to Solana network */
    connection: Connection;
    /** Specific token mint to clean up (if not provided, cleans all tokens) */
    targetTokenMint?: PublicKey;
    /** Whether to close all token accounts */
    closeAllTokenAccounts?: boolean;
    /** Whether to transfer remaining SOL */
    transferRemainingSOL?: boolean;
    /** Minimum SOL balance to leave for rent */
    minRentBalance?: number;
    /** Batch size for processing */
    batchSize?: number;
    /** Whether to destroy tokens instead of transferring them */
    destroyTokens?: boolean;
}

/**
 * Result of mass cleanup operation
 */
export interface MassCleanupResult {
    totalAddresses: number;
    successfulCleanups: number;
    failedCleanups: number;
    totalSolRecovered: number;
    totalTokensRecovered: Record<string, number>; // mint -> amount
    totalTokensDestroyed: Record<string, number>; // mint -> amount
    results: CleanupResult[];
    errors: string[];
    estimatedRentRecovered: number;
}

/**
 * Configuration for token destruction (burning)
 */
export interface TokenDestructionConfig {
    /** Addresses containing tokens to destroy */
    addresses: GeneratedAddress[];
    /** Token mint to destroy */
    tokenMint: PublicKey;
    /** Connection to Solana network */
    connection: Connection;
    /** Batch size for processing */
    batchSize?: number;
}

/**
 * Result of token destruction operation
 */
export interface TokenDestructionResult {
    totalAddresses: number;
    successfulDestructions: number;
    failedDestructions: number;
    totalTokensDestroyed: number;
    results: Array<{
        address: string;
        success: boolean;
        tokensDestroyed?: number;
        txSignature?: string;
        error?: string;
    }>;
    errors: string[];
}

/**
 * Perform mass cleanup of addresses with comprehensive fund and token recovery
 * @param config Mass cleanup configuration
 * @returns Mass cleanup result
 */
export async function performMassCleanup(config: MassCleanupConfig): Promise<MassCleanupResult> {
    const {
        addresses,
        destinationWallet,
        connection,
        targetTokenMint,
        closeAllTokenAccounts = true,
        transferRemainingSOL = true,
        minRentBalance = 0.001,
        batchSize = 5,
        destroyTokens = false
    } = config;

    const results: CleanupResult[] = [];
    const errors: string[] = [];
    let totalSolRecovered = 0;
    const totalTokensRecovered: Record<string, number> = {};
    const totalTokensDestroyed: Record<string, number> = {};
    let successfulCleanups = 0;
    let failedCleanups = 0;
    let estimatedRentRecovered = 0;

    try {
        // If we're destroying tokens, handle that first
        if (destroyTokens && targetTokenMint) {
            const destructionResult = await destroyTokensFromAddresses({
                addresses,
                tokenMint: targetTokenMint,
                connection,
                batchSize
            });

            // Add destruction results to totals
            totalTokensDestroyed[targetTokenMint.toBase58()] = destructionResult.totalTokensDestroyed;
            errors.push(...destructionResult.errors);
        }

        // Process cleanup in batches
        for (let i = 0; i < addresses.length; i += batchSize) {
            const batch = addresses.slice(i, i + batchSize);
            
            // Process each address in the batch
            for (const address of batch) {
                try {
                    // Customize cleanup for specific token or all tokens
                    const cleanupResult = await cleanupAddressAdvanced(address, {
                        destinationWallet,
                        connection,
                        targetTokenMint,
                        closeAllTokenAccounts,
                        transferRemainingSOL,
                        minRentBalance,
                        destroySpecificTokens: destroyTokens
                    });

                    results.push(cleanupResult);

                    if (cleanupResult.success) {
                        successfulCleanups++;
                        if (cleanupResult.recoveredSol) {
                            totalSolRecovered += cleanupResult.recoveredSol;
                        }
                        
                        // Aggregate recovered tokens
                        if (cleanupResult.recoveredTokens) {
                            cleanupResult.recoveredTokens.forEach(token => {
                                totalTokensRecovered[token.mint] = (totalTokensRecovered[token.mint] || 0) + token.amount;
                            });
                        }

                        // Estimate rent recovered from closed accounts
                        if (cleanupResult.recoveredTokens) {
                            estimatedRentRecovered += cleanupResult.recoveredTokens.length * 0.00203928; // Approximate ATA rent
                        }
                    } else {
                        failedCleanups++;
                        if (cleanupResult.error) {
                            errors.push(`${cleanupResult.address}: ${cleanupResult.error}`);
                        }
                    }

                    // Small delay between addresses
                    await new Promise(resolve => setTimeout(resolve, 500));

                } catch (error) {
                    failedCleanups++;
                    const errorMsg = `${address.address}: ${(error as Error).message}`;
                    errors.push(errorMsg);
                    
                    results.push({
                        success: false,
                        address: address.address,
                        error: (error as Error).message
                    });
                }
            }

            // Longer delay between batches
            if (i + batchSize < addresses.length) {
                await new Promise(resolve => setTimeout(resolve, 2000));
            }
        }

    } catch (error) {
        errors.push(`Mass cleanup failed: ${(error as Error).message}`);
    }

    return {
        totalAddresses: addresses.length,
        successfulCleanups,
        failedCleanups,
        totalSolRecovered,
        totalTokensRecovered,
        totalTokensDestroyed,
        results,
        errors,
        estimatedRentRecovered
    };
}

/**
 * Advanced cleanup for a single address with more options
 */
async function cleanupAddressAdvanced(
    address: GeneratedAddress,
    config: {
        destinationWallet: Keypair;
        connection: Connection;
        targetTokenMint?: PublicKey;
        closeAllTokenAccounts?: boolean;
        transferRemainingSOL?: boolean;
        minRentBalance?: number;
        destroySpecificTokens?: boolean;
    }
): Promise<CleanupResult> {
    const {
        destinationWallet,
        connection,
        targetTokenMint,
        closeAllTokenAccounts = true,
        transferRemainingSOL = true,
        minRentBalance = 0.001,
        destroySpecificTokens = false
    } = config;

    const txSignatures: string[] = [];
    const recoveredTokens: Array<{ mint: string; amount: number }> = [];

    try {
        // Get all token accounts
        const tokenAccounts = await connection.getTokenAccountsByOwner(
            address.keypair.publicKey,
            { programId: TOKEN_PROGRAM_ID }
        );

        // Process token accounts
        for (const tokenAccount of tokenAccounts.value) {
            const accountInfo = await connection.getTokenAccountBalance(tokenAccount.pubkey);
            const mint = new PublicKey((accountInfo.value as any).mint);
            
            // Skip if we're only targeting a specific token and this isn't it
            if (targetTokenMint && !mint.equals(targetTokenMint)) {
                continue;
            }

            if (accountInfo.value.uiAmount && accountInfo.value.uiAmount > 0) {
                if (destroySpecificTokens && targetTokenMint && mint.equals(targetTokenMint)) {
                    // Destroy tokens by closing the account (tokens are burned)
                    const closeInstruction = createCloseAccountInstruction(
                        tokenAccount.pubkey,
                        destinationWallet.publicKey, // Rent goes to destination
                        address.keypair.publicKey
                    );
                    
                    const transaction = new Transaction().add(closeInstruction);
                    const signature = await sendAndConfirmTransaction(
                        connection,
                        transaction,
                        [address.keypair],
                        { commitment: 'confirmed' }
                    );
                    
                    txSignatures.push(signature);
                    // Don't count destroyed tokens as recovered
                } else {
                    // Transfer tokens to destination
                    const destinationAta = await getAssociatedTokenAddress(
                        mint,
                        destinationWallet.publicKey
                    );
                    
                    // Create destination ATA if needed
                    const destinationAtaInfo = await connection.getAccountInfo(destinationAta);
                    const instructions: TransactionInstruction[] = [];
                    
                    if (!destinationAtaInfo) {
                        instructions.push(
                            createAssociatedTokenAccountInstruction(
                                destinationWallet.publicKey,
                                destinationAta,
                                destinationWallet.publicKey,
                                mint
                            )
                        );
                    }
                    
                    // Transfer and close
                    instructions.push(
                        createTransferInstruction(
                            tokenAccount.pubkey,
                            destinationAta,
                            address.keypair.publicKey,
                            BigInt(accountInfo.value.amount)
                        ),
                        createCloseAccountInstruction(
                            tokenAccount.pubkey,
                            destinationWallet.publicKey,
                            address.keypair.publicKey
                        )
                    );
                    
                    const transaction = new Transaction().add(...instructions);
                    const signature = await sendAndConfirmTransaction(
                        connection,
                        transaction,
                        [address.keypair, destinationWallet],
                        { commitment: 'confirmed' }
                    );
                    
                    txSignatures.push(signature);
                    recoveredTokens.push({
                        mint: mint.toBase58(),
                        amount: accountInfo.value.uiAmount
                    });
                }
            } else if (closeAllTokenAccounts) {
                // Close empty accounts
                const closeInstruction = createCloseAccountInstruction(
                    tokenAccount.pubkey,
                    destinationWallet.publicKey,
                    address.keypair.publicKey
                );
                
                const transaction = new Transaction().add(closeInstruction);
                const signature = await sendAndConfirmTransaction(
                    connection,
                    transaction,
                    [address.keypair],
                    { commitment: 'confirmed' }
                );
                
                txSignatures.push(signature);
            }
        }

        // Transfer remaining SOL if requested
        let recoveredSol = 0;
        if (transferRemainingSOL) {
            const currentBalance = await connection.getBalance(address.keypair.publicKey);
            const availableBalance = currentBalance / LAMPORTS_PER_SOL;
            
            if (availableBalance > minRentBalance + 0.001) {
                const transferAmount = availableBalance - minRentBalance - 0.001;
                const transferLamports = Math.floor(transferAmount * LAMPORTS_PER_SOL);
                
                const transferTransaction = new Transaction().add(
                    SystemProgram.transfer({
                        fromPubkey: address.keypair.publicKey,
                        toPubkey: destinationWallet.publicKey,
                        lamports: transferLamports
                    })
                );
                
                const signature = await sendAndConfirmTransaction(
                    connection,
                    transferTransaction,
                    [address.keypair],
                    { commitment: 'confirmed' }
                );
                
                txSignatures.push(signature);
                recoveredSol = transferAmount;
            }
        }

        return {
            success: true,
            address: address.address,
            recoveredSol,
            recoveredTokens,
            txSignatures
        };

    } catch (error) {
        return {
            success: false,
            address: address.address,
            error: (error as Error).message
        };
    }
}

/**
 * Destroy tokens from multiple addresses by burning them
 * @param config Token destruction configuration
 * @returns Token destruction result
 */
export async function destroyTokensFromAddresses(config: TokenDestructionConfig): Promise<TokenDestructionResult> {
    const { addresses, tokenMint, connection, batchSize = 10 } = config;
    
    const results: Array<{
        address: string;
        success: boolean;
        tokensDestroyed?: number;
        txSignature?: string;
        error?: string;
    }> = [];
    
    const errors: string[] = [];
    let totalTokensDestroyed = 0;
    let successfulDestructions = 0;
    let failedDestructions = 0;

    // Process addresses in batches
    for (let i = 0; i < addresses.length; i += batchSize) {
        const batch = addresses.slice(i, i + batchSize);
        
        for (const address of batch) {
            try {
                // Get token account for this mint
                const tokenAccount = await getAssociatedTokenAddress(
                    tokenMint,
                    address.keypair.publicKey
                );
                
                // Check if account exists and has tokens
                const accountInfo = await connection.getTokenAccountBalance(tokenAccount);
                
                if (accountInfo.value.uiAmount && accountInfo.value.uiAmount > 0) {
                    // Close the account to burn the tokens
                    const closeInstruction = createCloseAccountInstruction(
                        tokenAccount,
                        address.keypair.publicKey, // Rent goes back to the token account owner
                        address.keypair.publicKey
                    );
                    
                    const transaction = new Transaction().add(closeInstruction);
                    const signature = await sendAndConfirmTransaction(
                        connection,
                        transaction,
                        [address.keypair],
                        { commitment: 'confirmed' }
                    );
                    
                    results.push({
                        address: address.address,
                        success: true,
                        tokensDestroyed: accountInfo.value.uiAmount,
                        txSignature: signature
                    });
                    
                    totalTokensDestroyed += accountInfo.value.uiAmount;
                    successfulDestructions++;
                } else {
                    results.push({
                        address: address.address,
                        success: true,
                        tokensDestroyed: 0
                    });
                    successfulDestructions++;
                }
                
                // Small delay between operations
                await new Promise(resolve => setTimeout(resolve, 300));
                
            } catch (error) {
                const errorMsg = `${address.address}: ${(error as Error).message}`;
                errors.push(errorMsg);
                
                results.push({
                    address: address.address,
                    success: false,
                    error: (error as Error).message
                });
                
                failedDestructions++;
            }
        }
        
        // Delay between batches
        if (i + batchSize < addresses.length) {
            await new Promise(resolve => setTimeout(resolve, 1000));
        }
    }

    return {
        totalAddresses: addresses.length,
        successfulDestructions,
        failedDestructions,
        totalTokensDestroyed,
        results,
        errors
    };
}

/**
 * Estimate the total recoverable value from a set of addresses
 * @param addresses Addresses to analyze
 * @param connection Connection to Solana network
 * @param targetTokenMint Optional specific token to analyze
 * @returns Estimation of recoverable assets
 */
export async function estimateRecoverableAssets(
    addresses: GeneratedAddress[],
    connection: Connection,
    targetTokenMint?: PublicKey
): Promise<{
    totalSolBalance: number;
    tokenBalances: Record<string, number>; // mint -> total amount
    estimatedRentRecoverable: number;
    totalAddressesWithTokens: number;
    totalTokenAccounts: number;
}> {
    let totalSolBalance = 0;
    const tokenBalances: Record<string, number> = {};
    let totalTokenAccounts = 0;
    let totalAddressesWithTokens = 0;

    for (const address of addresses) {
        try {
            // Get SOL balance
            const solBalance = await connection.getBalance(address.keypair.publicKey);
            totalSolBalance += solBalance / LAMPORTS_PER_SOL;

            // Get token accounts
            const tokenAccounts = await connection.getTokenAccountsByOwner(
                address.keypair.publicKey,
                { programId: TOKEN_PROGRAM_ID }
            );

            let hasTokens = false;
            for (const tokenAccount of tokenAccounts.value) {
                const accountInfo = await connection.getTokenAccountBalance(tokenAccount.pubkey);
                const mint = (accountInfo.value as any).mint;
                
                // Skip if we're only interested in a specific token
                if (targetTokenMint && !new PublicKey(mint).equals(targetTokenMint)) {
                    continue;
                }

                totalTokenAccounts++;
                
                if (accountInfo.value.uiAmount && accountInfo.value.uiAmount > 0) {
                    tokenBalances[mint] = (tokenBalances[mint] || 0) + accountInfo.value.uiAmount;
                    hasTokens = true;
                }
            }
            
            if (hasTokens) {
                totalAddressesWithTokens++;
            }

        } catch (error) {
            console.warn(`Error analyzing address ${address.address}:`, error);
        }
    }

    // Estimate rent recoverable (approximately 0.00203928 SOL per token account)
    const estimatedRentRecoverable = totalTokenAccounts * 0.00203928;

    return {
        totalSolBalance,
        tokenBalances,
        estimatedRentRecoverable,
        totalAddressesWithTokens,
        totalTokenAccounts
    };
}