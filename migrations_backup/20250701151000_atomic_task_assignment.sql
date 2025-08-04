-- Create atomic task assignment function to prevent concurrent conflicts
CREATE OR REPLACE FUNCTION assign_tasks_to_runners(
    p_max_concurrent INT,
    p_limit INT DEFAULT 10
)
RETURNS TABLE (
    task_id BIGINT,
    task_type task_type,
    task_status task_status
) AS $$
DECLARE
    v_current_running INT;
    v_available_slots INT;
BEGIN
    -- Lock the tasks table to prevent concurrent modifications
    LOCK TABLE tasks IN SHARE UPDATE EXCLUSIVE MODE;
    
    -- Count currently running tasks (IN_PROGRESS status)
    SELECT COUNT(*) INTO v_current_running
    FROM tasks
    WHERE status = 'IN_PROGRESS';
    
    -- Calculate available slots
    v_available_slots := GREATEST(0, p_max_concurrent - v_current_running);
    
    -- If no slots available, return empty
    IF v_available_slots = 0 THEN
        RETURN;
    END IF;
    
    -- Limit the number of tasks to assign
    v_available_slots := LEAST(v_available_slots, p_limit);
    
    -- Update tasks atomically and return the assigned ones
    RETURN QUERY
    WITH assignable_tasks AS (
        SELECT t.id
        FROM tasks t
        WHERE t.status IN ('SUBMITTED', 'QUEUED', 'RETRYING')
        ORDER BY 
            -- Priority order: RETRYING > SUBMITTED > QUEUED
            CASE t.status 
                WHEN 'RETRYING' THEN 1
                WHEN 'SUBMITTED' THEN 2
                WHEN 'QUEUED' THEN 3
            END,
            -- Within same status, order by priority (lower number = higher priority)
            t.priority ASC,
            -- Finally by creation time
            t.created_time ASC
        LIMIT v_available_slots
        FOR UPDATE SKIP LOCKED  -- Skip rows locked by other transactions
    ),
    updated_tasks AS (
        UPDATE tasks
        SET status = 'IN_PROGRESS',
            updated_time = EXTRACT(epoch FROM NOW()) * 1000
        FROM assignable_tasks
        WHERE tasks.id = assignable_tasks.id
        RETURNING tasks.id, tasks.type, tasks.status
    )
    SELECT * FROM updated_tasks;
END;
$$ LANGUAGE plpgsql;

-- Create function to atomically count running tasks
CREATE OR REPLACE FUNCTION count_running_tasks()
RETURNS INT AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tasks
    WHERE status = 'IN_PROGRESS';
    
    RETURN v_count;
END;
$$ LANGUAGE plpgsql STABLE;

-- Create function to safely update task status with concurrency check
CREATE OR REPLACE FUNCTION safe_update_task_status(
    p_task_id BIGINT,
    p_new_status task_status,
    p_expected_status task_status DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_row_count INT;
BEGIN
    IF p_expected_status IS NOT NULL THEN
        -- Update only if current status matches expected
        UPDATE tasks
        SET status = p_new_status,
            updated_time = EXTRACT(epoch FROM NOW()) * 1000
        WHERE id = p_task_id 
        AND status = p_expected_status;
    ELSE
        -- Update regardless of current status
        UPDATE tasks
        SET status = p_new_status,
            updated_time = EXTRACT(epoch FROM NOW()) * 1000
        WHERE id = p_task_id;
    END IF;
    
    GET DIAGNOSTICS v_row_count = ROW_COUNT;
    RETURN v_row_count > 0;
END;
$$ LANGUAGE plpgsql;

-- Add index to improve concurrent task queries
CREATE INDEX IF NOT EXISTS idx_tasks_status_priority_created 
ON tasks(status, priority, created_time) 
WHERE status IN ('SUBMITTED', 'QUEUED', 'RETRYING', 'IN_PROGRESS');

-- Comment on functions
COMMENT ON FUNCTION assign_tasks_to_runners IS 'Atomically assigns available tasks to runners, preventing concurrent conflicts';
COMMENT ON FUNCTION count_running_tasks IS 'Returns the count of currently running tasks';
COMMENT ON FUNCTION safe_update_task_status IS 'Safely updates task status with optional expected status check';