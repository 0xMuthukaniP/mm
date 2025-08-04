// Import bs58 type declaration
import {
  ProcessInfo,
  Task,
  TaskLog,
  TaskState,
  TaskStatus,
  TaskType
} from '@stardust-labs/shared'
import '../../task-scheduler/src/types/bs58'

// Re-export types from shared
export type {
  ProcessInfo, Task, TaskLog, TaskState,
  TaskStatus,
  TaskType
}

// Additional task-runner specific types
export interface SupabaseConfig {
  url: string
  key: string
  tasksTable: string
  processesTable: string
}

export interface TaskRunnerConfig {
  heartbeatInterval: number // Heartbeat interval in ms
}

export interface TaskHandler {
  execute(task: Task): Promise<void>
}