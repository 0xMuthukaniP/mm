-- Create wallet groups tables first
CREATE TABLE wallet_groups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE wallets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  address TEXT NOT NULL,
  name TEXT,
  wallet_group_id UUID NOT NULL REFERENCES wallet_groups(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  private_key_encrypted TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(address, user_id)
);

-- Create RLS policies for wallet tables
ALTER TABLE wallet_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;

CREATE POLICY wallet_groups_user_policy ON wallet_groups
  FOR ALL USING (user_id = auth.uid());

CREATE POLICY wallets_user_policy ON wallets
  FOR ALL USING (user_id = auth.uid());

-- Create task status enum
CREATE TYPE task_status AS ENUM (
  'SUBMITTED',
  'IN_PROGRESS',
  'CANCELLED',
  'ERRORED',
  'SUCCESS'
);

-- Create task type enum
CREATE TYPE task_type AS ENUM (
  'token-release',
  'token-snipe',
  'batch-buy',
  'batch-sell',
  'auto-maker',
  'random-trading',
  'address-gen',
  'auto-transfer',
  'sol-transfer',
  'token-transfer',
  'script-execution'
);

-- Create log level enum
CREATE TYPE log_level AS ENUM (
  'debug',
  'info',
  'warning',
  'error'
);

-- Create tasks table
CREATE TABLE tasks (
  id BIGSERIAL PRIMARY KEY,
  created_time BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  updated_time BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  status task_status NOT NULL DEFAULT 'SUBMITTED',
  type task_type NOT NULL,
  priority INTEGER NOT NULL DEFAULT 5, -- 0-10, higher priority first
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  wallet_group_id UUID REFERENCES wallet_groups(id),
  target_token TEXT,
  
  -- Task metadata as JSONB to store flexible data
  metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
  
  -- Progress and result
  progress INTEGER DEFAULT 0, -- 0-100 percentage
  result JSONB DEFAULT NULL,
  
  -- Error handling
  error_count INTEGER DEFAULT 0,
  max_retries INTEGER DEFAULT 3,
  estimated_completion_time BIGINT,
  
  -- Dependencies (array of task IDs)
  dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  
  -- Add a JSON array to store task runner process information
  process_info JSONB DEFAULT NULL
);

-- Create task_states table to track state history
CREATE TABLE task_states (
  id BIGSERIAL PRIMARY KEY,
  task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  timestamp BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  status task_status NOT NULL,
  executor TEXT, -- Task runner ID
  
  -- Request and response data
  req JSONB DEFAULT NULL,
  res JSONB DEFAULT NULL,
  
  -- Logs will be stored in a separate table for better performance
  CONSTRAINT fk_task FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
);

-- Create logs table for detailed logging
CREATE TABLE task_logs (
  id BIGSERIAL PRIMARY KEY,
  task_state_id BIGINT NOT NULL REFERENCES task_states(id) ON DELETE CASCADE,
  level log_level NOT NULL,
  message TEXT NOT NULL,
  timestamp BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  context JSONB DEFAULT NULL,
  stack TEXT,
  
  CONSTRAINT fk_task_state FOREIGN KEY (task_state_id) REFERENCES task_states(id) ON DELETE CASCADE
);

-- Create task_runner table to track active task runners
CREATE TABLE task_runners (
  id TEXT PRIMARY KEY, -- Task runner unique ID
  process_id INTEGER NOT NULL, -- OS process ID
  task_id BIGINT REFERENCES tasks(id) ON DELETE SET NULL,
  started_at BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  last_heartbeat BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
  status TEXT NOT NULL DEFAULT 'active',
  metadata JSONB DEFAULT '{}'::JSONB
);

-- Create indexes for better query performance
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_tasks_type ON tasks(type);
CREATE INDEX idx_task_states_task_id ON task_states(task_id);
CREATE INDEX idx_task_logs_task_state_id ON task_logs(task_state_id);
CREATE INDEX idx_task_runners_task_id ON task_runners(task_id);

-- Add a trigger to update the updated_time field automatically
CREATE OR REPLACE FUNCTION update_task_updated_time()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_task_updated_time
BEFORE UPDATE ON tasks
FOR EACH ROW
EXECUTE FUNCTION update_task_updated_time();

-- Create a function to add a task state with logs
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

-- Create function to create a new task with initial state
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
    auth.uid(),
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

-- Create RLS policies
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_runners ENABLE ROW LEVEL SECURITY;

-- Users can only see their own tasks
CREATE POLICY tasks_user_policy ON tasks
  FOR ALL USING (user_id = auth.uid());

