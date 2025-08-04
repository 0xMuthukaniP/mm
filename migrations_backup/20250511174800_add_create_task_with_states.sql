-- Create function to create a new task with custom initial states
-- This allows setting custom req and res fields in the initial state
CREATE OR REPLACE FUNCTION create_task_with_states(
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_states JSONB[] DEFAULT ARRAY[]::JSONB[]
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  state JSONB;
  state_id BIGINT;
  initial_state JSONB;
BEGIN
  -- Create the task
  INSERT INTO tasks (
    type,
    priority,
    user_id,
    metadata,
    max_retries,
    dependencies
  ) VALUES (
    p_type,
    p_priority,
    auth.uid(),
    p_metadata,
    p_max_retries,
    p_dependencies
  ) RETURNING id INTO task_id;
  
  -- If no initial states provided, create a default SUBMITTED state
  IF p_initial_states IS NULL OR array_length(p_initial_states, 1) = 0 THEN
    initial_state := json_build_object(
      'status', 'SUBMITTED'::task_status,
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'req', NULL,
      'res', NULL,
      'logs', ARRAY[
        json_build_object(
          'level', 'info',
          'message', 'Task created',
          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
          'context', json_build_object('task_id', task_id, 'task_type', p_type)
        )
      ]::JSONB[]
    );
    p_initial_states := ARRAY[initial_state];
  END IF;
  
  -- Process each initial state
  FOREACH state IN ARRAY p_initial_states
  LOOP
    -- Add state with logs
    state_id := add_task_state_with_logs(
      task_id,
      (state->>'status')::task_status,
      state->>'executor',
      state->'req',
      state->'res',
      COALESCE((state->'logs')::JSONB[], ARRAY[]::JSONB[])
    );
  END LOOP;
  
  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

-- Create an unsafe version of create_task_with_states that allows specifying the user_id
CREATE OR REPLACE FUNCTION create_task_with_states_unsafe(
  p_user_id UUID,
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_states JSONB[] DEFAULT ARRAY[]::JSONB[]
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  state JSONB;
  state_id BIGINT;
  initial_state JSONB;
BEGIN
  -- Create the task
  INSERT INTO tasks (
    type,
    priority,
    user_id,
    metadata,
    max_retries,
    dependencies
  ) VALUES (
    p_type,
    p_priority,
    p_user_id,
    p_metadata,
    p_max_retries,
    p_dependencies
  ) RETURNING id INTO task_id;
  
  -- If no initial states provided, create a default SUBMITTED state
  IF p_initial_states IS NULL OR array_length(p_initial_states, 1) = 0 THEN
    initial_state := json_build_object(
      'status', 'SUBMITTED'::task_status,
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'req', NULL,
      'res', NULL,
      'logs', ARRAY[
        json_build_object(
          'level', 'info',
          'message', 'Task created',
          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
          'context', json_build_object('task_id', task_id, 'task_type', p_type)
        )
      ]::JSONB[]
    );
    p_initial_states := ARRAY[initial_state];
  END IF;
  
  -- Process each initial state
  FOREACH state IN ARRAY p_initial_states
  LOOP
    -- Add state with logs
    state_id := add_task_state_with_logs(
      task_id,
      (state->>'status')::task_status,
      state->>'executor',
      state->'req',
      state->'res',
      COALESCE((state->'logs')::JSONB[], ARRAY[]::JSONB[])
    );
  END LOOP;
  
  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.';
COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'; 