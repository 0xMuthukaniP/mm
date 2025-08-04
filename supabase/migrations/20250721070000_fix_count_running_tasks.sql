-- Fix count_running_tasks to only count tasks where the LATEST state is IN_PROGRESS
CREATE OR REPLACE FUNCTION count_running_tasks()
RETURNS INTEGER
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM tasks t
        WHERE EXISTS (
            SELECT 1 
            FROM task_states ts1
            WHERE ts1.task_id = t.id
            AND ts1.status = 'IN_PROGRESS'
            AND ts1.timestamp = (
                SELECT MAX(ts2.timestamp)
                FROM task_states ts2
                WHERE ts2.task_id = t.id
            )
        )
    );
END;
$$;