-- For task states, logs, and runners we'll allow system access
-- but restrict user access to only their tasks
CREATE POLICY task_states_user_policy ON task_states
  FOR ALL USING (
    task_id IN (SELECT id FROM tasks WHERE user_id = auth.uid())
    OR auth.role() = 'service_role'
  );

CREATE POLICY task_logs_user_policy ON task_logs
  FOR ALL USING (
    task_state_id IN (
      SELECT ts.id FROM task_states ts
      JOIN tasks t ON ts.task_id = t.id
      WHERE t.user_id = auth.uid()
    )
    OR auth.role() = 'service_role'
  );

CREATE POLICY task_runners_service_policy ON task_runners
  FOR ALL USING (auth.role() = 'service_role');

CREATE POLICY task_runners_user_read_policy ON task_runners
  FOR SELECT USING (
    task_id IN (SELECT id FROM tasks WHERE user_id = auth.uid())
  );

-- Function to register a task runner
CREATE OR REPLACE FUNCTION register_task_runner(
  p_runner_id TEXT,
  p_process_id INTEGER,
  p_metadata JSONB DEFAULT '{}'::JSONB
) RETURNS TEXT AS $$
BEGIN
  INSERT INTO task_runners (id, process_id, metadata)
  VALUES (p_runner_id, p_process_id, p_metadata)
  ON CONFLICT (id) 
  DO UPDATE SET 
    process_id = p_process_id,
    last_heartbeat = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
    metadata = p_metadata;
  
  RETURN p_runner_id;
END;
$$ LANGUAGE plpgsql;

-- Function to update task runner heartbeat
CREATE OR REPLACE FUNCTION update_task_runner_heartbeat(
  p_runner_id TEXT
) RETURNS BOOLEAN AS $$
BEGIN
  UPDATE task_runners 
  SET last_heartbeat = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_runner_id;
  
  RETURN FOUND;
END;
$$ LANGUAGE plpgsql;

-- Function to assign a task to a runner
CREATE OR REPLACE FUNCTION assign_task_to_runner(
  p_task_id BIGINT,
  p_runner_id TEXT
) RETURNS BOOLEAN AS $$
BEGIN
  -- Check if the task is in SUBMITTED status
  IF NOT EXISTS (SELECT 1 FROM tasks WHERE id = p_task_id AND status = 'SUBMITTED') THEN
    RETURN FALSE;
  END IF;
  
  -- Check if the runner exists and is active
  IF NOT EXISTS (SELECT 1 FROM task_runners WHERE id = p_runner_id AND status = 'active') THEN
    RETURN FALSE;
  END IF;
  
  -- Assign the task to the runner
  UPDATE task_runners SET task_id = p_task_id WHERE id = p_runner_id;
  
  -- Add a state transition
  PERFORM add_task_state_with_logs(
    p_task_id,
    'IN_PROGRESS',
    p_runner_id,
    NULL,
    NULL,
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task assigned to runner ' || p_runner_id,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('runner_id', p_runner_id)
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to find and assign highest priority task to a runner
CREATE OR REPLACE FUNCTION assign_next_task_to_runner(
  p_runner_id TEXT
) RETURNS BIGINT AS $$
DECLARE
  next_task_id BIGINT;
BEGIN
  -- Find the highest priority task that is in SUBMITTED status
  SELECT id INTO next_task_id
  FROM tasks
  WHERE status = 'SUBMITTED'
  AND (
    -- Check if any dependencies exist
    array_length(dependencies, 1) IS NULL 
    OR 
    -- Or if they all have status SUCCESS
    NOT EXISTS (
      SELECT 1 FROM tasks dependent
      WHERE dependent.id = ANY(tasks.dependencies)
      AND dependent.status != 'SUCCESS'
    )
  )
  ORDER BY priority DESC, created_time ASC
  LIMIT 1;
  
  -- If no task found, return null
  IF next_task_id IS NULL THEN
    RETURN NULL;
  END IF;
  
  -- Assign the task to the runner
  IF assign_task_to_runner(next_task_id, p_runner_id) THEN
    RETURN next_task_id;
  ELSE
    RETURN NULL;
  END IF;
END;
$$ LANGUAGE plpgsql;

-- Function to mark a task as complete
CREATE OR REPLACE FUNCTION complete_task(
  p_task_id BIGINT,
  p_runner_id TEXT,
  p_success BOOLEAN,
  p_result JSONB DEFAULT NULL,
  p_progress INTEGER DEFAULT 100,
  p_logs JSONB[] DEFAULT NULL
) RETURNS BOOLEAN AS $$
DECLARE
  task_status task_status;
  log_message TEXT;
BEGIN
  -- Determine the new status
  IF p_success THEN
    task_status := 'SUCCESS';
    log_message := 'Task completed successfully';
  ELSE
    task_status := 'ERRORED';
    log_message := 'Task failed';
  END IF;
  
  -- Create default log if none provided
  IF p_logs IS NULL OR array_length(p_logs, 1) = 0 THEN
    p_logs := ARRAY[
      json_build_object(
        'level', CASE WHEN p_success THEN 'info' ELSE 'error' END,
        'message', log_message,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('runner_id', p_runner_id, 'result', p_result)
      )
    ]::JSONB[];
  END IF;
  
  -- Update the task
  UPDATE tasks 
  SET 
    status = task_status,
    progress = p_progress,
    result = p_result,
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    task_status,
    p_runner_id,
    NULL,
    p_result,
    p_logs
  );
  
  -- Unassign the runner
  UPDATE task_runners 
  SET task_id = NULL 
  WHERE id = p_runner_id AND task_id = p_task_id;
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to cancel a task
CREATE OR REPLACE FUNCTION cancel_task(
  p_task_id BIGINT,
  p_reason TEXT DEFAULT 'Cancelled by user'
) RETURNS BOOLEAN AS $$
DECLARE
  runner_id TEXT;
