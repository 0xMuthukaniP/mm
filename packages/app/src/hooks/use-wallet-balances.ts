import { useCallback, useState, useEffect } from 'react'
import { toast } from 'sonner'
import { useNetworkName, useNetwork } from '@/components/providers/network-provider'
import { useQueryClient } from '@tanstack/react-query'
import { createClient } from '@/lib/supabase/client'

interface WalletBalance {
    address: string
    solBalance: number
    tokens?: Record<string, number>
}

interface BatchBalanceResponse {
    balances: Record<string, {
        solBalance: number
        tokens: Record<string, number>
    }>
    timestamp: number
}

interface UseWalletBalancesProps {
    network?: 'mainnet' | 'devnet'
    includeTokens?: boolean
    includeZeroBalances?: boolean
}

/**
 * Hook for fetching wallet balances
 */
export function useWalletBalances({
    network,
    includeTokens = false,
    includeZeroBalances = false
}: UseWalletBalancesProps = {}) {
    const [loading, setLoading] = useState(false)
    const [error, setError] = useState<string | null>(null)
    const [lastNetworkUsed, setLastNetworkUsed] = useState<string | null>(null)
    
    // Use global network if not specified
    const currentNetworkName = useNetworkName()
    const { isInitialized } = useNetwork()
    const queryClient = useQueryClient()
    const effectiveNetwork = network || (currentNetworkName.toLowerCase() === 'mainnet' ? 'mainnet' : 'devnet')
    
    // Invalidate cached balance queries when network changes
    useEffect(() => {
        if (isInitialized && lastNetworkUsed && lastNetworkUsed !== effectiveNetwork) {
            // Invalidate all balance-related queries
            queryClient.invalidateQueries({ queryKey: ['wallet-balance'] })
            queryClient.invalidateQueries({ queryKey: ['wallet-balances'] })
            
            console.log('Network changed from', lastNetworkUsed, 'to', effectiveNetwork, '- invalidating balance caches')
            
            // Also clear any stale cached balance data display
            setError(null)
        }
        setLastNetworkUsed(effectiveNetwork)
    }, [effectiveNetwork, isInitialized, lastNetworkUsed, queryClient])

    /**
     * Fetch balance for a single wallet
     */
    const fetchWalletBalance = useCallback(async (
        address: string
    ): Promise<WalletBalance | null> => {
        try {
            setLoading(true)

            const queryParams = new URLSearchParams({
                address,
                network: effectiveNetwork,
                includeTokens: includeTokens.toString(),
                includeZeroBalances: includeZeroBalances.toString()
            })

            const response = await fetch(`/api/wallet/balance?${queryParams.toString()}`)

            if (!response.ok) {
                const errorData = await response.json()
                throw new Error(errorData.message || 'Failed to fetch wallet balance')
            }

            const data = await response.json()
            return data
        } catch (err: any) {
            setError(err.message)
            console.error('Error fetching wallet balance:', err)
            return null
        } finally {
            setLoading(false)
        }
    }, [effectiveNetwork, includeTokens, includeZeroBalances])

    /**
     * Fetch balances for multiple wallets
     */
    const fetchWalletBalances = useCallback(async (
        addresses: string[]
    ): Promise<Record<string, WalletBalance> | null> => {
        if (!addresses.length) {
            return {}
        }

        try {
            setLoading(true)
            setError(null)

            const response = await fetch('/api/wallet/balance', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    addresses,
                    network: effectiveNetwork,
                    includeTokens,
                    includeZeroBalances
                })
            })

            if (!response.ok) {
                const errorData = await response.json()
                throw new Error(errorData.message || 'Failed to fetch wallet balances')
            }

            const data: BatchBalanceResponse = await response.json()

            // Format the response to match our WalletBalance type
            const formattedBalances: Record<string, WalletBalance> = {}

            for (const [address, balanceData] of Object.entries(data.balances)) {
                formattedBalances[address] = {
                    address,
                    solBalance: balanceData.solBalance,
                    tokens: balanceData.tokens
                }
            }

            return formattedBalances
        } catch (err: any) {
            setError(err.message)
            console.error('Error fetching wallet balances:', err)
            return null
        } finally {
            setLoading(false)
        }
    }, [effectiveNetwork, includeTokens, includeZeroBalances])

    /**
     * Store balance data in database
     */
    const storeBalancesInDatabase = useCallback(async (
        balances: Record<string, WalletBalance>,
        walletIdMapping: Record<string, string>
    ) => {
        const supabase = createClient()
        
        try {
            // Prepare balance data for database storage
            const balanceRecords = Object.entries(balances).map(([address, balance]) => ({
                wallet_id: walletIdMapping[address],
                network: effectiveNetwork,
                sol_balance: balance.solBalance,
                token_balances: balance.tokens || {}
            })).filter(record => record.wallet_id) // Only include wallets we have IDs for

            if (balanceRecords.length > 0) {
                console.log(`Storing ${balanceRecords.length} balance records for network ${effectiveNetwork}`)
                
                const { error } = await supabase.rpc('batch_upsert_wallet_balances', {
                    p_balances: balanceRecords
                })

                if (error) {
                    console.error('Error storing balances in database:', error)
                } else {
                    console.log('Successfully stored balance records in database')
                }
            }
        } catch (error) {
            console.error('Error in storeBalancesInDatabase:', error)
        }
    }, [effectiveNetwork])

    /**
     * Load cached balances from database
     */
    const loadCachedBalances = useCallback(async (
        walletIds: string[]
    ): Promise<Record<string, WalletBalance>> => {
        const supabase = createClient()
        
        try {
            const { data, error } = await supabase.rpc('get_wallet_balances_by_network', {
                p_network: effectiveNetwork,
                p_wallet_ids: walletIds
            })

            if (error) {
                console.error('Error loading cached balances:', error)
                return {}
            }

            // Convert database format to WalletBalance format
            const cachedBalances: Record<string, WalletBalance> = {}
            
            if (data) {
                // We need to get wallet addresses for the wallet IDs
                const { data: walletData, error: walletError } = await supabase
                    .from('wallets')
                    .select('id, address')
                    .in('id', walletIds)

                if (!walletError && walletData) {
                    const idToAddressMap = Object.fromEntries(
                        walletData.map(w => [w.id, w.address])
                    )

                    data.forEach((balance: any) => {
                        const address = idToAddressMap[balance.wallet_id]
                        if (address) {
                            cachedBalances[address] = {
                                address,
                                solBalance: parseFloat(balance.sol_balance) || 0,
                                tokens: balance.token_balances || {}
                            }
                        }
                    })
                }
            }

            return cachedBalances
        } catch (error) {
            console.error('Error in loadCachedBalances:', error)
            return {}
        }
    }, [effectiveNetwork])

    /**
     * Refresh balances for wallets and update the wallet data
     */
    const refreshBalances = useCallback(async (
        wallets: Array<{ address: string, id: string }>,
        updateWalletData: (walletId: string, balance: number, tokens?: Record<string, number>) => void
    ): Promise<boolean> => {
        try {
            setLoading(true)
            setError(null)

            // Create address to wallet ID mapping
            const addressToIdMap = Object.fromEntries(
                wallets.map(w => [w.address, w.id])
            )
            const walletIds = wallets.map(w => w.id)

            // Load cached balances first
            const cachedBalances = await loadCachedBalances(walletIds)
            
            // Show cached data immediately if available
            for (const wallet of wallets) {
                const cachedBalance = cachedBalances[wallet.address]
                if (cachedBalance) {
                    updateWalletData(
                        wallet.id,
                        cachedBalance.solBalance,
                        cachedBalance.tokens
                    )
                }
            }

            // Extract addresses
            const addresses = wallets.map(wallet => wallet.address)

            // Fetch fresh balances from blockchain
            const balances = await fetchWalletBalances(addresses)

            if (!balances) {
                throw new Error('Failed to fetch wallet balances')
            }

            // Store fresh balances in database
            await storeBalancesInDatabase(balances, addressToIdMap)

            // Update wallet data with fresh balances
            for (const wallet of wallets) {
                const balanceData = balances[wallet.address]
                if (balanceData) {
                    updateWalletData(
                        wallet.id,
                        balanceData.solBalance,
                        balanceData.tokens
                    )
                }
            }
            return true
        } catch (err: any) {
            setError(err.message)
            toast.error('更新余额失败', {
                description: err.message
            })
            return false
        } finally {
            setLoading(false)
        }
    }, [fetchWalletBalances, loadCachedBalances, storeBalancesInDatabase])

    return {
        loading,
        error,
        fetchWalletBalance,
        fetchWalletBalances,
        refreshBalances,
        loadCachedBalances,
        currentNetwork: effectiveNetwork,
        networkName: currentNetworkName
    }
} 