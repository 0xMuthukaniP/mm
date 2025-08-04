import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Button } from '@/components/ui/button'
import { Checkbox } from '@/components/ui/checkbox'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue
} from '@/components/ui/select'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import {
  TradingGroup as TradingGroupType,
  TradingRow as TradingRowType,
  WalletOption,
  SwapMode,
  AmountInputMode,
  RandomDistributionConfig
} from '../types'
import { TradingRowWithStatus } from './trading-row-with-status'
import { Plus, Trash2, Play, Settings, Shuffle } from 'lucide-react'
import { useState } from 'react'

interface TradingGroupProps {
  group: TradingGroupType
  availableWallets: WalletOption[]
  onRemoveGroup: (groupId: number) => void
  onAddRow: (groupId: number, amountInputMode?: AmountInputMode) => void
  onRemoveRow: (rowId: number) => void
  onToggleRowSelection: (rowId: number) => void
  onSelectAllRows: (groupId: number, selected: boolean) => void
  onUpdateRandomDistribution: (groupId: number, config: RandomDistributionConfig) => void
  onApplyRandomDistribution: (groupId: number) => void
  onExecuteSelectedRows: (groupId: number) => void
  onUpdateGroupTokenAddress: (groupId: number, tokenAddress: string) => void
  onUpdateGroupSwapMode: (groupId: number, swapMode: SwapMode) => void
  onUpdateRow: (rowId: number, updates: Partial<TradingRowType>) => void
  onAmountClick: (rowId: number, amount: string, mode: 'buy' | 'sell') => void
  onSwitchMode: (rowId: number, mode: 'buy' | 'sell') => void
  onSwitchAmountInputMode: (rowId: number, inputMode: AmountInputMode) => void
  onExecuteAction: (rowId: number) => void
  onResetStatus: (rowId: number) => void
}

