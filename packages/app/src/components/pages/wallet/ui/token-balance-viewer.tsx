import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue
} from '@/components/ui/select'
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow
} from '@/components/ui/table'
import { Wallet, WalletGroup } from '@/hooks/use-wallet-data'
import { Copy, RefreshCw, Search, Star, Network, Plus } from 'lucide-react'
import { useCallback, useState, useEffect } from 'react'
import { toast } from 'sonner'
import { useNetworkName } from '@/components/providers/network-provider'
import { Badge } from '@/components/ui/badge'
import { AddCustomTokenDialog, CustomToken } from './add-custom-token-dialog'

// 常用代币列表
const POPULAR_TOKENS = [
    {
        name: 'USDC',
        symbol: 'USDC',
        address: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v'
    },
    {
        name: 'USDT',
        symbol: 'USDT', 
        address: 'Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB'
    },
    {
        name: 'BONK',
        symbol: 'BONK',
        address: 'DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263'
    },
    {
        name: 'JUP',
        symbol: 'JUP',
        address: 'JUPyiwrYJFskUPiHa7hkeR8VUtAeFoSYbKedZNsDvCN'
    },
    {
        name: 'WIF',
        symbol: 'WIF',
        address: 'EKpQGSJtjMFqKZ9KQanSqYXRcF8fBopzLHYxdM65zcjm'
    },
    {
        name: 'RAY',
        symbol: 'RAY',
        address: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'
    }
]

interface TokenBalance {
    walletId: string
    walletName: string
    walletAddress: string
    balance: number
    loading: boolean
    error?: string
}

interface TokenBalanceViewerProps {
    wallets: Wallet[]
    walletGroups: WalletGroup[]
    walletsByGroup: Record<string, Wallet[]>
}

