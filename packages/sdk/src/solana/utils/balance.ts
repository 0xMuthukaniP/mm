import { Connection, LAMPORTS_PER_SOL, PublicKey } from '@solana/web3.js';
import { SolanaNetwork, getRpcUrl } from './common';
import { getCurrentConnection, getNetworkManager } from '../../network/network-manager';

/**
 * Options for getSOLBalance function
 */
export interface GetBalanceOptions {
    /** Network to use (mainnet, devnet, or custom) - legacy option, use global network manager instead */
    network?: SolanaNetwork;
    /** Custom RPC endpoint URL (required if network is 'custom') - legacy option */
    customRpcUrl?: string;
    /** Connection options */
    commitment?: 'processed' | 'confirmed' | 'finalized';
    /** Force use of legacy network options instead of global network manager */
    useLegacyNetwork?: boolean;
}

/**
 * Get SOL balance for a wallet address
 * @param address - The wallet address (base58 encoded string)
 * @param options - Options including network and commitment
 * @returns A Promise resolving to the SOL balance as a number
 */
export async function getSOLBalance(
    address: string,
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

        // Create public key from address
        const publicKey = new PublicKey(address);

        // Get balance in lamports
        const balanceInLamports = await connection.getBalance(publicKey);

        // Convert lamports to SOL and return
        return balanceInLamports / LAMPORTS_PER_SOL;
    } catch (error) {
        console.error('Error getting SOL balance:', error);
        throw error;
    }
}

/**
 * Get SOL balance for multiple wallet addresses
 * @param addresses - Array of wallet addresses (base58 encoded strings)
 * @param options - Options including network and commitment
 * @returns A Promise resolving to an object mapping addresses to their SOL balances
 */
export async function getMultipleSOLBalances(
    addresses: string[],
    options: GetBalanceOptions = {}
): Promise<Record<string, number>> {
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

        // Create public keys from addresses
        const publicKeys = addresses.map(address => new PublicKey(address));

        // Get balances for all addresses in one batch request
        const balances = await Promise.all(
            publicKeys.map(pubkey => connection.getBalance(pubkey))
        );

        // Map addresses to balances
        const result: Record<string, number> = {};
        addresses.forEach((address, index) => {
            result[address] = balances[index] / LAMPORTS_PER_SOL;
        });

        return result;
    } catch (error) {
        console.error('Error getting multiple SOL balances:', error);
        throw error;
    }
} 