'use client'

import { type NetworkConfig, type NetworkType } from '@stardust-labs/shared'

/**
 * Client-side network configuration manager
 * Simplified version for frontend use without server dependencies
 */
export class ClientNetworkManager {
  private static instance: ClientNetworkManager
  private currentConfig: NetworkConfig | null = null
  private configChangeCallbacks: Set<(config: NetworkConfig) => void> = new Set()

  private constructor() {}

  static getInstance(): ClientNetworkManager {
    if (!ClientNetworkManager.instance) {
      ClientNetworkManager.instance = new ClientNetworkManager()
    }
    return ClientNetworkManager.instance
  }

  /**
   * Set the current network configuration
   */
  setNetworkConfig(config: NetworkConfig): void {
    const previousConfig = this.currentConfig
    this.currentConfig = config
    
    console.log('ClientNetworkManager: Config updated from', previousConfig?.network, 'to', config.network)
    
    // Notify all callbacks of the config change
    this.configChangeCallbacks.forEach(callback => {
      try {
        callback(config)
      } catch (error) {
        console.error('Error in network config change callback:', error)
      }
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
    
    // Notify all callbacks of the reset
    this.configChangeCallbacks.forEach(callback => {
      try {
        callback({} as NetworkConfig) // Empty config to signal reset
      } catch (error) {
        console.error('Error in network config reset callback:', error)
      }
    })
  }

  /**
   * Subscribe to network configuration changes
   */
  onConfigChange(callback: (config: NetworkConfig) => void): () => void {
    this.configChangeCallbacks.add(callback)
    
    // Return unsubscribe function
    return () => {
      this.configChangeCallbacks.delete(callback)
    }
  }
}

/**
 * Get the global client network manager instance
 */
export function getClientNetworkManager(): ClientNetworkManager {
  return ClientNetworkManager.getInstance()
}

/**
 * Convenience function to get the current network config
 */
export function getCurrentNetworkConfig(): NetworkConfig | null {
  return getClientNetworkManager().getCurrentNetworkConfig()
}

/**
 * Convenience function to get the current network display name
 */
export function getCurrentNetworkName(): string {
  return getClientNetworkManager().getNetworkDisplayName()
}

/**
 * Convenience function to check if current network is mainnet
 */
export function isMainnet(): boolean {
  return getClientNetworkManager().isMainnet()
}

/**
 * Convenience function to check if current network is devnet
 */
export function isDevnet(): boolean {
  return getClientNetworkManager().isDevnet()
}