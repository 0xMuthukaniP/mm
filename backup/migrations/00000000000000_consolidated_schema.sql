-- =====================================================
-- CONSOLIDATED SUPABASE MIGRATION - ACCURATE SCHEMA
-- Based on actual working database export
-- For migrating market-maker database to another machine
-- =====================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- ENUMS AND TYPES
-- =====================================================

-- Log level enum
CREATE TYPE log_level AS ENUM (
  'debug',
  'info', 
  'warning',
  'error'
);

-- Network type enum
CREATE TYPE network_type AS ENUM (
  'mainnet', 
  'devnet', 
  'testnet', 
  'custom'
);

-- Task status enum with actual values from database
CREATE TYPE task_status AS ENUM (
  'SUBMITTED',
  'IN_PROGRESS',
  'CANCELLED',
  'ERRORED',
  'SUCCESS',
  'PAUSED',
  'RETRYING',
  'QUEUED',
  'STOPPED'
);

-- Task type enum with all supported task types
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
  'script-execution',
  'single-pump-swap',
  'batch-transfer',
  'pump-amm-swap'
);

-- Token status enum
CREATE TYPE token_status AS ENUM (
  'initialized',    -- Token metadata created, mint keypair generated
  'deployed',       -- Token deployed to blockchain
  'archived'        -- Token archived/removed
);

-- =====================================================
-- TABLES
-- =====================================================

-- Tasks table (actual structure from working database)
CREATE TABLE tasks (
  id bigint NOT NULL,
  created_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  updated_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  type task_type NOT NULL,
  priority integer DEFAULT 5 NOT NULL,
  user_id uuid NOT NULL,
  wallet_group_id uuid,
  target_token text,
  metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
  progress integer DEFAULT 0,
  result jsonb,
  error_count integer DEFAULT 0,
  max_retries integer DEFAULT 3,
  estimated_completion_time bigint,
  dependencies bigint[] DEFAULT ARRAY[]::bigint[],
  process_info jsonb,
  status task_status DEFAULT 'SUBMITTED'::task_status NOT NULL
);

-- Tasks sequence
CREATE SEQUENCE tasks_id_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE tasks_id_seq OWNED BY tasks.id;
ALTER TABLE ONLY tasks ALTER COLUMN id SET DEFAULT nextval('tasks_id_seq'::regclass);

-- Cleanup history table
CREATE TABLE cleanup_history (
  id bigint NOT NULL,
  cleanup_type text NOT NULL,
  items_cleaned integer DEFAULT 0 NOT NULL,
  space_freed_mb numeric,
  execution_time_ms integer,
  details jsonb DEFAULT '{}'::jsonb,
  created_at timestamp with time zone DEFAULT now()
);

CREATE SEQUENCE cleanup_history_id_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE cleanup_history_id_seq OWNED BY cleanup_history.id;
ALTER TABLE ONLY cleanup_history ALTER COLUMN id SET DEFAULT nextval('cleanup_history_id_seq'::regclass);

