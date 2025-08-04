/**
 * Shared type definitions for tasks
 */

/**
 * Task status
 */
export type TaskStatus =
  | 'SUBMITTED' // 已提交到系统
  | 'QUEUED' // 已排队等待处理
  | 'IN_PROGRESS' // 正在处理中
  | 'PARTIALLY_COMPLETED' // 部分完成（适用于批量操作）
  | 'PAUSED' // 暂停执行但可恢复
  | 'ERRORED' // 遇到错误
  | 'RETRYING' // 正在重试
  | 'SUCCESS' // 完全成功
  | 'STOPPED' // 已停止（系统原因）
  | 'CANCELLED' // 用户主动取消

/**
 * Task types
 */
export type TaskType =
  | 'token-release' // Token issuance
  | 'token-snipe' // Token sniping
  | 'batch-buy' // Batch buy
  | 'batch-sell' // Batch sell
  | 'auto-maker' // Auto market making (anti-squeeze volume)
  | 'random-trading' // Random trading (auto sideways)
  | 'address-gen' // New address generation
  | 'auto-transfer' // Auto transfer
  | 'sol-transfer' // SOL transfer and obfuscation
  | 'token-transfer' // Token transfer
  | 'script-execution' // Script execution
  | 'single-pump-swap' // Single pump swap
  | 'batch-transfer' // Batch transfer (批量转账)
  | 'pump-amm-swap' // Pump AMM swap using pump-swap-sdk
  | 'address-boost-buy' // Address boost via buy operations (方式一)
  | 'address-boost-distribution' // Address boost via token distribution (方式二)

/**
 * Log level type
 */
export type LogLevel = 'debug' | 'info' | 'warning' | 'error'

/**
 * Task log entry
 */
export interface TaskLog {
  id?: number // Database ID
  task_state_id?: number // Reference to task state
  level: LogLevel
  message: string
  timestamp: number
  context?: Record<string, any> // Log context information
  stack?: string // Error stack (if applicable)
}

// Alias for backwards compatibility
export type LogEntry = TaskLog

/**
 * Task state record
 */
export interface TaskState {
  id?: number // Database ID
  timestamp: number // State update timestamp
  status: TaskStatus // Status
  executor?: string // TaskRunner ID that processed
  task_id?: number // Reference to parent task

  // Request and result data
  req?: {
    create_token_params?: any // CreateAndBuyTokenMetadataParams from SDK
    priority_fee_config?: any // PriorityFeeConfig from SDK
    dev_wallet_address?: string // Wallet used
    sniper_wallet_addresses?: string[] // Wallets used
    amount?: number // Transaction amount
    slippage?: number // Slippage
  } // Request data
  res?: Record<string, any> // Operation result

  // Detailed logs - not included directly in DB representation but accessible via relationship
  logs: TaskLog[]
}

/**
 * Task record
 */
export interface Task {
  id: number
  created_time: number
  updated_time: number
  status: TaskStatus
  type: TaskType
  priority: number // 0-10, higher priority processed first
  user_id?: string // User ID that created the task
  wallet_group_id?: string // Associated wallet group ID
  target_token?: string // Target token address
  title?: string // Task title (for display)

  // Task metadata, varies by task type
  metadata: {
    // Common fields
    description?: string // Task description
    rpc_endpoint?: string // RPC node used
    script_type?: string // Script type

    // Specific fields (vary by type)
    wallets?: string[] // Wallets used
    amount?: number // Transaction amount
    slippage?: number // Slippage
    repeat_count?: number // Repeat count
    interval?: number // Interval time (ms)
    // Other specific parameters...
    [key: string]: any
  }

  // Task progress and results
  progress?: number // 0-100 progress percentage
  result?: {
    success_count?: number // Successful operations count
    failed_count?: number // Failed operations count
    total_amount?: number // Total transaction amount
    tx_ids?: string[] // Transaction ID list
    // Other result data...
    [key: string]: any
  }

  error_count?: number // Error/retry count
  max_retries?: number // Maximum retry count
  estimated_completion_time?: number // Estimated completion timestamp
  dependencies?: number[] // Dependencies on other task IDs

  // Status history - not included directly in DB representation but accessible via relationship
  states: TaskState[]
  logs?: TaskLog[] // All logs from all states
}

/**
 * Process information for task runners
 */
export interface ProcessInfo {
  id: string // Task runner ID
  pid: number // Process ID
  task_id: number // Associated task ID
  created_at: number // Process creation time
  last_heartbeat?: number // Last heartbeat time
}

/**
 * Network types supported by the system
 */
export type NetworkType = 'mainnet' | 'devnet' | 'custom'

/**
 * Network settings configuration
 */
export interface NetworkSettings {
  id?: number
  user_id?: string
  is_global: boolean
  active_network: NetworkType
  
  // RPC endpoint configurations
  mainnet_rpc_url?: string
  devnet_rpc_url?: string
  custom_rpc_url?: string
  custom_network_name?: string
  
  // Additional network settings
  enable_jito_acceleration: boolean
  enable_bloxroute_acceleration: boolean
  priority_fee_unit_price: number // micro-lamports per compute unit
  priority_fee_unit_limit: number // compute unit limit
  
  created_at?: string
  updated_at?: string
  
  // Indicates if settings are inherited from global
  is_from_global?: boolean
}

/**
 * Network configuration for use throughout the system
 */
export interface NetworkConfig {
  network: NetworkType
  rpc_url: string
  custom_network_name?: string
  enable_jito_acceleration: boolean
  enable_bloxroute_acceleration: boolean
  priority_fee_unit_price: number // micro-lamports per compute unit
  priority_fee_unit_limit: number // compute unit limit
}

/**
 * RPC endpoint configuration
 */
export interface RpcEndpoint {
  id: string
  user_id: string
  network_type: NetworkType
  name: string
  url: string
  is_active: boolean
  priority: number
  health_status: 'healthy' | 'unhealthy' | 'unknown'
  last_health_check?: string
  average_latency?: number
  metadata?: Record<string, any>
  created_at: string
  updated_at: string
}

/**
 * Create RPC endpoint DTO
 */
export interface CreateRpcEndpointDto {
  network_type: NetworkType
  name: string
  url: string
  is_active?: boolean
  priority?: number
}

/**
 * Update RPC endpoint DTO
 */
export interface UpdateRpcEndpointDto {
  name?: string
  url?: string
  is_active?: boolean
  priority?: number
  health_status?: 'healthy' | 'unhealthy' | 'unknown'
  average_latency?: number
}

/**
 * RPC connection test result
 */
export interface RpcConnectionTestResult {
  success: boolean
  latency?: number
  error?: string
  timestamp: number
}