export function TokenBalanceViewer({ wallets, walletGroups, walletsByGroup }: TokenBalanceViewerProps) {
    const [tokenAddress, setTokenAddress] = useState('')
    const [tokenBalances, setTokenBalances] = useState<TokenBalance[]>([])
    const [isLoading, setIsLoading] = useState(false)
    const [lastSearchedToken, setLastSearchedToken] = useState('')
    const [selectedGroupId, setSelectedGroupId] = useState<string>('all')
    const [customTokens, setCustomTokens] = useState<CustomToken[]>([])
    const [showAddTokenDialog, setShowAddTokenDialog] = useState(false)
    const currentNetworkName = useNetworkName()
    const currentNetwork = currentNetworkName.toLowerCase() === 'mainnet' ? 'mainnet' : 'devnet'
    
    // Load custom tokens from localStorage on mount
    useEffect(() => {
        const savedTokens = localStorage.getItem('customTokens')
        if (savedTokens) {
            try {
                const tokens = JSON.parse(savedTokens)
                setCustomTokens(tokens)
            } catch (error) {
                console.error('Failed to load custom tokens:', error)
            }
        }
    }, [])

    // Save custom tokens to localStorage whenever they change
    const saveCustomTokens = (tokens: CustomToken[]) => {
        setCustomTokens(tokens)
        localStorage.setItem('customTokens', JSON.stringify(tokens))
    }

    const handleAddCustomToken = (token: CustomToken) => {
        const updatedTokens = [...customTokens, token]
        saveCustomTokens(updatedTokens)
    }

    const handleRemoveCustomToken = (address: string) => {
        const updatedTokens = customTokens.filter(t => t.address !== address)
        saveCustomTokens(updatedTokens)
        toast.success('自定义代币已移除')
    }

    const getNetworkBadgeVariant = (networkName: string) => {
        switch (networkName.toLowerCase()) {
            case 'mainnet':
                return 'default'
            case 'devnet':
                return 'secondary'
            default:
                return 'outline'
        }
    }

    const copyAddress = useCallback(async (address: string) => {
        try {
            if (navigator.clipboard) {
                await navigator.clipboard.writeText(address)
                toast.success('地址已复制', {
                    description: address
                })
            } else {
                // Fallback for older browsers or non-secure contexts
                const textArea = document.createElement('textarea')
                textArea.value = address
                textArea.style.position = 'fixed'
                textArea.style.left = '-999999px'
                textArea.style.top = '-999999px'
                document.body.appendChild(textArea)
                textArea.focus()
                textArea.select()
                
                const successful = document.execCommand('copy')
                document.body.removeChild(textArea)
                
                if (successful) {
                    toast.success('地址已复制', {
                        description: address
                    })
                } else {
                    toast.error('复制失败')
                }
            }
        } catch (error) {
            console.error('Failed to copy address:', error)
            toast.error('复制失败')
        }
    }, [])

    const formatAddress = (address: string) => {
        if (!address) return ''
        return `${address.substring(0, 6)}...${address.substring(address.length - 6)}`
    }

    const formatBalance = (balance: number) => {
        if (balance === 0) return '0.00'
        if (balance < 0.0001) return '< 0.0001'
        return balance.toLocaleString(undefined, { 
            minimumFractionDigits: 2, 
            maximumFractionDigits: 6 
        })
    }

    const getTokenInfo = (address: string) => {
        // Check popular tokens first
        const popularToken = POPULAR_TOKENS.find(t => t.address === address)
        if (popularToken) {
            return `${popularToken.symbol} (${popularToken.name})`
        }
        
        // Check custom tokens
        const customToken = customTokens.find(t => t.address === address)
        if (customToken) {
            return `${customToken.symbol} (${customToken.name})`
        }
        
        return formatAddress(address)
    }

    // Combine popular and custom tokens for display
    const allTokens = [...POPULAR_TOKENS, ...customTokens]

    const getSelectedWallets = () => {
        if (selectedGroupId === 'all') {
            return wallets
        }
        return walletsByGroup[selectedGroupId] || []
    }

    const getSelectedGroupName = () => {
        if (selectedGroupId === 'all') {
            return '全部分组'
        }
        const group = walletGroups.find(g => g.id === selectedGroupId)
        return group?.name || '未知分组'
    }

    const queryTokenBalances = useCallback(async () => {
        if (!tokenAddress.trim()) {
            toast.error('请输入代币地址')
            return
        }

        const selectedWallets = getSelectedWallets()
        
        if (selectedWallets.length === 0) {
            toast.error('所选分组中没有钱包')
            return
        }

        setIsLoading(true)
        setLastSearchedToken(tokenAddress.trim())

        // 初始化余额数据
        const initialBalances: TokenBalance[] = selectedWallets.map(wallet => ({
            walletId: wallet.id,
            walletName: wallet.name || '未命名钱包',
            walletAddress: wallet.address,
            balance: 0,
            loading: true
        }))
        setTokenBalances(initialBalances)

        try {
            // 使用批量查询API
            const addresses = selectedWallets.map(wallet => wallet.address)
            
            const response = await fetch('/api/wallet/balance', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    addresses,
                    network: currentNetwork,
                    includeTokens: true,
                    includeZeroBalances: true
                })
            })

            if (!response.ok) {
                throw new Error('批量查询失败')
            }

            const data = await response.json()
            const balances = data.balances

            // 构建结果数组
            const results = selectedWallets.map(wallet => {
                const balanceData = balances[wallet.address]
                const tokenBalance = balanceData?.tokens?.[tokenAddress.trim()] || 0
                
                return {
                    walletId: wallet.id,
                    walletName: wallet.name || '未命名钱包',
                    walletAddress: wallet.address,
                    balance: tokenBalance,
                    loading: false,
                    error: balanceData ? undefined : '查询失败'
                }
            })
            setTokenBalances(results)

            // 显示查询结果摘要
            const totalWallets = results.length
            const walletsWithBalance = results.filter(r => r.balance > 0).length
            const totalBalance = results.reduce((sum, r) => sum + r.balance, 0)

            toast.success('代币余额查询完成', {
                description: `${getSelectedGroupName()} (${currentNetworkName})：${totalWallets}个钱包，${walletsWithBalance}个有余额，总计: ${formatBalance(totalBalance)}`
            })

        } catch (error) {
            toast.error('查询代币余额失败', {
                description: error instanceof Error ? error.message : '未知错误'
            })
        } finally {
            setIsLoading(false)
        }
    }, [tokenAddress, selectedGroupId, getSelectedWallets])

    const handleKeyPress = (e: React.KeyboardEvent) => {
        if (e.key === 'Enter') {
            queryTokenBalances()
        }
    }

    const totalBalance = tokenBalances.reduce((sum, tb) => sum + tb.balance, 0)
    const walletsWithBalance = tokenBalances.filter(tb => tb.balance > 0).length

    return (
        <Card>
            <CardHeader>
                <div className="flex items-center justify-between">
                    <CardTitle className="flex items-center gap-2">
                        <Search className="h-5 w-5" />
                        代币余额查询
                    </CardTitle>
                    <Badge 
                        variant={getNetworkBadgeVariant(currentNetworkName)}
                        className="text-sm px-3 py-1 h-7"
                    >
                        <Network className="h-4 w-4 mr-1" />
                        {currentNetworkName}
                    </Badge>
                </div>
            </CardHeader>
            <CardContent className="space-y-4">
                {/* 查询输入区 */}
                <div className="space-y-4">
                    {/* 钱包分组选择 */}
                    <div>
                        <Label className="text-sm mb-2 block">
                            选择钱包分组
                        </Label>
                        <Select value={selectedGroupId} onValueChange={setSelectedGroupId}>
                            <SelectTrigger className="w-[200px]">
                                <SelectValue placeholder="选择分组" />
                            </SelectTrigger>
                            <SelectContent>
                                <SelectItem value="all">
                                    全部分组 ({wallets.length}个钱包)
                                </SelectItem>
                                {walletGroups.map((group) => {
                                    const groupWallets = walletsByGroup[group.id] || []
                                    return (
                                        <SelectItem key={group.id} value={group.id}>
                                            {group.name} ({groupWallets.length}个钱包)
                                        </SelectItem>
                                    )
                                })}
                            </SelectContent>
                        </Select>
                    </div>

                    {/* 常用代币快速选择 */}
                    <div>
                        <div className="flex items-center justify-between mb-2">
                            <Label className="text-sm flex items-center gap-2">
                                <Star className="h-4 w-4" />
                                常用代币
                            </Label>
                            <Button
                                variant="outline"
                                size="sm"
                                onClick={() => setShowAddTokenDialog(true)}
                                className="flex items-center gap-1"
                            >
                                <Plus className="h-4 w-4" />
                                添加代币
                            </Button>
                        </div>
                        <div className="flex flex-wrap gap-2">
                            {/* Popular tokens */}
                            {POPULAR_TOKENS.map((token) => (
                                <Button
                                    key={token.address}
                                    variant="outline"
                                    size="sm"
                                    onClick={() => setTokenAddress(token.address)}
                                    className="flex items-center gap-1"
                                >
                                    <span className="font-medium">{token.symbol}</span>
                                    <span className="text-muted-foreground">({token.name})</span>
                                </Button>
                            ))}
                            
                            {/* Custom tokens */}
                            {customTokens.map((token) => (
                                <div key={token.address} className="relative group">
                                    <Button
                                        variant="outline"
                                        size="sm"
                                        onClick={() => setTokenAddress(token.address)}
                                        className="flex items-center gap-1 pr-8"
                                    >
                                        <span className="font-medium">{token.symbol}</span>
                                        <span className="text-muted-foreground">({token.name})</span>
                                    </Button>
                                    <button
                                        onClick={() => handleRemoveCustomToken(token.address)}
                                        className="absolute right-1 top-1/2 -translate-y-1/2 p-1 rounded opacity-0 group-hover:opacity-100 hover:bg-destructive/20 transition-opacity"
                                        title="移除自定义代币"
                                    >
                                        <span className="text-destructive text-xs">×</span>
                                    </button>
                                </div>
                            ))}
                        </div>
                    </div>

                    {/* 自定义代币地址输入 */}
                    <div className="flex gap-2">
                        <div className="flex-1">
                            <Label htmlFor="token-address" className="text-sm">
                                代币地址
                            </Label>
                            <Input
                                id="token-address"
                                placeholder="输入代币合约地址 或 选择常用代币..."
                                value={tokenAddress}
                                onChange={(e) => setTokenAddress(e.target.value)}
                                onKeyPress={handleKeyPress}
                                className="mt-1"
                            />
                        </div>
                        <div className="flex items-end">
                            <Button 
                                onClick={queryTokenBalances}
                                disabled={isLoading || !tokenAddress.trim()}
                                className="flex items-center gap-2"
                            >
                                {isLoading ? (
                                    <RefreshCw className="h-4 w-4 animate-spin" />
                                ) : (
                                    <Search className="h-4 w-4" />
                                )}
                                查询余额
                            </Button>
                        </div>
                    </div>
                </div>

                {/* 查询结果摘要 */}
                {tokenBalances.length > 0 && (
                    <div className="bg-muted/50 p-4 rounded-lg space-y-2">
                        <div className="flex items-center gap-4 text-sm flex-wrap">
                            <div className="flex items-center gap-2">
                                <span className="text-muted-foreground">查询代币:</span>
                                <span className="font-medium">{getTokenInfo(lastSearchedToken)}</span>
                            </div>
                            <div className="flex items-center gap-2">
                                <span className="text-muted-foreground">钱包分组:</span>
                                <span className="font-medium text-purple-600">{getSelectedGroupName()}</span>
                            </div>
                            <div className="flex items-center gap-2">
                                <span className="text-muted-foreground">查询网络:</span>
                                <span className="font-medium text-blue-600">{currentNetworkName}</span>
                            </div>
                        </div>
                        <div className="flex gap-6 text-sm">
                            <div>
                                <span className="text-muted-foreground">有余额钱包:</span>
                                <span className="ml-1 font-medium text-green-600">{walletsWithBalance}</span>
                                <span className="text-muted-foreground">/{tokenBalances.length}</span>
                            </div>
                            <div>
                                <span className="text-muted-foreground">总余额:</span>
                                <span className="ml-1 font-medium text-blue-600">{formatBalance(totalBalance)}</span>
                            </div>
                        </div>
                    </div>
                )}

                {/* 余额表格 */}
                {tokenBalances.length > 0 && (
                    <div className="rounded-md border">
                        <Table>
                            <TableHeader>
                                <TableRow>
                                    <TableHead className="w-[120px]">钱包ID</TableHead>
                                    <TableHead className="w-[150px]">名称</TableHead>
                                    <TableHead>地址</TableHead>
                                    <TableHead className="w-[150px] text-right">代币余额</TableHead>
                                    <TableHead className="w-[80px]">状态</TableHead>
                                </TableRow>
                            </TableHeader>
                            <TableBody>
                                {tokenBalances.map((tokenBalance) => (
                                    <TableRow key={tokenBalance.walletId}>
                                        <TableCell className="font-medium">
                                            {tokenBalance.walletId.substring(0, 8)}
                                        </TableCell>
                                        <TableCell>{tokenBalance.walletName}</TableCell>
                                        <TableCell className="flex items-center gap-2">
                                            {formatAddress(tokenBalance.walletAddress)}
                                            <Button
                                                size="icon"
                                                variant="ghost"
                                                className="h-6 w-6"
                                                onClick={() => copyAddress(tokenBalance.walletAddress)}
                                            >
                                                <Copy className="h-3.5 w-3.5" />
                                            </Button>
                                        </TableCell>
                                        <TableCell className="text-right">
                                            {tokenBalance.loading ? (
                                                <div className="flex justify-end">
                                                    <RefreshCw className="h-4 w-4 animate-spin" />
                                                </div>
                                            ) : (
                                                <span className={tokenBalance.balance > 0 ? 'font-medium text-green-600' : 'text-muted-foreground'}>
                                                    {formatBalance(tokenBalance.balance)}
                                                </span>
                                            )}
                                        </TableCell>
                                        <TableCell>
                                            {tokenBalance.loading ? (
                                                <span className="text-muted-foreground">查询中...</span>
                                            ) : tokenBalance.error ? (
                                                <span className="text-red-500">失败</span>
                                            ) : tokenBalance.balance > 0 ? (
                                                <span className="text-green-500">有余额</span>
                                            ) : (
                                                <span className="text-muted-foreground">无</span>
                                            )}
                                        </TableCell>
                                    </TableRow>
                                ))}
                            </TableBody>
                        </Table>
                    </div>
                )}

                {/* 无钱包提示 */}
                {getSelectedWallets().length === 0 && (
                    <div className="text-center py-8 text-muted-foreground">
                        {selectedGroupId === 'all' 
                            ? '暂无钱包数据，请先添加钱包'
                            : `所选分组 "${getSelectedGroupName()}" 中暂无钱包`
                        }
                    </div>
                )}
            </CardContent>
            
            {/* Add Custom Token Dialog */}
            <AddCustomTokenDialog
                open={showAddTokenDialog}
                onOpenChange={setShowAddTokenDialog}
                onAddToken={handleAddCustomToken}
                existingTokens={allTokens}
            />
        </Card>
    )
} 
