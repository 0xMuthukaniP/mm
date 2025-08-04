-- =====================================================
-- CONSOLIDATED SUPABASE MIGRATION - COMPLETE SCHEMA
-- Generated from all migration files in chronological order
-- For migrating market-maker database to another machine
-- =====================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- ENUMS AND TYPES
-- =====================================================

-- Task status enum with all possible states
CREATE TYPE task_status AS ENUM (
  'SUBMITTED',
  'QUEUED', 
  'PENDING',
  'RUNNING',
  'PAUSED',
  'RETRYING',
  'COMPLETED',
  'FAILED',
  'CANCELLED',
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

-- Log level enum
CREATE TYPE log_level AS ENUM (
  'DEBUG',
  'INFO', 
  'WARN',
  'ERROR',
  'FATAL'
);

-- Token status enum
CREATE TYPE token_status AS ENUM (
  'initialized',    -- Token metadata created, mint keypair generated
  'deployed',       -- Token deployed to blockchain
  'archived'        -- Token archived/removed
);

-- Network type enum
CREATE TYPE network_type AS ENUM ('mainnet', 'devnet', 'testnet', 'custom');

-- =====================================================
-- TABLES
-- =====================================================

-- Wallet groups table
CREATE TABLE wallet_groups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  user_id UUID NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Wallets table with encryption support
CREATE TABLE wallets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  wallet_group_id UUID NOT NULL REFERENCES wallet_groups(id) ON DELETE CASCADE,
  user_id UUID NOT NULL,
  wallet_key_pair_encrypted JSONB NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Constraints for wallet encryption validation
  CONSTRAINT wallet_encryption_v1_format CHECK (
    wallet_key_pair_encrypted ? 'encryptedPrivateKey' AND
    wallet_key_pair_encrypted ? 'publicKey' AND
    wallet_key_pair_encrypted ? 'version' AND
    (wallet_key_pair_encrypted->>'version')::text = '1'
  ) OR CONSTRAINT wallet_encryption_v2_format CHECK (
    wallet_key_pair_encrypted ? 'encryptedData' AND
    wallet_key_pair_encrypted ? 'version' AND
    (wallet_key_pair_encrypted->>'version')::text = '2'
  )
);

-- Wallet audit logs
CREATE TABLE wallet_audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
  user_id UUID NOT NULL,
  action TEXT NOT NULL,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Wallet balances table for network-specific balance storage
CREATE TABLE wallet_balances (
  id SERIAL PRIMARY KEY,
  wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
  network TEXT NOT NULL CHECK (network IN ('mainnet', 'devnet')),
  sol_balance DECIMAL(20,9) DEFAULT 0,
  token_balances JSONB DEFAULT '{}',
  last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Ensure unique wallet-network combination
  UNIQUE(wallet_id, network)
);

-- Tokens table for pre-initialized token storage
CREATE TABLE tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,
  updated_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,
  
  -- Basic token information
  name TEXT NOT NULL,
  symbol TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  
  -- Metadata and image
  metadata_uri TEXT, -- IPFS URI after metadata upload
  image_base64 TEXT, -- Base64 encoded image data
  
  -- Social links (optional)
  twitter TEXT DEFAULT '',
  telegram TEXT DEFAULT '',
  website TEXT DEFAULT '',
  
  -- Blockchain data
  mint_public_key TEXT, -- Public key of the mint keypair
  mint_private_key_encrypted BYTEA, -- Encrypted private key of mint keypair
  
  -- Status and ownership
  status token_status NOT NULL DEFAULT 'initialized',
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  
  -- Deployment information (filled when deployed)
  deployed_at BIGINT, -- Timestamp when deployed to blockchain
  deployed_tx_id TEXT, -- Transaction ID of deployment
  bonding_curve_address TEXT, -- PDA address of bonding curve
  
  -- Usage tracking
  used_in_tasks INTEGER DEFAULT 0, -- Count of tasks that used this token
  last_used_at BIGINT -- Last time this token was used
);

