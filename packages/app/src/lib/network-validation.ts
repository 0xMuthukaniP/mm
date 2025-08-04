/**
 * Network validation utilities
 */

import { type SolanaNetwork } from './rpc-config'

/**
 * Validate if a network string is a valid Solana network
 * @param network - The network string to validate
 * @returns true if valid, false otherwise
 */
export function isValidSolanaNetwork(network: string): network is SolanaNetwork {
  return ['mainnet', 'devnet'].includes(network)
}

/**
 * Validate network parameter and throw error if invalid
 * @param network - The network string to validate
 * @throws Error if network is invalid
 */
export function validateSolanaNetwork(network: string): asserts network is SolanaNetwork {
  if (!isValidSolanaNetwork(network)) {
    throw new Error(`Invalid network: ${network}. Must be one of: mainnet, devnet`)
  }
}

/**
 * Get a default network if the provided network is invalid
 * @param network - The network string to validate
 * @param defaultNetwork - The default network to return if invalid
 * @returns Valid network or default
 */
export function getSafeNetwork(
  network: string | undefined, 
  defaultNetwork: SolanaNetwork = 'devnet'
): SolanaNetwork {
  if (network && isValidSolanaNetwork(network)) {
    return network
  }
  return defaultNetwork
}

/**
 * Check if Jito should be enabled for a given network
 * @param network - The Solana network
 * @returns true if Jito should be enabled (only mainnet)
 */
export function shouldEnableJito(network: SolanaNetwork): boolean {
  return network === 'mainnet'
}

/**
 * Get the environment type for task runner based on network
 * @param network - The Solana network
 * @returns 'mainnet' for mainnet, 'devnet' for devnet
 */
export function getTaskEnvironment(network: SolanaNetwork): 'mainnet' | 'devnet' {
  return network === 'mainnet' ? 'mainnet' : 'devnet'
}