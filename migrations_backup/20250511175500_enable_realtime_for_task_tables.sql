-- Enable Realtime for all task-related tables
-- This migration builds upon 20250511175400_enable_realtime_for_task_logs.sql to include all task tables

-- Update the publication to include all task-related tables
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime FOR TABLE tasks, task_states, task_logs;

-- Set replica identity to FULL for tasks and task_states tables to ensure all data is included in change events
-- (task_logs already set in previous migration)
ALTER TABLE tasks REPLICA IDENTITY FULL;
ALTER TABLE task_states REPLICA IDENTITY FULL; 