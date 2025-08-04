import { TradingRow } from '../types'

interface AmountFormatDebugProps {
  row: TradingRow
}

export function AmountFormatDebug({ row }: AmountFormatDebugProps) {
  if (process.env.NODE_ENV !== 'development') {
    return null
  }

  return (
    <div className="mt-2 p-2 bg-gray-100 rounded text-xs">
      <div><strong>调试信息:</strong></div>
      <div>模式: {row.amountInputMode}</div>
      <div>原始输入: "{row.customAmount}"</div>
      <div>格式化结果: "{row.amount}"</div>
      <div>交易类型: {row.mode}</div>
    </div>
  )
} 
