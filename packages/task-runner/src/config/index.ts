import { SupabaseConfig, TaskRunnerConfig } from '../types';
import { loadEnvironmentVariables, getEnvVar, getEnvNumber } from '@stardust-labs/shared/dist/config/env-loader';

// Load environment variables
loadEnvironmentVariables('Task Runner');

const supabaseConfig: SupabaseConfig = {
    url: getEnvVar('SUPABASE_URL', ''),
    key: getEnvVar('SUPABASE_SERVICE_KEY', ''),
    tasksTable: getEnvVar('TASKS_TABLE', 'tasks'),
    processesTable: getEnvVar('PROCESSES_TABLE', 'task_runners')
};

const taskRunnerConfig: TaskRunnerConfig = {
    heartbeatInterval: getEnvNumber('HEARTBEAT_INTERVAL', 5000)
};

// Debug log configuration
console.log('Task Runner Configuration:');
console.log('- SUPABASE_URL:', supabaseConfig.url);
console.log('- SUPABASE_SERVICE_KEY:', supabaseConfig.key ? 'SET' : 'NOT SET');
console.log('- Heartbeat Interval:', taskRunnerConfig.heartbeatInterval, 'ms');

// Validate configuration
if (!supabaseConfig.url || !supabaseConfig.key) {
    throw new Error('Supabase configuration is missing. Please check your environment variables.');
}

export default {
    supabase: supabaseConfig,
    taskRunner: taskRunnerConfig
}; 