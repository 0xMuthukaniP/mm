/**
 * RPC Configuration Utility
 * Centralized management of Solana RPC endpoints
 */

export type SolanaNetwork = 'mainnet' | 'devnet';

/**
 * Get the appropriate RPC endpoint based on the network
 * @param network - The Solana network to use (mainnet or devnet only)
 * @returns The RPC endpoint URL
 */
export function getRpcEndpoint(network: SolanaNetwork): string {
  // Get network-specific environment variable
  switch (network) {
    case 'mainnet':
      return process.env.NEXT_PUBLIC_SOLANA_MAINNET_RPC_URL || 'https://api.mainnet-beta.solana.com';
    case 'devnet':
      return process.env.NEXT_PUBLIC_SOLANA_DEVNET_RPC_URL || 'https://api.devnet.solana.com';
    default:
      throw new Error(`Unsupported network: ${network}. Only 'mainnet' and 'devnet' are supported.`);
  }
}

/**
 * Get the RPC endpoint from server-side environment variables
 * This should be used in API routes and server-side code
 * @param network - The Solana network to use (mainnet or devnet only)
 * @returns The RPC endpoint URL
 */
export function getServerRpcEndpoint(network: SolanaNetwork): string {
  // Get network-specific environment variable
  switch (network) {
    case 'mainnet':
      return process.env.SOLANA_MAINNET_RPC_URL || 'https://api.mainnet-beta.solana.com';
    case 'devnet':
      return process.env.SOLANA_DEVNET_RPC_URL || 'https://api.devnet.solana.com';
    default:
      throw new Error(`Unsupported network: ${network}. Only 'mainnet' and 'devnet' are supported.`);
  }
}

/**
 * Determine the network type from an RPC URL
 * @param rpcUrl - The RPC endpoint URL
 * @returns The detected network type (mainnet or devnet)
 */
export function detectNetwork(rpcUrl: string): SolanaNetwork {
  if (rpcUrl.includes('mainnet')) {
    return 'mainnet';
  } else {
    return 'devnet';
  }
}