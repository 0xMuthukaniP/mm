import { createClient } from '@supabase/supabase-js';
import config from '../config';
import { ProcessInfo, Task, TaskState, TaskStatus } from '../types';

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key);

/**
 * Get task by ID
 */
export async function getTask(taskId: number): Promise<Task | null> {
    try {
        // Use the RPC function to get task with states and logs
        const { data, error } = await supabase.rpc('get_task_by_id', {
            p_task_id: taskId
        });

        if (error) {
            throw new Error(`Failed to get task: ${error.message}`);
        }

        if (!data) {
            return null;
        }

        // Extract task and states from the returned JSON
        const task = data.task as Task;
        const states = data.states as TaskState[];

        // Add states to the task object
        task.states = states;

        return task;
    } catch (error) {
        console.error('Error fetching task by ID:', error);
        throw new Error(`Failed to get task: ${(error as Error).message}`);
    }
}

/**
 * Update task status
 */
export async function updateTaskStatus(taskId: number, status: TaskStatus): Promise<void> {
    const { error } = await supabase
        .from(config.supabase.tasksTable)
        .update({
            status,
            updated_time: Math.floor(Date.now() / 1000)
        })
        .eq('id', taskId);

    if (error) {
        throw new Error(`Failed to update task status: ${error.message}`);
    }
}

/**
 * Update task result and state with better error handling
 */
export async function updateTaskResult(
    taskId: number,
    status: TaskStatus,
    progress: number,
    res: any,
    state: any
): Promise<void> {
    const maxRetries = 3;
    let lastError: Error | null = null;

    for (let attempt = 1; attempt <= maxRetries; attempt++) {
        try {
            // Convert state to logs array if needed
            const logs = state?.logs || [];

            // Call the RPC function to add task state with logs
            const { data, error } = await supabase.rpc('add_task_state_with_logs', {
                p_task_id: taskId,
                p_status: status,
                p_executor: process.pid?.toString() || 'unknown',
                p_req: null,
                p_res: res,
                p_logs: logs
            });

            if (error) {
                throw new Error(`Failed to add task state with logs: ${error.message}`);
            }

            // Update the task progress and result (task status is updated by the RPC)
            const { error: updateError } = await supabase
                .from(config.supabase.tasksTable)
                .update({
                    progress,
                    result: res, // Database task table uses 'result' field
                    updated_time: Math.floor(Date.now() / 1000)
                })
                .eq('id', taskId);

            if (updateError) {
                throw new Error(`Failed to update task progress and result: ${updateError.message}`);
            }

            // If we reach here, the update was successful
            return;
        } catch (error) {
            lastError = error as Error;
            console.warn(`Task result update attempt ${attempt}/${maxRetries} failed:`, error);
            
            if (attempt < maxRetries) {
                // Wait before retrying (exponential backoff)
                const delay = Math.pow(2, attempt - 1) * 1000; // 1s, 2s, 4s
                await new Promise(resolve => setTimeout(resolve, delay));
            }
        }
    }

    // If all retries failed, throw the last error
    throw new Error(`Failed to update task result after ${maxRetries} attempts: ${lastError?.message}`);
}

/**
 * Update process heartbeat
 */
export async function updateHeartbeat(processId: string): Promise<void> {
    const { error } = await supabase
        .from(config.supabase.processesTable)
        .update({ last_heartbeat: Date.now() })
        .eq('id', processId);

    if (error) {
        throw new Error(`Failed to update heartbeat: ${error.message}`);
    }
}

/**
 * Get process info by task ID
 */
export async function getProcessByTaskId(taskId: number): Promise<ProcessInfo | null> {
    const { data, error } = await supabase
        .from(config.supabase.processesTable)
        .select('*')
        .eq('task_id', taskId)
        .single();

    if (error && error.code !== 'PGRST116') { // Not found is acceptable
        throw new Error(`Failed to get process: ${error.message}`);
    }

    return data;
} 