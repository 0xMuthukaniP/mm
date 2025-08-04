import { SupabaseClient } from '@supabase/supabase-js'
import { NetworkSettings, NetworkConfig, NetworkType } from '../types'

/**
 * Network configuration service
 * Manages global and user-specific network settings
 */
export class NetworkConfigService {
  constructor(private supabase: SupabaseClient) {}

  /**
   * Get effective network settings for current user
   * Falls back to global settings if user settings don't exist
   */
  async getEffectiveNetworkSettings(userId?: string): Promise<NetworkSettings | null> {
    try {
      const { data, error } = await this.supabase
        .rpc('get_effective_network_settings', { 
          p_user_id: userId || undefined 
        })
        .single()

      if (error) {
        console.error('Error getting effective network settings:', error)
        return null
      }

      return data as NetworkSettings
    } catch (error) {
      console.error('Error getting effective network settings:', error)
      return null
    }
  }

  /**
   * Get current network configuration based on user's active network
   */
  async getCurrentNetworkConfig(userId?: string): Promise<NetworkConfig | null> {
    try {
      console.log('NetworkConfigService: Getting network config for userId:', userId)
      const settings = await this.getEffectiveNetworkSettings(userId)
      console.log('NetworkConfigService: Got settings:', settings)
      if (!settings) return null

      // Get RPC URL from the new rpc_endpoints table
      let rpcUrl = null
      if (userId) {
        // Try to get active RPC endpoint for the user
        const { data: activeEndpoint } = await this.supabase
          .from('rpc_endpoints')
          .select('url')
          .eq('user_id', userId)
          .eq('network_type', settings.active_network)
          .eq('is_active', true)
          .single()

        if (activeEndpoint) {
          rpcUrl = activeEndpoint.url
        }
      }

      // Fallback to default URLs if no active endpoint found
      if (!rpcUrl) {
        rpcUrl = await this.getCurrentRpcUrl(userId)
      }
      
      console.log('NetworkConfigService: Got RPC URL:', rpcUrl)
      if (!rpcUrl) return null

      const config = {
        network: settings.active_network,
        rpc_url: rpcUrl,
        custom_network_name: settings.custom_network_name,
        enable_jito_acceleration: settings.enable_jito_acceleration,
        enable_bloxroute_acceleration: settings.enable_bloxroute_acceleration,
        priority_fee_unit_price: settings.priority_fee_unit_price,
        priority_fee_unit_limit: settings.priority_fee_unit_limit
      }
      console.log('NetworkConfigService: Returning config:', config)
      return config
    } catch (error) {
      console.error('Error getting current network config:', error)
      return null
    }
  }

  /**
   * Get current RPC URL based on active network
   */
  async getCurrentRpcUrl(userId?: string): Promise<string | null> {
    try {
      const { data, error } = await this.supabase
        .rpc('get_current_rpc_url', { 
          p_user_id: userId || undefined 
        })
        .single()

      if (error) {
        console.error('Error getting current RPC URL:', error)
        return null
      }

      return (data as string) || null
    } catch (error) {
      console.error('Error getting current RPC URL:', error)
      return null
    }
  }

  /**
   * Get user's network settings (not including global fallback)
   */
  async getUserNetworkSettings(userId?: string): Promise<NetworkSettings | null> {
    try {
      const { data, error } = await this.supabase
        .from('network_settings')
        .select('*')
        .eq('user_id', userId)
        .eq('is_global', false)
        .single()

      if (error && error.code !== 'PGRST116') {
        console.error('Error getting user network settings:', error)
        return null
      }

      return data || null
    } catch (error) {
      console.error('Error getting user network settings:', error)
      return null
    }
  }

  /**
   * Get global network settings
   */
  async getGlobalNetworkSettings(): Promise<NetworkSettings | null> {
    try {
      const { data, error } = await this.supabase
        .from('network_settings')
        .select('*')
        .eq('is_global', true)
        .is('user_id', null)
        .single()

      if (error) {
        console.error('Error getting global network settings:', error)
        return null
      }

      return data || null
    } catch (error) {
      console.error('Error getting global network settings:', error)
      return null
    }
  }

