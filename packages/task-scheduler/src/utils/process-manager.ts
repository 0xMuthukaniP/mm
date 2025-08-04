import { execa } from 'execa';
import { schedulerConfig, supabaseConfig } from '../config';
import { createProcess, deleteProcess } from '../db/supabase';
import { Task } from '../types';
import logger from './logger';

// In-memory storage for process status
const processStatus = new Map<number, {
  lastActivity: number;
  taskId: number;
  exitCode?: number | null;
  exitSignal?: string | null;
}>();

/**
 * Starts a new task runner process for a specific task
 */
export async function startTaskRunnerProcess(task: Task): Promise<number> {
  try {
    logger.info(`Starting task runner for task ${task.id}`, { taskId: task.id, taskType: task.type });

    // Start the task runner process with pipe stdio
    const childProcess = execa('node', [schedulerConfig.taskRunnerPath, '--task-id', task.id.toString()], {
      env: {
        ...process.env,
        TASK_ID: task.id.toString(),
        TASK_TYPE: task.type,
        SUPABASE_URL: supabaseConfig.url,
        SUPABASE_SERVICE_KEY: supabaseConfig.key,
        DEBUG: process.env.DEBUG || 'true', // Enable debugging output
      },
      // Do not detach - keep stdio connected to parent
      stdio: ['ignore', 'pipe', 'pipe'],
    });

    const pid = childProcess.pid || 0;

    // Track process status
    processStatus.set(pid, {
      lastActivity: Date.now(),
      taskId: task.id,
    });

    // Pipe stdout with task ID prefix
    childProcess.stdout?.on('data', (data) => {
      const lines = data.toString().trim().split('\n');
      for (const line of lines) {
        if (line) {
          // Log to console with [Task ID] prefix
          console.log(`[Task ${task.id}] ${line}`);
        }
      }
      // Update last activity
      if (processStatus.has(pid)) {
        processStatus.get(pid)!.lastActivity = Date.now();
      }
    });

    // Pipe stderr with task ID prefix
    childProcess.stderr?.on('data', (data) => {
      const lines = data.toString().trim().split('\n');
      for (const line of lines) {
        if (line) {
          // Use yellow color for warnings, red for errors
          const color = line.includes('WARN') ? '\x1b[33m' : '\x1b[31m';
          // Log to console with [Task ID] prefix in appropriate color
          console.error(`${color}[Task ${task.id}] ${line}\x1b[0m`);
        }
      }
      // Update last activity
      if (processStatus.has(pid)) {
        processStatus.get(pid)!.lastActivity = Date.now();
      }
    });

    // Handle process exit
    childProcess.on('exit', (code, signal) => {
      if (processStatus.has(pid)) {
        processStatus.get(pid)!.exitCode = code;
        processStatus.get(pid)!.exitSignal = signal;
      }

      logger.info(`Task ${task.id} process exited with code ${code}, signal ${signal}`, {
        taskId: task.id,
        pid,
        exitCode: code,
        exitSignal: signal
      });
    });

    // Register the process in the database
    await createProcess({
      pid,
      task_id: task.id,
      created_at: Date.now()
    });

    logger.info(`Task runner process started with PID ${pid}`, {
      taskId: task.id,
      pid
    });

    return pid;
  } catch (error) {
    logger.error(`Failed to start task runner for task ${task.id}`, { taskId: task.id, error });
    throw error;
  }
}

/**
 * Monitors a running process and returns detailed status
 */
export async function getProcessStatus(pid: number): Promise<{
  isRunning: boolean;
  memoryUsage?: string;
  cpuUsage?: string;
  uptime?: string;
  lastActivity?: number;
  exitCode?: number | null;
  exitSignal?: string | null;
}> {
  try {
    // Check if process is running
    const isRunning = await isProcessRunning(pid);

    // Get stored status info
    const status = processStatus.get(pid);

    if (!isRunning) {
      return {
        isRunning: false,
        lastActivity: status?.lastActivity,
        exitCode: status?.exitCode,
        exitSignal: status?.exitSignal
      };
    }

    // For Unix-like systems, use 'ps' command to get detailed process stats
    const { stdout } = await execa('ps', ['-p', pid.toString(), '-o', 'pid,ppid,%cpu,%mem,etime,rss,vsz']);

    // Parse the output
    const lines = stdout.trim().split('\n');
    if (lines.length < 2) {
      return {
        isRunning: true,
        lastActivity: status?.lastActivity
      };
    }

    const stats = lines[1].trim().split(/\s+/);

    return {
      isRunning: true,
      cpuUsage: stats[2] ? `${stats[2]}%` : undefined,
      memoryUsage: stats[3] ? `${stats[3]}%` : undefined,
      uptime: stats[4] || undefined,
      lastActivity: status?.lastActivity
    };
  } catch (error) {
    logger.error(`Failed to get status for process ${pid}`, { pid, error });
    return { isRunning: false };
  }
}

/**
 * Checks if a process with the given PID is running
 */
export async function isProcessRunning(pid: number): Promise<boolean> {
  try {
    // On Unix-like systems, we can check if a process exists by sending signal 0
    process.kill(pid, 0);
    return true;
  } catch (error) {
    // If this fails, the process doesn't exist
    return false;
  }
}

/**
 * Kills a process with the given PID
 */
export async function killProcess(pid: number, processId: string): Promise<boolean> {
  try {
    logger.info(`Attempting to kill process ${pid}`, { pid, processId });

    // Check if the process is running before attempting to kill it
    if (await isProcessRunning(pid)) {
      process.kill(pid);
      logger.info(`Process ${pid} killed successfully`, { pid, processId });
    } else {
      logger.info(`Process ${pid} was not running`, { pid, processId });
    }

    // Clean up in-memory status
    processStatus.delete(pid);

    // Remove the process from the database
    await deleteProcess(processId);
    logger.info(`Process ${processId} removed from database`, { pid, processId });

    return true;
  } catch (error) {
    logger.error(`Failed to kill process ${pid}`, { pid, processId, error });

    // Still try to remove from database even if process kill failed
    try {
      await deleteProcess(processId);
      logger.info(`Process ${processId} removed from database despite kill failure`, { pid, processId });
    } catch (dbError) {
      logger.error(`Failed to remove process ${processId} from database`, { pid, processId, error: dbError });
    }

    return false;
  }
} 