BEGIN
  -- Get the current runner ID if task is in progress
  SELECT tr.id INTO runner_id
  FROM task_runners tr
  WHERE tr.task_id = p_task_id;
  
  -- Update the task status
  UPDATE tasks SET status = 'CANCELLED' WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    'CANCELLED',
    runner_id,
    NULL,
    NULL,
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task cancelled: ' || p_reason,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('reason', p_reason)
      )
    ]::JSONB[]
  );
  
  -- Unassign from any runner
  IF runner_id IS NOT NULL THEN
    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;
  END IF;
  
  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- View to get the latest state for each task
CREATE VIEW tasks_with_latest_state AS
SELECT 
  t.*,
  ts.status AS latest_status,
  ts.timestamp AS latest_status_timestamp,
  ts.executor AS latest_executor,
  ts.req AS latest_req,
  ts.res AS latest_res
FROM 
  tasks t
LEFT JOIN LATERAL (
  SELECT * FROM task_states
  WHERE task_id = t.id
  ORDER BY timestamp DESC
  LIMIT 1
) ts ON true;

-- View to get active tasks for a user
CREATE VIEW active_user_tasks AS
SELECT *
FROM tasks_with_latest_state
WHERE status IN ('SUBMITTED', 'IN_PROGRESS')
ORDER BY priority DESC, created_time ASC;

-- View to get completed tasks for a user
CREATE VIEW completed_user_tasks AS
SELECT *
FROM tasks_with_latest_state
WHERE status IN ('SUCCESS', 'CANCELLED', 'ERRORED')
ORDER BY updated_time DESC;

-- View to get task runners with their current assigned task
CREATE VIEW task_runners_with_tasks AS
SELECT 
  tr.*,
  t.id AS current_task_id,
  t.type AS current_task_type,
  t.status AS current_task_status,
  t.progress AS current_task_progress,
  t.updated_time AS current_task_updated,
  extract(epoch from now()) * 1000 - tr.last_heartbeat AS heartbeat_age_ms
FROM 
  task_runners tr
LEFT JOIN tasks t ON tr.task_id = t.id;

-- View to get inactive runners (no heartbeat for over 30 seconds)
CREATE VIEW inactive_runners AS
SELECT *
FROM task_runners_with_tasks
WHERE extract(epoch from now()) * 1000 - last_heartbeat > 30000;

-- Create triggers for realtime subscriptions
CREATE OR REPLACE FUNCTION on_task_update()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_time := (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT;
  
  -- Notify subscribers about the change
  PERFORM pg_notify(
    'task_updates',
    json_build_object(
      'task_id', NEW.id,
      'status', NEW.status,
      'user_id', NEW.user_id,
      'progress', NEW.progress
    )::text
  );
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER task_update_trigger
BEFORE UPDATE ON tasks
FOR EACH ROW
EXECUTE FUNCTION on_task_update();

-- Create trigger for task state changes
CREATE OR REPLACE FUNCTION on_task_state_change()
RETURNS TRIGGER AS $$
BEGIN
  -- Notify subscribers about state change
  PERFORM pg_notify(
    'task_state_changes',
    json_build_object(
      'task_id', NEW.task_id,
      'status', NEW.status,
      'timestamp', NEW.timestamp
    )::text
  );
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER task_state_change_trigger
AFTER INSERT ON task_states
FOR EACH ROW
EXECUTE FUNCTION on_task_state_change();
