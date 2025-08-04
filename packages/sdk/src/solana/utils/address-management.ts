import {
    Connection,
    Keypair,
    LAMPORTS_PER_SOL,
    PublicKey,
    SystemProgram,
    Transaction,
    TransactionInstruction,
    sendAndConfirmTransaction
} from '@solana/web3.js';
import {
    ASSOCIATED_TOKEN_PROGRAM_ID,
    TOKEN_PROGRAM_ID,
    createAssociatedTokenAccountInstruction,
    createCloseAccountInstruction,
    createTransferInstruction,
    getAssociatedTokenAddress
} from '@solana/spl-token';
import { GeneratedAddress } from './address-generation';

/**
 * Configuration for address funding
 */
export interface FundingConfig {
    /** Amount of SOL to fund each address with (in SOL, not lamports) */
    solAmount: number;
    /** Source wallet to fund from */
    sourceWallet: Keypair;
    /** Connection to Solana network */
    connection: Connection;
}

/**
 * Configuration for address cleanup
 */
export interface CleanupConfig {
    /** Destination wallet to receive remaining funds */
    destinationWallet: Keypair;
    /** Connection to Solana network */
    connection: Connection;
    /** Whether to close token accounts */
    closeTokenAccounts?: boolean;
    /** Minimum SOL balance to leave for rent (default: 0.001 SOL) */
    minRentBalance?: number;
}

/**
 * Result of funding operation
 */
export interface FundingResult {
    success: boolean;
    address: string;
    txSignature?: string;
    error?: string;
    finalBalance?: number;
}

/**
 * Result of cleanup operation
 */
export interface CleanupResult {
    success: boolean;
    address: string;
    recoveredSol?: number;
    recoveredTokens?: Array<{
        mint: string;
        amount: number;
    }>;
    txSignatures?: string[];
    error?: string;
}

/**
 * Fund a single address with SOL
 * @param address Generated address to fund
 * @param config Funding configuration
 * @returns Funding result
 */
