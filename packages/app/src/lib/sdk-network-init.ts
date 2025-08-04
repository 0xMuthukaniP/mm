import { getNetworkManager } from '@stardust-labs/sdk'
import { createServerClient } from '@/lib/auth-server'
import { ServerNetworkService } from './network/server-network-service'

/**
 * Initialize the SDK's NetworkManager with the user's selected network configuration.
 * This ensures all SDK operations use the correct RPC endpoint and network.
 */
export async function initializeSDKNetwork(): Promise<void> {
  const supabase = await createServerClient()
  const { data: { user }, error } = await supabase.auth.getUser()
  
  if (error || !user) {
    throw new Error('Unauthorized')
  }

  // Get user's network configuration
  const service = new ServerNetworkService()
  const networkConfig = await service.getEffectiveNetworkConfig(user.id)

  // Get the NetworkManager instance and set the configuration
  const networkManager = getNetworkManager()
  networkManager.setNetworkConfig(networkConfig)
}