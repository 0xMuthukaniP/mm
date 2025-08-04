'use client'

import { useNetworkStore } from '@/lib/stores/network-store'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { Globe, Wifi } from 'lucide-react'
import type { NetworkType } from '@stardust-labs/shared'

export function NetworkSelector() {
  const { currentNetwork, setCurrentNetwork, isLoading } = useNetworkStore()

  const handleNetworkChange = (value: NetworkType) => {
    setCurrentNetwork(value)
  }

  const getNetworkIcon = (network: NetworkType) => {
    switch (network) {
      case 'mainnet':
        return <div className="w-2 h-2 bg-green-500 rounded-full" />
      case 'devnet':
        return <div className="w-2 h-2 bg-blue-500 rounded-full" />
      case 'custom':
        return <div className="w-2 h-2 bg-purple-500 rounded-full" />
      default:
        return <div className="w-2 h-2 bg-gray-500 rounded-full" />
    }
  }

  const getNetworkLabel = (network: NetworkType) => {
    switch (network) {
      case 'mainnet':
        return 'Mainnet'
      case 'devnet':
        return 'Devnet'
      case 'custom':
        return 'Custom'
      default:
        return network
    }
  }

  return (
    <div className="flex items-center gap-2">
      <Wifi className="h-4 w-4 text-muted-foreground" />
      <Select
        value={currentNetwork}
        onValueChange={handleNetworkChange}
        disabled={isLoading}
      >
        <SelectTrigger className="w-[140px] h-8">
          <SelectValue>
            <div className="flex items-center gap-2">
              {getNetworkIcon(currentNetwork)}
              <span>{getNetworkLabel(currentNetwork)}</span>
            </div>
          </SelectValue>
        </SelectTrigger>
        <SelectContent>
          <SelectItem value="devnet">
            <div className="flex items-center gap-2">
              <div className="w-2 h-2 bg-blue-500 rounded-full" />
              <span>Devnet</span>
            </div>
          </SelectItem>
          <SelectItem value="mainnet">
            <div className="flex items-center gap-2">
              <div className="w-2 h-2 bg-green-500 rounded-full" />
              <span>Mainnet</span>
            </div>
          </SelectItem>
          <SelectItem value="custom">
            <div className="flex items-center gap-2">
              <div className="w-2 h-2 bg-purple-500 rounded-full" />
              <span>Custom</span>
            </div>
          </SelectItem>
        </SelectContent>
      </Select>
    </div>
  )
}