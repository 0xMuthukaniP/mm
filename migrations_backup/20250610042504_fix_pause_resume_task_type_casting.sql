-- Fix type casting issues in pause_task and resume_task functions when calling add_task_state_with_logs
-- Explicitly cast parameters to the correct types

-- Fix pause_task function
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
    'PAUSED'::task_status,
    runner_id,
    NULL::JSONB,
    json_build_object('reason', p_reason)::JSONB,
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

-- Fix resume_task function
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
    'QUEUED'::task_status,
    NULL::TEXT,
    NULL::JSONB,
    json_build_object('reason', p_reason)::JSONB,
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

COMMENT ON FUNCTION pause_task IS 'Pauses an active task. Fixed type casting issues.';
COMMENT ON FUNCTION resume_task IS 'Resumes a paused task. Fixed type casting issues.'; 