export async function fundAddress(
    address: GeneratedAddress,
    config: FundingConfig
): Promise<FundingResult> {
    try {
        const { solAmount, sourceWallet, connection } = config;
        const lamports = Math.floor(solAmount * LAMPORTS_PER_SOL);
        
        // Create transfer transaction
        const transaction = new Transaction().add(
            SystemProgram.transfer({
                fromPubkey: sourceWallet.publicKey,
                toPubkey: address.keypair.publicKey,
                lamports
            })
        );
        
        // Send and confirm transaction
        const signature = await sendAndConfirmTransaction(
            connection,
            transaction,
            [sourceWallet],
            { commitment: 'confirmed' }
        );
        
        // Get final balance
        const finalBalance = await connection.getBalance(address.keypair.publicKey);
        
        return {
            success: true,
            address: address.address,
            txSignature: signature,
            finalBalance: finalBalance / LAMPORTS_PER_SOL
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
 * Fund multiple addresses with SOL in batches
 * @param addresses Array of generated addresses to fund
 * @param config Funding configuration
 * @param batchSize Number of addresses to fund per batch (default: 10)
 * @returns Array of funding results
 */
export async function fundAddressesBatch(
    addresses: GeneratedAddress[],
    config: FundingConfig,
    batchSize: number = 10
): Promise<FundingResult[]> {
    const results: FundingResult[] = [];
    
    // Process addresses in batches
    for (let i = 0; i < addresses.length; i += batchSize) {
        const batch = addresses.slice(i, i + batchSize);
        
        // Process batch in parallel
        const batchPromises = batch.map(address => fundAddress(address, config));
        const batchResults = await Promise.allSettled(batchPromises);
        
        // Process results
        batchResults.forEach((result, index) => {
            if (result.status === 'fulfilled') {
                results.push(result.value);
            } else {
                results.push({
                    success: false,
                    address: batch[index].address,
                    error: result.reason?.message || 'Unknown error'
                });
            }
        });
        
        // Add delay between batches to avoid rate limiting
        if (i + batchSize < addresses.length) {
            await new Promise(resolve => setTimeout(resolve, 1000));
        }
    }
    
    return results;
}

/**
 * Clean up a single address by transferring remaining funds and closing accounts
 * @param address Generated address to clean up
 * @param config Cleanup configuration
 * @returns Cleanup result
 */
export async function cleanupAddress(
    address: GeneratedAddress,
    config: CleanupConfig
): Promise<CleanupResult> {
    try {
        const { destinationWallet, connection, closeTokenAccounts = true, minRentBalance = 0.001 } = config;
        const txSignatures: string[] = [];
        const recoveredTokens: Array<{ mint: string; amount: number }> = [];
        
        // Get current SOL balance
        const currentBalance = await connection.getBalance(address.keypair.publicKey);
        const currentSolBalance = currentBalance / LAMPORTS_PER_SOL;
        
        // If closing token accounts, do that first
        if (closeTokenAccounts) {
            try {
                // Get all token accounts for this address
                const tokenAccounts = await connection.getTokenAccountsByOwner(
                    address.keypair.publicKey,
                    { programId: TOKEN_PROGRAM_ID }
                );
                
                for (const tokenAccount of tokenAccounts.value) {
                    const accountInfo = await connection.getTokenAccountBalance(tokenAccount.pubkey);
                    
                    if (accountInfo.value.uiAmount && accountInfo.value.uiAmount > 0) {
                        // Transfer tokens to destination
                        const mint = new PublicKey((accountInfo.value as any).mint);
                        const destinationAta = await getAssociatedTokenAddress(
                            mint,
                            destinationWallet.publicKey
                        );
                        
                        // Create destination ATA if it doesn't exist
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
                        
                        // Transfer tokens
                        instructions.push(
                            createTransferInstruction(
                                tokenAccount.pubkey,
                                destinationAta,
                                address.keypair.publicKey,
                                BigInt(accountInfo.value.amount)
                            )
                        );
                        
                        // Close token account
                        instructions.push(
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
                    } else if (accountInfo.value.uiAmount === 0) {
                        // Close empty token account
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
            } catch (tokenError) {
                console.warn(`Error cleaning up token accounts for ${address.address}:`, tokenError);
            }
        }
        
        // Transfer remaining SOL (minus rent and fees)
        let recoveredSol = 0;
        const updatedBalance = await connection.getBalance(address.keypair.publicKey);
        const availableBalance = updatedBalance / LAMPORTS_PER_SOL;
        
        if (availableBalance > minRentBalance + 0.001) { // Leave some extra for transaction fees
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
 * Clean up multiple addresses in batches
 * @param addresses Array of generated addresses to clean up
 * @param config Cleanup configuration
 * @param batchSize Number of addresses to clean up per batch (default: 5)
 * @returns Array of cleanup results
 */
export async function cleanupAddressesBatch(
    addresses: GeneratedAddress[],
    config: CleanupConfig,
    batchSize: number = 5
): Promise<CleanupResult[]> {
    const results: CleanupResult[] = [];
    
    // Process addresses in batches
    for (let i = 0; i < addresses.length; i += batchSize) {
        const batch = addresses.slice(i, i + batchSize);
        
        // Process batch sequentially to avoid overwhelming the network
        for (const address of batch) {
            const result = await cleanupAddress(address, config);
            results.push(result);
            
            // Small delay between cleanups
            await new Promise(resolve => setTimeout(resolve, 500));
        }
        
        // Longer delay between batches
        if (i + batchSize < addresses.length) {
            await new Promise(resolve => setTimeout(resolve, 2000));
        }
    }
    
    return results;
}

/**
 * Get balance information for an address
 * @param address Generated address to check
 * @param connection Connection to Solana network
 * @returns Balance information
 */
export async function getAddressBalanceInfo(
    address: GeneratedAddress,
    connection: Connection
): Promise<{
    solBalance: number;
    tokenAccounts: Array<{
        mint: string;
        amount: number;
        decimals: number;
    }>;
}> {
    // Get SOL balance
    const solBalance = await connection.getBalance(address.keypair.publicKey);
    
    // Get token accounts
    const tokenAccounts = await connection.getTokenAccountsByOwner(
        address.keypair.publicKey,
        { programId: TOKEN_PROGRAM_ID }
    );
    
    const tokenInfo = [];
    for (const tokenAccount of tokenAccounts.value) {
        const accountBalance = await connection.getTokenAccountBalance(tokenAccount.pubkey);
        if (accountBalance.value.uiAmount && accountBalance.value.uiAmount > 0) {
            // Get the mint from the parsed account data
            const accountData = await connection.getParsedAccountInfo(tokenAccount.pubkey);
            const parsedData = accountData.value?.data as any;
            
            tokenInfo.push({
                mint: (accountBalance.value as any).mint,
                amount: accountBalance.value.uiAmount,
                decimals: accountBalance.value.decimals
            });
        }
    }
    
    return {
        solBalance: solBalance / LAMPORTS_PER_SOL,
        tokenAccounts: tokenInfo
    };
}
