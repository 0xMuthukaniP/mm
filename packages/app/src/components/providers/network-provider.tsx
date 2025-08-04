'use client'

import { createContext, useContext, useEffect, useState, ReactNode } from 'react'
import { type NetworkConfig } from '@stardust-labs/shared'
import { getNetworkInitializer, initializeNetwork } from '@/lib/network/network-initializer'
import { createClient } from '@/lib/supabase/client'
import { type User } from '@supabase/supabase-js'

interface NetworkContextType {
  isInitialized: boolean
  currentConfig: NetworkConfig | null
  currentNetworkName: string
  isLoading: boolean
  error: string | null
  reinitialize: () => Promise<void>
}

const NetworkContext = createContext<NetworkContextType | undefined>(undefined)

interface NetworkProviderProps {
  children: ReactNode
}

export function NetworkProvider({ children }: NetworkProviderProps) {
  const [isInitialized, setIsInitialized] = useState(false)
  const [currentConfig, setCurrentConfig] = useState<NetworkConfig | null>(null)
  const [currentNetworkName, setCurrentNetworkName] = useState('Unknown Network')
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [user, setUser] = useState<User | null>(null)

  const supabase = createClient()
  const networkInitializer = getNetworkInitializer()

  // Initialize network configuration
  const initialize = async (userId?: string) => {
    try {
      setIsLoading(true)
      setError(null)
      
      console.log('NetworkProvider: Initializing network configuration...')
      const success = await initializeNetwork(userId)
      
      if (success) {
        setIsInitialized(true)
        setCurrentConfig(networkInitializer.getCurrentConfig())
        setCurrentNetworkName(networkInitializer.getCurrentNetworkName())
        console.log('NetworkProvider: Network configuration initialized successfully')
      } else {
        setError('Failed to initialize network configuration')
        console.error('NetworkProvider: Failed to initialize network configuration')
      }
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : 'Unknown error'
      setError(errorMessage)
      console.error('NetworkProvider: Error initializing network:', error)
    } finally {
      setIsLoading(false)
    }
  }

  // Reinitialize network configuration
  const reinitialize = async () => {
    console.log('NetworkProvider: Manual reinitialize called')
    await initialize(user?.id)
  }

  // Monitor user authentication state
  useEffect(() => {
    let mounted = true

    const initializeAuth = async () => {
      try {
        const { data: { user: currentUser } } = await supabase.auth.getUser()
        if (mounted) {
          setUser(currentUser)
          await initialize(currentUser?.id)
        }
      } catch (error) {
        console.error('NetworkProvider: Error getting current user:', error)
        if (mounted) {
          await initialize() // Initialize without user ID
        }
      }
    }

    initializeAuth()

    // Subscribe to auth state changes
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      async (event, session) => {
        if (!mounted) return

        console.log('NetworkProvider: Auth state changed:', event)
        const newUser = session?.user || null
        setUser(newUser)
        
        // Reinitialize network when user changes
        await initialize(newUser?.id)
        
        // Force immediate config update after auth change
        if (newUser?.id) {
          setTimeout(() => {
            const newConfig = networkInitializer.getCurrentConfig()
            const newNetworkName = networkInitializer.getCurrentNetworkName()
            console.log('NetworkProvider: Force updating after auth change:', { newConfig, newNetworkName })
            setCurrentConfig(newConfig)
            setCurrentNetworkName(newNetworkName)
          }, 500) // Small delay to ensure initialization is complete
        }
      }
    )

    return () => {
      mounted = false
      subscription.unsubscribe()
    }
  }, [])

  // Subscribe to network settings changes
  useEffect(() => {
    if (!user?.id) return

    console.log('NetworkProvider: Setting up network settings subscription for user:', user.id)
    
    const subscription = networkInitializer.subscribeToNetworkChanges(user.id)

    // Update local state when network config changes
    const updateConfig = () => {
      const newConfig = networkInitializer.getCurrentConfig()
      const newNetworkName = networkInitializer.getCurrentNetworkName()
      console.log('NetworkProvider: Updating config:', { newConfig, newNetworkName })
      setCurrentConfig(newConfig)
      setCurrentNetworkName(newNetworkName)
    }

    // Immediate update
    updateConfig()

    // Regular polling with reduced frequency
    const configCheckInterval = setInterval(updateConfig, 2000)

    return () => {
      subscription.unsubscribe()
      clearInterval(configCheckInterval)
    }
  }, [user?.id])

  const contextValue: NetworkContextType = {
    isInitialized,
    currentConfig,
    currentNetworkName,
    isLoading,
    error,
    reinitialize
  }

  return (
    <NetworkContext.Provider value={contextValue}>
      {children}
    </NetworkContext.Provider>
  )
}

export function useNetwork(): NetworkContextType {
  const context = useContext(NetworkContext)
  if (context === undefined) {
    throw new Error('useNetwork must be used within a NetworkProvider')
  }
  return context
}

// Export individual hooks for convenience
export function useNetworkConfig(): NetworkConfig | null {
  const { currentConfig } = useNetwork()
  return currentConfig
}

export function useNetworkName(): string {
  const { currentNetworkName } = useNetwork()
  return currentNetworkName
}

export function useNetworkInitialization(): {
  isInitialized: boolean
  isLoading: boolean
  error: string | null
  reinitialize: () => Promise<void>
} {
  const { isInitialized, isLoading, error, reinitialize } = useNetwork()
  return { isInitialized, isLoading, error, reinitialize }
}