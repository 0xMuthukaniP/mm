import { TOKEN_PROGRAM_ID } from '@solana/spl-token';
import { Connection, PublicKey } from '@solana/web3.js';
import { GetBalanceOptions } from './balance';
import { getRpcUrl } from './common';
import { getCurrentConnection } from '../../network/network-manager';

/**
 * Interface for token account info
 */
export interface TokenAccountInfo {
    /** The token mint address */
    mint: string;
    /** The owner of the token account */
    owner: string;
    /** The token account address */
    address: string;
    /** The token amount as a number with decimal precision applied */
    amount: number;
    /** The raw token amount as a bigint */
    rawAmount: bigint;
    /** The number of decimals for the token */
    decimals: number;
}

/**
 * Interface for token balances by mint
 */
export interface TokenBalances {
    /** Map of token mint addresses to token balances */
    [mint: string]: number;
}

/**
 * Options for getting token balances
 */
export interface GetTokenBalanceOptions extends GetBalanceOptions {
    /** Whether to include tokens with zero balance */
    includeZeroBalances?: boolean;
}

/**
 * Get all SPL token balances for a wallet address
 * @param ownerAddress - The wallet address (base58 encoded string)
 * @param options - Options for the operation
 * @returns A Promise resolving to an object mapping token mints to balances
 */
export async function getTokenBalances(
    ownerAddress: string,
    options: GetTokenBalanceOptions = {}
): Promise<TokenBalances> {
    try {
        // Default options
        const includeZeroBalances = options.includeZeroBalances ?? false;

        let connection: Connection;

        // Use global network manager if available and not using legacy network
        if (!options.useLegacyNetwork) {
            const globalConnection = getCurrentConnection();
            if (globalConnection) {
                connection = globalConnection;
            } else {
                // Fall back to legacy behavior if global network not configured
                const rpcUrl = getRpcUrl(options);
                connection = new Connection(rpcUrl, options.commitment || 'confirmed');
            }
        } else {
            // Use legacy network options
            const rpcUrl = getRpcUrl(options);
            connection = new Connection(rpcUrl, options.commitment || 'confirmed');
        }
        const ownerPublicKey = new PublicKey(ownerAddress);

        // Get all token accounts for this owner
        const tokenAccounts = await connection.getParsedTokenAccountsByOwner(
            ownerPublicKey,
            { programId: TOKEN_PROGRAM_ID },
            options.commitment || 'confirmed'
        );

        // Map to token balances
        const balances: TokenBalances = {};

        for (const { account } of tokenAccounts.value) {
            const parsedData = account.data.parsed.info;
            const tokenMint = parsedData.mint;
            const amount = Number(parsedData.tokenAmount.uiAmount);

            // Skip zero balances if not including them
            if (amount === 0 && !includeZeroBalances) {
                continue;
            }

            balances[tokenMint] = amount;
        }

        return balances;
    } catch (error) {
        console.error('Error getting token balances:', error);
        throw error;
    }
}

/**
 * Get balance for a specific SPL token
 * @param ownerAddress - The wallet address (base58 encoded string)
 * @param tokenMint - The token mint address
 * @param options - Options for the operation
 * @returns A Promise resolving to the token balance
 */
export async function getTokenBalance(
    ownerAddress: string,
    tokenMint: string,
    options: GetBalanceOptions = {}
): Promise<number> {
    try {
        let connection: Connection;

        // Use global network manager if available and not using legacy network
        if (!options.useLegacyNetwork) {
            const globalConnection = getCurrentConnection();
            if (globalConnection) {
                connection = globalConnection;
            } else {
                // Fall back to legacy behavior if global network not configured
                const rpcUrl = getRpcUrl(options);
                connection = new Connection(rpcUrl, options.commitment || 'confirmed');
            }
        } else {
            // Use legacy network options
            const rpcUrl = getRpcUrl(options);
            connection = new Connection(rpcUrl, options.commitment || 'confirmed');
        }
        const ownerPublicKey = new PublicKey(ownerAddress);
        const tokenMintPublicKey = new PublicKey(tokenMint);

        // Get token accounts for this specific mint and owner
        const tokenAccounts = await connection.getParsedTokenAccountsByOwner(
            ownerPublicKey,
            { mint: tokenMintPublicKey },
            options.commitment || 'confirmed'
        );

        // Sum up the balances from all accounts with this mint
        let totalBalance = 0;
        for (const { account } of tokenAccounts.value) {
            const parsedData = account.data.parsed.info;
            totalBalance += Number(parsedData.tokenAmount.uiAmount);
        }

        return totalBalance;
    } catch (error) {
        console.error('Error getting token balance:', error);
        throw error;
    }
}