-- Network settings table
CREATE TABLE network_settings (
  id bigint NOT NULL,
  user_id uuid,
  is_global boolean DEFAULT false NOT NULL,
  active_network network_type DEFAULT 'devnet'::network_type NOT NULL,
  mainnet_rpc_url text,
  devnet_rpc_url text,
  testnet_rpc_url text,
  custom_rpc_url text,
  custom_network_name text,
  enable_jito_acceleration boolean DEFAULT true NOT NULL,
  enable_bloxroute_acceleration boolean DEFAULT true NOT NULL,
  priority_fee_multiplier numeric(5,2) DEFAULT 1.0 NOT NULL,
  max_priority_fee_lamports bigint DEFAULT 1000000 NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE SEQUENCE network_settings_id_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE network_settings_id_seq OWNED BY network_settings.id;
ALTER TABLE ONLY network_settings ALTER COLUMN id SET DEFAULT nextval('network_settings_id_seq'::regclass);

-- Task logs table
CREATE TABLE task_logs (
  id bigint NOT NULL,
  task_id bigint NOT NULL,
  task_state_id bigint NOT NULL,
  level log_level NOT NULL,
  message text NOT NULL,
  "timestamp" bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  context jsonb,
  stack text
);

CREATE SEQUENCE task_logs_id_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE task_logs_id_seq OWNED BY task_logs.id;
ALTER TABLE ONLY task_logs ALTER COLUMN id SET DEFAULT nextval('task_logs_id_seq'::regclass);

-- Task runners table (actual structure from working database)
CREATE TABLE task_runners (
  id text NOT NULL,
  process_id integer NOT NULL,
  task_id bigint,
  started_at bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  last_heartbeat bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  status text DEFAULT 'active'::text NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb
);

-- Task states table
CREATE TABLE task_states (
  id bigint NOT NULL,
  task_id bigint NOT NULL,
  "timestamp" bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  executor text,
  req jsonb,
  res jsonb,
  status task_status NOT NULL
);

CREATE SEQUENCE task_states_id_seq
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE task_states_id_seq OWNED BY task_states.id;
ALTER TABLE ONLY task_states ALTER COLUMN id SET DEFAULT nextval('task_states_id_seq'::regclass);

-- Tokens table
CREATE TABLE tokens (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  created_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  updated_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
  name text NOT NULL,
  symbol text NOT NULL,
  description text DEFAULT ''::text NOT NULL,
  metadata_uri text,
  image_base64 text,
  twitter text DEFAULT ''::text,
  telegram text DEFAULT ''::text,
  website text DEFAULT ''::text,
  mint_public_key text,
  mint_private_key_encrypted bytea,
  status token_status DEFAULT 'initialized'::token_status NOT NULL,
  user_id uuid NOT NULL,
  deployed_at bigint,
  deployed_tx_id text,
  bonding_curve_address text,
  used_in_tasks integer DEFAULT 0,
  last_used_at bigint
);

-- Wallet audit logs table
CREATE TABLE wallet_audit_logs (
  id uuid DEFAULT uuid_generate_v4() NOT NULL,
  wallet_id uuid NOT NULL,
  user_id uuid NOT NULL,
  action text NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamp with time zone DEFAULT now()
);

-- Wallet balances table
CREATE TABLE wallet_balances (
  id integer NOT NULL,
  wallet_id uuid NOT NULL,
  network text NOT NULL,
  sol_balance numeric(20,9) DEFAULT 0,
  token_balances jsonb DEFAULT '{}'::jsonb,
  last_updated timestamp with time zone DEFAULT now(),
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT wallet_balances_network_check CHECK ((network = ANY (ARRAY['mainnet'::text, 'devnet'::text])))
);

CREATE SEQUENCE wallet_balances_id_seq
  AS integer
  START WITH 1
  INCREMENT BY 1
  NO MINVALUE
  NO MAXVALUE
  CACHE 1;

ALTER SEQUENCE wallet_balances_id_seq OWNED BY wallet_balances.id;
ALTER TABLE ONLY wallet_balances ALTER COLUMN id SET DEFAULT nextval('wallet_balances_id_seq'::regclass);

-- Wallet groups table
CREATE TABLE wallet_groups (
  id uuid DEFAULT uuid_generate_v4() NOT NULL,
  name text NOT NULL,
  user_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

-- Wallets table
CREATE TABLE wallets (
  id uuid DEFAULT uuid_generate_v4() NOT NULL,
  name text NOT NULL,
  address text NOT NULL,
  wallet_group_id uuid NOT NULL,
  user_id uuid NOT NULL,
  wallet_key_pair_encrypted jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

-- =====================================================
-- PRIMARY KEYS
-- =====================================================

ALTER TABLE ONLY cleanup_history ADD CONSTRAINT cleanup_history_pkey PRIMARY KEY (id);
ALTER TABLE ONLY network_settings ADD CONSTRAINT network_settings_pkey PRIMARY KEY (id);
ALTER TABLE ONLY task_logs ADD CONSTRAINT task_logs_pkey PRIMARY KEY (id);
ALTER TABLE ONLY task_runners ADD CONSTRAINT task_runners_pkey PRIMARY KEY (id);
ALTER TABLE ONLY task_states ADD CONSTRAINT task_states_pkey PRIMARY KEY (id);
ALTER TABLE ONLY tasks ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);
ALTER TABLE ONLY tokens ADD CONSTRAINT tokens_pkey PRIMARY KEY (id);
ALTER TABLE ONLY wallet_audit_logs ADD CONSTRAINT wallet_audit_logs_pkey PRIMARY KEY (id);
ALTER TABLE ONLY wallet_balances ADD CONSTRAINT wallet_balances_pkey PRIMARY KEY (id);
ALTER TABLE ONLY wallet_groups ADD CONSTRAINT wallet_groups_pkey PRIMARY KEY (id);
ALTER TABLE ONLY wallets ADD CONSTRAINT wallets_pkey PRIMARY KEY (id);

-- =====================================================
-- UNIQUE CONSTRAINTS
-- =====================================================

ALTER TABLE ONLY wallet_balances ADD CONSTRAINT wallet_balances_wallet_id_network_key UNIQUE (wallet_id, network);

-- =====================================================
-- INDEXES
-- =====================================================

-- Task logs indexes
CREATE INDEX idx_task_logs_task_state_id ON task_logs USING btree (task_state_id);

-- Task runners indexes
CREATE INDEX idx_task_runners_task_id ON task_runners USING btree (task_id);

-- Task states indexes
CREATE INDEX idx_task_states_task_id ON task_states USING btree (task_id);

-- Tasks indexes
CREATE INDEX idx_tasks_status_priority_created ON tasks USING btree (status, priority, created_time) WHERE (status = ANY (ARRAY['SUBMITTED'::task_status, 'QUEUED'::task_status, 'RETRYING'::task_status, 'IN_PROGRESS'::task_status]));
CREATE INDEX idx_tasks_type ON tasks USING btree (type);
CREATE INDEX idx_tasks_user_id ON tasks USING btree (user_id);

-- Tokens indexes
CREATE INDEX idx_tokens_created_time ON tokens USING btree (created_time);
CREATE INDEX idx_tokens_mint_public_key ON tokens USING btree (mint_public_key);
CREATE INDEX idx_tokens_status ON tokens USING btree (status);
CREATE INDEX idx_tokens_user_id ON tokens USING btree (user_id);

-- Wallet balances indexes
CREATE INDEX idx_wallet_balances_last_updated ON wallet_balances USING btree (last_updated);
CREATE INDEX idx_wallet_balances_wallet_network ON wallet_balances USING btree (wallet_id, network);

-- Network settings indexes
CREATE UNIQUE INDEX unique_global_network_settings ON network_settings USING btree (is_global) WHERE (is_global = true);
CREATE UNIQUE INDEX unique_user_network_settings ON network_settings USING btree (user_id) WHERE (user_id IS NOT NULL);

-- =====================================================
-- FOREIGN KEYS
-- =====================================================

ALTER TABLE ONLY task_logs ADD CONSTRAINT task_logs_task_id_fkey FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE;
ALTER TABLE ONLY task_logs ADD CONSTRAINT task_logs_task_state_id_fkey FOREIGN KEY (task_state_id) REFERENCES task_states(id) ON DELETE CASCADE;
ALTER TABLE ONLY task_runners ADD CONSTRAINT task_runners_task_id_fkey FOREIGN KEY (task_id) REFERENCES tasks(id);
ALTER TABLE ONLY task_states ADD CONSTRAINT task_states_task_id_fkey FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE;
ALTER TABLE ONLY tokens ADD CONSTRAINT tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY wallet_audit_logs ADD CONSTRAINT wallet_audit_logs_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES wallets(id) ON DELETE CASCADE;
ALTER TABLE ONLY wallet_balances ADD CONSTRAINT wallet_balances_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES wallets(id) ON DELETE CASCADE;
ALTER TABLE ONLY wallets ADD CONSTRAINT wallets_wallet_group_id_fkey FOREIGN KEY (wallet_group_id) REFERENCES wallet_groups(id) ON DELETE CASCADE;

-- =====================================================
-- ROW LEVEL SECURITY POLICIES
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE cleanup_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE network_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_runners ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;

-- Tasks policies
CREATE POLICY "Users can view their own tasks" ON tasks FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own tasks" ON tasks FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own tasks" ON tasks FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete their own tasks" ON tasks FOR DELETE USING (auth.uid() = user_id);

-- Task states policies
CREATE POLICY "Users can view task states for their tasks" ON task_states FOR SELECT USING (
  EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_states.task_id AND tasks.user_id = auth.uid())
);
CREATE POLICY "Users can insert task states for their tasks" ON task_states FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_states.task_id AND tasks.user_id = auth.uid())
);

