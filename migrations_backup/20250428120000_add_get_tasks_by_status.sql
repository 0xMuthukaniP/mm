-- Create function to get tasks by status array
CREATE OR REPLACE FUNCTION get_tasks_by_status(
  p_status task_status[]
) RETURNS SETOF tasks AS $$
BEGIN
  RETURN QUERY
  SELECT *
  FROM tasks
  WHERE status = ANY(p_status)
  ORDER BY priority DESC, created_time ASC;
END;
$$ LANGUAGE plpgsql; 