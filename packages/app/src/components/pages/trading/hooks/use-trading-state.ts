import { useCallback, useState } from 'react'
import { toast } from 'sonner'
import { TradingApiResponse, TradingGroup, TradingParams, TradingRow, WalletOption, AmountInputMode, RandomDistributionConfig } from '../types'

let nextGroupId = 2 // Start from 2 since we initialize with group 1
let nextRowId = 3 // Start from 3 since we initialize with 2 rows

export function useTradingState() {
  // Initialize trading groups with only 1 group, each with 2 rows initially
  const [tradingGroups, setTradingGroups] = useState<TradingGroup[]>(() => {
    const groups: TradingGroup[] = []
    const groupId = 1
    const rows: TradingRow[] = []
    
    // Create 2 initial rows (1 percentage + 1 quantity)
    for (let rowId = 1; rowId <= 2; rowId++) {
      rows.push({
        id: rowId,
        groupId,
        walletId: '',
        tokenAddress: '',
        amount: rowId === 2 ? '买卖金额' : '100%',
        slippage: 100, // 1.00%
        mode: rowId === 2 ? 'buy' : 'sell',
        amountInputMode: rowId === 2 ? 'quantity' : 'percentage',
        customAmount: '',
        isProcessing: false,
        status: 'idle',
        isSelected: false
      })
    }
    
    groups.push({
      id: groupId,
      name: `组${groupId}`,
      tokenAddress: '',
      swapMode: 'pump',
      rows,
      randomDistribution: {
        mode: 'fixed_total',
        totalAmount: 10,
        rangePercentage: 20
      }
    })
    
    return groups
  })

  // Update row configuration
  const updateRow = useCallback((rowId: number, updates: Partial<TradingRow>) => {
    setTradingGroups(prev =>
      prev.map(group => ({
        ...group,
        rows: group.rows.map(row => (row.id === rowId ? { ...row, ...updates } : row))
      }))
    )
  }, [])

  // Add new trading group
  const addTradingGroup = useCallback(() => {
    const newGroupId = nextGroupId++
    const newRows: TradingRow[] = []
    
    // Create 2 initial rows for new group
    for (let i = 1; i <= 2; i++) {
      const newRowId = nextRowId++
      newRows.push({
        id: newRowId,
        groupId: newGroupId,
        walletId: '',
        tokenAddress: '',
        amount: i === 2 ? '买卖金额' : '100%',
        slippage: 100,
        mode: i === 2 ? 'buy' : 'sell',
        amountInputMode: i === 2 ? 'quantity' : 'percentage',
        customAmount: '',
        isProcessing: false,
        status: 'idle',
        isSelected: false
      })
    }
    
    const newGroup: TradingGroup = {
      id: newGroupId,
      name: `组${newGroupId}`,
      tokenAddress: '',
      swapMode: 'pump',
      rows: newRows,
      randomDistribution: {
        mode: 'fixed_total',
        totalAmount: 10,
        rangePercentage: 20
      }
    }
    
    setTradingGroups(prev => [...prev, newGroup])
    toast.success(`已添加新的交易组：${newGroup.name}`)
  }, [])

  // Remove trading group
  const removeTradingGroup = useCallback((groupId: number) => {
    if (tradingGroups.length <= 1) {
      toast.error('至少需要保留一个交易组')
      return
    }
    
    setTradingGroups(prev => prev.filter(group => group.id !== groupId))
    toast.success(`已删除交易组`)
  }, [tradingGroups.length])

  // Add new row to a group
  const addRowToGroup = useCallback((groupId: number, amountInputMode: AmountInputMode = 'percentage') => {
    const newRowId = nextRowId++
    const newRow: TradingRow = {
      id: newRowId,
      groupId,
      walletId: '',
      tokenAddress: '',
      amount: amountInputMode === 'percentage' ? '100%' : '1 sol',
      slippage: 100,
      mode: amountInputMode === 'percentage' ? 'sell' : 'buy',
      amountInputMode,
      customAmount: '',
      isProcessing: false,
      status: 'idle',
      isSelected: false
    }
    
    setTradingGroups(prev =>
      prev.map(group =>
        group.id === groupId
          ? { ...group, rows: [...group.rows, newRow] }
          : group
      )
    )
    
    toast.success(`已添加新的执行行`)
  }, [])

  // Remove row from group
  const removeRowFromGroup = useCallback((rowId: number) => {
    const group = tradingGroups.find(g => g.rows.some(r => r.id === rowId))
    if (!group) return
    
    if (group.rows.length <= 1) {
      toast.error('每个交易组至少需要保留一个执行行')
      return
    }
    
    setTradingGroups(prev =>
      prev.map(g =>
        g.id === group.id
          ? { ...g, rows: g.rows.filter(row => row.id !== rowId) }
          : g
      )
    )
    
    toast.success(`已删除执行行`)
  }, [tradingGroups])

  // Toggle row selection
  const toggleRowSelection = useCallback((rowId: number) => {
    updateRow(rowId, { isSelected: !tradingGroups.flatMap(g => g.rows).find(r => r.id === rowId)?.isSelected })
  }, [tradingGroups, updateRow])

  // Select all rows in a group
  const selectAllRowsInGroup = useCallback((groupId: number, selected: boolean) => {
    setTradingGroups(prev =>
      prev.map(group =>
        group.id === groupId
          ? { ...group, rows: group.rows.map(row => ({ ...row, isSelected: selected })) }
          : group
      )
    )
  }, [])

  // Update random distribution config
  const updateRandomDistribution = useCallback((groupId: number, config: RandomDistributionConfig) => {
    setTradingGroups(prev =>
      prev.map(group =>
        group.id === groupId
          ? { ...group, randomDistribution: config }
          : group
      )
    )
  }, [])

  // Apply random distribution to selected rows
  const applyRandomDistribution = useCallback((groupId: number) => {
    const group = tradingGroups.find(g => g.id === groupId)
    if (!group || !group.randomDistribution) return

    const selectedRows = group.rows.filter(row => row.isSelected && row.amountInputMode === 'quantity')
    if (selectedRows.length === 0) {
      toast.error('请选择至少一个固定数量模式的执行行')
      return
    }

    const { mode, totalAmount, baseAmount, rangePercentage } = group.randomDistribution

    if (mode === 'fixed_total' && totalAmount) {
      // Fixed total mode: distribute total amount randomly among selected rows
      const amounts: number[] = []
      let remaining = totalAmount
      
      for (let i = 0; i < selectedRows.length - 1; i++) {
        const maxAmount = remaining - (selectedRows.length - i - 1) * 0.1 // Leave at least 0.1 for each remaining row
        const amount = Math.random() * Math.max(0.1, maxAmount)
        amounts.push(Math.round(amount * 1000) / 1000) // Round to 3 decimal places
        remaining -= amounts[i]
      }
      amounts.push(Math.max(0.1, remaining)) // Add remaining to last row
      
      selectedRows.forEach((row, index) => {
        updateRow(row.id, { amount: `${amounts[index]} sol` })
      })
      
      toast.success(`已随机分配总计 ${totalAmount} SOL 给 ${selectedRows.length} 个执行行`)
    } else if (mode === 'fixed_range' && baseAmount && rangePercentage) {
      // Fixed range mode: each row gets base amount ± range percentage
      const range = baseAmount * (rangePercentage / 100)
      
      selectedRows.forEach(row => {
        const randomFactor = (Math.random() - 0.5) * 2 // Random between -1 and 1
        const amount = baseAmount + (randomFactor * range)
        const finalAmount = Math.max(0.1, Math.round(amount * 1000) / 1000) // Minimum 0.1 SOL
        updateRow(row.id, { amount: `${finalAmount} sol` })
      })
      
      toast.success(`已随机分配金额给 ${selectedRows.length} 个执行行（基准: ${baseAmount} SOL ±${rangePercentage}%）`)
    }
  }, [tradingGroups, updateRow])

  // Update group token address
  const updateGroupTokenAddress = useCallback((groupId: number, tokenAddress: string) => {
    setTradingGroups(prev =>
      prev.map(group => (group.id === groupId ? { ...group, tokenAddress } : group))
    )
  }, [])

  // Update group swap mode
  const updateGroupSwapMode = useCallback((groupId: number, swapMode: 'pump' | 'amm') => {
    setTradingGroups(prev =>
      prev.map(group => (group.id === groupId ? { ...group, swapMode } : group))
    )
  }, [])

  // Handle amount button clicks
  const handleAmountClick = useCallback(
    (rowId: number, amount: string, mode: 'buy' | 'sell') => {
      updateRow(rowId, { amount, mode })
    },
    [updateRow]
  )

  // Switch between buy/sell modes
  const switchMode = useCallback(
    (rowId: number, mode: 'buy' | 'sell') => {
      const newAmountInputMode = mode === 'buy' ? 'quantity' : 'percentage'
      const newAmount = mode === 'buy' ? '1 sol' : '100%'
      updateRow(rowId, { 
        mode, 
        amount: newAmount, 
        amountInputMode: newAmountInputMode,
        customAmount: '',
        status: 'idle' 
      })
    },
    [updateRow]
  )

  // Switch between percentage and quantity input modes
  const switchAmountInputMode = useCallback(
    (rowId: number, inputMode: 'percentage' | 'quantity') => {
      const row = tradingGroups.flatMap(g => g.rows).find(r => r.id === rowId)
      if (!row) return

      let newAmount: string
      if (inputMode === 'percentage') {
        newAmount = row.mode === 'sell' ? '100%' : '100%'
      } else {
        newAmount = row.mode === 'buy' ? '1 sol' : '1 sol'
      }

      updateRow(rowId, { 
        amountInputMode: inputMode, 
        amount: newAmount,
        customAmount: ''
      })
    },
    [updateRow, tradingGroups]
  )

  // Execute trading action
  const executeAction = useCallback(
    async (rowId: number, availableWallets: WalletOption[]) => {
      const row = tradingGroups.flatMap(g => g.rows).find(r => r.id === rowId)
      const group = tradingGroups.find(g => g.rows.some(r => r.id === rowId))

      if (!row || !group) return

      if (!row.walletId) {
        toast.error('请选择钱包')
        return
      }

      if (!group.tokenAddress) {
        toast.error('请输入代币地址')
        return
      }

      updateRow(rowId, { isProcessing: true, status: 'processing' })

      try {
        // Find the selected wallet
        const selectedWallet = availableWallets.find(w => w.id === row.walletId)
        if (!selectedWallet) {
          throw new Error('未找到选择的钱包')
        }

        // Prepare trading parameters
        const params: TradingParams = {
          wallet_address: selectedWallet.address,
          token_address: group.tokenAddress,
          amount: row.amount,
          slippage: row.slippage / 10000, // Convert basis points to decimal
          is_buy: row.mode === 'buy',
          swap_mode: group.swapMode
        }

        const swapModeText = group.swapMode === 'pump' ? 'Pump内盘' : 'AMM'
        toast.success(`${row.mode === 'buy' ? '买入' : '卖出'}交易已发送`, {
          description: `正在通过${swapModeText}执行 ${
            row.mode === 'buy' ? '买入' : '卖出'
          } 操作，请稍候...`,
          duration: 2000
        })

        // Determine API endpoint based on swap mode
        const apiEndpoint =
          group.swapMode === 'pump' ? '/api/trading/pump-swap' : '/api/trading/amm-swap'

        // Call the trading API
        const response = await fetch(apiEndpoint, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(params)
        })

        const result: TradingApiResponse = await response.json()

        if (!response.ok) {
          throw new Error(result.error || 'Trading API request failed')
        }

        updateRow(rowId, {
          isProcessing: false,
          status: 'success',
          taskId: result.task_id
        })

        toast.success(`${row.mode === 'buy' ? '买入' : '卖出'}任务已创建`, {
          description: `任务ID: ${result.task_id}，正在处理中...`,
          duration: 3000
        })
      } catch (error) {
        console.error('Trading error:', error)
        const errorMessage = error instanceof Error ? error.message : '未知错误'

        updateRow(rowId, {
          isProcessing: false,
          status: 'error',
          errorMessage
        })

        toast.error('交易失败', {
          description: errorMessage,
          duration: 3000
        })
      }
    },
    [tradingGroups, updateRow]
  )

  // Batch execute selected rows
  const executeSelectedRows = useCallback(
    async (groupId: number, availableWallets: WalletOption[]) => {
      const group = tradingGroups.find(g => g.id === groupId)
      if (!group) return

      const selectedRows = group.rows.filter(row => row.isSelected && !row.isProcessing)
      if (selectedRows.length === 0) {
        toast.error('请选择要执行的交易行')
        return
      }

      if (!group.tokenAddress) {
        toast.error('请输入代币地址')
        return
      }

      // Check if all selected rows have wallets
      const rowsWithoutWallet = selectedRows.filter(row => !row.walletId)
      if (rowsWithoutWallet.length > 0) {
        toast.error(`有 ${rowsWithoutWallet.length} 个执行行未选择钱包`)
        return
      }

      toast.success(`开始批量执行 ${selectedRows.length} 个交易`, {
        description: '正在并行处理多个交易...',
        duration: 3000
      })

      // Execute all selected rows in parallel
      const promises = selectedRows.map(row => executeAction(row.id, availableWallets))
      await Promise.allSettled(promises)

      toast.success(`批量执行完成`)
    },
    [tradingGroups, executeAction]
  )

  // Reset row status
  const resetRowStatus = useCallback(
    (rowId: number) => {
      updateRow(rowId, {
        status: 'idle',
        taskId: undefined,
        taskStatus: null,
        errorMessage: undefined
      })
    },
    [updateRow]
  )

  return {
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
  }
}
