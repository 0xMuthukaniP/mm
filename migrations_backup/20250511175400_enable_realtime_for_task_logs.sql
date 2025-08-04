-- Enable Realtime for task logs
-- Create a publication specifically for task logs
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime FOR TABLE task_logs;

-- Set the replication identity to FULL for task_logs to ensure all data is included in change events
ALTER TABLE task_logs REPLICA IDENTITY FULL; 