import config from './config';
import { getProcessByTaskId, getTask, updateTaskStatus } from './db/supabase';
import { getTaskHandler } from './handlers';
import logger from './utils/logger';
import { heartbeatManager } from './utils/heartbeat-manager';

/**
 * Main task runner function
 */
export async function runTaskRunner(taskId: number): Promise<void> {
    logger.setTaskId(taskId);
    logger.info(`Task runner starting for task ${taskId}`);

    try {
        // Get task details from database
        const task = await getTask(taskId);

        if (!task) {
            throw new Error(`Task not found: ${taskId}`);
        }

        logger.info(`Task loaded: ${task.type}`, { taskId, taskType: task.type });

        // Get process info to set up heartbeat
        const process = await getProcessByTaskId(taskId);

        if (process) {
            // 启动心跳管理器
            await heartbeatManager.start(process.id);
            logger.info(`Heartbeat established for process ${process.id}`, { processId: process.id });
        } else {
            logger.warning(`No process record found for task ${taskId}`);
        }

        // Get the appropriate handler for this task type
        const handler = getTaskHandler(task.type);

        // Execute the task using the handler
        await handler.execute(task);

        logger.info(`Task ${taskId} execution completed`);
    } catch (error) {
        const errorMessage = (error as Error).message;
        logger.error(`Task ${taskId} failed`, error as Error);

        // Only mark as ERRORED if it's a genuine task execution failure
        // Don't mark as ERRORED if it's just a status update failure
        const isStatusUpdateError = errorMessage.includes('Failed to update task') || 
                                   errorMessage.includes('Failed to add task state');
        
        if (!isStatusUpdateError) {
            // Update task status to ERRORED only for genuine task failures
            try {
                await updateTaskStatus(taskId, 'ERRORED');
                logger.info(`Task ${taskId} marked as ERRORED due to execution failure`);
            } catch (updateError) {
                logger.error('Failed to update task status to ERRORED', updateError as Error);
                // Critical: If we can't even update the status to ERRORED, 
                // this could lead to infinite retries
                logger.error(`CRITICAL: Task ${taskId} status update failed completely - manual intervention required`);
            }
        } else {
            logger.warning(`Task ${taskId} execution may have succeeded but status update failed. Manual verification needed.`);
            logger.info(`Task ${taskId} requires manual status verification due to update failure`);
            
            // Don't mark as ERRORED since the task execution might have succeeded
            // The scheduler's orphaned task handler will eventually pick this up
            logger.info(`Task ${taskId} left in current state for scheduler cleanup`);
        }
    } finally {
        // 停止心跳管理器
        heartbeatManager.stop();
    }
} 
