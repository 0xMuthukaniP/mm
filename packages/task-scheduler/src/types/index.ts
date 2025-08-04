export type TaskStatus = 'SUBMITTED' | 'QUEUED' | 'IN_PROGRESS' | 'CANCELLED' | 'ERRORED' | 'SUCCESS' | 'RETRYING'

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

export interface TaskLog {
  level: 'debug' | 'info' | 'warning' | 'error'
  message: string
  timestamp: number
  context?: Record<string, any> // Log context information
  stack?: string // Error stack (if applicable)
}

export interface TaskState {
  timestamp: number // State update timestamp
  status: TaskStatus // Status
  executor?: string // TaskRunner ID that processed

  // Request and result data
  req?: Record<string, any> // Request data
  res?: Record<string, any> // Operation result

  // Detailed logs
  logs: TaskLog[]
}

export interface Task {
  id: number
  created_time: number
  updated_time: number
  status: TaskStatus
  type: TaskType
  priority: number // 0-10, higher priority processed first
  user_id: string // User ID that created the task
  wallet_group_id?: string // Associated wallet group ID
  target_token?: string // Target token address

  // Task metadata, varies by task type
  metadata: {
    // Common fields
    description?: string // Task description
    rpc_endpoint?: string // RPC node used

    // Specific fields (vary by type)
    wallets?: string[] // Wallets used
    repeat_count?: number // Repeat count
    interval?: number // Interval time (ms)
    // Other specific parameters...
  }

  // Task progress and results
  progress?: number // 0-100 progress percentage
  result?: {
    success_count?: number // Successful operations count
    failed_count?: number // Failed operations count
    total_amount?: number // Total transaction amount
    tx_ids?: string[] // Transaction ID list
    // Other result data...
  }

  error_count?: number // Error/retry count
  max_retries?: number // Maximum retry count
  estimated_completion_time?: number // Estimated completion timestamp
  dependencies?: number[] // Dependencies on other task IDs

  // Status history
  states: TaskState[]
}

export interface ProcessInfo {
  id: string // Task runner ID
  pid: number // Process ID
  task_id: number // Associated task ID
  created_at: number // Process creation time
  last_heartbeat?: number // Last heartbeat time
}

// Scheduler-specific types
export interface SupabaseConfig {
  url: string
  key: string
  tasksTable: string
  processesTable: string
}

export interface SchedulerConfig {
  pollingInterval: number // Polling interval in seconds
  maxConcurrentTasks: number // Maximum concurrent tasks
  taskRunnerPath: string // Path to task runner
  heartbeatTimeout: number // Timeout in seconds to consider a process dead
}
