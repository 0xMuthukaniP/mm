import { Database } from '@/lib/database.types'
import { createClient } from '@/lib/supabase/client'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import { useEffect, useState, useRef } from 'react'
import { toast } from 'sonner'
import { useWalletBalances } from './use-wallet-balances'
import { useNetworkName, useNetwork } from '@/components/providers/network-provider'

export type WalletGroup = Database['public']['Tables']['wallet_groups']['Row']
export type Wallet = Database['public']['Tables']['wallets']['Row'] & {
    balance?: string
    tokens?: { symbol: string; balance: string }[]
}

// Define the type for wallet items returned from get_wallets_by_group function
interface WalletFromDB {
    id: string
    address: string
    name: string | null
    wallet_group_id: string
    has_key_pair: boolean
    created_at: string
    updated_at: string
}

export function useWalletData() {
    const supabase = createClient()
    const queryClient = useQueryClient()
    const networkName = useNetworkName()
    const { isInitialized } = useNetwork()
    const [walletGroups, setWalletGroups] = useState<WalletGroup[]>([])
    const [wallets, setWallets] = useState<Record<string, Wallet[]>>({})
    const [loading, setLoading] = useState(true)
    const [error, setError] = useState<string | null>(null)
    const previousNetworkRef = useRef<string>(networkName)

    // Convert network name to the format expected by the API
    const getApiNetwork = (networkName: string): 'mainnet' | 'devnet' => {
        const lowerName = networkName.toLowerCase()
        if (lowerName.includes('mainnet')) return 'mainnet'
        if (lowerName.includes('devnet')) return 'devnet'
        // Default to mainnet if we can't determine
        return 'mainnet'
    }

    // Initialize the wallet balances hook with current network
    const {
        refreshBalances,
        loadCachedBalances,
        loading: balancesLoading,
        error: balancesError
    } = useWalletBalances({
        network: getApiNetwork(networkName),
        includeTokens: true
    })
    
    // Handle network changes - invalidate queries and refresh balances
    useEffect(() => {
        if (isInitialized && previousNetworkRef.current !== networkName) {
            console.log('Network changed in useWalletData:', previousNetworkRef.current, '->', networkName)
            
            // Invalidate all wallet-related queries
            queryClient.invalidateQueries({ queryKey: ['walletBalances'] })
            queryClient.invalidateQueries({ queryKey: ['wallet-balance'] })
            queryClient.invalidateQueries({ queryKey: ['wallet-balances'] })
            
            // Update balance display to show stale state temporarily
            setWallets(prevWallets => {
                const newWallets = { ...prevWallets }
                for (const groupId in newWallets) {
                    newWallets[groupId] = newWallets[groupId].map(wallet => ({
                        ...wallet,
                        balance: '0.0000', // Reset balance during network switch
                        tokens: []
                    }))
                }
                return newWallets
            })
            
            // Load cached balances immediately, then refresh after delay
            const allWallets = Object.values(wallets).flat()
            const allWalletIds = allWallets.map(w => w.id)
            if (allWalletIds.length > 0) {
                // Convert Wallet type to WalletFromDB type for compatibility
                const walletDbData: WalletFromDB[] = allWallets.map(w => ({
                    id: w.id,
                    address: w.address,
                    name: w.name,
                    wallet_group_id: w.wallet_group_id,
                    has_key_pair: true, // Default to true for existing wallets
                    created_at: w.created_at,
                    updated_at: w.updated_at
                }))
                loadCachedBalancesForWallets(allWalletIds, walletDbData)
            }
            
            // Refresh balances after a short delay to allow network to settle
            setTimeout(() => {
                handleRefreshBalances()
            }, 1000)
            
            previousNetworkRef.current = networkName
        }
    }, [networkName, isInitialized, queryClient])

    // Update a wallet's balance data
    const updateWalletBalance = (walletId: string, solBalance: number, tokens?: Record<string, number>) => {
        setWallets(prevWallets => {
            const newWallets = { ...prevWallets }

            // Find and update the wallet in all groups
            for (const groupId in newWallets) {
                newWallets[groupId] = newWallets[groupId].map(wallet => {
                    if (wallet.id === walletId) {
                        // Format tokens as needed for UI
                        const formattedTokens = tokens
                            ? Object.entries(tokens).map(([mint, balance]) => ({
                                symbol: mint.substring(0, 5) + '...' + mint.substring(mint.length - 3),
                                balance: balance.toString()
                            }))
                            : undefined;

                        return {
                            ...wallet,
                            balance: solBalance.toFixed(4),
                            tokens: formattedTokens
                        }
                    }
                    return wallet
                })
            }

            return newWallets
        })
    }

    // Fetch wallet groups
    const fetchWalletGroups = async () => {
        try {
            const { data, error } = await supabase
                .from('wallet_groups')
                .select('*')
                .order('created_at', { ascending: true })

            if (error) {
                throw new Error(error.message)
            }

            setWalletGroups(data || [])
            return data || []
        } catch (err: any) {
            setError(err.message)
            toast.error('获取钱包分组失败', {
                description: err.message
            })
            return []
        }
    }

    // Fetch wallets by group
    const fetchWalletsByGroup = async (groupId: string) => {
        try {
            const { data, error } = await supabase.rpc('get_wallets_by_group', {
                p_wallet_group_id: groupId
            })

            if (error) {
                throw new Error(error.message)
            }

            // Initialize wallets with empty balance values
            const enrichedWallets = data.map((wallet: WalletFromDB) => ({
                ...wallet,
                balance: '0.0000',
                tokens: []
            }))

            setWallets(prev => ({
                ...prev,
                [groupId]: enrichedWallets
            }))

            // Load cached balances for this group
            const walletIds = enrichedWallets.map((w: WalletFromDB) => w.id)
            if (walletIds.length > 0) {
                loadCachedBalancesForWallets(walletIds, enrichedWallets)
            }

            return enrichedWallets
        } catch (err: any) {
            setError(err.message)
            toast.error('获取钱包列表失败', {
                description: err.message
            })
            return []
        }
    }

    // Load cached balances for wallets
    const loadCachedBalancesForWallets = async (
        walletIds: string[],
        walletsData: WalletFromDB[]
    ) => {
        try {
            const cachedBalances = await loadCachedBalances(walletIds)
            
            if (Object.keys(cachedBalances).length > 0) {
                // Create address to wallet mapping
                const addressToWalletMap = Object.fromEntries(
                    walletsData.map(w => [w.address, w])
                )

                // Update wallet balances with cached data
                Object.entries(cachedBalances).forEach(([address, balance]) => {
                    const wallet = addressToWalletMap[address]
                    if (wallet) {
                        updateWalletBalance(wallet.id, balance.solBalance, balance.tokens)
                    }
                })
            }
        } catch (error) {
            console.error('Error loading cached balances for wallets:', error)
        }
    }

    // Refresh balances for all wallets
    const handleRefreshBalances = async () => {
        try {
            // Get all wallets from all groups
            const allWallets = Object.values(wallets).flat()

            if (allWallets.length === 0) {
                return
            }

            // Use the refreshBalances function from useWalletBalances
            await refreshBalances(allWallets, updateWalletBalance)
        } catch (err: any) {
            toast.error('更新余额失败', {
                description: err.message
            })
        }
    }

    // Create a new wallet
    const createWallet = async (
        name: string,
        groupId: string
    ): Promise<string | null> => {
        try {
            // Call API route to create wallet
            const response = await fetch('/api/wallets', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    action: 'create',
                    name,
                    groupId
                }),
            });

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.error || 'Failed to create wallet');
            }

            // Refresh wallets for this group
            await fetchWalletsByGroup(groupId);

            // Refresh balances automatically after wallet creation
            queryClient.invalidateQueries({ queryKey: ['walletBalances'] })
            queryClient.invalidateQueries({ queryKey: ['wallet-balance'] })
            queryClient.invalidateQueries({ queryKey: ['wallet-balances'] })

            toast.success('创建钱包成功', {
                description: `钱包地址: ${result.address}`
            });

            return result.data;
        } catch (err: any) {
            setError(err.message);
            toast.error('创建钱包失败', {
                description: err.message
            });
            return null;
        }
    }

    // Create a new wallet group
    const createWalletGroup = async (name: string): Promise<string | null> => {
        try {
            // Get current user
            const { data: userData, error: userError } = await supabase.auth.getUser()

            if (userError || !userData.user) {
                throw new Error(userError?.message || 'User not authenticated')
            }

            const { data, error } = await supabase
                .from('wallet_groups')
                .insert({
                    name,
                    user_id: userData.user.id
                })
                .select()
                .single()

            if (error) {
                throw new Error(error.message)
            }

            // Refresh wallet groups
            await fetchWalletGroups()

            toast.success('创建钱包分组成功', {
                description: `分组名称: ${name}`
            })

            return data.id
        } catch (err: any) {
            setError(err.message)
            toast.error('创建钱包分组失败', {
                description: err.message
            })
            return null
        }
    }

    // Delete a wallet
    const deleteWallet = async (walletId: string, groupId: string): Promise<boolean> => {
        try {
            const { data, error } = await supabase.rpc('delete_wallet', {
                p_wallet_id: walletId
            })

            if (error) {
                throw new Error(error.message)
            }

            // Refresh wallets for this group
            await fetchWalletsByGroup(groupId)

            toast.success('删除钱包成功')

            return true
        } catch (err: any) {
            setError(err.message)
            toast.error('删除钱包失败', {
                description: err.message
            })
            return false
        }
    }

    // Import a wallet from private key
    const importWallet = async (
        name: string,
        privateKey: string,
        groupId: string,
        tags?: string[]
    ): Promise<string | null> => {
        try {
            // Call API route to import wallet
            const response = await fetch('/api/wallets', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    action: 'import',
                    name,
                    privateKey,
                    groupId,
                    tags
                }),
            });

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.error || 'Failed to import wallet');
            }

            // Refresh wallets for this group
            await fetchWalletsByGroup(groupId);

            // Refresh balances automatically after wallet import
            queryClient.invalidateQueries({ queryKey: ['walletBalances'] });

            toast.success('导入钱包成功', {
                description: `钱包地址: ${result.address}`
            });

            return result.data;
        } catch (err: any) {
            setError(err.message);
            toast.error('导入钱包失败', {
                description: err.message
            });
            return null;
        }
    }

    // Update a wallet group
    const updateWalletGroup = async (groupId: string, name: string): Promise<boolean> => {
        try {
            const { error } = await supabase
                .from('wallet_groups')
                .update({ name })
                .eq('id', groupId)

            if (error) {
                throw new Error(error.message)
            }

            // Refresh wallet groups
            await fetchWalletGroups()

            toast.success('更新钱包分组成功')
            return true
        } catch (err: any) {
            setError(err.message)
            toast.error('更新钱包分组失败', {
                description: err.message
            })
            return false
        }
    }

    // Delete a wallet group and move its wallets to another group
    const deleteWalletGroup = async (groupId: string, targetGroupId: string): Promise<boolean> => {
        try {
            // Call the RPC function to delete group and move wallets
            const { error } = await supabase.rpc('delete_wallet_group', {
                p_group_id: groupId,
                p_target_group_id: targetGroupId
            })

            if (error) {
                throw new Error(error.message)
            }

            // Refresh wallet groups
            await fetchWalletGroups()

            // Refresh wallets for the target group if wallets were moved
            if (targetGroupId) {
                await fetchWalletsByGroup(targetGroupId)
            }

            toast.success('删除钱包分组成功')
            return true
        } catch (err: any) {
            setError(err.message)
            toast.error('删除钱包分组失败', {
                description: err.message
            })
            return false
        }
    }

    // Move wallets from one group to another
    const moveWalletsToGroup = async (walletIds: string[], targetGroupId: string): Promise<boolean> => {
        try {
            // Move each wallet to the target group
            const { error } = await supabase
                .from('wallets')
                .update({ wallet_group_id: targetGroupId })
                .in('id', walletIds)

            if (error) {
                throw new Error(error.message)
            }

            // Get all affected group IDs
            const groupsToRefresh = new Set<string>()
            groupsToRefresh.add(targetGroupId)

            // Find source groups for the wallets
            for (const [groupId, groupWallets] of Object.entries(wallets)) {
                for (const wallet of groupWallets) {
                    if (walletIds.includes(wallet.id)) {
                        groupsToRefresh.add(groupId)
                        break
                    }
                }
            }

            // Refresh wallets for all affected groups
            for (const groupId of groupsToRefresh) {
                await fetchWalletsByGroup(groupId)
            }

            toast.success('移动钱包成功')
            return true
        } catch (err: any) {
            setError(err.message)
            toast.error('移动钱包失败', {
                description: err.message
            })
            return false
        }
    }

    // React Query for automatic balance updates
    const { isLoading: isLoadingBalances } = useQuery({
        queryKey: ['walletBalances', networkName], // Include network in the query key
        queryFn: handleRefreshBalances,
        enabled: Object.values(wallets).flat().length > 0,
        refetchInterval: 60000, // Refresh every minute
        refetchOnWindowFocus: true,
        refetchOnMount: true
    });

    // Effect to refresh balances when network changes
    useEffect(() => {
        if (Object.values(wallets).flat().length > 0) {
            // Invalidate and refetch balances when network changes
            queryClient.invalidateQueries({ queryKey: ['walletBalances'] });
        }
    }, [networkName, queryClient]);

    // Initialize data
    useEffect(() => {
        const initializeData = async () => {
            setLoading(true)
            try {
                const groups = await fetchWalletGroups()

                // Fetch wallets for each group
                for (const group of groups) {
                    await fetchWalletsByGroup(group.id)
                }
            } catch (err: any) {
                setError(err.message)
            } finally {
                setLoading(false)
            }
        }

        initializeData()
    }, [])

    // Batch import wallets
    const batchImportWallets = async (
        wallets: { name: string; privateKey: string; tags?: string[] }[],
        groupId: string
    ): Promise<{ success: number; failed: number; errors: any[] }> => {
        try {
            // Call API route to batch import wallets
            const response = await fetch('/api/wallets', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    action: 'batchImport',
                    wallets,
                    groupId
                }),
            });

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.error || 'Failed to batch import wallets');
            }

            // Refresh wallets for this group
            await fetchWalletsByGroup(groupId);

            // Refresh balances automatically after wallet import
            queryClient.invalidateQueries({ queryKey: ['walletBalances'] });

            if (result.imported > 0) {
                toast.success(`批量导入完成`, {
                    description: `成功导入 ${result.imported} 个钱包，失败 ${result.failed} 个`
                });
            } else {
                toast.error('批量导入失败', {
                    description: '没有成功导入任何钱包'
                });
            }

            return {
                success: result.imported,
                failed: result.failed,
                errors: result.errors
            };
        } catch (err: any) {
            setError(err.message);
            toast.error('批量导入失败', {
                description: err.message
            });
            return {
                success: 0,
                failed: wallets.length,
                errors: [{ error: err.message }]
            };
        }
    }

    return {
        walletGroups,
        wallets,
        loading: loading || balancesLoading || isLoadingBalances,
        error: error || balancesError,
        refreshWalletGroups: fetchWalletGroups,
        refreshWalletsByGroup: fetchWalletsByGroup,
        refreshBalances: handleRefreshBalances,
        createWallet,
        createWalletGroup,
        updateWalletGroup,
        deleteWalletGroup,
        deleteWallet,
        importWallet,
        batchImportWallets,
        moveWalletsToGroup
    }
} 