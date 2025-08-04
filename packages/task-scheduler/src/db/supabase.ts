import { createClient } from '@supabase/supabase-js'
import { supabaseConfig } from '../config'
import { ProcessInfo, Task, TaskStatus } from '../types'
import logger from '../utils/logger'

// Create a Supabase client
const supabase = createClient(supabaseConfig.url, supabaseConfig.key)

// Task-related functions
export async function getTasks(status: TaskStatus | TaskStatus[]): Promise<Task[]> {
  try {
    const statusArray = Array.isArray(status) ? status : [status]

    // Create a timeout promise that rejects after 5 seconds
    const timeoutPromise = new Promise<never>((_, reject) => {
      setTimeout(() => {
        reject(new Error('Query timeout'))
      }, 5000)
    })

    // Use the RPC for all cases
    const queryPromise = supabase.rpc('get_tasks_by_status', { p_status: statusArray })

    // Race the query against the timeout
    const { data, error } = await Promise.race([queryPromise, timeoutPromise])

    if (error) {
      logger.error('Error fetching tasks', { error })
      throw error
    }

    return data as Task[]
  } catch (error: any) {
    if (error.message === 'Query timeout') {
      console.log('error', error)
      logger.warn(
        `Query for tasks with status ${
          Array.isArray(status) ? status.join(', ') : status
        } timed out`
      )
      return [] // Return empty array to prevent blocking
    }
    logger.error('Unexpected error in getTasks', { error })
    return [] // Return empty array to avoid breaking the scheduler
  }
}

export async function updateTaskStatus(taskId: number, status: TaskStatus): Promise<void> {
  try {
    const now = Date.now()
    const updateData: any = {
      status,
      updated_time: now
    }

    // If status is RETRYING or ERRORED, increment error_count
    if (status === 'RETRYING' || status === 'ERRORED') {
      const { data: task, error: fetchError } = await supabase
        .from(supabaseConfig.tasksTable)
        .select('error_count')
        .eq('id', taskId)
        .single()

      if (fetchError) {
        logger.error('Error fetching task for error count', { taskId, error: fetchError })
        throw fetchError
      }

      updateData.error_count = (task?.error_count || 0) + 1
    }

    const { error } = await supabase
      .from(supabaseConfig.tasksTable)
      .update(updateData)
      .eq('id', taskId)

    if (error) {
      logger.error('Error updating task status', { taskId, status, error })
      throw error
    }
  } catch (error) {
    logger.error('Unexpected error in updateTaskStatus', { taskId, status, error })
    throw error
  }
}

// Process-related functions
export async function createProcess(processInfo: Omit<ProcessInfo, 'id'>): Promise<string> {
  try {
    const id = Math.random().toString(36).substring(2, 15)
    const now = Date.now()

    const { error } = await supabase.from(supabaseConfig.processesTable).insert({
      id,
      process_id: processInfo.pid,
      task_id: processInfo.task_id,
      started_at: now,
      last_heartbeat: now,
      status: 'active',
      metadata: {}
    })

    if (error) {
      logger.error('Error creating process entry', { processInfo, error })
      throw error
    }

    return id
  } catch (error) {
    logger.error('Unexpected error in createProcess', { processInfo, error })
    throw error
  }
}

export async function getProcesses(): Promise<ProcessInfo[]> {
  try {
    const { data, error } = await supabase.from(supabaseConfig.processesTable).select('*')

    if (error) {
      logger.error('Error fetching processes', { error })
      throw error
    }

    // Map task_runners fields to ProcessInfo fields
    return data.map(runner => ({
      id: runner.id,
      pid: runner.process_id,
      task_id: runner.task_id,
      created_at: runner.started_at,
      last_heartbeat: runner.last_heartbeat
    })) as ProcessInfo[]
  } catch (error) {
    logger.error('Unexpected error in getProcesses', { error })
    throw error
  }
}

export async function deleteProcess(id: string): Promise<void> {
  try {
    const { error } = await supabase.from(supabaseConfig.processesTable).delete().eq('id', id)

    if (error) {
      logger.error('Error deleting process', { id, error })
      throw error
    }
  } catch (error) {
    logger.error('Unexpected error in deleteProcess', { id, error })
    throw error
  }
}