/**
 * Get detailed info for all token accounts owned by a wallet
 * @param ownerAddress - The wallet address (base58 encoded string)
 * @param options - Options for the operation
 * @returns A Promise resolving to an array of token account info objects
 */
export async function getTokenAccountsInfo(
    ownerAddress: string,
    options: GetTokenBalanceOptions = {}
): Promise<TokenAccountInfo[]> {
    try {
        // Default options
        const includeZeroBalances = options.includeZeroBalances ?? false;

        let connection: Connection;

        // Use global network manager if available and not using legacy network
        if (!options.useLegacyNetwork) {
            const globalConnection = getCurrentConnection();
            if (globalConnection) {
                connection = globalConnection;
            } else {
                // Fall back to legacy behavior if global network not configured
                const rpcUrl = getRpcUrl(options);
                connection = new Connection(rpcUrl, options.commitment || 'confirmed');
            }
        } else {
            // Use legacy network options
            const rpcUrl = getRpcUrl(options);
            connection = new Connection(rpcUrl, options.commitment || 'confirmed');
        }
        const ownerPublicKey = new PublicKey(ownerAddress);

        // Get all token accounts for this owner
        const tokenAccounts = await connection.getParsedTokenAccountsByOwner(
            ownerPublicKey,
            { programId: TOKEN_PROGRAM_ID },
            options.commitment || 'confirmed'
        );

        // Map to token account info objects
        const accountsInfo: TokenAccountInfo[] = [];

        for (const { pubkey, account } of tokenAccounts.value) {
            const parsedData = account.data.parsed.info;
            const amount = Number(parsedData.tokenAmount.uiAmount);

            // Skip zero balances if not including them
            if (amount === 0 && !includeZeroBalances) {
                continue;
            }

            accountsInfo.push({
                mint: parsedData.mint,
                owner: parsedData.owner,
                address: pubkey.toString(),
                amount: amount,
                rawAmount: BigInt(parsedData.tokenAmount.amount),
                decimals: parsedData.tokenAmount.decimals
            });
        }

        return accountsInfo;
    } catch (error) {
        console.error('Error getting token accounts info:', error);
        throw error;
    }
}

/**
 * Get balances for multiple wallets and tokens in one batch request
 * @param addressMintPairs - Array of [walletAddress, tokenMint] pairs
 * @param options - Options for the operation
 * @returns A Promise resolving to an object mapping to token balances
 */
export async function getMultipleTokenBalances(
    addressMintPairs: [string, string][],
    options: GetBalanceOptions = {}
): Promise<Record<string, Record<string, number>>> {
    // Group by wallet address to minimize RPC calls
    const walletAddresses = [...new Set(addressMintPairs.map(pair => pair[0]))];
    const result: Record<string, Record<string, number>> = {};

    // Initialize result object
    for (const address of walletAddresses) {
        result[address] = {};
    }

    // Create a map of addresses to mints we need to check
    const addressToMints: Record<string, string[]> = {};
    for (const [address, mint] of addressMintPairs) {
        if (!addressToMints[address]) {
            addressToMints[address] = [];
        }
        addressToMints[address].push(mint);
    }

    // Get token balances for each wallet
    await Promise.all(
        walletAddresses.map(async (address) => {
            try {
                // Get all token balances for this wallet
                const balances = await getTokenBalances(address, {
                    ...options,
                    includeZeroBalances: true
                });

                // Filter to only the mints we care about
                const mintsToCheck = addressToMints[address];
                for (const mint of mintsToCheck) {
                    result[address][mint] = balances[mint] || 0;
                }
            } catch (error) {
                console.error(`Error getting token balances for ${address}:`, error);
                // Fill with zeros if there was an error
                const mintsToCheck = addressToMints[address];
                for (const mint of mintsToCheck) {
                    result[address][mint] = 0;
                }
            }
        })
    );

    return result;
} 