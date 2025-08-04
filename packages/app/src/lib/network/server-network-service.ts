import { createClient } from '@/utils/supabase/server'
import { type NetworkConfig } from '@stardust-labs/shared'
import { getServerRpcEndpoint } from '@/lib/server-rpc-config'

/**
 * Server-side network configuration service
 * Provides network configuration for API routes and server-side operations
 */
export class ServerNetworkService {
  private supabase = createClient()

  constructor() {}

  /**
   * Get effective network configuration for a user
   * Falls back to environment-based config if no user settings found
   */
  async getEffectiveNetworkConfig(userId?: string): Promise<NetworkConfig> {
    try {
      // Try to get user's network configuration directly from database
      const supabase = await this.supabase
      const { data: settings, error } = await supabase
        .from('network_settings')
        .select('*')
        .eq('user_id', userId)
        .single()
      
      if (!error && settings) {
        // User has custom network settings
        const rpcUrl = this.getRpcUrlFromSettings(settings)
        console.log(`Using user network config: ${settings.active_network} - ${rpcUrl}`)
        return {
          network: settings.active_network,
          rpc_url: rpcUrl,
          enable_jito_acceleration: settings.enable_jito_acceleration || false,
          enable_bloxroute_acceleration: settings.enable_bloxroute_acceleration || false,
          priority_fee_unit_price: settings.priority_fee_unit_price || 50000,
          priority_fee_unit_limit: settings.priority_fee_unit_limit || 300000
        }
      } else {
        console.log('No user network settings found, using environment config')
      }
    } catch (error) {
      console.warn('Failed to get user network config, using fallback:', error)
    }

    // Fall back to environment-based configuration
    return this.getEnvironmentNetworkConfig()
  }

  /**
   * Get RPC URL from network settings based on active network
   */
  private getRpcUrlFromSettings(settings: any): string {
    switch (settings.active_network) {
      case 'mainnet':
        return settings.mainnet_rpc_url || getServerRpcEndpoint('mainnet')
      case 'devnet':
        return settings.devnet_rpc_url || getServerRpcEndpoint('devnet')
      case 'testnet':
        return settings.testnet_rpc_url || 'https://api.testnet.solana.com'
      case 'custom':
        return settings.custom_rpc_url || getServerRpcEndpoint('devnet')
      default:
        return getServerRpcEndpoint('devnet')
    }
  }

  /**
   * Get network configuration based on environment variables
   * This is the fallback when no user settings are available
   */
  private getEnvironmentNetworkConfig(): NetworkConfig {
    // Default to devnet for safety
    const defaultNetwork = (process.env.DEFAULT_NETWORK as 'mainnet' | 'devnet') || 'devnet'
    
    return {
      network: defaultNetwork,
      rpc_url: getServerRpcEndpoint(defaultNetwork),
      enable_jito_acceleration: defaultNetwork === 'mainnet',
      enable_bloxroute_acceleration: true,
      priority_fee_unit_price: parseInt(process.env.DEFAULT_PRIORITY_FEE_UNIT_PRICE || (defaultNetwork === 'mainnet' ? '1000000' : '50000')),
      priority_fee_unit_limit: parseInt(process.env.DEFAULT_PRIORITY_FEE_UNIT_LIMIT || (defaultNetwork === 'mainnet' ? '1000000' : '300000'))
    }
  }

  /**
   * Get network configuration for task creation
   * Includes proper metadata structure for tasks
   */
  async getTaskNetworkConfig(userId?: string): Promise<{
    rpc_endpoint: string
    network: string
    priority_fee_config?: {
      priorityFee?: {
        unitPrice: number
        unitLimit: number
      }
    }
    jito_config?: {
      enabled: boolean
    }
    bloxroute_config?: {
      enabled: boolean
    }
  }> {
    const config = await this.getEffectiveNetworkConfig(userId)
    
    return {
      rpc_endpoint: config.rpc_url,
      network: config.network,
      priority_fee_config: {
        priorityFee: {
          unitPrice: config.priority_fee_unit_price,
          unitLimit: config.priority_fee_unit_limit
        }
      },
      jito_config: {
        enabled: config.enable_jito_acceleration
      },
      bloxroute_config: {
        enabled: config.enable_bloxroute_acceleration
      }
    }
  }

  /**
   * Get RPC endpoint for a user (convenience method)
   */
  async getRpcEndpoint(userId?: string): Promise<string> {
    const config = await this.getEffectiveNetworkConfig(userId)
    return config.rpc_url
  }

  /**
   * Get current network for a user (convenience method)
   */
  async getCurrentNetwork(userId?: string): Promise<string> {
    const config = await this.getEffectiveNetworkConfig(userId)
    return config.network
  }

  /**
   * Check if Jito acceleration is enabled for a user
   */
  async isJitoEnabled(userId?: string): Promise<boolean> {
    const config = await this.getEffectiveNetworkConfig(userId)
    return config.enable_jito_acceleration
  }

  /**
   * Check if BloxRoute acceleration is enabled for a user
   */
  async isBloxRouteEnabled(userId?: string): Promise<boolean> {
    const config = await this.getEffectiveNetworkConfig(userId)
    return config.enable_bloxroute_acceleration
  }

  /**
   * Get priority fee configuration for a user
   */
  async getPriorityFeeConfig(userId?: string): Promise<{
    multiplier: number
    maxLamports: number
  }> {
    const config = await this.getEffectiveNetworkConfig(userId)
    return {
      multiplier: config.priority_fee_unit_price / 1000000, // Convert to approximate multiplier for compatibility
      maxLamports: config.priority_fee_unit_limit * config.priority_fee_unit_price / 1000000 // Approximate max in lamports
    }
  }

  /**
   * Validate that a network matches user's current network setting
   * Used for API validation to ensure consistency
   */
  async validateUserNetwork(userId: string, requestedNetwork: string): Promise<boolean> {
    try {
      const userNetwork = await this.getCurrentNetwork(userId)
      return userNetwork === requestedNetwork
    } catch (error) {
      console.warn('Failed to validate user network, allowing request:', error)
      return true // Allow if validation fails
    }
  }
}

/**
 * Create a server network service instance
 */
export function createServerNetworkService(): ServerNetworkService {
  return new ServerNetworkService()
}

/**
 * Get effective network configuration for a user (convenience function)
 */
export async function getEffectiveNetworkConfig(userId?: string): Promise<NetworkConfig> {
  const service = createServerNetworkService()
  return service.getEffectiveNetworkConfig(userId)
}

/**
 * Get task network configuration (convenience function)
 */
export async function getTaskNetworkConfig(userId?: string) {
  const service = createServerNetworkService()
  return service.getTaskNetworkConfig(userId)
}

/**
 * Get RPC endpoint for user (convenience function)
 */
export async function getUserRpcEndpoint(userId?: string): Promise<string> {
  const service = createServerNetworkService()
  return service.getRpcEndpoint(userId)
}