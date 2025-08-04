import { create } from 'zustand'
import { persist } from 'zustand/middleware'
import type { NetworkType } from '@stardust-labs/shared'

interface NetworkStore {
  currentNetwork: NetworkType
  isLoading: boolean
  setCurrentNetwork: (network: NetworkType) => void
  setLoading: (loading: boolean) => void
}

export const useNetworkStore = create<NetworkStore>()(
  persist(
    (set) => ({
      currentNetwork: 'devnet' as NetworkType,
      isLoading: false,
      setCurrentNetwork: (network) => {
        set({ currentNetwork: network })
        // Emit custom event for network change
        window.dispatchEvent(new CustomEvent('network-changed', { detail: { network } }))
      },
      setLoading: (loading) => set({ isLoading: loading }),
    }),
    {
      name: 'network-store',
      partialize: (state) => ({ currentNetwork: state.currentNetwork }), // Only persist network selection
    }
  )
)