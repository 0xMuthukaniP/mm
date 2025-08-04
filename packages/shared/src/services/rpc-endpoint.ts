import { SupabaseClient } from '@supabase/supabase-js'
import type {
  RpcEndpoint,
  CreateRpcEndpointDto,
  UpdateRpcEndpointDto,
  RpcConnectionTestResult,
  NetworkType
} from '../types'

/**
 * RPC endpoint management service
 */
export class RpcEndpointService {
  constructor(private supabase: SupabaseClient) {}

  /**
   * Get all RPC endpoints for a user and network
   */
  async getUserRpcEndpointsByNetwork(
    userId: string,
    network: NetworkType
  ): Promise<RpcEndpoint[]> {
    try {
      const { data, error } = await this.supabase
        .from('rpc_endpoints')
        .select('*')
        .eq('user_id', userId)
        .eq('network_type', network)
        .order('priority', { ascending: true })

      if (error) {
        console.error('Error fetching RPC endpoints:', error)
        return []
      }

      return data || []
    } catch (error) {
      console.error('Error fetching RPC endpoints:', error)
      return []
    }
  }

  /**
   * Get the active RPC endpoint for a user and network
   */
  async getActiveRpcEndpoint(
    userId: string,
    network: NetworkType
  ): Promise<RpcEndpoint | null> {
    try {
      const { data, error } = await this.supabase
        .from('rpc_endpoints')
        .select('*')
        .eq('user_id', userId)
        .eq('network_type', network)
        .eq('is_active', true)
        .single()

      if (error && error.code !== 'PGRST116') {
        console.error('Error fetching active RPC endpoint:', error)
        return null
      }

      return data || null
    } catch (error) {
      console.error('Error fetching active RPC endpoint:', error)
      return null
    }
  }

  /**
   * Add a new RPC endpoint
   */
  async addRpcEndpoint(
    userId: string,
    endpoint: CreateRpcEndpointDto
  ): Promise<RpcEndpoint | null> {
    try {
      // If this endpoint should be active, deactivate others first
      if (endpoint.is_active) {
        await this.deactivateAllEndpoints(userId, endpoint.network_type)
      }

      const { data, error } = await this.supabase
        .from('rpc_endpoints')
        .insert({
          user_id: userId,
          ...endpoint,
          health_status: 'unknown',
          priority: endpoint.priority ?? 0
        })
        .select()
        .single()

      if (error) {
        console.error('Error adding RPC endpoint:', error)
        return null
      }

      return data
    } catch (error) {
      console.error('Error adding RPC endpoint:', error)
      return null
    }
  }

  /**
   * Update an RPC endpoint
   */
  async updateRpcEndpoint(
    id: string,
    updates: UpdateRpcEndpointDto
  ): Promise<boolean> {
    try {
      // If setting as active, need to get the network type first
      if (updates.is_active) {
        const { data: endpoint } = await this.supabase
          .from('rpc_endpoints')
          .select('user_id, network_type')
          .eq('id', id)
          .single()

        if (endpoint) {
          await this.deactivateAllEndpoints(endpoint.user_id, endpoint.network_type)
        }
      }

      const { error } = await this.supabase
        .from('rpc_endpoints')
        .update(updates)
        .eq('id', id)

      if (error) {
        console.error('Error updating RPC endpoint:', error)
        return false
      }

      return true
    } catch (error) {
      console.error('Error updating RPC endpoint:', error)
      return false
    }
  }

  /**
   * Delete an RPC endpoint
   */
  async deleteRpcEndpoint(id: string): Promise<boolean> {
    try {
      const { error } = await this.supabase
        .from('rpc_endpoints')
        .delete()
        .eq('id', id)

      if (error) {
        console.error('Error deleting RPC endpoint:', error)
        return false
      }

      return true
    } catch (error) {
      console.error('Error deleting RPC endpoint:', error)
      return false
    }
  }

  /**
   * Set the active RPC endpoint
   */
  async setActiveRpcEndpoint(
    userId: string,
    network: NetworkType,
    endpointId: string
  ): Promise<boolean> {
    try {
      const { data, error } = await this.supabase
        .rpc('set_active_rpc_endpoint', {
          p_user_id: userId,
          p_network_type: network,
          p_endpoint_id: endpointId
        })

      if (error) {
        console.error('Error setting active RPC endpoint:', error)
        return false
      }

      return data === true
    } catch (error) {
      console.error('Error setting active RPC endpoint:', error)
      return false
    }
  }

