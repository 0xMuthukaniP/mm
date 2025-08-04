import { Button } from '@/components/ui/button'
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue
} from '@/components/ui/select'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@/components/ui/collapsible'
import { cn } from '@/lib/utils'
import { RefreshCw, ChevronDown, Settings2 } from 'lucide-react'
import { useState } from 'react'
import { TradingRow as TradingRowType, WalletOption, AmountInputMode } from '../types'
import { AmountButtons } from './amount-buttons'
import { AdvancedAmountSelector } from './advanced-amount-selector'
import { StatusIndicator } from './status-indicator'
import { WalletSelectItem } from './wallet-select-item'
import { WalletSelectValue } from './wallet-select-value'

interface TradingRowProps {
    row: TradingRowType
    availableWallets: WalletOption[]
    tokenAddress: string
    onUpdateRow: (rowId: number, updates: Partial<TradingRowType>) => void
    onAmountClick: (rowId: number, amount: string, mode: 'buy' | 'sell') => void
    onSwitchMode: (rowId: number, mode: 'buy' | 'sell') => void
    onSwitchAmountInputMode: (rowId: number, inputMode: AmountInputMode) => void
    onExecuteAction: (rowId: number) => void
    onResetStatus: (rowId: number) => void
    isRealtime?: boolean
}

export function TradingRow({
    row,
    availableWallets,
    tokenAddress,
    onUpdateRow,
    onAmountClick,
    onSwitchMode,
    onSwitchAmountInputMode,
    onExecuteAction,
    onResetStatus,
    isRealtime
}: TradingRowProps) {
    const [isAdvancedMode, setIsAdvancedMode] = useState(false)
    
    return (
        <Collapsible open={isAdvancedMode} onOpenChange={setIsAdvancedMode}>
            <div className="border-b last:border-b-0 p-3">
                <div className="grid grid-cols-12 gap-1 items-center text-xs">
                    {/* Wallet Selection */}
                    <div className="col-span-2">
                        <Select
                            value={row.walletId}
                            onValueChange={(value) => onUpdateRow(row.id, { walletId: value })}
                        >
                            <SelectTrigger className="h-7 text-xs">
                                <SelectValue placeholder="钱包">
                                    {row.walletId && (
                                        <WalletSelectValue 
                                            wallet={availableWallets.find(w => w.id === row.walletId)} 
                                            tokenAddress={tokenAddress} 
                                        />
                                    )}
                                </SelectValue>
                            </SelectTrigger>
                            <SelectContent>
                                {availableWallets.map((wallet) => (
                                    <SelectItem key={wallet.id} value={wallet.id}>
                                        <WalletSelectItem wallet={wallet} tokenAddress={tokenAddress} />
                                    </SelectItem>
                                ))}
                            </SelectContent>
                        </Select>
                    </div>

                    {/* Amount Display */}
                    <div className="col-span-1 text-center text-xs font-medium truncate">
                        {row.amount}
                    </div>

                    {/* Slippage */}
                    <div className="col-span-1 text-center text-xs">
                        {(row.slippage / 100).toFixed(2)}%
                    </div>

                    {/* Amount Buttons or Advanced Toggle */}
                    {!isAdvancedMode ? (
                        <div className="col-span-3">
                            <AmountButtons row={row} onAmountClick={onAmountClick} />
                        </div>
                    ) : (
                        <div className="col-span-3"></div>
                    )}

                    {/* Advanced Mode Toggle */}
                    <div className="col-span-1">
                        <CollapsibleTrigger asChild>
                            <Button
                                size="sm"
                                variant="ghost"
                                className="h-6 px-1 text-xs w-full"
                            >
                                <Settings2 className="h-3 w-3" />
                                <ChevronDown className={cn(
                                    "h-3 w-3 transition-transform",
                                    isAdvancedMode && "rotate-180"
                                )} />
                            </Button>
                        </CollapsibleTrigger>
                    </div>

                    {/* Action Buttons */}
                    <div className="col-span-2 flex gap-1">
                        <Button
                            size="sm"
                            variant={row.mode === 'buy' ? 'default' : 'outline'}
                            className={cn(
                                "h-6 px-2 text-xs flex-1",
                                row.mode === 'buy' && "bg-green-600 hover:bg-green-700"
                            )}
                            onClick={() => onSwitchMode(row.id, 'buy')}
                        >
                            买入
                        </Button>
                        <Button
                            size="sm"
                            variant={row.mode === 'sell' ? 'destructive' : 'outline'}
                            className="h-6 px-2 text-xs flex-1"
                            onClick={() => onSwitchMode(row.id, 'sell')}
                        >
                            卖出
                        </Button>
                    </div>

                    {/* Execute Button */}
                    <div className="col-span-1">
                        <Button
                            size="sm"
                            variant="secondary"
                            className="h-6 px-2 text-xs w-full"
                            onClick={() => onExecuteAction(row.id)}
                            disabled={row.isProcessing}
                        >
                            {row.isProcessing ? (
                                <RefreshCw className="h-3 w-3 animate-spin" />
                            ) : (
                                '执行'
                            )}
                        </Button>
                    </div>

                    {/* Status Indicator */}
                    <div className="col-span-1 flex justify-center">
                        <StatusIndicator row={row} onReset={onResetStatus} isRealtime={isRealtime} />
                    </div>
                </div>

                {/* Advanced Amount Selector - Collapsible */}
                <CollapsibleContent className="mt-3">
                    <div className="bg-muted/30 rounded-lg p-3">
                        <AdvancedAmountSelector
                            row={row}
                            onAmountClick={onAmountClick}
                            onSwitchAmountInputMode={onSwitchAmountInputMode}
                            onUpdateRow={onUpdateRow}
                        />
                    </div>
                </CollapsibleContent>

                {/* Error Message Display */}
                {row.status === 'error' && row.errorMessage && (
                    <div className="mt-2 text-xs text-red-600 bg-red-50 p-2 rounded">
                        错误: {row.errorMessage}
                    </div>
                )}

                {/* Success Message Display */}
                {row.status === 'success' && row.taskId && (
                    <div className="mt-2 text-xs text-green-600 bg-green-50 p-2 rounded">
                        任务已创建: {row.taskId}
                    </div>
                )}
            </div>
        </Collapsible>
    )
} 
