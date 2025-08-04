-- Fix the GROUP BY issue in task query functions
DROP FUNCTION IF EXISTS get_task_by_id;
DROP FUNCTION IF EXISTS get_my_task_by_id;

-- Create a function to get task by ID with all related states and logs
CREATE OR REPLACE FUNCTION get_task_by_id(
  p_task_id BIGINT
) RETURNS JSON AS $$
DECLARE
  task_json JSON;
  states_json JSON;
  task_record RECORD;
  task_states RECORD;
  result JSON;
BEGIN
  -- Get the task record
  SELECT * INTO task_record FROM tasks WHERE id = p_task_id;
  
  -- Return null if task not found
  IF task_record IS NULL THEN
    RETURN NULL;
  END IF;
  
  -- Convert task to JSON
  task_json = row_to_json(task_record);
  
  -- Get task states with logs as a nested JSON structure
  WITH states_with_logs AS (
    SELECT 
      ts.id,
      ts.task_id,
      ts.timestamp,
      ts.status,
      ts.executor,
      ts.req,
      ts.res,
      COALESCE(
        (
          SELECT json_agg(
            json_build_object(
              'id', tl.id,
              'task_state_id', tl.task_state_id,
              'level', tl.level,
              'message', tl.message,
              'timestamp', tl.timestamp,
              'context', tl.context,
              'stack', tl.stack
            )
            ORDER BY tl.timestamp ASC
          )
          FROM task_logs tl
          WHERE tl.task_state_id = ts.id
        ),
        '[]'::json
      ) AS logs
    FROM task_states ts
    WHERE ts.task_id = p_task_id
    ORDER BY ts.timestamp ASC
  )
  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json
  FROM states_with_logs;
  
  -- Handle null states
  IF states_json IS NULL THEN
    states_json = '[]'::json;
  END IF;
  
  -- Combine task and states into a single JSON object
  result = json_build_object(
    'task', task_json,
    'states', states_json
  );
  
  RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Create a version that ensures row-level security
CREATE OR REPLACE FUNCTION get_my_task_by_id(
  p_task_id BIGINT
) RETURNS JSON AS $$
DECLARE
  task_json JSON;
  states_json JSON;
  task_record RECORD;
  task_states RECORD;
  result JSON;
BEGIN
  -- Get the task record with user_id check for security
  SELECT * INTO task_record FROM tasks WHERE id = p_task_id AND user_id = auth.uid();
  
  -- Return null if task not found or not owned by user
  IF task_record IS NULL THEN
    RETURN NULL;
  END IF;
  
  -- Convert task to JSON
  task_json = row_to_json(task_record);
  
  -- Get task states with logs as a nested JSON structure
  WITH states_with_logs AS (
    SELECT 
      ts.id,
      ts.task_id,
      ts.timestamp,
      ts.status,
      ts.executor,
      ts.req,
      ts.res,
      COALESCE(
        (
          SELECT json_agg(
            json_build_object(
              'id', tl.id,
              'task_state_id', tl.task_state_id,
              'level', tl.level,
              'message', tl.message,
              'timestamp', tl.timestamp,
              'context', tl.context,
              'stack', tl.stack
            )
            ORDER BY tl.timestamp ASC
          )
          FROM task_logs tl
          WHERE tl.task_state_id = ts.id
        ),
        '[]'::json
      ) AS logs
    FROM task_states ts
    WHERE ts.task_id = p_task_id
    ORDER BY ts.timestamp ASC
  )
  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json
  FROM states_with_logs;
  
  -- Handle null states
  IF states_json IS NULL THEN
    states_json = '[]'::json;
  END IF;
  
  -- Combine task and states into a single JSON object
  result = json_build_object(
    'task', task_json,
    'states', states_json
  );
  
  RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Comment on functions
COMMENT ON FUNCTION get_task_by_id IS 'Gets a task by ID with all related states and logs. For admin/service use only.';
COMMENT ON FUNCTION get_my_task_by_id IS 'Gets a task by ID with all related states and logs, with row-level security applied. For authenticated users to access their own tasks.'; 