  /**
   * Update user's network settings
   */
  async updateUserNetworkSettings(
    userId: string,
    settings: Partial<NetworkSettings>
  ): Promise<boolean> {
    try {
      const { error } = await this.supabase
        .rpc('upsert_network_settings', {
          p_user_id: userId,
          p_active_network: settings.active_network,
          p_custom_network_name: settings.custom_network_name,
          p_enable_jito_acceleration: settings.enable_jito_acceleration,
          p_enable_bloxroute_acceleration: settings.enable_bloxroute_acceleration,
          p_priority_fee_unit_price: settings.priority_fee_unit_price,
          p_priority_fee_unit_limit: settings.priority_fee_unit_limit
        })

      if (error) {
        console.error('Error updating user network settings:', error)
        return false
      }

      return true
    } catch (error) {
      console.error('Error updating user network settings:', error)
      return false
    }
  }

  /**
   * Switch active network for user
   */
  async switchNetwork(userId: string, network: NetworkType): Promise<boolean> {
    try {
      const currentSettings = await this.getUserNetworkSettings(userId)
      
      const { error } = await this.supabase
        .rpc('upsert_network_settings', {
          p_active_network: network,
          p_mainnet_rpc_url: currentSettings?.mainnet_rpc_url,
          p_devnet_rpc_url: currentSettings?.devnet_rpc_url,
          p_custom_rpc_url: currentSettings?.custom_rpc_url,
          p_custom_network_name: currentSettings?.custom_network_name,
          p_enable_jito_acceleration: currentSettings?.enable_jito_acceleration ?? true,
          p_enable_bloxroute_acceleration: currentSettings?.enable_bloxroute_acceleration ?? true,
          p_priority_fee_unit_price: currentSettings?.priority_fee_unit_price ?? 50000,
          p_priority_fee_unit_limit: currentSettings?.priority_fee_unit_limit ?? 300000,
          p_user_id: userId
        })

      if (error) {
        console.error('Error switching network:', error)
        return false
      }

      return true
    } catch (error) {
      console.error('Error switching network:', error)
      return false
    }
  }

  /**
   * Subscribe to network settings changes
   */
  subscribeToNetworkSettings(
    userId: string,
    callback: (settings: NetworkSettings) => void
  ) {
    return this.supabase
      .channel('network_settings_changes')
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'network_settings',
          filter: `user_id=eq.${userId}`
        },
        (payload: any) => {
          if (payload.new) {
            callback(payload.new as NetworkSettings)
          }
        }
      )
      .subscribe()
  }

  /**
   * Get default network configuration for fallback
   */
  getDefaultNetworkConfig(): NetworkConfig {
    return {
      network: 'devnet',
      rpc_url: 'https://api.devnet.solana.com',
      enable_jito_acceleration: true,
      enable_bloxroute_acceleration: true,
      priority_fee_unit_price: 50000,
      priority_fee_unit_limit: 300000
    }
  }

  /**
   * Validate network configuration
   */
  validateNetworkConfig(config: Partial<NetworkConfig>): boolean {
    if (!config.network || !config.rpc_url) {
      return false
    }

    const validNetworks: NetworkType[] = ['mainnet', 'devnet', 'custom']
    if (!validNetworks.includes(config.network)) {
      return false
    }

    try {
      new URL(config.rpc_url)
      return true
    } catch {
      return false
    }
  }

  /**
   * Get network display name
   */
  getNetworkDisplayName(network: NetworkType, customName?: string): string {
    switch (network) {
      case 'mainnet':
        return 'Mainnet'
      case 'devnet':
        return 'Devnet'
      case 'custom':
        return customName || 'Custom Network'
      default:
        return 'Unknown Network'
    }
  }
}

/**
 * Create network config service instance
 */
export function createNetworkConfigService(supabase: SupabaseClient): NetworkConfigService {
  return new NetworkConfigService(supabase)
}