import { Connection } from '@solana/web3.js'
import { NetworkType, NetworkConfig } from '@stardust-labs/shared'

/**
 * Network configuration manager
 * Provides unified network configuration for SDK operations
 */
export class NetworkManager {
  private static instance: NetworkManager
  private currentConfig: NetworkConfig | null = null
  private connection: Connection | null = null
  private configProviders: Set<NetworkConfigProvider> = new Set()

  private constructor() {}

  static getInstance(): NetworkManager {
    if (!NetworkManager.instance) {
      NetworkManager.instance = new NetworkManager()
    }
    return NetworkManager.instance
  }

  /**
   * Register a network configuration provider
   */
  registerProvider(provider: NetworkConfigProvider): void {
    this.configProviders.add(provider)
  }

  /**
   * Unregister a network configuration provider
   */
  unregisterProvider(provider: NetworkConfigProvider): void {
    this.configProviders.delete(provider)
  }

  /**
   * Set the current network configuration
   */
  setNetworkConfig(config: NetworkConfig): void {
    this.currentConfig = config
    this.connection = null // Reset connection when config changes
    
    // Notify all providers of the config change
    this.configProviders.forEach(provider => {
      provider.onNetworkConfigChanged?.(config)
    })
  }

  /**
   * Get the current network configuration
   */
  getCurrentNetworkConfig(): NetworkConfig | null {
    return this.currentConfig
  }

  /**
   * Get the current network type
   */
  getCurrentNetwork(): NetworkType | null {
    return this.currentConfig?.network || null
  }

  /**
   * Get the current RPC URL
   */
  getCurrentRpcUrl(): string | null {
    return this.currentConfig?.rpc_url || null
  }

  /**
   * Get a Solana connection instance (cached)
   */
  getConnection(): Connection | null {
    if (!this.currentConfig) {
      return null
    }

    if (!this.connection) {
      this.connection = new Connection(this.currentConfig.rpc_url, {
        commitment: 'confirmed',
        wsEndpoint: this.getWebSocketEndpoint(this.currentConfig.rpc_url)
      })
    }

    return this.connection
  }

  /**
   * Create a new Solana connection instance (not cached)
   */
  createConnection(commitment: 'processed' | 'confirmed' | 'finalized' = 'confirmed'): Connection | null {
    if (!this.currentConfig) {
      return null
    }

    return new Connection(this.currentConfig.rpc_url, {
      commitment,
      wsEndpoint: this.getWebSocketEndpoint(this.currentConfig.rpc_url)
    })
  }

  /**
   * Check if the current network supports Jito acceleration
   */
  isJitoAccelerationEnabled(): boolean {
    if (!this.currentConfig) return false
    return this.currentConfig.network === 'mainnet' && this.currentConfig.enable_jito_acceleration
  }

  /**
   * Check if the current network supports BloxRoute acceleration
   */
  isBloxRouteAccelerationEnabled(): boolean {
    if (!this.currentConfig) return false
    return this.currentConfig.enable_bloxroute_acceleration
  }

  /**
   * Get priority fee configuration
   */
  getPriorityFeeConfig() {
    if (!this.currentConfig) return null
    
    return {
      unitPrice: this.currentConfig.priority_fee_unit_price,
      unitLimit: this.currentConfig.priority_fee_unit_limit
    }
  }

  /**
   * Check if the current network is mainnet
   */
  isMainnet(): boolean {
    return this.currentConfig?.network === 'mainnet'
  }

  /**
   * Check if the current network is devnet
   */
  isDevnet(): boolean {
    return this.currentConfig?.network === 'devnet'
  }


  /**
   * Check if the current network is custom
   */
  isCustomNetwork(): boolean {
    return this.currentConfig?.network === 'custom'
  }

  /**
   * Get network display name
   */
  getNetworkDisplayName(): string {
    if (!this.currentConfig) return 'No Network'
    
    switch (this.currentConfig.network) {
      case 'mainnet':
        return 'Mainnet'
      case 'devnet':
        return 'Devnet'
      case 'custom':
        return this.currentConfig.custom_network_name || 'Custom Network'
      default:
        return 'Unknown Network'
    }
  }

  /**
   * Validate current network configuration
   */
  validateCurrentConfig(): boolean {
    if (!this.currentConfig) return false
    
    const validNetworks: NetworkType[] = ['mainnet', 'devnet', 'custom']
    if (!validNetworks.includes(this.currentConfig.network)) {
      return false
    }

    try {
      new URL(this.currentConfig.rpc_url)
      return true
    } catch {
      return false
    }
  }

  /**
   * Reset network configuration
   */
  reset(): void {
    this.currentConfig = null
    this.connection = null
    
    // Notify all providers of the reset
    this.configProviders.forEach(provider => {
      provider.onNetworkReset?.()
    })
  }

  /**
   * Get WebSocket endpoint from HTTP RPC URL
   */
  private getWebSocketEndpoint(rpcUrl: string): string | undefined {
    try {
      const url = new URL(rpcUrl)
      
      // Convert HTTP(S) to WS(S)
      if (url.protocol === 'https:') {
        url.protocol = 'wss:'
      } else if (url.protocol === 'http:') {
        url.protocol = 'ws:'
      }
      
      return url.toString()
    } catch {
      return undefined
    }
  }
}

/**
 * Interface for network configuration providers
 */
export interface NetworkConfigProvider {
  onNetworkConfigChanged?(config: NetworkConfig): void
  onNetworkReset?(): void
}

/**
 * Get the global network manager instance
 */
export function getNetworkManager(): NetworkManager {
  return NetworkManager.getInstance()
}

/**
 * Convenience function to get the current connection
 */
export function getCurrentConnection(): Connection | null {
  return getNetworkManager().getConnection()
}

/**
 * Convenience function to get the current network config
 */
export function getCurrentNetworkConfig(): NetworkConfig | null {
  return getNetworkManager().getCurrentNetworkConfig()
}

/**
 * Convenience function to check if Jito is enabled
 */
export function isJitoEnabled(): boolean {
  return getNetworkManager().isJitoAccelerationEnabled()
}

/**
 * Convenience function to check if BloxRoute is enabled
 */
export function isBloxRouteEnabled(): boolean {
  return getNetworkManager().isBloxRouteAccelerationEnabled()
}

/**
 * Convenience function to get priority fee config
 */
export function getPriorityFeeConfig() {
  return getNetworkManager().getPriorityFeeConfig()
}