-- Restore missing add_task_state_with_logs function
-- This function was accidentally removed in 20250428000000_recreate_task_system.sql

CREATE OR REPLACE FUNCTION add_task_state_with_logs(
  p_task_id BIGINT,
  p_status task_status,
  p_executor TEXT,
  p_req JSONB,
  p_res JSONB,
  p_logs JSONB[]
) RETURNS BIGINT AS $$
DECLARE
  state_id BIGINT;
BEGIN
  -- Insert the task state
  INSERT INTO task_states (task_id, status, executor, req, res)
  VALUES (p_task_id, p_status, p_executor, p_req, p_res)
  RETURNING id INTO state_id;
  
  -- Insert logs if provided
  IF p_logs IS NOT NULL AND array_length(p_logs, 1) > 0 THEN
    FOR i IN 1..array_length(p_logs, 1) LOOP
      INSERT INTO task_logs (
        task_state_id,
        level,
        message,
        timestamp,
        context,
        stack
      )
      VALUES (
        state_id,
        (p_logs[i]->>'level')::log_level,
        p_logs[i]->>'message',
        COALESCE((p_logs[i]->>'timestamp')::BIGINT, (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT),
        p_logs[i]->'context',
        p_logs[i]->>'stack'
      );
    END LOOP;
  END IF;
  
  -- Update the task status
  UPDATE tasks SET status = p_status WHERE id = p_task_id;
  
  RETURN state_id;
END;
$$ LANGUAGE plpgsql;

-- Grant execute permissions
GRANT EXECUTE ON FUNCTION add_task_state_with_logs(BIGINT, task_status, TEXT, JSONB, JSONB, JSONB[]) TO authenticated;
GRANT EXECUTE ON FUNCTION add_task_state_with_logs(BIGINT, task_status, TEXT, JSONB, JSONB, JSONB[]) TO service_role;

COMMENT ON FUNCTION add_task_state_with_logs IS 'Adds a task state with associated logs and updates the task status'; 
