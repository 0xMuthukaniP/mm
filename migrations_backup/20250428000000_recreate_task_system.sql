-- First, drop all related functions and types
DROP FUNCTION IF EXISTS pause_task(BIGINT, TEXT);
DROP FUNCTION IF EXISTS resume_task(BIGINT, TEXT);
DROP FUNCTION IF EXISTS retry_task(BIGINT, TEXT);
DROP TYPE IF EXISTS task_status CASCADE;

-- Recreate task_status enum with all required states
CREATE TYPE task_status AS ENUM (
  'SUBMITTED',
  'IN_PROGRESS',
  'CANCELLED',
  'ERRORED',
  'SUCCESS',
  'PAUSED',
  'RETRYING',
  'QUEUED',
  'STOPPED'
);

-- Recreate the status columns that were dropped with CASCADE
ALTER TABLE tasks ADD COLUMN status task_status NOT NULL DEFAULT 'SUBMITTED';
ALTER TABLE task_states ADD COLUMN status task_status NOT NULL;

-- Function to pause a task
CREATE OR REPLACE FUNCTION pause_task(
  p_task_id BIGINT,
  p_reason TEXT DEFAULT 'Paused by user'
) RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
  runner_id TEXT;
BEGIN
  -- Get current task status
  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;
  
  -- Only allow pausing tasks that are in progress or retrying
  IF current_status NOT IN ('IN_PROGRESS', 'RETRYING', 'QUEUED') THEN
    RAISE EXCEPTION 'Cannot pause task with status %', current_status;
  END IF;
  
  -- Get the current runner ID if task is assigned
  SELECT tr.id INTO runner_id
  FROM task_runners tr
  WHERE tr.task_id = p_task_id;
  
  -- Update the task status to paused
  UPDATE tasks 
  SET 
    status = 'PAUSED',
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    'PAUSED',
    runner_id,
    NULL,
    json_build_object('reason', p_reason),
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task paused: ' || p_reason,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('reason', p_reason, 'previous_status', current_status)
      )
    ]::JSONB[]
  );
  
  -- Unassign from runner to prevent it from being picked up
  IF runner_id IS NOT NULL THEN
    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;
  END IF;
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to resume a paused task
CREATE OR REPLACE FUNCTION resume_task(
  p_task_id BIGINT,
  p_reason TEXT DEFAULT 'Resumed by user'
) RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
BEGIN
  -- Get current task status
  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;
  
  -- Only allow resuming paused tasks
  IF current_status != 'PAUSED' THEN
    RAISE EXCEPTION 'Cannot resume task with status %', current_status;
  END IF;
  
  -- Update the task status back to queued so it can be picked up by runners
  UPDATE tasks 
  SET 
    status = 'QUEUED',
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    'QUEUED',
    NULL,
    NULL,
    json_build_object('reason', p_reason),
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task resumed: ' || p_reason,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('reason', p_reason, 'previous_status', current_status)
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to retry a failed task
CREATE OR REPLACE FUNCTION retry_task(
  p_task_id BIGINT,
  p_reason TEXT DEFAULT 'Retried by user'
) RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
  current_error_count INTEGER;
  max_retries INTEGER;
  task_user_id UUID;
BEGIN
  -- Get current task information
  SELECT status, error_count, max_retries, user_id 
  INTO current_status, current_error_count, max_retries, task_user_id
  FROM tasks WHERE id = p_task_id;
  
  -- Check if task exists
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Task % not found', p_task_id;
  END IF;
  
  -- Check user authorization
  IF task_user_id != auth.uid() THEN
    RAISE EXCEPTION 'Unauthorized to retry this task';
  END IF;
  
  -- Only allow retrying failed, cancelled, or errored tasks
  IF current_status NOT IN ('ERRORED', 'CANCELLED', 'STOPPED') THEN
    RAISE EXCEPTION 'Cannot retry task with status %', current_status;
  END IF;
  
  -- Check retry limits (if max_retries is set)
  IF max_retries IS NOT NULL AND current_error_count >= max_retries THEN
    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, max_retries;
  END IF;
  
  -- Reset task status and increment error count for tracking
  UPDATE tasks 
  SET 
    status = 'QUEUED',
    progress = 0,
    result = NULL,
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change to indicate retry
  PERFORM add_task_state_with_logs(
    p_task_id,
    'QUEUED',
    NULL,
    NULL,
    json_build_object(
      'reason', p_reason,
      'retry_attempt', current_error_count + 1,
      'max_retries', max_retries
    ),
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || 
                   CASE WHEN max_retries IS NOT NULL THEN '/' || max_retries::TEXT ELSE '' END || ')',
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object(
          'reason', p_reason, 
          'previous_status', current_status,
          'retry_attempt', current_error_count + 1,
          'max_retries', max_retries
        )
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Grant execute permissions on the new functions
GRANT EXECUTE ON FUNCTION pause_task(BIGINT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION resume_task(BIGINT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION retry_task(BIGINT, TEXT) TO authenticated;

-- Recreate tables that depend on task_status
ALTER TABLE tasks ALTER COLUMN status TYPE task_status USING status::text::task_status;
ALTER TABLE task_states ALTER COLUMN status TYPE task_status USING status::text::task_status; 
