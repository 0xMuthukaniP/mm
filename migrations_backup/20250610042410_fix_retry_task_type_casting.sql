-- Fix type casting issues in retry_task function when calling add_task_state_with_logs
-- Explicitly cast parameters to the correct types

CREATE OR REPLACE FUNCTION retry_task(
  p_task_id BIGINT,
  p_reason TEXT DEFAULT 'Retried by user'
) RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
  current_error_count INTEGER;
  task_max_retries INTEGER;  -- Renamed to avoid ambiguity
  task_user_id UUID;
BEGIN
  -- Get current task information
  SELECT status, error_count, max_retries, user_id 
  INTO current_status, current_error_count, task_max_retries, task_user_id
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
  IF task_max_retries IS NOT NULL AND current_error_count >= task_max_retries THEN
    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, task_max_retries;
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
    'QUEUED'::task_status,    -- Explicitly cast to task_status
    NULL::TEXT,               -- Explicitly cast to TEXT
    NULL::JSONB,              -- Explicitly cast to JSONB
    json_build_object(
      'reason', p_reason,
      'retry_attempt', current_error_count + 1,
      'max_retries', task_max_retries
    )::JSONB,                 -- Explicitly cast to JSONB
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || 
                   CASE WHEN task_max_retries IS NOT NULL THEN '/' || task_max_retries::TEXT ELSE '' END || ')',
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object(
          'reason', p_reason, 
          'previous_status', current_status,
          'retry_attempt', current_error_count + 1,
          'max_retries', task_max_retries
        )
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION retry_task IS 'Retries a failed task by resetting its status to QUEUED. Fixed ambiguous column reference and type casting issues.'; 
