/**
 * Acceleration Configuration Utilities
 * Shared utilities for managing priority fee and acceleration settings
 */

import { type SolanaNetwork } from '@/lib/rpc-config'

export interface NetworkConfig {
  rpcEndpoint: string
  priorityFee: {
    unitLimit: number
    unitPrice: number
  }
  jitoConfig: {
    enabled: boolean
    tipLamports: number
    blockEngine: string
  }
  bloxrouteConfig: {
    enabled: boolean
    authToken: string
    endpoint: string
    tipLamports: number
    frontRunning: boolean
  }
}

export const DEFAULT_CONFIGS: Record<SolanaNetwork, NetworkConfig> = {
  mainnet: {
    rpcEndpoint: 'https://api.mainnet-beta.solana.com',
    priorityFee: {
      unitLimit: 1000000,
      unitPrice: 1000000
    },
    jitoConfig: {
      enabled: true,
      tipLamports: 10000,
      blockEngine: 'https://mainnet.block-engine.jito.wtf'
    },
    bloxrouteConfig: {
      enabled: false,
      authToken: '',
      endpoint: 'https://solana-mainnet.bloxroute.com',
      tipLamports: 10000,
      frontRunning: true
    }
  },
  devnet: {
    rpcEndpoint: 'https://api.devnet.solana.com',
    priorityFee: {
      unitLimit: 300000,
      unitPrice: 50000
    },
    jitoConfig: {
      enabled: false,
      tipLamports: 10000,
      blockEngine: 'https://devnet.block-engine.jito.wtf'
    },
    bloxrouteConfig: {
      enabled: false,
      authToken: '',
      endpoint: '',
      tipLamports: 10000,
      frontRunning: false
    }
  }
}

/**
 * Load network configuration from localStorage
 * @param network - Target network
 * @returns Network configuration or default if not found
 */
export function loadNetworkConfig(network: SolanaNetwork): NetworkConfig {
  try {
    const savedConfigs = localStorage.getItem('acceleration-configs')
    if (savedConfigs) {
      const parsedConfigs = JSON.parse(savedConfigs)
      if (parsedConfigs[network]) {
        return parsedConfigs[network]
      }
    }
  } catch (error) {
    console.error('Failed to load network config:', error)
  }
  
  return DEFAULT_CONFIGS[network]
}

/**
 * Convert NetworkConfig from shared types to acceleration config format
 * @param sharedConfig - NetworkConfig from shared package
 * @returns NetworkConfig for acceleration system
 */
export function convertSharedNetworkConfig(sharedConfig: any): NetworkConfig {
  return {
    rpcEndpoint: sharedConfig.rpc_url,
    priorityFee: {
      unitLimit: sharedConfig.priority_fee_unit_limit || 300000,
      unitPrice: sharedConfig.priority_fee_unit_price || 50000
    },
    jitoConfig: {
      enabled: sharedConfig.enable_jito_acceleration || false,
      tipLamports: 10000,
      blockEngine: sharedConfig.network === 'mainnet' 
        ? 'https://mainnet.block-engine.jito.wtf' 
        : 'https://devnet.block-engine.jito.wtf'
    },
    bloxrouteConfig: {
      enabled: sharedConfig.enable_bloxroute_acceleration || false,
      authToken: '',
      endpoint: sharedConfig.network === 'mainnet' ? 'https://solana-mainnet.bloxroute.com' : '',
      tipLamports: 10000,
      frontRunning: false
    }
  }
}

/**
 * Save network configuration to localStorage
 * @param network - Target network
 * @param config - Configuration to save
 */
export function saveNetworkConfig(network: SolanaNetwork, config: NetworkConfig): void {
  try {
    const existingConfigs = localStorage.getItem('acceleration-configs')
    const configs = existingConfigs ? JSON.parse(existingConfigs) : {}
    
    configs[network] = config
    localStorage.setItem('acceleration-configs', JSON.stringify(configs))
  } catch (error) {
    console.error('Failed to save network config:', error)
  }
}

/**
 * Get effective priority fee configuration for a network
 * @param network - Target network
 * @returns Priority fee configuration
 */
export function getPriorityFeeConfig(network: SolanaNetwork) {
  const config = loadNetworkConfig(network)
  return config.priorityFee
}

/**
 * Get effective Jito configuration for a network
 * @param network - Target network
 * @returns Jito configuration
 */
export function getJitoConfig(network: SolanaNetwork) {
  const config = loadNetworkConfig(network)
  return config.jitoConfig
}

/**
 * Calculate priority fee in SOL
 * @param unitLimit - Compute unit limit
 * @param unitPrice - Price per compute unit in micro-lamports
 * @returns Fee in SOL
 */
export function calculatePriorityFeeSol(unitLimit: number, unitPrice: number): number {
  return (unitLimit * unitPrice) / 1000000000
}

/**
 * Format priority fee for display
 * @param unitLimit - Compute unit limit
 * @param unitPrice - Price per compute unit in micro-lamports
 * @returns Formatted fee string
 */
export function formatPriorityFee(unitLimit: number, unitPrice: number): string {
  const sol = calculatePriorityFeeSol(unitLimit, unitPrice)
  return `${sol.toFixed(6)} SOL`
}