export function TradingGroup({
  group,
  availableWallets,
  onRemoveGroup,
  onAddRow,
  onRemoveRow,
  onToggleRowSelection,
  onSelectAllRows,
  onUpdateRandomDistribution,
  onApplyRandomDistribution,
  onExecuteSelectedRows,
  onUpdateGroupTokenAddress,
  onUpdateGroupSwapMode,
  onUpdateRow,
  onAmountClick,
  onSwitchMode,
  onSwitchAmountInputMode,
  onExecuteAction,
  onResetStatus
}: TradingGroupProps) {
  const [randomDialogOpen, setRandomDialogOpen] = useState(false)
  const [tempRandomConfig, setTempRandomConfig] = useState<RandomDistributionConfig>(
    group.randomDistribution || {
      mode: 'fixed_total',
      totalAmount: 10,
      rangePercentage: 20
    }
  )

  const selectedRowsCount = group.rows.filter(row => row.isSelected).length
  const allRowsSelected = group.rows.length > 0 && selectedRowsCount === group.rows.length
  const someRowsSelected = selectedRowsCount > 0 && selectedRowsCount < group.rows.length

  const handleSelectAllChange = (checked: boolean) => {
    onSelectAllRows(group.id, checked)
  }

  const handleApplyRandomDistribution = () => {
    onUpdateRandomDistribution(group.id, tempRandomConfig)
    onApplyRandomDistribution(group.id)
    setRandomDialogOpen(false)
  }

  return (
    <Card className='h-fit'>
      <CardHeader className='pb-3 bg-muted/50'>
        <div className='flex justify-between items-start'>
          <CardTitle className='text-sm'>{group.name}</CardTitle>
          <Button
            variant='ghost'
            size='sm'
            onClick={() => onRemoveGroup(group.id)}
            className='text-destructive hover:text-destructive'
          >
            <Trash2 className='w-4 h-4' />
          </Button>
        </div>
        
        <div className='space-y-3'>
          <div className='space-y-2'>
            <Label htmlFor={`tokenAddress${group.id}`} className='text-xs'>
              代币地址:
            </Label>
            <Input
              id={`tokenAddress${group.id}`}
              placeholder='输入 pump.fun 代币地址 (例: 4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R)'
              value={group.tokenAddress}
              onChange={e => onUpdateGroupTokenAddress(group.id, e.target.value)}
              className='text-xs'
            />
            <p className='text-xs text-muted-foreground'>
              请输入有效的 pump.fun 代币地址。已毕业到 Raydium 的代币无法交易。
            </p>
          </div>

          <div className='space-y-2'>
            <Label htmlFor={`swapMode${group.id}`} className='text-xs'>
              交易方式:
            </Label>
            <Select
              value={group.swapMode}
              onValueChange={(value: SwapMode) => onUpdateGroupSwapMode(group.id, value)}
            >
              <SelectTrigger className='text-xs'>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='pump'>Pump内盘交易</SelectItem>
                <SelectItem value='amm'>AMM交易</SelectItem>
              </SelectContent>
            </Select>
            <p className='text-xs text-muted-foreground'>
              {group.swapMode === 'pump'
                ? 'Pump内盘交易：直接在pump.fun平台进行交易'
                : 'AMM交易：通过自动化做市商进行交易'}
            </p>
          </div>

          {/* Multi-select controls */}
          <div className='space-y-2 border-t pt-3'>
            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-2'>
                <Checkbox
                  id={`selectAll${group.id}`}
                  checked={allRowsSelected}
                  onCheckedChange={handleSelectAllChange}
                />
                <Label htmlFor={`selectAll${group.id}`} className='text-xs'>
                  {allRowsSelected ? '取消全选' : someRowsSelected ? '全选' : '全选'}
                  {selectedRowsCount > 0 && ` (${selectedRowsCount})`}
                </Label>
              </div>
              
              <div className='flex gap-1'>
                {selectedRowsCount > 0 && (
                  <>
                    <Dialog open={randomDialogOpen} onOpenChange={setRandomDialogOpen}>
                      <DialogTrigger asChild>
                        <Button variant='outline' size='sm' className='text-xs'>
                          <Shuffle className='w-3 h-3 mr-1' />
                          随机分配
                        </Button>
                      </DialogTrigger>
                      <DialogContent className='sm:max-w-md'>
                        <DialogHeader>
                          <DialogTitle>随机分配设置</DialogTitle>
                          <DialogDescription>
                            为选中的执行行设置随机金额分配规则
                          </DialogDescription>
                        </DialogHeader>
                        <div className='space-y-4'>
                          <div className='space-y-2'>
                            <Label>分配模式</Label>
                            <Select
                              value={tempRandomConfig.mode}
                              onValueChange={(value: 'fixed_total' | 'fixed_range') => 
                                setTempRandomConfig({ ...tempRandomConfig, mode: value })
                              }
                            >
                              <SelectTrigger>
                                <SelectValue />
                              </SelectTrigger>
                              <SelectContent>
                                <SelectItem value='fixed_total'>总量固定</SelectItem>
                                <SelectItem value='fixed_range'>范围浮动</SelectItem>
                              </SelectContent>
                            </Select>
                          </div>
                          
                          {tempRandomConfig.mode === 'fixed_total' ? (
                            <div className='space-y-2'>
                              <Label>总金额 (SOL)</Label>
                              <Input
                                type='number'
                                step='0.1'
                                min='0'
                                value={tempRandomConfig.totalAmount || 10}
                                onChange={e => setTempRandomConfig({
                                  ...tempRandomConfig,
                                  totalAmount: parseFloat(e.target.value) || 10
                                })}
                              />
                              <p className='text-xs text-muted-foreground'>
                                总金额将随机分配给选中的执行行
                              </p>
                            </div>
                          ) : (
                            <>
                              <div className='space-y-2'>
                                <Label>基准金额 (SOL)</Label>
                                <Input
                                  type='number'
                                  step='0.1'
                                  min='0'
                                  value={tempRandomConfig.baseAmount || 1}
                                  onChange={e => setTempRandomConfig({
                                    ...tempRandomConfig,
                                    baseAmount: parseFloat(e.target.value) || 1
                                  })}
                                />
                              </div>
                              <div className='space-y-2'>
                                <Label>浮动范围 (%)</Label>
                                <Input
                                  type='number'
                                  min='0'
                                  max='100'
                                  value={tempRandomConfig.rangePercentage || 20}
                                  onChange={e => setTempRandomConfig({
                                    ...tempRandomConfig,
                                    rangePercentage: parseInt(e.target.value) || 20
                                  })}
                                />
                                <p className='text-xs text-muted-foreground'>
                                  每个执行行的金额在基准值±{tempRandomConfig.rangePercentage || 20}%范围内随机
                                </p>
                              </div>
                            </>
                          )}
                          
                          <div className='flex justify-end gap-2'>
                            <Button variant='outline' onClick={() => setRandomDialogOpen(false)}>
                              取消
                            </Button>
                            <Button onClick={handleApplyRandomDistribution}>
                              应用分配
                            </Button>
                          </div>
                        </div>
                      </DialogContent>
                    </Dialog>
                    
                    <Button 
                      variant='default' 
                      size='sm' 
                      onClick={() => onExecuteSelectedRows(group.id)}
                      className='text-xs'
                    >
                      <Play className='w-3 h-3 mr-1' />
                      批量执行
                    </Button>
                  </>
                )}
              </div>
            </div>
          </div>

          {/* Add row controls */}
          <div className='flex gap-2 border-t pt-3'>
            <Button
              variant='outline'
              size='sm'
              onClick={() => onAddRow(group.id, 'percentage')}
              className='text-xs flex-1'
            >
              <Plus className='w-3 h-3 mr-1' />
              添加百分比行
            </Button>
            <Button
              variant='outline'
              size='sm'
              onClick={() => onAddRow(group.id, 'quantity')}
              className='text-xs flex-1'
            >
              <Plus className='w-3 h-3 mr-1' />
              添加数量行
            </Button>
          </div>
        </div>
      </CardHeader>
      
      <CardContent className='p-0'>
        {group.rows.map(row => (
          <div key={row.id} className='border-b last:border-b-0 relative'>
            <div className='flex items-center'>
              <div className='p-2'>
                <Checkbox
                  checked={row.isSelected || false}
                  onCheckedChange={() => onToggleRowSelection(row.id)}
                />
              </div>
              <div className='flex-1'>
                <TradingRowWithStatus
                  row={row}
                  availableWallets={availableWallets}
                  groupTokenAddress={group.tokenAddress}
                  onUpdateRow={onUpdateRow}
                  onAmountClick={onAmountClick}
                  onSwitchMode={onSwitchMode}
                  onSwitchAmountInputMode={onSwitchAmountInputMode}
                  onExecuteAction={onExecuteAction}
                  onResetStatus={onResetStatus}
                />
              </div>
              <div className='p-2'>
                <Button
                  variant='ghost'
                  size='sm'
                  onClick={() => onRemoveRow(row.id)}
                  className='text-destructive hover:text-destructive'
                >
                  <Trash2 className='w-3 h-3' />
                </Button>
              </div>
            </div>
          </div>
        ))}
      </CardContent>
    </Card>
  )
}
