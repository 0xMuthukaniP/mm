import { schedulerConfig } from '../config';
import {
  assignTasksToRunners,
  countRunningTasks,
  getCompletedTasksWithProcesses,
  getOrphanedProcesses,
  getProcesses,
  getTasks,
  safeUpdateTaskStatus,
  updateTaskStatus
} from '../db/supabase';
import logger from '../utils/logger';
import { isProcessRunning, killProcess, startTaskRunnerProcess } from '../utils/process-manager';

// Note: We no longer track active processes in memory
// Instead, we query the database for the real-time count

// Track last logged count to avoid spamming logs
let lastLoggedRunningCount: number | null = null;

/**
 * Processes submitted tasks by starting task runners
 */
async function processSubmittedTasks(): Promise<void> {
  try {
    // Atomically assign tasks to runners
    const assignedTasks = await assignTasksToRunners(
      schedulerConfig.maxConcurrentTasks,
      10 // Process up to 10 tasks at once
    );

    if (assignedTasks.length === 0) {
      return;
    }

    logger.info(`Assigned ${assignedTasks.length} tasks to runners`);

    // Start task runners for each assigned task
    for (const task of assignedTasks) {
      try {
        // If this is a retrying task, log it
        if (task.status === 'RETRYING') {
          logger.info(`Retrying task ${task.id} (attempt ${(task.error_count || 0) + 1})`);
        }

        // Start task runner process
        await startTaskRunnerProcess(task);

        logger.info(`Started task runner for task ${task.id}`, { taskId: task.id, taskType: task.type });
      } catch (error) {
        logger.error(`Failed to start runner for task ${task.id}`, { taskId: task.id, error });

        // Revert task status to SUBMITTED if failed to start
        await safeUpdateTaskStatus(task.id, 'SUBMITTED', 'IN_PROGRESS');
      }
    }
  } catch (error) {
    logger.error('Error processing submitted tasks', { error });
  }
}

/**
 * Handles orphaned tasks (IN_PROGRESS with no active process)
 */
async function handleOrphanedTasks(): Promise<void> {
  try {
    // Get orphaned processes
    const orphanedProcesses = await getOrphanedProcesses(schedulerConfig.heartbeatTimeout);

    if (orphanedProcesses.length === 0) {
      return;
    }

    logger.info(`Found ${orphanedProcesses.length} orphaned processes`);

    // Update tasks to ERRORED status with retry logic
    for (const process of orphanedProcesses) {
      try {
        // Check if task has exceeded max retries
        const task = await getTasks('IN_PROGRESS').then(tasks => 
          tasks.find(t => t.id === process.task_id)
        );
        
        if (task) {
          const currentRetries = task.error_count || 0;
          const maxRetries = task.max_retries || 3; // Default max retries
          
          if (currentRetries < maxRetries) {
            // Increment retry count and mark for retry
            await updateTaskStatus(process.task_id, 'RETRYING');
            logger.info(`Task ${process.task_id} marked for retry (${currentRetries + 1}/${maxRetries})`);
          } else {
            // Max retries exceeded, mark as ERRORED
            await updateTaskStatus(process.task_id, 'ERRORED');
            logger.info(`Task ${process.task_id} exceeded max retries, marked as ERRORED`);
          }
        } else {
          // Can't find task, mark as ERRORED
          await updateTaskStatus(process.task_id, 'ERRORED');
        }

        if (process.pid) {
          // Try to kill the process if it's still running
          await killProcess(process.pid, process.id);
        }

        logger.info(`Handled orphaned task ${process.task_id}`, {
          taskId: process.task_id,
          pid: process.pid
        });

        // No need to decrement counter - we query the database instead
      } catch (error) {
        logger.error(`Failed to handle orphaned task ${process.task_id}`, {
          taskId: process.task_id,
          pid: process.pid,
          error
        });
      }
    }
  } catch (error) {
    logger.error('Error handling orphaned tasks', { error });
  }
}

/**
 * Cleans up completed tasks with running processes
 */
