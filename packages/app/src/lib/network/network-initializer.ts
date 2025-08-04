'use client'

import { type NetworkConfigService, createNetworkConfigService, type NetworkConfig } from '@stardust-labs/shared'
import { getClientNetworkManager } from './client-network-manager'
import { createClient } from '@/lib/supabase/client'

/**
 * Network configuration initializer for the frontend
 * Loads user's network settings and initializes the global network manager
 */
export class NetworkInitializer {
  private static instance: NetworkInitializer
  private networkService: NetworkConfigService
  private isInitialized: boolean = false

  private constructor() {
    const supabase = createClient()
    this.networkService = createNetworkConfigService(supabase as any)
  }

  static getInstance(): NetworkInitializer {
    if (!NetworkInitializer.instance) {
      NetworkInitializer.instance = new NetworkInitializer()
    }
    return NetworkInitializer.instance
  }

  /**
   * Initialize network configuration from user settings
   */
  async initialize(userId?: string): Promise<boolean> {
    try {
      console.log('Initializing network configuration for userId:', userId)
      
      // Get effective network settings (user settings or global fallback)
      const config = await this.networkService.getCurrentNetworkConfig(userId)
      console.log('Network config from service:', config)
      
      if (config) {
        // Set the network configuration in the client network manager
        const networkManager = getClientNetworkManager()
        networkManager.setNetworkConfig(config)
        
        console.log('Network initialized successfully:', {
          network: config.network,
          rpc_url: config.rpc_url,
          jito_enabled: config.enable_jito_acceleration,
          bloxroute_enabled: config.enable_bloxroute_acceleration
        })
        
        // Verify the config was set correctly
        const verifyConfig = networkManager.getCurrentNetworkConfig()
        const verifyName = networkManager.getNetworkDisplayName()
        console.log('NetworkInitializer: Config verification:', { verifyConfig: verifyConfig?.network, verifyName })
        
        this.isInitialized = true
        return true
      } else {
        // Fall back to default configuration
        console.warn('No network settings found, using default configuration')
        const defaultConfig = this.getDefaultConfig()
        console.log('Using default config:', defaultConfig)
        const networkManager = getClientNetworkManager()
        networkManager.setNetworkConfig(defaultConfig)
        
        this.isInitialized = true
        return true
      }
    } catch (error) {
      console.error('Failed to initialize network configuration:', error)
      
      // Fall back to default configuration on error
      const defaultConfig = this.getDefaultConfig()
      const networkManager = getClientNetworkManager()
      networkManager.setNetworkConfig(defaultConfig)
      
      this.isInitialized = true
      return false
    }
  }

  /**
   * Check if network has been initialized
   */
  isNetworkInitialized(): boolean {
    return this.isInitialized
  }

  /**
   * Reinitialize network configuration (useful after settings change)
   */
  async reinitialize(userId?: string): Promise<boolean> {
    this.isInitialized = false
    return this.initialize(userId)
  }

  /**
   * Subscribe to network settings changes and auto-reinitialize
   */
  subscribeToNetworkChanges(userId: string) {
    return this.networkService.subscribeToNetworkSettings(userId, async (settings) => {
      console.log('Network settings changed, reinitializing...')
      
      try {
        const config = await this.networkService.getCurrentNetworkConfig(userId)
        if (config) {
          const networkManager = getClientNetworkManager()
          networkManager.setNetworkConfig(config)
          console.log('Network configuration updated:', config.network)
        }
      } catch (error) {
        console.error('Failed to update network configuration:', error)
      }
    })
  }

  /**
   * Get default network configuration
   */
  private getDefaultConfig(): NetworkConfig {
    // Try to get from environment variables first
    const envNetwork = process.env.NEXT_PUBLIC_DEFAULT_NETWORK as 'mainnet' | 'devnet' || 'devnet'
    const envRpcUrl = envNetwork === 'mainnet' 
      ? process.env.NEXT_PUBLIC_SOLANA_MAINNET_RPC_URL 
      : process.env.NEXT_PUBLIC_SOLANA_DEVNET_RPC_URL

    return {
      network: envNetwork,
      rpc_url: envRpcUrl || (envNetwork === 'mainnet' 
        ? 'https://api.mainnet-beta.solana.com' 
        : 'https://api.devnet.solana.com'),
      enable_jito_acceleration: envNetwork === 'mainnet',
      enable_bloxroute_acceleration: true,
      priority_fee_unit_price: envNetwork === 'mainnet' ? 1000000 : 50000,
      priority_fee_unit_limit: envNetwork === 'mainnet' ? 1000000 : 300000
    }
  }

  /**
   * Get current network configuration
   */
  getCurrentConfig(): NetworkConfig | null {
    const networkManager = getClientNetworkManager()
    return networkManager.getCurrentNetworkConfig()
  }

  /**
   * Get current network display name
   */
  getCurrentNetworkName(): string {
    const networkManager = getClientNetworkManager()
    return networkManager.getNetworkDisplayName()
  }
}

/**
 * Get the global network initializer instance
 */
export function getNetworkInitializer(): NetworkInitializer {
  return NetworkInitializer.getInstance()
}

/**
 * Initialize network configuration (convenience function)
 */
export async function initializeNetwork(userId?: string): Promise<boolean> {
  return getNetworkInitializer().initialize(userId)
}

/**
 * Reinitialize network configuration (convenience function)
 */
export async function reinitializeNetwork(userId?: string): Promise<boolean> {
  return getNetworkInitializer().reinitialize(userId)
}

/**
 * Check if network is initialized (convenience function)
 */
export function isNetworkInitialized(): boolean {
  return getNetworkInitializer().isNetworkInitialized()
}