  /**
   * Test RPC connection
   */
  async testRpcConnection(url: string): Promise<RpcConnectionTestResult> {
    const startTime = Date.now()
    
    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          jsonrpc: '2.0',
          id: 1,
          method: 'getHealth'
        }),
        signal: AbortSignal.timeout(5000) // 5 second timeout
      })

      const latency = Date.now() - startTime

      if (response.ok) {
        const result = await response.json()
        if (result.result === 'ok' || result.result === undefined) {
          return {
            success: true,
            latency,
            timestamp: Date.now()
          }
        } else {
          return {
            success: false,
            error: 'RPC node returned unhealthy status',
            timestamp: Date.now()
          }
        }
      } else {
        return {
          success: false,
          error: `HTTP ${response.status}: ${response.statusText}`,
          timestamp: Date.now()
        }
      }
    } catch (error) {
      return {
        success: false,
        error: error instanceof Error ? error.message : 'Connection failed',
        timestamp: Date.now()
      }
    }
  }

  /**
   * Update health status for an endpoint
   */
  async updateHealthStatus(
    id: string,
    testResult: RpcConnectionTestResult
  ): Promise<boolean> {
    try {
      const updates: UpdateRpcEndpointDto = {
        health_status: testResult.success ? 'healthy' : 'unhealthy',
        average_latency: testResult.latency
      }

      const { error } = await this.supabase
        .from('rpc_endpoints')
        .update({
          ...updates,
          last_health_check: new Date().toISOString()
        })
        .eq('id', id)

      if (error) {
        console.error('Error updating health status:', error)
        return false
      }

      return true
    } catch (error) {
      console.error('Error updating health status:', error)
      return false
    }
  }

  /**
   * Batch update RPC endpoints (for reordering, etc.)
   */
  async updateRpcEndpoints(
    userId: string,
    network: NetworkType,
    endpoints: Array<{ id: string; updates: UpdateRpcEndpointDto }>
  ): Promise<boolean> {
    try {
      // Use a transaction-like approach
      for (const { id, updates } of endpoints) {
        const { error } = await this.supabase
          .from('rpc_endpoints')
          .update(updates)
          .eq('id', id)
          .eq('user_id', userId)
          .eq('network_type', network)

        if (error) {
          console.error(`Error updating endpoint ${id}:`, error)
          return false
        }
      }

      return true
    } catch (error) {
      console.error('Error batch updating RPC endpoints:', error)
      return false
    }
  }

  /**
   * Deactivate all endpoints for a user and network
   */
  private async deactivateAllEndpoints(
    userId: string,
    network: NetworkType
  ): Promise<void> {
    await this.supabase
      .from('rpc_endpoints')
      .update({ is_active: false })
      .eq('user_id', userId)
      .eq('network_type', network)
  }

  /**
   * Get or create default RPC endpoints for a user
   */
  async ensureDefaultRpcEndpoints(userId: string): Promise<void> {
    try {
      // Check if user has any endpoints
      const { data: existingEndpoints } = await this.supabase
        .from('rpc_endpoints')
        .select('network_type')
        .eq('user_id', userId)

      const existingNetworks = new Set(
        existingEndpoints?.map(e => e.network_type) || []
      )

      // Default endpoints to create
      const defaultEndpoints: CreateRpcEndpointDto[] = []

      if (!existingNetworks.has('mainnet')) {
        defaultEndpoints.push({
          network_type: 'mainnet',
          name: 'Solana Official',
          url: 'https://api.mainnet-beta.solana.com',
          is_active: true,
          priority: 0
        })
      }

      if (!existingNetworks.has('devnet')) {
        defaultEndpoints.push({
          network_type: 'devnet',
          name: 'Solana Official',
          url: 'https://api.devnet.solana.com',
          is_active: true,
          priority: 0
        })
      }

      // Insert default endpoints
      for (const endpoint of defaultEndpoints) {
        await this.addRpcEndpoint(userId, endpoint)
      }
    } catch (error) {
      console.error('Error ensuring default RPC endpoints:', error)
    }
  }
}

/**
 * Create RPC endpoint service instance
 */
export function createRpcEndpointService(supabase: SupabaseClient): RpcEndpointService {
  return new RpcEndpointService(supabase)
}