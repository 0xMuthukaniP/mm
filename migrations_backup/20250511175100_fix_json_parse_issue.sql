-- Drop existing functions and recreate them with fixed JSON parsing
DROP FUNCTION IF EXISTS create_task_with_states;
DROP FUNCTION IF EXISTS create_task_with_states_unsafe;

-- Create function to create a new task with custom initial states
-- This allows setting custom req and res fields in the initial state
CREATE OR REPLACE FUNCTION create_task_with_states(
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_states TEXT DEFAULT '[]'::TEXT
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  state JSONB;
  state_id BIGINT;
  initial_state JSONB;
  parsed_states JSONB;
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
  
  -- Parse the initial states from text to JSONB
  BEGIN
    parsed_states := p_initial_states::JSONB;
  EXCEPTION WHEN OTHERS THEN
    parsed_states := '[]'::JSONB;
  END;
  
  -- If no initial states provided or not an array, create a default SUBMITTED state
  IF parsed_states IS NULL OR jsonb_typeof(parsed_states) != 'array' OR jsonb_array_length(parsed_states) = 0 THEN
    -- Add state with logs
    state_id := add_task_state_with_logs(
      task_id,
      'SUBMITTED',
      NULL,
      NULL,
      NULL,
      ARRAY[
        json_build_object(
          'level', 'info',
          'message', 'Task created',
          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
          'context', json_build_object('task_id', task_id, 'task_type', p_type)
        )
      ]::JSONB[]
    );
  ELSE
    -- Process each initial state from the JSONB array
    FOR i IN 0..jsonb_array_length(parsed_states) - 1 LOOP
      state := parsed_states->i;
      
      -- Extract logs array or create empty array if not provided
      DECLARE
        logs_array JSONB[] := ARRAY[]::JSONB[];
        log_item JSONB;
        logs_jsonb JSONB := state->'logs';
      BEGIN
        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN
          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP
            log_item := logs_jsonb->j;
            logs_array := array_append(logs_array, log_item);
          END LOOP;
        END IF;
        
        -- Add state with logs
        state_id := add_task_state_with_logs(
          task_id,
          (state->>'status')::task_status,
          state->>'executor',
          state->'req',
          state->'res',
          logs_array
        );
      END;
    END LOOP;
  END IF;
  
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
  p_initial_states TEXT DEFAULT '[]'::TEXT
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  state JSONB;
  state_id BIGINT;
  initial_state JSONB;
  parsed_states JSONB;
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
  
  -- Parse the initial states from text to JSONB
  BEGIN
    parsed_states := p_initial_states::JSONB;
  EXCEPTION WHEN OTHERS THEN
    parsed_states := '[]'::JSONB;
  END;
  
  -- If no initial states provided or not an array, create a default SUBMITTED state
  IF parsed_states IS NULL OR jsonb_typeof(parsed_states) != 'array' OR jsonb_array_length(parsed_states) = 0 THEN
    -- Add state with logs
    state_id := add_task_state_with_logs(
      task_id,
      'SUBMITTED',
      NULL,
      NULL,
      NULL,
      ARRAY[
        json_build_object(
          'level', 'info',
          'message', 'Task created',
          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
          'context', json_build_object('task_id', task_id, 'task_type', p_type)
        )
      ]::JSONB[]
    );
  ELSE
    -- Process each initial state from the JSONB array
    FOR i IN 0..jsonb_array_length(parsed_states) - 1 LOOP
      state := parsed_states->i;
      
      -- Extract logs array or create empty array if not provided
      DECLARE
        logs_array JSONB[] := ARRAY[]::JSONB[];
        log_item JSONB;
        logs_jsonb JSONB := state->'logs';
      BEGIN
        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN
          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP
            log_item := logs_jsonb->j;
            logs_array := array_append(logs_array, log_item);
          END LOOP;
        END IF;
        
        -- Add state with logs
        state_id := add_task_state_with_logs(
          task_id,
          (state->>'status')::task_status,
          state->>'executor',
          state->'req',
          state->'res',
          logs_array
        );
      END;
    END LOOP;
  END IF;
  
  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.';
COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'; 