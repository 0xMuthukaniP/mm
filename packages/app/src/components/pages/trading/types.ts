import { TaskStatus } from '@stardust-labs/shared'

// Swap mode types
export type SwapMode = 'pump' | 'amm'

// Amount input mode types
export type AmountInputMode = 'percentage' | 'quantity'

// Random distribution modes
export type RandomDistributionMode = 'fixed_total' | 'fixed_range'

// Random distribution configuration
export interface RandomDistributionConfig {
  mode: RandomDistributionMode
  totalAmount?: number // For fixed_total mode
  baseAmount?: number // For fixed_range mode
  rangePercentage?: number // For fixed_range mode (e.g., 20 means ±20%)
}

// Trading row configuration
export interface TradingRow {
  id: number
  groupId: number
  walletId: string
  tokenAddress: string
  amount: string
  slippage: number
  mode: 'buy' | 'sell'
  amountInputMode: AmountInputMode // 新增：输入模式（百分比/数量）
  customAmount: string // 新增：自定义输入值
  isProcessing: boolean
  status: 'idle' | 'processing' | 'success' | 'error'
  taskId?: string
  taskStatus?: TaskStatus | null
  errorMessage?: string
  isSelected?: boolean // New: for multi-selection
}

// Trading group configuration
export interface TradingGroup {
  id: number
  name: string
  tokenAddress: string
  swapMode: SwapMode
  rows: TradingRow[]
  randomDistribution?: RandomDistributionConfig // New: random distribution settings
}

// Wallet data for selection
export interface WalletOption {
  id: string
  address: string
  name: string
  balance: string
  tokens?: { mint: string; balance: string }[]
}

// Trading parameters for API calls
export interface TradingParams {
  wallet_address: string
  token_address: string
  amount: string
  slippage: number
  is_buy: boolean
  swap_mode: SwapMode
}

// API response types
export interface TradingApiResponse {
  success: boolean
  task_id: string
  message: string
  error?: string
}

// Batch execution parameters
export interface BatchExecutionParams {
  rows: TradingRow[]
  group: TradingGroup
  wallets: WalletOption[]
}
