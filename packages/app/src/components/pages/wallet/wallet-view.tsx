'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { useWalletData, Wallet as WalletType } from '@/hooks/use-wallet-data'
import { RefreshCw, Search, Tag, Wallet, Coins, Network, Download } from 'lucide-react'
import * as React from 'react'
import { toast } from 'sonner'
import { useNetworkName } from '@/components/providers/network-provider'
import { Badge } from '@/components/ui/badge'
import { CreateWalletDialog } from './ui/create-wallet-dialog'
import { ImportWalletDialog } from './ui/import-wallet-dialog'
import { BatchImportWalletDialog } from './ui/batch-import-wallet-dialog'
import { TokenBalanceViewer } from './ui/token-balance-viewer'
import { WalletGroupView } from './ui/wallet-group-view'
import { WalletList } from './ui/wallet-list'
import { ExportWalletDialog } from './ui/export-wallet-dialog'

export function WalletView() {
  const {
    walletGroups,
    wallets,
    loading,
    error,
    refreshWalletGroups,
    refreshWalletsByGroup,
    refreshBalances,
    createWallet,
    createWalletGroup,
    updateWalletGroup,
    deleteWalletGroup,
    deleteWallet,
    importWallet,
    batchImportWallets,
    moveWalletsToGroup
  } = useWalletData()

  const [searchTerm, setSearchTerm] = React.useState('')
  const [selectedGroupId, setSelectedGroupId] = React.useState<string | 'all'>('all')
  const [selectedWallets, setSelectedWallets] = React.useState<string[]>([])
  const [isRefreshing, setIsRefreshing] = React.useState(false)
  const [isExportDialogOpen, setIsExportDialogOpen] = React.useState(false)
  const currentNetworkName = useNetworkName()
  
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

  // Handle batch wallet creation
  const handleCreateWallets = async (name: string, groupId: string, count: number) => {
    try {
      const walletPromises = []
      for (let i = 0; i < count; i++) {
        const walletName = count > 1 ? `${name}${i + 1}` : name
        walletPromises.push(createWallet(walletName, groupId))
      }

      await Promise.all(walletPromises)
      setSelectedGroupId(groupId)

      toast.success(`成功创建 ${count} 个钱包`, {
        description: '钱包创建成功并已加密保存'
      })
    } catch (err: any) {
      toast.error('批量创建钱包失败', {
        description: err.message
      })
    }
  }

  // Handle wallet import
  const handleImportWallet = async (name: string, privateKey: string, groupId: string): Promise<string | null> => {
    try {
      const result = await importWallet(name, privateKey, groupId)
      setSelectedGroupId(groupId)
      return result
    } catch (err: any) {
      // Error is handled in the hook
      console.error('Error importing wallet:', err)
      return null
    }
  }

  const handleDeleteWallet = async (walletId: string) => {
    const groupId = getGroupIdForWallet(walletId)
    if (groupId) {
      await deleteWallet(walletId, groupId)
    }
  }

  // New handler for updating a wallet group
  const handleUpdateWalletGroup = async (groupId: string, name: string) => {
    return await updateWalletGroup(groupId, name)
  }

  // New handler for deleting a wallet group and moving its wallets to another group
  const handleDeleteWalletGroup = async (groupId: string, targetGroupId: string) => {
    return await deleteWalletGroup(groupId, targetGroupId)
  }

  // New handler for moving wallets between groups
  const handleMoveWallets = async (walletIds: string[], targetGroupId: string) => {
    const result = await moveWalletsToGroup(walletIds, targetGroupId)
    if (result) {
      setSelectedWallets([]) // Clear selection after successful move
    }
    return result
  }

  const getGroupIdForWallet = (walletId: string): string | null => {
    for (const [groupId, groupWallets] of Object.entries(wallets)) {
      const wallet = groupWallets.find(w => w.id === walletId)
      if (wallet) {
        return groupId
      }
    }
    return null
  }

  const handleSelectAll = (checked: boolean) => {
    if (checked) {
      const allWalletIds = getFilteredWallets().map(w => w.id)
      setSelectedWallets(allWalletIds)
    } else {
      setSelectedWallets([])
    }
  }

  const handleSelectWallet = (walletId: string, checked: boolean) => {
    if (checked) {
      setSelectedWallets(prev => [...prev, walletId])
    } else {
      setSelectedWallets(prev => prev.filter(id => id !== walletId))
    }
  }

  // Get filtered wallets based on search and selected group
  const getFilteredWallets = () => {
    let filteredWallets: WalletType[] = []

    // Get wallets from selected group or all groups
    if (selectedGroupId === 'all') {
      // Flatten all wallets from all groups
      filteredWallets = Object.values(wallets).flat()
    } else if (wallets[selectedGroupId]) {
      filteredWallets = wallets[selectedGroupId]
    }

    // Apply search filter
    if (searchTerm) {
      const lowerSearchTerm = searchTerm.toLowerCase()
      filteredWallets = filteredWallets.filter(wallet => {
        return (
          wallet.id.toLowerCase().includes(lowerSearchTerm) ||
          (wallet.name && wallet.name.toLowerCase().includes(lowerSearchTerm)) ||
          wallet.address.toLowerCase().includes(lowerSearchTerm)
        )
      })
    }

    return filteredWallets
  }

  // Calculate totals for filtered wallets
  const filteredWallets = getFilteredWallets()
  const totalSol = filteredWallets
    .reduce((sum, wallet) => sum + parseFloat(wallet.balance || '0'), 0)
    .toFixed(2)

  // Handle balance refresh
  const handleRefreshBalances = async () => {
    setIsRefreshing(true)
    try {
      await refreshBalances()
      toast.success('余额更新成功', {
        description: '已成功更新所有钱包余额'
      })
    } catch (err) {
      // Error is already handled in the hook
    } finally {
      setIsRefreshing(false)
    }
  }

  return (
    <div className='container px-6 space-y-6'>
      <Tabs defaultValue='wallets'>
        <TabsList className='grid w-full grid-cols-3'>
          <TabsTrigger value='wallets' className='flex items-center gap-2'>
            <Wallet className='h-4 w-4' />
            <span>钱包列表</span>
          </TabsTrigger>
          <TabsTrigger value='groups' className='flex items-center gap-2'>
            <Tag className='h-4 w-4' />
            <span>分组和标签</span>
          </TabsTrigger>
          <TabsTrigger value='tokens' className='flex items-center gap-2'>
            <Coins className='h-4 w-4' />
            <span>代币余额</span>
          </TabsTrigger>
        </TabsList>

        {/* 钱包列表 Tab */}
        <TabsContent value='wallets' className='space-y-6 pt-4'>
          <Card>
            <CardHeader className='pb-3'>
              <div className='flex flex-col md:flex-row justify-between items-start md:items-center gap-4'>
                <div>
                  <div className='flex items-center gap-2'>
                    <CardTitle>钱包信息</CardTitle>
                    <Badge 
                      variant={getNetworkBadgeVariant(currentNetworkName)}
                      className='text-xs px-2 py-1 h-6'
                    >
                      <Network className='h-3 w-3 mr-1' />
                      {currentNetworkName}
                    </Badge>
                  </div>
                  <CardDescription>所有注册钱包的详细信息和余额 (当前网络: {currentNetworkName})</CardDescription>
                </div>
                <div className='flex gap-2'>
                  <CreateWalletDialog
                    walletGroups={walletGroups}
                    onCreateWallet={handleCreateWallets}
                    onCreateWalletGroup={createWalletGroup}
                  />
                  <ImportWalletDialog
                    walletGroups={walletGroups}
                    onImportWallet={handleImportWallet}
                    onCreateWalletGroup={createWalletGroup}
                  />
                  <BatchImportWalletDialog
                    walletGroups={walletGroups}
                    onImportWallet={handleImportWallet}
                    onBatchImportWallets={batchImportWallets}
                    onCreateWalletGroup={createWalletGroup}
                  />
                  <Button
                    size="sm"
                    variant="outline"
                    onClick={() => setIsExportDialogOpen(true)}
                    className="flex items-center gap-1"
                  >
                    <Download className="h-4 w-4" />
                    导出
                  </Button>
                </div>
              </div>
            </CardHeader>
            <CardContent>
              <div className='flex flex-col space-y-4'>
                <div className='flex flex-col md:flex-row justify-between gap-4'>
                  <div className='flex gap-2 items-center'>
                    <div className='relative'>
                      <Search className='absolute left-2 top-2.5 h-4 w-4 text-muted-foreground' />
                      <Input
                        placeholder='搜索钱包...'
                        className='pl-8 w-[250px] h-9'
                        value={searchTerm}
                        onChange={(e) => setSearchTerm(e.target.value)}
                      />
                    </div>
                    <Select
                      value={selectedGroupId}
                      onValueChange={(value) => setSelectedGroupId(value as string)}
                    >
                      <SelectTrigger className='w-[180px] h-9'>
                        <SelectValue placeholder='选择分组' />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value='all'>全部分组</SelectItem>
                        {walletGroups.map((group) => (
                          <SelectItem key={group.id} value={group.id}>
                            {group.name}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                    <Button
                      variant="outline"
                      size="sm"
                      onClick={handleRefreshBalances}
                      disabled={isRefreshing || loading}
                      className="flex items-center gap-1 h-9"
                    >
                      <RefreshCw className={`h-4 w-4 ${isRefreshing ? 'animate-spin' : ''}`} />
                      <span>更新余额</span>
                    </Button>
                  </div>
                  <div className='flex gap-4 text-sm'>
                    <div>
                      <span className='text-muted-foreground'>所选钱包:</span>
                      <span className='ml-1 font-medium'>{selectedWallets.length}</span>
                    </div>
                    <div>
                      <span className='text-muted-foreground'>总余额:</span>
                      <span className='ml-1 font-medium'>{totalSol} SOL</span>
                      <span className='text-xs text-muted-foreground ml-1'>({currentNetworkName})</span>
                    </div>
                  </div>
                </div>

                {loading ? (
                  <div className='py-8 text-center text-muted-foreground'>
                    加载钱包数据中...
                  </div>
                ) : error ? (
                  <div className='py-8 text-center text-destructive'>
                    加载钱包数据失败: {error}
                  </div>
                ) : (
                  <WalletList
                    wallets={filteredWallets}
                    selectedWallets={selectedWallets}
                    walletGroups={walletGroups}
                    onSelectWallet={handleSelectWallet}
                    onSelectAll={handleSelectAll}
                    onDelete={handleDeleteWallet}
                    onMoveWallets={handleMoveWallets}
                    isBalanceRefreshing={isRefreshing}
                  />
                )}
              </div>
            </CardContent>
          </Card>
        </TabsContent>

        {/* 分组和标签 Tab */}
        <TabsContent value='groups' className='pt-4'>
          {loading ? (
            <div className='py-8 text-center text-muted-foreground'>
              加载分组数据中...
            </div>
          ) : error ? (
            <div className='py-8 text-center text-destructive'>
              加载分组数据失败: {error}
            </div>
          ) : (
            <WalletGroupView
              walletGroups={walletGroups}
              wallets={wallets}
              onCreateGroup={createWalletGroup}
              onUpdateGroup={handleUpdateWalletGroup}
              onDeleteGroup={handleDeleteWalletGroup}
              onMoveWallets={handleMoveWallets}
            />
          )}
        </TabsContent>

        {/* 代币余额 Tab */}
        <TabsContent value='tokens' className='pt-4'>
          {loading ? (
            <div className='py-8 text-center text-muted-foreground'>
              加载钱包数据中...
            </div>
          ) : error ? (
            <div className='py-8 text-center text-destructive'>
              加载钱包数据失败: {error}
            </div>
          ) : (
            <TokenBalanceViewer 
              wallets={Object.values(wallets).flat()}
              walletGroups={walletGroups}
              walletsByGroup={wallets}
            />
          )}
        </TabsContent>
      </Tabs>

      {/* Export Dialog - Available globally */}
      <ExportWalletDialog
        open={isExportDialogOpen}
        onOpenChange={setIsExportDialogOpen}
        selectedWallets={filteredWallets.filter(w => selectedWallets.includes(w.id))}
        allWallets={Object.values(wallets).flat()}
        walletGroups={walletGroups}
      />
    </div>
  )
}
