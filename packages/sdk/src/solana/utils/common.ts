export async function sleepTime(ms: number) {
  return new Promise(resolve => setTimeout(resolve, ms))
}

/**
 * Network type for Solana
 */
export type SolanaNetwork = 'mainnet' | 'devnet' | 'custom';

/**
 * Default Solana RPC endpoints
 * You should use your own endpoint in production for better reliability
 */
export const SOLANA_RPC_ENDPOINTS = {
  MAINNET: process.env.SOLANA_RPC_URL || 'https://api.mainnet-beta.solana.com',
  DEVNET: process.env.SOLANA_DEVNET_RPC_URL || 'https://api.devnet.solana.com',
  // You can add more endpoints or use a load balancer for production
};

/**
 * Get the RPC URL for a specific network or custom URL
 * Prioritizes environment variables if available
 * @param options - Options including network and custom URL
 * @returns The RPC URL to use
 */
export function getRpcUrl(options: { network?: SolanaNetwork; customRpcUrl?: string }): string {
  const network = options.network || 'mainnet';

  if (network === 'custom') {
    // For custom network, we require customRpcUrl
    if (!options.customRpcUrl && !process.env.SOLANA_RPC_URL) {
      throw new Error('customRpcUrl is required when network is set to "custom" and SOLANA_RPC_URL is not set');
    }
    return options.customRpcUrl || process.env.SOLANA_RPC_URL!;
  } else {
    // For standard networks, check for network-specific env vars first
    if (network === 'devnet' && process.env.SOLANA_DEVNET_RPC_URL) {
      return process.env.SOLANA_DEVNET_RPC_URL;
    }

    // Then check for the general SOLANA_RPC_URL
    if (process.env.SOLANA_RPC_URL) {
      return process.env.SOLANA_RPC_URL;
    }

    // Finally fall back to the default endpoints
    const networkKey = network.toUpperCase() as keyof typeof SOLANA_RPC_ENDPOINTS;
    return SOLANA_RPC_ENDPOINTS[networkKey];
  }
}
