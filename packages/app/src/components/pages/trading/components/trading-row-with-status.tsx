import { useTaskStatus } from '@/hooks/useTaskStatus'
import { useEffect } from 'react'
import { TradingRow as TradingRowType, WalletOption, AmountInputMode } from '../types'
import { TradingRow } from './trading-row'

interface TradingRowWithStatusProps {
    row: TradingRowType
    availableWallets: WalletOption[]
    groupTokenAddress: string
    onUpdateRow: (rowId: number, updates: Partial<TradingRowType>) => void
    onAmountClick: (rowId: number, amount: string, mode: 'buy' | 'sell') => void
    onSwitchMode: (rowId: number, mode: 'buy' | 'sell') => void
    onSwitchAmountInputMode: (rowId: number, inputMode: AmountInputMode) => void
    onExecuteAction: (rowId: number) => void
    onResetStatus: (rowId: number) => void
}

export function TradingRowWithStatus({
    row,
    availableWallets,
    groupTokenAddress,
    onUpdateRow,
    onAmountClick,
    onSwitchMode,
    onSwitchAmountInputMode,
    onExecuteAction,
    onResetStatus
}: TradingRowWithStatusProps) {
    // Parse task ID from string to number
    const taskId = row.taskId ? parseInt(row.taskId, 10) : undefined

    // Subscribe to task status updates
    const { status: taskStatus, isRealtime } = useTaskStatus({ taskId })

    // Update the row with task status when it changes
    useEffect(() => {
        if (taskStatus && taskStatus !== row.taskStatus) {
            onUpdateRow(row.id, { taskStatus })
        }
    }, [taskStatus, row.taskStatus, row.id, onUpdateRow])

    return (
        <TradingRow
            row={row}
            availableWallets={availableWallets}
            tokenAddress={groupTokenAddress}
            onUpdateRow={onUpdateRow}
            onAmountClick={onAmountClick}
            onSwitchMode={onSwitchMode}
            onSwitchAmountInputMode={onSwitchAmountInputMode}
            onExecuteAction={onExecuteAction}
            onResetStatus={onResetStatus}
            isRealtime={isRealtime}
        />
    )
} 
