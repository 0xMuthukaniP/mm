'use client'

import { useWalletData } from '@/hooks/use-wallet-data'
import * as React from 'react'
import { TradingGroup } from './components/trading-group'
import { SniperConfig } from './components/sniper-config'
import { MarketMakerConfig } from './components/market-maker-config'
import { useTradingState } from './hooks/use-trading-state'
import { WalletOption } from './types'
import { Button } from '@/components/ui/button'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { Plus, Target, TrendingUp, BarChart3 } from 'lucide-react'

export function TradingView() {
  const { wallets, loading } = useWalletData()
  const {
    tradingGroups,
    addTradingGroup,
    removeTradingGroup,
    addRowToGroup,
    removeRowFromGroup,
    toggleRowSelection,
    selectAllRowsInGroup,
    updateRandomDistribution,
    applyRandomDistribution,
    executeSelectedRows,
    updateGroupTokenAddress,
    updateGroupSwapMode,
    updateRow,
    handleAmountClick,
    switchMode,
    switchAmountInputMode,
    executeAction,
    resetRowStatus
  } = useTradingState()

  // Get available wallets for selection
  const availableWallets: WalletOption[] = React.useMemo(() => {
    const allWallets = Object.values(wallets).flat()
    return allWallets.map(wallet => ({
      id: wallet.id,
      address: wallet.address,
      name: wallet.name || `钱包-${wallet.address.slice(0, 8)}`,
      balance: wallet.balance || '0.00',
      tokens: wallet.tokens?.map(token => ({
        mint: token.symbol, // This is already shortened in use-wallet-data
        balance: token.balance
      }))
    }))
  }, [wallets])

  // Handle execute action with wallet data
  const handleExecuteAction = React.useCallback(
    (rowId: number) => {
      executeAction(rowId, availableWallets)
    },
    [executeAction, availableWallets]
  )

  // Handle batch execute with wallet data
  const handleExecuteSelectedRows = React.useCallback(
    (groupId: number) => {
      executeSelectedRows(groupId, availableWallets)
    },
    [executeSelectedRows, availableWallets]
  )

  if (loading) {
    return (
      <div className='container px-6 space-y-6 h-[calc(100vh-64px)] max-w-screen'>
        <div className='h-full flex items-center justify-center'>
          <div className='text-center'>
            <div className='animate-spin rounded-full h-8 w-8 border-b-2 border-primary mx-auto mb-2'></div>
            <p className='text-sm text-muted-foreground'>加载钱包数据中...</p>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className='container px-6 space-y-6 h-[calc(100vh-64px)] max-w-screen'>
      <Tabs defaultValue='trading' className='h-full'>
        <TabsList className='grid w-full max-w-[600px] grid-cols-3'>
          <TabsTrigger value='trading' className='flex items-center gap-2'>
            <TrendingUp className='w-4 h-4' />
            批量交易
          </TabsTrigger>
          <TabsTrigger value='sniper' className='flex items-center gap-2'>
            <Target className='w-4 h-4' />
            狙击配置
          </TabsTrigger>
          <TabsTrigger value='market-maker' className='flex items-center gap-2'>
            <BarChart3 className='w-4 h-4' />
            自动做市
          </TabsTrigger>
        </TabsList>

        <TabsContent value='trading' className='h-[calc(100%-48px)]'>
          <div className='h-full'>
            <div className='border-b p-4 flex justify-between items-center'>
              <div>
                <h3 className='font-semibold'>交易控制面板</h3>
                <p className='text-sm text-muted-foreground'>批量交易操作</p>
              </div>
              <Button onClick={addTradingGroup} className='flex items-center gap-2'>
                <Plus className='w-4 h-4' />
                新增交易组
              </Button>
            </div>

            <div className='flex-1 overflow-auto p-4'>
              <div className='grid grid-cols-1 xl:grid-cols-2 gap-4'>
                {tradingGroups.map(group => (
                  <TradingGroup
                    key={group.id}
                    group={group}
                    availableWallets={availableWallets}
                    onRemoveGroup={removeTradingGroup}
                    onAddRow={addRowToGroup}
                onRemoveRow={removeRowFromGroup}
                onToggleRowSelection={toggleRowSelection}
                onSelectAllRows={selectAllRowsInGroup}
                onUpdateRandomDistribution={updateRandomDistribution}
                onApplyRandomDistribution={applyRandomDistribution}
                onExecuteSelectedRows={handleExecuteSelectedRows}
                onUpdateGroupTokenAddress={updateGroupTokenAddress}
                onUpdateGroupSwapMode={updateGroupSwapMode}
                onUpdateRow={updateRow}
                onAmountClick={handleAmountClick}
                onSwitchMode={switchMode}
                onSwitchAmountInputMode={switchAmountInputMode}
                onExecuteAction={handleExecuteAction}
                onResetStatus={resetRowStatus}
              />
            ))}
          </div>
        </div>
      </div>
    </TabsContent>

    <TabsContent value='sniper' className='h-[calc(100%-48px)]'>
      <div className='h-full overflow-auto p-4'>
        <div className='max-w-4xl mx-auto'>
          <SniperConfig />
        </div>
      </div>
    </TabsContent>

    <TabsContent value='market-maker' className='h-[calc(100%-48px)]'>
      <div className='h-full overflow-auto p-4'>
        <div className='max-w-4xl mx-auto'>
          <MarketMakerConfig />
        </div>
      </div>
    </TabsContent>
  </Tabs>
  </div>
  )
}
