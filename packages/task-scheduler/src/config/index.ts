import path from 'path'
import { SchedulerConfig, SupabaseConfig } from '../types'
import { loadEnvironmentVariables, getEnvVar, getEnvNumber } from '@stardust-labs/shared/dist/config/env-loader'

// Load environment variables
loadEnvironmentVariables('Task Scheduler');

// Supabase configuration
export const supabaseConfig: SupabaseConfig = {
  url: getEnvVar('SUPABASE_URL', 'https://supabase.starstarlight.work'),
  key: getEnvVar('SUPABASE_SERVICE_KEY', ''),
  tasksTable: 'tasks',
  processesTable: 'task_runners'
}

// Scheduler configuration
export const schedulerConfig: SchedulerConfig = {
  pollingInterval: getEnvNumber('TASK_SCHEDULER_POLLING_INTERVAL', 1), // 1 second default for near real-time processing
  maxConcurrentTasks: getEnvNumber('TASK_SCHEDULER_MAX_CONCURRENT_TASKS', 5), // 5 concurrent tasks default
  taskRunnerPath: getEnvVar('TASK_RUNNER_PATH', path.resolve(__dirname, '../../../task-runner/dist/index.js')),
  heartbeatTimeout: getEnvNumber('TASK_SCHEDULER_HEARTBEAT_TIMEOUT', 300) // 300 seconds (5 minutes) default for longer tasks
}

// Debug log configuration
console.log('Task Scheduler Configuration:');
console.log('- SUPABASE_URL:', supabaseConfig.url);
console.log('- SUPABASE_SERVICE_KEY:', supabaseConfig.key ? 'SET' : 'NOT SET');
console.log('- Max Concurrent Tasks:', schedulerConfig.maxConcurrentTasks);
console.log('- Polling Interval:', schedulerConfig.pollingInterval, 'seconds');

// Logger configuration
export const loggerConfig = {
  level: process.env.LOG_LEVEL || 'info',
  format: 'json'
}

// Add additional configurations here as needed
export default {
  supabase: supabaseConfig,
  scheduler: schedulerConfig,
  logger: loggerConfig
}
