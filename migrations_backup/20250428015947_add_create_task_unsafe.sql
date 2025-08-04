-- First, drop the functions if they already exist
DROP FUNCTION IF EXISTS create_task_unsafe;
DROP FUNCTION IF EXISTS create_task;

-- Create function to create a new task with initial state with specific user_id (unsafe)
CREATE OR REPLACE FUNCTION create_task_unsafe(
  p_user_id UUID,
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_wallet_group_id UUID DEFAULT NULL,
  p_target_token TEXT DEFAULT NULL,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_logs JSONB[] DEFAULT ARRAY[]::JSONB[]
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  initial_log JSONB;
BEGIN
  -- Create the task
  INSERT INTO tasks (
    type,
    priority,
    user_id,
    wallet_group_id,
    target_token,
    metadata,
    max_retries,
    dependencies
  ) VALUES (
    p_type,
    p_priority,
    p_user_id,
    p_wallet_group_id,
    p_target_token,
    p_metadata,
    p_max_retries,
    p_dependencies
  ) RETURNING id INTO task_id;
  
  -- Create default initial log if none provided
  IF p_initial_logs IS NULL OR array_length(p_initial_logs, 1) = 0 THEN
    initial_log := json_build_object(
      'level', 'info',
      'message', 'Task created',
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'context', json_build_object('task_id', task_id, 'task_type', p_type)
    );
    p_initial_logs := ARRAY[initial_log];
  END IF;
  
  -- Add initial state with logs
  PERFORM add_task_state_with_logs(
    task_id,
    'SUBMITTED',
    NULL,
    NULL,
    NULL,
    p_initial_logs
  );
  
  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

-- Modify the existing create_task function to be a wrapper around create_task_unsafe
CREATE OR REPLACE FUNCTION create_task(
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_wallet_group_id UUID DEFAULT NULL,
  p_target_token TEXT DEFAULT NULL,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_logs JSONB[] DEFAULT ARRAY[]::JSONB[]
) RETURNS BIGINT AS $$
BEGIN
  RETURN create_task_unsafe(
    auth.uid(),
    p_type,
    p_priority,
    p_wallet_group_id,
    p_target_token,
    p_metadata,
    p_max_retries,
    p_dependencies,
    p_initial_logs
  );
END;
$$ LANGUAGE plpgsql; 