-- Network settings table for global network configuration
CREATE TABLE network_settings (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  is_global BOOLEAN NOT NULL DEFAULT false,
  active_network network_type NOT NULL DEFAULT 'devnet',
  
  -- RPC endpoint configurations
  mainnet_rpc_url TEXT,
  devnet_rpc_url TEXT,
  testnet_rpc_url TEXT,
  custom_rpc_url TEXT,
  custom_network_name TEXT,
  
  -- Additional network settings
  enable_jito_acceleration BOOLEAN NOT NULL DEFAULT true,
  enable_bloxroute_acceleration BOOLEAN NOT NULL DEFAULT true,
  priority_fee_multiplier DECIMAL(5,2) NOT NULL DEFAULT 1.0,
  max_priority_fee_lamports BIGINT NOT NULL DEFAULT 1000000,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tasks table
CREATE TABLE tasks (
  id BIGSERIAL PRIMARY KEY,
  type task_type NOT NULL,
  priority INTEGER DEFAULT 5,
  user_id UUID NOT NULL,
  wallet_group_id UUID REFERENCES wallet_groups(id),
  target_token TEXT,
  metadata JSONB DEFAULT '{}',
  max_retries INTEGER DEFAULT 3,
  dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Task states table
CREATE TABLE task_states (
  id BIGSERIAL PRIMARY KEY,
  task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  status task_status NOT NULL,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  request_data JSONB,
  response_data JSONB,
  error_data JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Task logs table
CREATE TABLE task_logs (
  id BIGSERIAL PRIMARY KEY,
  task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  task_state_id BIGINT REFERENCES task_states(id) ON DELETE CASCADE,
  level log_level NOT NULL,
  message TEXT NOT NULL,
  context JSONB DEFAULT '{}',
  timestamp BIGINT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Task runners table
CREATE TABLE task_runners (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'IDLE',
  last_heartbeat TIMESTAMPTZ DEFAULT NOW(),
  current_task_id BIGINT REFERENCES tasks(id),
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Cleanup history table
CREATE TABLE cleanup_history (
  id BIGSERIAL PRIMARY KEY,
  cleanup_type TEXT NOT NULL,
  items_cleaned INTEGER NOT NULL DEFAULT 0,
  space_freed_mb NUMERIC,
  execution_time_ms INTEGER,
  details JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- INDEXES
-- =====================================================

-- Performance indexes for tasks
CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_tasks_status ON tasks USING HASH ((SELECT status FROM task_states WHERE task_id = tasks.id ORDER BY created_at DESC LIMIT 1));
CREATE INDEX idx_tasks_type ON tasks(type);
CREATE INDEX idx_tasks_created_at ON tasks(created_at);
CREATE INDEX idx_tasks_status_priority_created ON tasks(status, priority, created_at) WHERE status IN ('SUBMITTED', 'QUEUED', 'RETRYING', 'RUNNING');

-- Task states indexes
CREATE INDEX idx_task_states_task_id ON task_states(task_id);
CREATE INDEX idx_task_states_status ON task_states(status);

-- Task logs indexes
CREATE INDEX idx_task_logs_task_id ON task_logs(task_id);
CREATE INDEX idx_task_logs_timestamp ON task_logs(timestamp);

-- Wallet indexes
CREATE INDEX idx_wallets_user_id ON wallets(user_id);
CREATE INDEX idx_wallets_group_id ON wallets(wallet_group_id);
CREATE INDEX idx_wallet_groups_user_id ON wallet_groups(user_id);

-- Index on wallet public key for performance (supports both v1 and v2 formats)
CREATE INDEX idx_wallets_public_key ON wallets USING GIN ((wallet_key_pair_encrypted->'publicKey'));

-- Wallet balances indexes
CREATE INDEX idx_wallet_balances_wallet_network ON wallet_balances(wallet_id, network);
CREATE INDEX idx_wallet_balances_last_updated ON wallet_balances(last_updated);

-- Token indexes
CREATE INDEX idx_tokens_user_id ON tokens(user_id);
CREATE INDEX idx_tokens_status ON tokens(status);
CREATE INDEX idx_tokens_created_time ON tokens(created_time);
CREATE INDEX idx_tokens_mint_public_key ON tokens(mint_public_key);

-- Network settings indexes
CREATE UNIQUE INDEX unique_global_network_settings ON network_settings (is_global) WHERE is_global = true;
CREATE UNIQUE INDEX unique_user_network_settings ON network_settings (user_id) WHERE user_id IS NOT NULL;

-- =====================================================
-- ROW LEVEL SECURITY POLICIES
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE wallet_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE network_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_runners ENABLE ROW LEVEL SECURITY;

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
  user_id = auth.uid() AND is_global = false
);
CREATE POLICY "Users can update their own network settings" ON network_settings FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can delete their own network settings" ON network_settings FOR DELETE USING (user_id = auth.uid());

-- Admin policy for global network settings
CREATE POLICY "Admin can manage global network settings" ON network_settings FOR ALL USING (
  is_global = true AND user_id IS NULL AND auth.jwt() ->> 'role' = 'admin'
) WITH CHECK (
  is_global = true AND user_id IS NULL AND auth.jwt() ->> 'role' = 'admin'
);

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

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Function to add task state with logs
CREATE OR REPLACE FUNCTION add_task_state_with_logs(
  p_task_id BIGINT,
  p_status task_status,
  p_started_at TIMESTAMPTZ DEFAULT NULL,
  p_completed_at TIMESTAMPTZ DEFAULT NULL,
  p_request_data JSONB DEFAULT NULL,
  p_response_data JSONB DEFAULT NULL,
  p_error_data JSONB DEFAULT NULL,
  p_logs JSONB[] DEFAULT ARRAY[]::JSONB[]
) RETURNS BIGINT AS $$
DECLARE
  state_id BIGINT;
  log_entry JSONB;
BEGIN
  -- Insert the task state
  INSERT INTO task_states (
    task_id,
    status,
    started_at,
    completed_at,
    request_data,
    response_data,
    error_data
  ) VALUES (
    p_task_id,
    p_status,
    p_started_at,
    p_completed_at,
    p_request_data,
    p_response_data,
    p_error_data
  ) RETURNING id INTO state_id;

  -- Insert logs if provided
  IF p_logs IS NOT NULL AND array_length(p_logs, 1) > 0 THEN
    FOR i IN 1..array_length(p_logs, 1) LOOP
      log_entry := p_logs[i];
      INSERT INTO task_logs (
        task_id,
        task_state_id,
        level,
        message,
        context,
        timestamp
      ) VALUES (
        p_task_id,
        state_id,
        (log_entry->>'level')::log_level,
        log_entry->>'message',
        COALESCE(log_entry->'context', '{}'::JSONB),
        (log_entry->>'timestamp')::BIGINT
      );
    END LOOP;
  END IF;

  -- Update task updated_at
  UPDATE tasks SET updated_at = NOW() WHERE id = p_task_id;

  RETURN state_id;
END;
$$ LANGUAGE plpgsql;

-- Function to create task (unsafe version)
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
    NULL,
    NULL,
    p_initial_logs
  );
  
  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

-- Function to create task (safe version)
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

-- Function to create task with custom initial states
CREATE OR REPLACE FUNCTION create_task_with_states(
  p_type task_type,
  p_priority INTEGER DEFAULT 5,
  p_wallet_group_id UUID DEFAULT NULL,
  p_target_token TEXT DEFAULT NULL,
  p_metadata JSONB DEFAULT '{}'::JSONB,
  p_max_retries INTEGER DEFAULT 3,
  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],
  p_initial_states TEXT DEFAULT '[]'
) RETURNS BIGINT AS $$
DECLARE
  task_id BIGINT;
  parsed_states JSONB;
  state_obj JSONB;
  logs_array JSONB[] := ARRAY[]::JSONB[];
BEGIN
  -- Parse the initial states JSON
  BEGIN
    parsed_states := p_initial_states::JSONB;
  EXCEPTION WHEN OTHERS THEN
    RAISE EXCEPTION 'Invalid JSON format for initial_states: %', p_initial_states;
  END;

  -- Create the task first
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

  -- Process initial states if provided
  IF parsed_states IS NOT NULL AND jsonb_array_length(parsed_states) > 0 THEN
    FOR i IN 0..jsonb_array_length(parsed_states) - 1 LOOP
      state_obj := parsed_states->i;
      
      -- Extract logs if present
      IF state_obj ? 'logs' AND jsonb_array_length(state_obj->'logs') > 0 THEN
        logs_array := ARRAY(SELECT jsonb_array_elements(state_obj->'logs'));
      ELSE
        logs_array := ARRAY[]::JSONB[];
      END IF;
      
      -- Add the state with logs
      PERFORM add_task_state_with_logs(
        task_id,
        (state_obj->>'status')::task_status,
        CASE WHEN state_obj ? 'started_at' THEN (state_obj->>'started_at')::TIMESTAMPTZ ELSE NULL END,
        CASE WHEN state_obj ? 'completed_at' THEN (state_obj->>'completed_at')::TIMESTAMPTZ ELSE NULL END,
        state_obj->'request_data',
        state_obj->'response_data',
        state_obj->'error_data',
        logs_array
      );
    END LOOP;
  ELSE
    -- Create default SUBMITTED state if no initial states provided
    PERFORM add_task_state_with_logs(
      task_id,
      'SUBMITTED',
      NULL,
      NULL,
      NULL,
      NULL,
      NULL,
      ARRAY[json_build_object(
        'level', 'info',
        'message', 'Task created',
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('task_id', task_id, 'task_type', p_type)
      )]
    );
  END IF;

  RETURN task_id;
END;
$$ LANGUAGE plpgsql;

-- Function to get tasks by status
CREATE OR REPLACE FUNCTION get_tasks_by_status(status_array task_status[])
RETURNS TABLE (
  id BIGINT,
  type task_type,
  priority INTEGER,
  user_id UUID,
  wallet_group_id UUID,
  target_token TEXT,
  metadata JSONB,
  max_retries INTEGER,
  dependencies BIGINT[],
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  current_status task_status,
  latest_state_id BIGINT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    t.id,
    t.type,
    t.priority,
    t.user_id,
    t.wallet_group_id,
    t.target_token,
    t.metadata,
    t.max_retries,
    t.dependencies,
    t.created_at,
    t.updated_at,
    ts.status as current_status,
    ts.id as latest_state_id
  FROM tasks t
  JOIN LATERAL (
    SELECT ts2.id, ts2.status
    FROM task_states ts2
    WHERE ts2.task_id = t.id
    ORDER BY ts2.created_at DESC
    LIMIT 1
  ) ts ON true
  WHERE ts.status = ANY(status_array)
  AND t.user_id = auth.uid()
  ORDER BY t.priority DESC, t.created_at ASC;
END;
$$ LANGUAGE plpgsql;

-- Function to get task by ID with all data
CREATE OR REPLACE FUNCTION get_task_by_id(task_id BIGINT)
RETURNS TABLE (
  id BIGINT,
  type task_type,
  priority INTEGER,
  user_id UUID,
  wallet_group_id UUID,
  target_token TEXT,
  metadata JSONB,
  max_retries INTEGER,
  dependencies BIGINT[],
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  states JSONB,
  logs JSONB
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    t.id,
    t.type,
    t.priority,
    t.user_id,
    t.wallet_group_id,
    t.target_token,
    t.metadata,
    t.max_retries,
    t.dependencies,
    t.created_at,
    t.updated_at,
    COALESCE(
      json_agg(
        json_build_object(
          'id', ts.id,
          'status', ts.status,
          'started_at', ts.started_at,
          'completed_at', ts.completed_at,
          'request_data', ts.request_data,
          'response_data', ts.response_data,
          'error_data', ts.error_data,
          'created_at', ts.created_at
        ) ORDER BY ts.created_at
      )::JSONB, 
      '[]'::JSONB
    ) as states,
    COALESCE(
      (
        SELECT json_agg(
          json_build_object(
            'id', tl.id,
            'task_state_id', tl.task_state_id,
            'level', tl.level,
            'message', tl.message,
            'context', tl.context,
            'timestamp', tl.timestamp,
            'created_at', tl.created_at
          ) ORDER BY tl.timestamp
        )::JSONB
        FROM task_logs tl
        WHERE tl.task_id = t.id
      ),
      '[]'::JSONB
    ) as logs
  FROM tasks t
  LEFT JOIN task_states ts ON ts.task_id = t.id
  WHERE t.id = task_id
  GROUP BY t.id, t.type, t.priority, t.user_id, t.wallet_group_id, 
           t.target_token, t.metadata, t.max_retries, t.dependencies, 
           t.created_at, t.updated_at;
END;
$$ LANGUAGE plpgsql;

-- Function to get my task by ID (with RLS)
CREATE OR REPLACE FUNCTION get_my_task_by_id(task_id BIGINT)
RETURNS TABLE (
  id BIGINT,
  type task_type,
  priority INTEGER,
  user_id UUID,
  wallet_group_id UUID,
  target_token TEXT,
  metadata JSONB,
  max_retries INTEGER,
  dependencies BIGINT[],
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  states JSONB,
  logs JSONB
) AS $$
BEGIN
  RETURN QUERY
  SELECT * FROM get_task_by_id(task_id)
  WHERE user_id = auth.uid();
END;
$$ LANGUAGE plpgsql;

-- Function to pause task
CREATE OR REPLACE FUNCTION pause_task(task_id_param BIGINT)
RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
BEGIN
  -- Get current status
  SELECT ts.status INTO current_status
  FROM task_states ts
  WHERE ts.task_id = task_id_param
  ORDER BY ts.created_at DESC
  LIMIT 1;

  -- Only allow pausing if task is in RUNNING, QUEUED, or PENDING state
  IF current_status NOT IN ('RUNNING', 'QUEUED', 'PENDING') THEN
    RETURN FALSE;
  END IF;

  -- Add PAUSED state
  PERFORM add_task_state_with_logs(
    task_id_param,
    'PAUSED'::task_status,
    NULL,
    NOW(),
    NULL,
    NULL,
    NULL,
    ARRAY[json_build_object(
      'level', 'info',
      'message', 'Task paused',
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'context', json_build_object('task_id', task_id_param, 'previous_status', current_status)
    )]
  );

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to resume task
CREATE OR REPLACE FUNCTION resume_task(task_id_param BIGINT)
RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
BEGIN
  -- Get current status
  SELECT ts.status INTO current_status
  FROM task_states ts
  WHERE ts.task_id = task_id_param
  ORDER BY ts.created_at DESC
  LIMIT 1;

  -- Only allow resuming if task is PAUSED
  IF current_status != 'PAUSED' THEN
    RETURN FALSE;
  END IF;

  -- Add QUEUED state to resume
  PERFORM add_task_state_with_logs(
    task_id_param,
    'QUEUED'::task_status,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    ARRAY[json_build_object(
      'level', 'info',
      'message', 'Task resumed',
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'context', json_build_object('task_id', task_id_param)
    )]
  );

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Function to retry task
CREATE OR REPLACE FUNCTION retry_task(task_id_param BIGINT)
RETURNS BOOLEAN AS $$
DECLARE
  current_status task_status;
  task_max_retries INTEGER;
  retry_count INTEGER;
BEGIN
  -- Get current status and max retries
  SELECT ts.status, t.max_retries INTO current_status, task_max_retries
  FROM task_states ts
  JOIN tasks t ON t.id = ts.task_id
  WHERE ts.task_id = task_id_param
  ORDER BY ts.created_at DESC
  LIMIT 1;

  -- Only allow retrying if task is FAILED
  IF current_status != 'FAILED' THEN
    RETURN FALSE;
  END IF;

  -- Count existing retry attempts
  SELECT COUNT(*) INTO retry_count
  FROM task_states
  WHERE task_id = task_id_param AND status = 'RETRYING';

  -- Check if we've exceeded max retries
  IF retry_count >= task_max_retries THEN
    RETURN FALSE;
  END IF;

  -- Add RETRYING state
  PERFORM add_task_state_with_logs(
    task_id_param,
    'RETRYING'::task_status,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    ARRAY[json_build_object(
      'level', 'info',
      'message', format('Task retry attempt %s of %s', retry_count + 1, task_max_retries),
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'context', json_build_object('task_id', task_id_param, 'retry_count', retry_count + 1)
    )]
  );

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Atomic task assignment function
CREATE OR REPLACE FUNCTION assign_tasks_to_runners(
  p_max_concurrent INT,
  p_limit INT DEFAULT 10
) RETURNS TABLE (
  id BIGINT,
  type task_type,
  status task_status
) AS $$
DECLARE
  v_current_running INT;
  v_available_slots INT;
BEGIN
  -- Lock the tasks table to prevent concurrent modifications
  LOCK TABLE tasks IN SHARE UPDATE EXCLUSIVE MODE;
  
  -- Count currently running tasks
  SELECT COUNT(*) INTO v_current_running
  FROM tasks t
  JOIN LATERAL (
    SELECT status FROM task_states ts
    WHERE ts.task_id = t.id
    ORDER BY ts.created_at DESC LIMIT 1
  ) latest_state ON true
  WHERE latest_state.status = 'RUNNING';
  
  -- Calculate available slots
  v_available_slots := GREATEST(0, p_max_concurrent - v_current_running);
  
  -- If no slots available, return empty
  IF v_available_slots = 0 THEN
    RETURN;
  END IF;
  
  -- Limit the number of tasks to assign
  v_available_slots := LEAST(v_available_slots, p_limit);
  
  -- Return assignable tasks
  RETURN QUERY
  WITH assignable_tasks AS (
    SELECT t.id, t.type, t.priority, t.created_at
    FROM tasks t
    JOIN LATERAL (
      SELECT status FROM task_states ts
      WHERE ts.task_id = t.id
      ORDER BY ts.created_at DESC LIMIT 1
    ) latest_state ON true
    WHERE latest_state.status IN ('SUBMITTED', 'QUEUED', 'RETRYING')
    ORDER BY 
      CASE latest_state.status 
        WHEN 'RETRYING' THEN 1
        WHEN 'SUBMITTED' THEN 2
        WHEN 'QUEUED' THEN 3
      END,
      t.priority ASC,
      t.created_at ASC
    LIMIT v_available_slots
    FOR UPDATE SKIP LOCKED
  )
  SELECT at.id, at.type, 'RUNNING'::task_status
  FROM assignable_tasks at;
END;
$$ LANGUAGE plpgsql;

-- Function to safely update task status
CREATE OR REPLACE FUNCTION safe_update_task_status(
  p_task_id BIGINT,
  p_new_status task_status,
  p_expected_status task_status DEFAULT NULL
) RETURNS BOOLEAN AS $$
DECLARE
  v_current_status task_status;
  v_updated BOOLEAN := FALSE;
BEGIN
  -- Get current status
  SELECT ts.status INTO v_current_status
  FROM task_states ts
  WHERE ts.task_id = p_task_id
  ORDER BY ts.created_at DESC
  LIMIT 1;

  -- Check expected status if provided
  IF p_expected_status IS NOT NULL AND v_current_status != p_expected_status THEN
    RETURN FALSE;
  END IF;

  -- Add new state
  PERFORM add_task_state_with_logs(
    p_task_id,
    p_new_status,
    CASE WHEN p_new_status = 'RUNNING' THEN NOW() ELSE NULL END,
    CASE WHEN p_new_status IN ('COMPLETED', 'FAILED', 'CANCELLED') THEN NOW() ELSE NULL END,
    NULL,
    NULL,
    NULL,
    ARRAY[json_build_object(
      'level', 'info',
      'message', format('Task status changed from %s to %s', v_current_status, p_new_status),
      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
      'context', json_build_object('task_id', p_task_id, 'old_status', v_current_status, 'new_status', p_new_status)
    )]
  );

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Wallet management function
CREATE OR REPLACE FUNCTION insert_wallet_with_audit(
  p_name TEXT,
  p_address TEXT,
  p_wallet_group_id UUID,
  p_wallet_key_pair_encrypted JSONB
) RETURNS UUID AS $$
DECLARE
  wallet_id UUID;
  current_user_id UUID;
BEGIN
  current_user_id := auth.uid();
  
  -- Insert wallet
  INSERT INTO wallets (
    name,
    address,
    wallet_group_id,
    user_id,
    wallet_key_pair_encrypted
  ) VALUES (
    p_name,
    p_address,
    p_wallet_group_id,
    current_user_id,
    p_wallet_key_pair_encrypted
  ) RETURNING id INTO wallet_id;
  
  -- Log wallet creation
  INSERT INTO wallet_audit_logs (
    wallet_id,
    user_id,
    action,
    metadata
  ) VALUES (
    wallet_id,
    current_user_id,
    'WALLET_CREATED',
    json_build_object(
      'wallet_name', p_name,
      'wallet_address', p_address,
      'wallet_group_id', p_wallet_group_id
    )
  );
  
  RETURN wallet_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Wallet balance functions
CREATE OR REPLACE FUNCTION upsert_wallet_balance(
  p_wallet_id UUID,
  p_network TEXT,
  p_sol_balance DECIMAL,
  p_token_balances JSONB DEFAULT '{}'
) RETURNS void AS $$
BEGIN
  INSERT INTO wallet_balances (wallet_id, network, sol_balance, token_balances, last_updated)
  VALUES (p_wallet_id, p_network, p_sol_balance, p_token_balances, NOW())
  ON CONFLICT (wallet_id, network)
  DO UPDATE SET
    sol_balance = EXCLUDED.sol_balance,
    token_balances = EXCLUDED.token_balances,
    last_updated = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get wallet balances for a specific network
CREATE OR REPLACE FUNCTION get_wallet_balances_by_network(
  p_network TEXT,
  p_wallet_ids UUID[] DEFAULT NULL
) RETURNS TABLE (
  wallet_id UUID,
  network TEXT,
  sol_balance DECIMAL,
  token_balances JSONB,
  last_updated TIMESTAMP WITH TIME ZONE
) AS $$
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
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to batch update wallet balances
CREATE OR REPLACE FUNCTION batch_upsert_wallet_balances(
  p_balances JSONB
) RETURNS void AS $$
DECLARE
  balance_record JSONB;
BEGIN
  FOR balance_record IN SELECT * FROM jsonb_array_elements(p_balances)
  LOOP
    PERFORM upsert_wallet_balance(
      (balance_record->>'wallet_id')::UUID,
      (balance_record->>'network')::TEXT,
      (balance_record->>'sol_balance')::DECIMAL,
      COALESCE(balance_record->'token_balances', '{}')
    );
  END LOOP;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get effective network settings for a user
CREATE OR REPLACE FUNCTION get_effective_network_settings(p_user_id UUID DEFAULT auth.uid())
RETURNS TABLE (
  id BIGINT,
  active_network network_type,
  mainnet_rpc_url TEXT,
  devnet_rpc_url TEXT,
  testnet_rpc_url TEXT,
  custom_rpc_url TEXT,
  custom_network_name TEXT,
  enable_jito_acceleration BOOLEAN,
  enable_bloxroute_acceleration BOOLEAN,
  priority_fee_multiplier DECIMAL(5,2),
  max_priority_fee_lamports BIGINT,
  is_from_global BOOLEAN
) AS $$
BEGIN
  -- First try to get user-specific settings
  RETURN QUERY
  SELECT 
    ns.id,
    ns.active_network,
    ns.mainnet_rpc_url,
    ns.devnet_rpc_url,
    ns.testnet_rpc_url,
    ns.custom_rpc_url,
    ns.custom_network_name,
    ns.enable_jito_acceleration,
    ns.enable_bloxroute_acceleration,
    ns.priority_fee_multiplier,
    ns.max_priority_fee_lamports,
    false as is_from_global
  FROM network_settings ns
  WHERE ns.user_id = p_user_id;
  
  -- If no user settings found, get global settings
  IF NOT FOUND THEN
    RETURN QUERY
    SELECT 
      ns.id,
      ns.active_network,
      ns.mainnet_rpc_url,
      ns.devnet_rpc_url,
      ns.testnet_rpc_url,
      ns.custom_rpc_url,
      ns.custom_network_name,
      ns.enable_jito_acceleration,
      ns.enable_bloxroute_acceleration,
      ns.priority_fee_multiplier,
      ns.max_priority_fee_lamports,
      true as is_from_global
    FROM network_settings ns
    WHERE ns.is_global = true AND ns.user_id IS NULL;
  END IF;
  
  -- If still no settings found, return default values
  IF NOT FOUND THEN
    RETURN QUERY
    SELECT 
      NULL::BIGINT as id,
      'devnet'::network_type as active_network,
      NULL::TEXT as mainnet_rpc_url,
      NULL::TEXT as devnet_rpc_url,
      NULL::TEXT as testnet_rpc_url,
      NULL::TEXT as custom_rpc_url,
      NULL::TEXT as custom_network_name,
      true as enable_jito_acceleration,
      true as enable_bloxroute_acceleration,
      1.0::DECIMAL(5,2) as priority_fee_multiplier,
      1000000::BIGINT as max_priority_fee_lamports,
      true as is_from_global;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get current RPC URL based on active network
CREATE OR REPLACE FUNCTION get_current_rpc_url(p_user_id UUID DEFAULT auth.uid())
RETURNS TEXT AS $$
DECLARE
  settings RECORD;
  result_url TEXT;
BEGIN
  -- Get effective network settings
  SELECT * INTO settings FROM get_effective_network_settings(p_user_id) LIMIT 1;
  
  -- Return RPC URL based on active network
  CASE settings.active_network
    WHEN 'mainnet' THEN
      result_url := COALESCE(settings.mainnet_rpc_url, 'https://api.mainnet-beta.solana.com');
    WHEN 'devnet' THEN
      result_url := COALESCE(settings.devnet_rpc_url, 'https://api.devnet.solana.com');
    WHEN 'testnet' THEN
      result_url := COALESCE(settings.testnet_rpc_url, 'https://api.testnet.solana.com');
    WHEN 'custom' THEN
      result_url := settings.custom_rpc_url;
    ELSE
      result_url := 'https://api.devnet.solana.com';
  END CASE;
  
  RETURN result_url;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to update token updated_time automatically
CREATE OR REPLACE FUNCTION update_token_updated_time()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_time = (EXTRACT(epoch FROM now()) * 1000)::bigint;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- CLEANUP FUNCTIONS
-- =====================================================

-- Function to clean old task logs
CREATE OR REPLACE FUNCTION cleanup_old_task_logs(days_to_keep INTEGER DEFAULT 30)
RETURNS TABLE (
  logs_deleted INTEGER,
  space_freed_mb NUMERIC,
  execution_time_ms INTEGER
) AS $$
DECLARE
  start_time TIMESTAMPTZ;
  end_time TIMESTAMPTZ;
  logs_count INTEGER;
  space_before NUMERIC;
  space_after NUMERIC;
  exec_time INTEGER;
BEGIN
  start_time := NOW();
  
  -- Get space before cleanup
  SELECT pg_total_relation_size('task_logs') / (1024.0 * 1024.0) INTO space_before;
  
  -- Delete old logs
  WITH deleted AS (
    DELETE FROM task_logs 
    WHERE created_at < NOW() - INTERVAL '1 day' * days_to_keep
    RETURNING id
  )
  SELECT COUNT(*) INTO logs_count FROM deleted;
  
  -- Get space after cleanup
  SELECT pg_total_relation_size('task_logs') / (1024.0 * 1024.0) INTO space_after;
  
  end_time := NOW();
  exec_time := EXTRACT(EPOCH FROM (end_time - start_time)) * 1000;
  
  -- Log cleanup activity
  INSERT INTO cleanup_history (
    cleanup_type,
    items_cleaned,
    space_freed_mb,
    execution_time_ms,
    details
  ) VALUES (
    'task_logs',
    logs_count,
    space_before - space_after,
    exec_time,
    json_build_object('days_to_keep', days_to_keep)
  );
  
  RETURN QUERY SELECT logs_count, space_before - space_after, exec_time;
END;
$$ LANGUAGE plpgsql;

-- Function to clean completed/failed tasks
CREATE OR REPLACE FUNCTION cleanup_old_tasks(days_to_keep INTEGER DEFAULT 7)
RETURNS TABLE (
  tasks_deleted INTEGER,
  space_freed_mb NUMERIC,
  execution_time_ms INTEGER
) AS $$
DECLARE
  start_time TIMESTAMPTZ;
  end_time TIMESTAMPTZ;
  tasks_count INTEGER;
  space_before NUMERIC;
  space_after NUMERIC;
  exec_time INTEGER;
BEGIN
  start_time := NOW();
  
  -- Get space before cleanup
  SELECT (pg_total_relation_size('tasks') + pg_total_relation_size('task_states')) / (1024.0 * 1024.0) INTO space_before;
  
  -- Delete old completed/failed tasks
  WITH old_tasks AS (
    SELECT t.id 
    FROM tasks t
    JOIN LATERAL (
      SELECT status
      FROM task_states ts
      WHERE ts.task_id = t.id
      ORDER BY ts.created_at DESC
      LIMIT 1
    ) latest_state ON true
    WHERE latest_state.status IN ('COMPLETED', 'FAILED', 'CANCELLED')
    AND t.created_at < NOW() - INTERVAL '1 day' * days_to_keep
  ),
  deleted AS (
    DELETE FROM tasks 
    WHERE id IN (SELECT id FROM old_tasks)
    RETURNING id
  )
  SELECT COUNT(*) INTO tasks_count FROM deleted;
  
  -- Get space after cleanup
  SELECT (pg_total_relation_size('tasks') + pg_total_relation_size('task_states')) / (1024.0 * 1024.0) INTO space_after;
  
  end_time := NOW();
  exec_time := EXTRACT(EPOCH FROM (end_time - start_time)) * 1000;
  
  -- Log cleanup activity
  INSERT INTO cleanup_history (
    cleanup_type,
    items_cleaned,
    space_freed_mb,
    execution_time_ms,
    details
  ) VALUES (
    'completed_tasks',
    tasks_count,
    space_before - space_after,
    exec_time,
    json_build_object('days_to_keep', days_to_keep)
  );
  
  RETURN QUERY SELECT tasks_count, space_before - space_after, exec_time;
END;
$$ LANGUAGE plpgsql;

-- Function to clean old wallet balances
CREATE OR REPLACE FUNCTION cleanup_old_wallet_balances(
  p_days_to_keep INTEGER DEFAULT 30
) RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM wallet_balances
  WHERE last_updated < NOW() - INTERVAL '1 day' * p_days_to_keep;
  
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to vacuum and analyze tables
CREATE OR REPLACE FUNCTION vacuum_and_analyze_tables()
RETURNS TABLE (
  table_vacuumed TEXT,
  execution_time_ms INTEGER
) AS $$
DECLARE
  start_time TIMESTAMPTZ;
  end_time TIMESTAMPTZ;
  exec_time INTEGER;
  table_name TEXT;
BEGIN
  FOR table_name IN 
    VALUES ('tasks'), ('task_states'), ('task_logs'), ('wallets'), ('wallet_groups'), ('wallet_balances'), ('tokens'), ('network_settings')
  LOOP
    start_time := NOW();
    
    EXECUTE format('VACUUM ANALYZE %I', table_name);
    
    end_time := NOW();
    exec_time := EXTRACT(EPOCH FROM (end_time - start_time)) * 1000;
    
    RETURN QUERY SELECT table_name, exec_time;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Create trigger to automatically update token updated_time
CREATE TRIGGER trigger_update_token_updated_time
  BEFORE UPDATE ON tokens
  FOR EACH ROW
  EXECUTE FUNCTION update_token_updated_time();

-- Function to notify task changes
CREATE OR REPLACE FUNCTION notify_task_change()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM pg_notify(
    'task_change',
    json_build_object(
      'table', TG_TABLE_NAME,
      'operation', TG_OP,
      'task_id', CASE 
        WHEN TG_TABLE_NAME = 'tasks' THEN NEW.id
        WHEN TG_TABLE_NAME = 'task_states' THEN NEW.task_id
        WHEN TG_TABLE_NAME = 'task_logs' THEN NEW.task_id
      END,
      'user_id', CASE
        WHEN TG_TABLE_NAME = 'tasks' THEN NEW.user_id
        WHEN TG_TABLE_NAME = 'task_states' THEN (SELECT user_id FROM tasks WHERE id = NEW.task_id)
        WHEN TG_TABLE_NAME = 'task_logs' THEN (SELECT user_id FROM tasks WHERE id = NEW.task_id)
      END
    )::text
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for real-time notifications
CREATE TRIGGER task_change_trigger
  AFTER INSERT OR UPDATE OR DELETE ON tasks
  FOR EACH ROW EXECUTE FUNCTION notify_task_change();

CREATE TRIGGER task_state_change_trigger
  AFTER INSERT OR UPDATE OR DELETE ON task_states
  FOR EACH ROW EXECUTE FUNCTION notify_task_change();

CREATE TRIGGER task_log_change_trigger
  AFTER INSERT OR UPDATE OR DELETE ON task_logs
  FOR EACH ROW EXECUTE FUNCTION notify_task_change();

-- =====================================================
-- VIEWS
-- =====================================================

-- View for task overview with latest status
CREATE VIEW task_overview AS
SELECT 
  t.id,
  t.type,
  t.priority,
  t.user_id,
  t.wallet_group_id,
  t.target_token,
  t.metadata,
  t.max_retries,
  t.dependencies,
  t.created_at,
  t.updated_at,
  ts.status as current_status,
  ts.started_at as status_started_at,
  ts.completed_at as status_completed_at,
  ts.error_data
FROM tasks t
JOIN LATERAL (
  SELECT status, started_at, completed_at, error_data
  FROM task_states ts
  WHERE ts.task_id = t.id
  ORDER BY ts.created_at DESC
  LIMIT 1
) ts ON true;

-- =====================================================
-- REALTIME CONFIGURATION
-- =====================================================

-- Set replica identity for realtime
ALTER TABLE tasks REPLICA IDENTITY FULL;
ALTER TABLE task_states REPLICA IDENTITY FULL;
ALTER TABLE task_logs REPLICA IDENTITY FULL;
ALTER TABLE tokens REPLICA IDENTITY FULL;
ALTER TABLE network_settings REPLICA IDENTITY FULL;

-- Create publication for realtime
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime FOR TABLE tasks, task_states, task_logs, tokens, network_settings;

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
-- TEST USER FOR DEVELOPMENT
-- =====================================================

-- Create test user function
CREATE OR REPLACE FUNCTION create_test_user()
RETURNS VOID AS $$
DECLARE
    test_user_id UUID := 'd3fcdc48-f322-4816-9b7c-d65178511313';
    test_user_email TEXT := 'test@stardust.com';
    test_user_password TEXT := 'stardust';
    test_user_hashed_password TEXT;
    existing_user_id UUID;
BEGIN
    -- Check if test user already exists
    SELECT id INTO existing_user_id FROM auth.users WHERE email = test_user_email;
    
    IF existing_user_id IS NULL THEN
        -- Generate hashed password
        test_user_hashed_password := crypt(test_user_password, gen_salt('bf'));
        
        -- Insert user into auth.users
        INSERT INTO auth.users (
            id, instance_id, email, encrypted_password, email_confirmed_at,
            created_at, updated_at, aud, role, raw_app_meta_data,
            raw_user_meta_data, is_super_admin, confirmation_token
        ) VALUES (
            test_user_id, '00000000-0000-0000-0000-000000000000', test_user_email,
            test_user_hashed_password, NOW(), NOW(), NOW(), 'authenticated',
            'authenticated', '{"provider":"email","providers":["email"]}',
            '{}', FALSE, ''
        );
        
        -- Create auth.identities entry
        INSERT INTO auth.identities (
            id, user_id, identity_data, provider, provider_id,
            last_sign_in_at, created_at, updated_at
        ) VALUES (
            gen_random_uuid(), test_user_id,
            jsonb_build_object('sub', test_user_id, 'email', test_user_email),
            'email', test_user_email, NOW(), NOW(), NOW()
        );
        
        RAISE NOTICE 'Created test user with ID: %', test_user_id;
    ELSE
        -- Update password for existing user
        UPDATE auth.users
        SET encrypted_password = crypt(test_user_password, gen_salt('bf')),
            updated_at = NOW()
        WHERE id = existing_user_id;
        
        RAISE NOTICE 'Updated password for existing test user with ID: %', existing_user_id;
        test_user_id := existing_user_id;
    END IF;
    
    -- Create default wallet group
    INSERT INTO public.wallet_groups (name, user_id, created_at, updated_at)
    SELECT '默认分组', test_user_id, NOW(), NOW()
    WHERE NOT EXISTS (
        SELECT 1 FROM public.wallet_groups 
        WHERE user_id = test_user_id AND name = '默认分组'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Execute test user creation
SELECT create_test_user();

-- Drop the function after execution
DROP FUNCTION IF EXISTS create_test_user();

-- =====================================================
-- FINAL SETUP
-- =====================================================

-- Update any NULL fields to empty strings for consistency
UPDATE auth.users 
SET 
  confirmation_token = COALESCE(confirmation_token, ''),
  recovery_token = COALESCE(recovery_token, ''),
  email_change_token_new = COALESCE(email_change_token_new, ''),
  email_change_token_current = COALESCE(email_change_token_current, '')
WHERE email = 'test@stardust.com';

-- Add database comment
COMMENT ON DATABASE postgres IS 'Market Maker Bot Database - Consolidated Migration';

-- Comments on tables
COMMENT ON TABLE tokens IS 'Stores pre-initialized tokens with metadata and mint keypairs before blockchain deployment';
COMMENT ON COLUMN tokens.mint_private_key_encrypted IS 'Encrypted private key using the same encryption as wallets table';
COMMENT ON COLUMN tokens.metadata_uri IS 'IPFS URI pointing to uploaded token metadata JSON';
COMMENT ON COLUMN tokens.used_in_tasks IS 'Counter tracking how many tasks have used this token';

-- =====================================================
-- END OF CONSOLIDATED MIGRATION
-- =====================================================