-- Task logs policies  
CREATE POLICY "Users can view task logs for their tasks" ON task_logs FOR SELECT USING (
  EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_logs.task_id AND tasks.user_id = auth.uid())
);
CREATE POLICY "Users can insert task logs for their tasks" ON task_logs FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM tasks WHERE tasks.id = task_logs.task_id AND tasks.user_id = auth.uid())
);

-- Task runners policies (accessible to all authenticated users)
CREATE POLICY "Authenticated users can view task runners" ON task_runners FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert task runners" ON task_runners FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update task runners" ON task_runners FOR UPDATE TO authenticated USING (true);

-- Wallet groups policies
CREATE POLICY "Users can view their own wallet groups" ON wallet_groups FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own wallet groups" ON wallet_groups FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own wallet groups" ON wallet_groups FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete their own wallet groups" ON wallet_groups FOR DELETE USING (auth.uid() = user_id);

-- Wallets policies
CREATE POLICY "Users can view their own wallets" ON wallets FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own wallets" ON wallets FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update their own wallets" ON wallets FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete their own wallets" ON wallets FOR DELETE USING (auth.uid() = user_id);

-- Wallet audit logs policies
CREATE POLICY "Users can view their own wallet audit logs" ON wallet_audit_logs FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own wallet audit logs" ON wallet_audit_logs FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Wallet balances policies
CREATE POLICY "Users can only access their own wallet balances" ON wallet_balances FOR ALL USING (
  wallet_id IN (SELECT id FROM wallets WHERE user_id = auth.uid())
);

