import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import { TradingRow, AmountInputMode } from '../types'
import { AmountFormatDebug } from './amount-format-debug'

interface AdvancedAmountSelectorProps {
  row: TradingRow
  onAmountClick: (rowId: number, amount: string, mode: 'buy' | 'sell') => void
  onSwitchAmountInputMode: (rowId: number, inputMode: AmountInputMode) => void
  onUpdateRow: (rowId: number, updates: Partial<TradingRow>) => void
}

export function AdvancedAmountSelector({ 
  row, 
  onAmountClick, 
  onSwitchAmountInputMode,
  onUpdateRow 
}: AdvancedAmountSelectorProps) {
  // 预设百分比选项
  const percentageOptions = ['1%', '5%', '10%', '25%', '50%', '75%', '100%']
  
  // 预设数量选项（买入时用SOL，卖出时也可以用SOL作为价值参考）
  const quantityOptions = row.mode === 'buy' 
    ? ['0.1 sol', '0.5 sol', '1 sol', '2 sol', '5 sol', '10 sol', 'ALL']
    : ['0.1 sol', '0.5 sol', '1 sol', '2 sol', '5 sol', '10 sol', 'ALL']

  const currentOptions = row.amountInputMode === 'percentage' ? percentageOptions : quantityOptions

  // 处理自定义输入
  const handleCustomInput = (value: string) => {
    let formattedAmount = value
    
    // 格式化输入以符合API要求
    if (value.trim()) {
      if (row.amountInputMode === 'percentage') {
        // 百分比模式：确保以%结尾
        const numericValue = value.replace(/[^\d.]/g, '')
        if (numericValue) {
          formattedAmount = `${numericValue}%`
        }
      } else {
        // 数量模式：确保以"sol"结尾，处理特殊情况
        const cleanValue = value.toLowerCase().trim()
        if (cleanValue === 'all' || cleanValue === '全部') {
          formattedAmount = 'ALL'
        } else {
          const numericValue = value.replace(/[^\d.]/g, '')
          if (numericValue) {
            formattedAmount = `${numericValue} sol`
          }
        }
      }
    } else {
      // 空值时使用默认值
      formattedAmount = row.amountInputMode === 'percentage' ? '100%' : '1 sol'
    }
    
    onUpdateRow(row.id, { 
      customAmount: value, // 保留原始输入用于显示
      amount: formattedAmount // 使用格式化后的值用于API
    })
  }

  // 处理预设选项点击
  const handlePresetClick = (amount: string) => {
    onAmountClick(row.id, amount, row.mode)
    onUpdateRow(row.id, { customAmount: '' }) // 清空自定义输入
  }

  return (
    <div className="space-y-2">
      {/* 模式切换开关 */}
      <div className="flex items-center justify-between text-xs">
        <Label htmlFor={`mode-switch-${row.id}`} className="text-xs">
          {row.amountInputMode === 'percentage' ? '百分比模式' : '数量模式'}
        </Label>
        <Switch
          id={`mode-switch-${row.id}`}
          checked={row.amountInputMode === 'quantity'}
          onCheckedChange={(checked) => 
            onSwitchAmountInputMode(row.id, checked ? 'quantity' : 'percentage')
          }
          className="scale-75"
        />
      </div>

      {/* 预设按钮组 */}
      <div className="grid grid-cols-4 gap-1">
        {currentOptions.slice(0, 4).map((option) => (
          <Button
            key={option}
            size="sm"
            variant={row.amount === option && !row.customAmount ? 'default' : 'outline'}
            className="h-6 px-1 text-xs"
            onClick={() => handlePresetClick(option)}
          >
            {option}
          </Button>
        ))}
      </div>

      {/* 更多预设选项 */}
      {currentOptions.length > 4 && (
        <div className="grid grid-cols-3 gap-1">
          {currentOptions.slice(4).map((option) => (
            <Button
              key={option}
              size="sm"
              variant={row.amount === option && !row.customAmount ? 'default' : 'outline'}
              className="h-6 px-1 text-xs"
              onClick={() => handlePresetClick(option)}
            >
              {option}
            </Button>
          ))}
        </div>
      )}

      {/* 自定义输入框 */}
      <div className="space-y-1">
        <Label htmlFor={`custom-input-${row.id}`} className="text-xs text-muted-foreground">
          自定义{row.amountInputMode === 'percentage' ? '百分比' : '数量'}
        </Label>
        <Input
          id={`custom-input-${row.id}`}
          type="text"
          placeholder={row.amountInputMode === 'percentage' ? '输入数字 (如: 15.5)' : '输入数字 (如: 1.5) 或输入 ALL'}
          value={row.customAmount}
          onChange={(e) => handleCustomInput(e.target.value)}
          className="h-6 text-xs"
        />
      </div>

      {/* 当前选择显示 */}
      <div className="text-xs text-muted-foreground text-center">
        当前: <span className="font-medium">{row.amount}</span>
      </div>

      {/* 开发环境调试信息 */}
      <AmountFormatDebug row={row} />
    </div>
  )
} 