async function cleanupCompletedTasks(): Promise<void> {
  try {
    // Get completed tasks with processes
    const completedTasksWithProcesses = await getCompletedTasksWithProcesses();

    if (completedTasksWithProcesses.length === 0) {
      return;
    }

    logger.info(`Found ${completedTasksWithProcesses.length} completed tasks with active processes`);

    // Kill processes for completed tasks
    for (const { task, process } of completedTasksWithProcesses) {
      try {
        const isRunning = await isProcessRunning(process.pid);

        if (isRunning) {
          await killProcess(process.pid, process.id);
          logger.info(`Killed process for completed task ${task.id}`, { taskId: task.id, pid: process.pid });
        } else {
          logger.info(`Process for completed task ${task.id} was not running`, { taskId: task.id, pid: process.pid });
          // Just remove from database
          await killProcess(process.pid, process.id);
        }

        // No need to decrement counter - we query the database instead
      } catch (error) {
        logger.error(`Failed to clean up completed task ${task.id}`, { taskId: task.id, pid: process.pid, error });
      }
    }
  } catch (error) {
    logger.error('Error cleaning up completed tasks', { error });
  }
}

/**
 * Logs current running task count only when it changes
 */
async function logRunningTaskCount(forceLog: boolean = false): Promise<void> {
  try {
    const runningCount = await countRunningTasks();
    
    // Only log if the count has changed, if we have running tasks, or if forced
    if (forceLog || (lastLoggedRunningCount !== runningCount && (runningCount > 0 || lastLoggedRunningCount === null))) {
      logger.info(`Currently running tasks: ${runningCount}/${schedulerConfig.maxConcurrentTasks}`);
      lastLoggedRunningCount = runningCount;
    }
  } catch (error) {
    logger.error('Error getting running task count', { error });
  }
}

/**
 * Main scheduler function to execute a single iteration
 */
export async function runSchedulerIteration(forceLog: boolean = false): Promise<void> {
  try {
    // Log current running task count
    await logRunningTaskCount(forceLog);

    // Handle orphaned tasks
    await handleOrphanedTasks();

    // Clean up completed tasks
    await cleanupCompletedTasks();

    // Process submitted tasks
    await processSubmittedTasks();
  } catch (error) {
    logger.error('Task scheduler iteration encountered an error', { error });
  }
}

/**
 * Sleep function to pause execution
 */
const sleep = (ms: number): Promise<void> => new Promise(resolve => setTimeout(resolve, ms));

/**
 * Starts the scheduler in an endless loop for near real-time processing
 */
export async function startScheduler(): Promise<void> {
  const sleepDurationMs = schedulerConfig.pollingInterval * 1000;
  let isRunning = false;
  let iterationCount = 0;

  // Run the scheduler in an endless loop
  while (true) {
    iterationCount++;

    try {
      if (!isRunning) {
        isRunning = true;
        
        // Log every 30 iterations (30 seconds) to show scheduler is alive
        const shouldForceLog = iterationCount % 30 === 0;
        
        // Use Promise.race with a timeout to ensure the iteration doesn't hang
        const timeoutMs = 10000; // 10 seconds timeout
        await Promise.race([
          runSchedulerIteration(shouldForceLog),
          new Promise((_, reject) => {
            setTimeout(() => {
              reject(new Error('Scheduler iteration timed out'));
            }, timeoutMs);
          })
        ]).catch(error => {
          // Log the timeout error but continue
          if (error.message === 'Scheduler iteration timed out') {
            logger.warn('Scheduler iteration timed out, continuing next cycle');
          } else {
            logger.error('Error in scheduler iteration', { error });
          }
        });

        isRunning = false;
      } else {
        logger.info('Previous iteration still running, skipping this cycle');
      }
    } catch (error) {
      logger.error('Error in scheduler loop', { error });
      isRunning = false;
    }
    
    // Sleep before next iteration
    await sleep(sleepDurationMs);
  }
}

export default {
  startScheduler,
  runSchedulerIteration
}; 
