import { useCallback, useEffect, useState } from 'react'

interface UseTokenBalanceProps {
  walletAddress: string
  tokenMint: string
  enabled?: boolean
}

interface TokenBalance {
  mint: string
  balance: number
  decimals: number
  formattedBalance: string
}

export function useTokenBalance({
  walletAddress,
  tokenMint,
  enabled = true
}: UseTokenBalanceProps) {
  const [balance, setBalance] = useState<TokenBalance | null>(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const fetchTokenBalance = useCallback(async () => {
    if (!walletAddress || !tokenMint || !enabled) {
      setBalance(null)
      return
    }

    try {
      setLoading(true)
      setError(null)

      const response = await fetch(`/api/wallet/token-balance?address=${walletAddress}&mint=${tokenMint}`)
      
      if (!response.ok) {
        const errorData = await response.json()
        throw new Error(errorData.message || 'Failed to fetch token balance')
      }

      const data = await response.json()
      setBalance(data)
    } catch (err: any) {
      setError(err.message)
      console.error('Error fetching token balance:', err)
      setBalance(null)
    } finally {
      setLoading(false)
    }
  }, [walletAddress, tokenMint, enabled])

  useEffect(() => {
    fetchTokenBalance()
  }, [fetchTokenBalance])

  return {
    balance,
    loading,
    error,
    refetch: fetchTokenBalance
  }
}