-- Tokens policies
CREATE POLICY "tokens_user_policy" ON tokens USING (user_id = auth.uid());

-- Network settings policies
CREATE POLICY "Users can view their own network settings" ON network_settings FOR SELECT USING (
  user_id = auth.uid() OR (is_global = true AND user_id IS NULL)
);
CREATE POLICY "Users can insert their own network settings" ON network_settings FOR INSERT WITH CHECK (
  user_id = auth.uid() OR (is_global = true AND user_id IS NULL)
);
CREATE POLICY "Users can update their own network settings" ON network_settings FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can delete their own network settings" ON network_settings FOR DELETE USING (user_id = auth.uid());

-- =====================================================
-- REPLICA IDENTITY FOR REALTIME
-- =====================================================

ALTER TABLE ONLY tasks REPLICA IDENTITY FULL;

-- =====================================================
-- COMMENTS
-- =====================================================

COMMENT ON TYPE task_type IS 'Task types for the market maker system. Updated to include batch-transfer (批量转账) and pump-amm-swap (AMM交换) task types.';
COMMENT ON TABLE tasks IS 'Tasks table updated to support batch-transfer and pump-amm-swap operations';
COMMENT ON TABLE tokens IS 'Stores pre-initialized tokens with metadata and mint keypairs before blockchain deployment';
COMMENT ON COLUMN tokens.mint_private_key_encrypted IS 'Encrypted private key using the same encryption as wallets table';
COMMENT ON COLUMN tokens.metadata_uri IS 'IPFS URI pointing to uploaded token metadata JSON';
COMMENT ON COLUMN tokens.used_in_tasks IS 'Counter tracking how many tasks have used this token';

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Function to add task state with logs
CREATE FUNCTION public.add_task_state_with_logs(p_task_id bigint, p_status public.task_status, p_executor text, p_req jsonb, p_res jsonb, p_logs jsonb[]) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
        task_id,
        task_state_id,
        level,
        message,
        timestamp,
        context,
        stack
      )
      VALUES (
        p_task_id,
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
$$;

-- Function to assign tasks to runners
CREATE FUNCTION public.assign_tasks_to_runners(p_max_concurrent integer, p_limit integer DEFAULT 10) RETURNS TABLE(id bigint, type public.task_type, status public.task_status)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_current_running INT;
    v_available_slots INT;
BEGIN
    LOCK TABLE tasks IN SHARE UPDATE EXCLUSIVE MODE;
    
    SELECT COUNT(*) INTO v_current_running
    FROM tasks
    WHERE tasks.status = 'IN_PROGRESS';
    
    v_available_slots := GREATEST(0, p_max_concurrent - v_current_running);
    
    IF v_available_slots = 0 THEN
        RETURN;
    END IF;
    
    v_available_slots := LEAST(v_available_slots, p_limit);
    
    RETURN QUERY
    WITH assignable_tasks AS (
        SELECT t.id
        FROM tasks t
        WHERE t.status IN ('SUBMITTED', 'QUEUED', 'RETRYING')
        ORDER BY 
            CASE t.status 
                WHEN 'RETRYING' THEN 1
                WHEN 'SUBMITTED' THEN 2
                WHEN 'QUEUED' THEN 3
            END,
            t.priority ASC,
            t.created_time ASC
        LIMIT v_available_slots
        FOR UPDATE SKIP LOCKED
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
$$;

-- Function to safely update task status
CREATE FUNCTION public.safe_update_task_status(p_task_id bigint, p_new_status public.task_status, p_expected_status public.task_status DEFAULT NULL::public.task_status) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  current_status public.task_status;
BEGIN
  -- Get current status
  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;
  
  -- Check if task exists
  IF NOT FOUND THEN
    RETURN FALSE;
  END IF;
  
  -- Check expected status if provided
  IF p_expected_status IS NOT NULL AND current_status != p_expected_status THEN
    RETURN FALSE;
  END IF;
  
  -- Update status
  UPDATE tasks SET status = p_new_status WHERE id = p_task_id;
  
  RETURN TRUE;
END;
$$;

-- Function to create task
CREATE FUNCTION public.create_task_unsafe(p_user_id uuid, p_type public.task_type, p_priority integer DEFAULT 5, p_wallet_group_id uuid DEFAULT NULL::uuid, p_target_token text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb, p_max_retries integer DEFAULT 3, p_dependencies bigint[] DEFAULT ARRAY[]::bigint[], p_initial_logs jsonb[] DEFAULT ARRAY[]::jsonb[]) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
  task_id BIGINT;
BEGIN
  -- Insert the task
  INSERT INTO tasks (
    type,
    priority,
    user_id,
    wallet_group_id,
    target_token,
    metadata,
    max_retries,
    dependencies,
    status
  ) VALUES (
    p_type,
    p_priority,
    p_user_id,
    p_wallet_group_id,
    p_target_token,
    p_metadata,
    p_max_retries,
    p_dependencies,
    'SUBMITTED'
  ) RETURNING id INTO task_id;
  
  RETURN task_id;
END;
$$;

-- Function to create task (safe version)
CREATE FUNCTION public.create_task(p_type public.task_type, p_priority integer DEFAULT 5, p_wallet_group_id uuid DEFAULT NULL::uuid, p_target_token text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb, p_max_retries integer DEFAULT 3, p_dependencies bigint[] DEFAULT ARRAY[]::bigint[], p_initial_logs jsonb[] DEFAULT ARRAY[]::jsonb[]) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
$$;

-- Function to get tasks by status
CREATE FUNCTION public.get_tasks_by_status(p_status public.task_status[]) RETURNS SETOF public.tasks
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN QUERY
  SELECT * FROM tasks
  WHERE status = ANY(p_status)
  AND user_id = auth.uid()
  ORDER BY priority ASC, created_time ASC;
END;
$$;

-- Function to complete task
CREATE FUNCTION public.complete_task(p_task_id bigint, p_runner_id text, p_success boolean, p_result jsonb DEFAULT NULL::jsonb, p_progress integer DEFAULT 100, p_logs jsonb[] DEFAULT NULL::jsonb[]) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  new_status public.task_status;
BEGIN
  -- Determine new status
  IF p_success THEN
    new_status := 'SUCCESS';
  ELSE
    new_status := 'ERRORED';
  END IF;
  
  -- Update task
  UPDATE tasks 
  SET status = new_status,
      result = p_result,
      progress = p_progress,
      updated_time = EXTRACT(epoch FROM NOW()) * 1000
  WHERE id = p_task_id;
  
  -- Add state with logs
  PERFORM add_task_state_with_logs(
    p_task_id,
    new_status,
    p_runner_id,
    NULL,
    p_result,
    COALESCE(p_logs, ARRAY[]::jsonb[])
  );
  
  RETURN TRUE;
END;
$$;

-- Function to update wallet balances
CREATE FUNCTION public.upsert_wallet_balance(p_wallet_id uuid, p_network text, p_sol_balance numeric, p_token_balances jsonb DEFAULT '{}'::jsonb) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  INSERT INTO wallet_balances (wallet_id, network, sol_balance, token_balances, last_updated)
  VALUES (p_wallet_id, p_network, p_sol_balance, p_token_balances, NOW())
  ON CONFLICT (wallet_id, network)
  DO UPDATE SET
    sol_balance = EXCLUDED.sol_balance,
    token_balances = EXCLUDED.token_balances,
    last_updated = NOW();
END;
$$;

-- Function to get wallet balances by network
CREATE FUNCTION public.get_wallet_balances_by_network(p_network text, p_wallet_ids uuid[] DEFAULT NULL::uuid[]) RETURNS TABLE(wallet_id uuid, network text, sol_balance numeric, token_balances jsonb, last_updated timestamp with time zone)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT 
    wb.wallet_id,
    wb.network,
    wb.sol_balance,
    wb.token_balances,
    wb.last_updated
  FROM wallet_balances wb
  INNER JOIN wallets w ON wb.wallet_id = w.id
  WHERE wb.network = p_network
  AND (p_wallet_ids IS NULL OR wb.wallet_id = ANY(p_wallet_ids))
  AND w.user_id = auth.uid();
END;
$$;

-- Function to count running tasks
CREATE FUNCTION public.count_running_tasks() RETURNS integer
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM tasks
    WHERE status = 'IN_PROGRESS';
    
    RETURN v_count;
END;
$$;

-- Function to get task by ID with states and logs
CREATE FUNCTION public.get_task_by_id(p_task_id bigint) RETURNS json
    LANGUAGE plpgsql
    AS $$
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
$$;

-- Function to get orphaned processes (with proper timestamp conversion)
CREATE FUNCTION public.get_orphaned_processes(p_heartbeat_timeout_seconds integer) RETURNS TABLE(
  id text,
  process_id integer,
  task_id bigint,
  started_at bigint,
  last_heartbeat bigint,
  status text,
  metadata jsonb
)
LANGUAGE plpgsql STABLE
AS $$
DECLARE
  cutoff_timestamp bigint;
BEGIN
  -- Convert timeout to milliseconds timestamp
  cutoff_timestamp := EXTRACT(epoch FROM NOW() - INTERVAL '1 second' * p_heartbeat_timeout_seconds) * 1000;
  
  RETURN QUERY
  SELECT 
    tr.id,
    tr.process_id,
    tr.task_id,
    tr.started_at,
    tr.last_heartbeat,
    tr.status,
    tr.metadata
  FROM task_runners tr
  INNER JOIN tasks t ON tr.task_id = t.id
  WHERE t.status = 'IN_PROGRESS'
  AND tr.last_heartbeat < cutoff_timestamp;
END;
$$;

-- =====================================================
-- TRIGGER FUNCTIONS
-- =====================================================

-- Function to update task updated_time
CREATE FUNCTION public.update_task_updated_time() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_time = EXTRACT(epoch FROM NOW()) * 1000;
  RETURN NEW;
END;
$$;

-- Function to update token updated_time
CREATE FUNCTION public.update_token_updated_time() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_time = (EXTRACT(epoch FROM now()) * (1000)::numeric)::bigint;
  RETURN NEW;
END;
$$;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Trigger to update task updated_time
CREATE TRIGGER trigger_update_task_updated_time
  BEFORE UPDATE ON tasks
  FOR EACH ROW
  EXECUTE FUNCTION update_task_updated_time();

-- Trigger to update token updated_time  
CREATE TRIGGER trigger_update_token_updated_time
  BEFORE UPDATE ON tokens
  FOR EACH ROW
  EXECUTE FUNCTION update_token_updated_time();

-- =====================================================
-- GRANTS FOR SERVICE ROLE
-- =====================================================

-- Grant execute permissions to service role
GRANT EXECUTE ON FUNCTION public.assign_tasks_to_runners(integer, integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.add_task_state_with_logs(bigint, task_status, text, jsonb, jsonb, jsonb[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.safe_update_task_status(bigint, task_status, task_status) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_task_unsafe(uuid, task_type, integer, uuid, text, jsonb, integer, bigint[], jsonb[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.create_task(task_type, integer, uuid, text, jsonb, integer, bigint[], jsonb[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_tasks_by_status(task_status[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.complete_task(bigint, text, boolean, jsonb, integer, jsonb[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.upsert_wallet_balance(uuid, text, numeric, jsonb) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_wallet_balances_by_network(text, uuid[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.count_running_tasks() TO service_role;
GRANT EXECUTE ON FUNCTION public.get_orphaned_processes(integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.get_task_by_id(bigint) TO service_role;

-- Grant table permissions to service role
GRANT ALL ON TABLE public.tasks TO service_role;
GRANT ALL ON TABLE public.task_states TO service_role;
GRANT ALL ON TABLE public.task_logs TO service_role;
GRANT ALL ON TABLE public.task_runners TO service_role;
GRANT ALL ON TABLE public.wallet_balances TO service_role;
GRANT ALL ON TABLE public.wallets TO service_role;
GRANT ALL ON TABLE public.wallet_groups TO service_role;
GRANT ALL ON TABLE public.wallet_audit_logs TO service_role;
GRANT ALL ON TABLE public.tokens TO service_role;
GRANT ALL ON TABLE public.network_settings TO service_role;
GRANT ALL ON TABLE public.cleanup_history TO service_role;

-- Grant sequence permissions to service role
GRANT ALL ON SEQUENCE public.tasks_id_seq TO service_role;
GRANT ALL ON SEQUENCE public.task_states_id_seq TO service_role;
GRANT ALL ON SEQUENCE public.task_logs_id_seq TO service_role;
GRANT ALL ON SEQUENCE public.wallet_balances_id_seq TO service_role;
GRANT ALL ON SEQUENCE public.network_settings_id_seq TO service_role;
GRANT ALL ON SEQUENCE public.cleanup_history_id_seq TO service_role;

-- =====================================================
-- GRANTS FOR ANON AND AUTHENTICATED ROLES
-- =====================================================

-- Grant schema usage to anon role
GRANT USAGE ON SCHEMA public TO anon;

-- Grant table permissions to anon role (read-only for network_settings)
GRANT SELECT ON TABLE public.network_settings TO anon;

-- Grant table permissions to authenticated role
GRANT ALL ON TABLE public.network_settings TO authenticated;
GRANT ALL ON TABLE public.tasks TO authenticated;
GRANT ALL ON TABLE public.task_states TO authenticated;
GRANT ALL ON TABLE public.task_logs TO authenticated;
GRANT ALL ON TABLE public.task_runners TO authenticated;
GRANT ALL ON TABLE public.wallet_balances TO authenticated;
GRANT ALL ON TABLE public.wallets TO authenticated;
GRANT ALL ON TABLE public.wallet_groups TO authenticated;
GRANT ALL ON TABLE public.wallet_audit_logs TO authenticated;
GRANT ALL ON TABLE public.tokens TO authenticated;

-- Grant function permissions to anon role
GRANT EXECUTE ON FUNCTION public.upsert_network_settings TO anon;

-- Grant function permissions to authenticated role
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO authenticated;

-- =====================================================
-- INITIAL DATA
-- =====================================================

-- Insert default global network settings
INSERT INTO network_settings (
  user_id,
  is_global,
  active_network,
  mainnet_rpc_url,
  devnet_rpc_url,
  testnet_rpc_url,
  enable_jito_acceleration,
  enable_bloxroute_acceleration,
  priority_fee_multiplier,
  max_priority_fee_lamports
) VALUES (
  NULL,
  true,
  'devnet',
  'https://api.mainnet-beta.solana.com',
  'https://api.devnet.solana.com', 
  'https://api.testnet.solana.com',
  true,
  true,
  1.0,
  1000000
) ON CONFLICT DO NOTHING;

-- =====================================================
-- END OF CONSOLIDATED MIGRATION
-- =====================================================