export async function getOrphanedProcesses(heartbeatTimeout: number): Promise<ProcessInfo[]> {
  try {
    // Create a timeout promise that rejects after 5 seconds
    const timeoutPromise = new Promise<never>((_, reject) => {
      setTimeout(() => {
        reject(new Error('Query timeout'))
      }, 5000)
    })

    // Use the PostgreSQL function that properly handles timestamp conversion
    const queryPromise = supabase.rpc('get_orphaned_processes', {
      p_heartbeat_timeout_seconds: heartbeatTimeout
    })

    // Race the query against the timeout
    const { data, error } = await Promise.race([queryPromise, timeoutPromise])

    if (error) {
      logger.error('Error fetching orphaned processes', { error })
      throw error
    }

    // Map the returned data to ProcessInfo fields
    const result = data.map((runner: any) => ({
      id: runner.id,
      pid: runner.process_id,
      task_id: runner.task_id,
      created_at: runner.started_at,
      last_heartbeat: runner.last_heartbeat
    })) as ProcessInfo[]

    return result
  } catch (error: any) {
    if (error.message === 'Query timeout') {
      logger.warn('Query for orphaned processes timed out')
      return [] // Return empty array to prevent blocking
    }
    logger.error('Unexpected error in getOrphanedProcesses', { error })
    return [] // Return empty array to avoid breaking the scheduler
  }
}

// Custom type for Supabase response
interface RecordWithProcesses {
  [key: string]: any
  id: number
  status: TaskStatus
}

export async function getCompletedTasksWithProcesses(): Promise<
  { task: Task; process: ProcessInfo }[]
> {
  try {
    // Create a timeout promise that rejects after 5 seconds
    const timeoutPromise = new Promise<never>((_, reject) => {
      setTimeout(() => {
        reject(new Error('Query timeout'))
      }, 5000)
    })

    // The actual query
    const queryPromise = supabase
      .from(supabaseConfig.tasksTable)
      .select(
        `
        *,
        ${supabaseConfig.processesTable}(*)
      `
      )
      .in('status', ['SUCCESS', 'CANCELLED', 'ERRORED'])

    // Race the query against the timeout
    const { data, error } = await Promise.race([queryPromise, timeoutPromise])

    if (error) {
      logger.error('Error fetching completed tasks with processes', { error })
      throw error
    }

    const result: { task: Task; process: ProcessInfo }[] = []

    if (data && Array.isArray(data)) {
      for (const record of data) {
        if (typeof record === 'object' && record !== null && 'id' in record && 'status' in record) {
          const typedRecord = record as RecordWithProcesses
          const processes = typedRecord[supabaseConfig.processesTable]

          if (Array.isArray(processes) && processes.length > 0) {
            // Create a clean copy without the processes field
            const { [supabaseConfig.processesTable]: _, ...taskData } = typedRecord

            // Map task_runners fields to ProcessInfo fields
            const processInfo: ProcessInfo = {
              id: processes[0].id,
              pid: processes[0].process_id,
              task_id: processes[0].task_id,
              created_at: processes[0].started_at,
              last_heartbeat: processes[0].last_heartbeat
            }

            result.push({
              task: taskData as Task,
              process: processInfo
            })
          }
        }
      }
    }

    return result
  } catch (error: any) {
    if (error.message === 'Query timeout') {
      logger.warn('Query for completed tasks with processes timed out')
      return [] // Return empty array to prevent blocking
    }
    logger.error('Unexpected error in getCompletedTasksWithProcesses', { error })
    return [] // Return empty array to avoid breaking the scheduler
  }
}

// Function to atomically assign tasks to runners
export async function assignTasksToRunners(maxConcurrent: number, limit: number = 10): Promise<Task[]> {
  try {
    const { data, error } = await supabase.rpc('assign_tasks_to_runners', {
      p_max_concurrent: maxConcurrent,
      p_limit: limit
    })

    if (error) {
      logger.error('Error assigning tasks to runners', { error })
      throw error
    }

    return data as Task[]
  } catch (error) {
    logger.error('Unexpected error in assignTasksToRunners', { error })
    return []
  }
}

// Function to count running tasks
export async function countRunningTasks(): Promise<number> {
  try {
    const { data, error } = await supabase.rpc('count_running_tasks')

    if (error) {
      logger.error('Error counting running tasks', { error })
      throw error
    }

    return data || 0
  } catch (error) {
    logger.error('Unexpected error in countRunningTasks', { error })
    return 0
  }
}

// Function to safely update task status
export async function safeUpdateTaskStatus(
  taskId: number, 
  newStatus: TaskStatus, 
  expectedStatus?: TaskStatus
): Promise<boolean> {
  try {
    const { data, error } = await supabase.rpc('safe_update_task_status', {
      p_task_id: taskId,
      p_new_status: newStatus,
      p_expected_status: expectedStatus || null
    })

    if (error) {
      logger.error('Error safely updating task status', { error })
      throw error
    }

    return data || false
  } catch (error) {
    logger.error('Unexpected error in safeUpdateTaskStatus', { error })
    return false
  }
}

export default supabase
