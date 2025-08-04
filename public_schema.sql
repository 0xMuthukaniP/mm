--
-- PostgreSQL database dump
--

-- Dumped from database version 15.8
-- Dumped by pg_dump version 15.8

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: log_level; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.log_level AS ENUM (
    'debug',
    'info',
    'warning',
    'error'
);


--
-- Name: network_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.network_type AS ENUM (
    'mainnet',
    'devnet',
    'testnet',
    'custom'
);


--
-- Name: task_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.task_status AS ENUM (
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


--
-- Name: task_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.task_type AS ENUM (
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


--
-- Name: TYPE task_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TYPE public.task_type IS 'Task types for the market maker system. Updated to include batch-transfer (批量转账) and pump-amm-swap (AMM交换) task types.';


--
-- Name: token_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.token_status AS ENUM (
    'initialized',
    'deployed',
    'archived'
);


--
-- Name: add_task_state_with_logs(bigint, public.task_status, text, jsonb, jsonb, jsonb[]); Type: FUNCTION; Schema: public; Owner: -
--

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
$$;


--
-- Name: FUNCTION add_task_state_with_logs(p_task_id bigint, p_status public.task_status, p_executor text, p_req jsonb, p_res jsonb, p_logs jsonb[]); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.add_task_state_with_logs(p_task_id bigint, p_status public.task_status, p_executor text, p_req jsonb, p_res jsonb, p_logs jsonb[]) IS 'Adds a task state with associated logs and updates the task status';


--
-- Name: add_wallet_audit_log(uuid, text, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.add_wallet_audit_log(p_wallet_id uuid, p_operation text, p_metadata jsonb DEFAULT '{}'::jsonb) RETURNS bigint
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  log_id BIGINT;
BEGIN
  INSERT INTO wallet_audit_logs (
    wallet_id,
    user_id,
    operation,
    metadata
  ) VALUES (
    p_wallet_id,
    auth.uid(),
    p_operation,
    p_metadata
  ) RETURNING id INTO log_id;
  
  RETURN log_id;
END;
$$;


--
-- Name: assign_next_task_to_runner(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assign_next_task_to_runner(p_runner_id text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: assign_task_to_runner(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assign_task_to_runner(p_task_id bigint, p_runner_id text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: assign_tasks_to_runners(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: auto_cleanup(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.auto_cleanup() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM cleanup_old_task_logs();
    PERFORM cleanup_old_analytics_logs();
    
    -- 执行 VACUUM 和 ANALYZE
    VACUUM ANALYZE;
    
    RAISE NOTICE '自动清理任务完成';
END;
$$;


--
-- Name: auto_cleanup_with_stats(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.auto_cleanup_with_stats() RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    task_logs_deleted INTEGER;
    tasks_deleted INTEGER;
    analytics_deleted INTEGER := 0;
BEGIN
    -- 清理任务日志并记录删除数量
    DELETE FROM task_logs 
    WHERE created_at < NOW() - INTERVAL '30 days';
    GET DIAGNOSTICS task_logs_deleted = ROW_COUNT;
    
    -- 清理过期任务并记录删除数量
    DELETE FROM tasks 
    WHERE status IN ('SUCCESS', 'ERRORED') 
    AND updated_at < NOW() - INTERVAL '7 days';
    GET DIAGNOSTICS tasks_deleted = ROW_COUNT;
    
    -- 尝试清理分析日志
    IF EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = '_analytics' 
        AND table_name = 'log_entries'
    ) THEN
        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';
        GET DIAGNOSTICS analytics_deleted = ROW_COUNT;
    END IF;
    
    -- 记录清理历史
    INSERT INTO cleanup_history (cleanup_type, records_deleted, notes) VALUES 
    ('task_logs', task_logs_deleted, '删除30天前的任务日志'),
    ('tasks', tasks_deleted, '删除7天前的成功/失败任务'),
    ('analytics', analytics_deleted, '删除7天前的分析日志');
    
    -- 执行 VACUUM 和 ANALYZE
    VACUUM ANALYZE;
    
    RAISE NOTICE '自动清理完成：task_logs删除%行，tasks删除%行，analytics删除%行', 
                 task_logs_deleted, tasks_deleted, analytics_deleted;
END;
$$;


--
-- Name: batch_upsert_wallet_balances(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.batch_upsert_wallet_balances(p_balances jsonb) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    balance_record JSONB;
BEGIN
    -- p_balances should be an array of objects with: wallet_id, network, sol_balance, token_balances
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
$$;


--
-- Name: cancel_task(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cancel_task(p_task_id bigint, p_reason text DEFAULT 'Cancelled by user'::text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: cleanup_old_analytics_logs(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cleanup_old_analytics_logs() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- 检查是否存在 _analytics.log_entries 表
    IF EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = '_analytics' 
        AND table_name = 'log_entries'
    ) THEN
        -- 删除7天前的分析日志
        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';
        RAISE NOTICE '清理完成：删除了过期的分析日志';
    ELSE
        RAISE NOTICE '跳过：_analytics.log_entries 表不存在';
    END IF;
END;
$$;


--
-- Name: cleanup_old_task_logs(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cleanup_old_task_logs() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- 删除30天前的任务日志
    DELETE FROM task_logs 
    WHERE created_at < NOW() - INTERVAL '30 days';
    
    -- 删除7天前的成功/失败任务
    DELETE FROM tasks 
    WHERE status IN ('SUCCESS', 'ERRORED') 
    AND updated_at < NOW() - INTERVAL '7 days';
    
    -- 记录清理操作
    RAISE NOTICE '清理完成：删除了过期的任务日志和任务记录';
END;
$$;


--
-- Name: cleanup_old_wallet_balances(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cleanup_old_wallet_balances(p_days_to_keep integer DEFAULT 30) RETURNS integer
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM wallet_balances
    WHERE last_updated < NOW() - INTERVAL '1 day' * p_days_to_keep;
    
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$;


--
-- Name: complete_task(bigint, text, boolean, jsonb, integer, jsonb[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.complete_task(p_task_id bigint, p_runner_id text, p_success boolean, p_result jsonb DEFAULT NULL::jsonb, p_progress integer DEFAULT 100, p_logs jsonb[] DEFAULT NULL::jsonb[]) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: count_running_tasks(); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: FUNCTION count_running_tasks(); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.count_running_tasks() IS 'Returns the count of currently running tasks';


--
-- Name: create_task(public.task_type, integer, uuid, text, jsonb, integer, bigint[], jsonb[]); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: create_task_unsafe(uuid, public.task_type, integer, uuid, text, jsonb, integer, bigint[], jsonb[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.create_task_unsafe(p_user_id uuid, p_type public.task_type, p_priority integer DEFAULT 5, p_wallet_group_id uuid DEFAULT NULL::uuid, p_target_token text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb, p_max_retries integer DEFAULT 3, p_dependencies bigint[] DEFAULT ARRAY[]::bigint[], p_initial_logs jsonb[] DEFAULT ARRAY[]::jsonb[]) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
    p_initial_logs
  );
  
  RETURN task_id;
END;
$$;


--
-- Name: create_task_with_states(public.task_type, integer, jsonb, integer, bigint[], text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.create_task_with_states(p_type public.task_type, p_priority integer DEFAULT 5, p_metadata jsonb DEFAULT '{}'::jsonb, p_max_retries integer DEFAULT 3, p_dependencies bigint[] DEFAULT ARRAY[]::bigint[], p_initial_states text DEFAULT '[]'::text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: FUNCTION create_task_with_states(p_type public.task_type, p_priority integer, p_metadata jsonb, p_max_retries integer, p_dependencies bigint[], p_initial_states text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.create_task_with_states(p_type public.task_type, p_priority integer, p_metadata jsonb, p_max_retries integer, p_dependencies bigint[], p_initial_states text) IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.';


--
-- Name: create_task_with_states_unsafe(uuid, public.task_type, integer, jsonb, integer, bigint[], text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.create_task_with_states_unsafe(p_user_id uuid, p_type public.task_type, p_priority integer DEFAULT 5, p_metadata jsonb DEFAULT '{}'::jsonb, p_max_retries integer DEFAULT 3, p_dependencies bigint[] DEFAULT ARRAY[]::bigint[], p_initial_states text DEFAULT '[]'::text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: FUNCTION create_task_with_states_unsafe(p_user_id uuid, p_type public.task_type, p_priority integer, p_metadata jsonb, p_max_retries integer, p_dependencies bigint[], p_initial_states text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.create_task_with_states_unsafe(p_user_id uuid, p_type public.task_type, p_priority integer, p_metadata jsonb, p_max_retries integer, p_dependencies bigint[], p_initial_states text) IS 'Creates a task with custom initial states for a specific user. For admin/service use only!';


--
-- Name: delete_wallet(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.delete_wallet(p_wallet_id uuid) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  affected_rows INTEGER;
  wallet_address TEXT;
BEGIN
  -- Get the wallet address for logging
  SELECT address INTO wallet_address
  FROM wallets
  WHERE id = p_wallet_id AND user_id = auth.uid();
  
  -- Only proceed if the wallet exists and belongs to the user
  IF wallet_address IS NOT NULL THEN
    -- Log the deletion in the audit log
    PERFORM add_wallet_audit_log(
      p_wallet_id, 
      'wallet_deleted', 
      jsonb_build_object('address', wallet_address)
    );
    
    -- Delete the wallet
    DELETE FROM wallets
    WHERE id = p_wallet_id AND user_id = auth.uid()
    RETURNING 1 INTO affected_rows;
    
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END;
$$;


--
-- Name: get_current_rpc_url(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_current_rpc_url(p_user_id uuid DEFAULT auth.uid()) RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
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
$$;


--
-- Name: get_effective_network_settings(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_effective_network_settings(p_user_id uuid DEFAULT auth.uid()) RETURNS TABLE(id bigint, active_network public.network_type, mainnet_rpc_url text, devnet_rpc_url text, testnet_rpc_url text, custom_rpc_url text, custom_network_name text, enable_jito_acceleration boolean, enable_bloxroute_acceleration boolean, priority_fee_unit_price integer, priority_fee_unit_limit integer, is_from_global boolean)
    LANGUAGE plpgsql
    AS $$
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
        ns.priority_fee_unit_price,
        ns.priority_fee_unit_limit,
        false as is_from_global
    FROM network_settings ns
    WHERE ns.user_id = p_user_id;

    -- If no user-specific settings found, return default settings
    IF NOT FOUND THEN
        RETURN QUERY
        SELECT 
            0::bigint as id,
            'devnet'::network_type as active_network,
            'https://api.mainnet-beta.solana.com'::text as mainnet_rpc_url,
            'https://api.devnet.solana.com'::text as devnet_rpc_url,
            'https://api.testnet.solana.com'::text as testnet_rpc_url,
            NULL::text as custom_rpc_url,
            NULL::text as custom_network_name,
            true as enable_jito_acceleration,
            true as enable_bloxroute_acceleration,
            50000 as priority_fee_unit_price,
            300000 as priority_fee_unit_limit,
            true as is_from_global;
    END IF;
END;
$$;


--
-- Name: get_my_task_by_id(bigint); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_my_task_by_id(p_task_id bigint) RETURNS json
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: FUNCTION get_my_task_by_id(p_task_id bigint); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.get_my_task_by_id(p_task_id bigint) IS 'Gets a task by ID with all related states and logs, with row-level security applied. For authenticated users to access their own tasks.';


--
-- Name: get_task_by_id(bigint); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: FUNCTION get_task_by_id(p_task_id bigint); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.get_task_by_id(p_task_id bigint) IS 'Gets a task by ID with all related states and logs. For admin/service use only.';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tasks (
    id bigint NOT NULL,
    created_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    updated_time bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    type public.task_type NOT NULL,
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
    status public.task_status DEFAULT 'SUBMITTED'::public.task_status NOT NULL
);

ALTER TABLE ONLY public.tasks REPLICA IDENTITY FULL;


--
-- Name: TABLE tasks; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.tasks IS 'Tasks table updated to support batch-transfer and pump-amm-swap operations';


--
-- Name: get_tasks_by_status(public.task_status[]); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_tasks_by_status(p_status public.task_status[]) RETURNS SETOF public.tasks
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN QUERY
  SELECT *
  FROM tasks
  WHERE status = ANY(p_status)
  ORDER BY priority DESC, created_time ASC;
END;
$$;


--
-- Name: get_wallet_balance_last_updated(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_wallet_balance_last_updated(p_wallet_id uuid, p_network text) RETURNS timestamp with time zone
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    last_update TIMESTAMP WITH TIME ZONE;
BEGIN
    SELECT last_updated INTO last_update
    FROM wallet_balances
    WHERE wallet_id = p_wallet_id AND network = p_network;
    
    RETURN COALESCE(last_update, '1970-01-01'::TIMESTAMP WITH TIME ZONE);
END;
$$;


--
-- Name: get_wallet_balances_by_network(text, uuid[]); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: get_wallet_with_key_pair(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_wallet_with_key_pair(p_wallet_id uuid) RETURNS TABLE(id uuid, address text, name text, wallet_group_id uuid, wallet_key_pair_encrypted jsonb, created_at timestamp with time zone, updated_at timestamp with time zone)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    w.id,
    w.address,
    w.name,
    w.wallet_group_id,
    w.wallet_key_pair_encrypted,
    w.created_at,
    w.updated_at
  FROM wallets w
  WHERE w.id = p_wallet_id AND w.user_id = auth.uid();
END;
$$;


--
-- Name: get_wallets_by_group(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_wallets_by_group(p_wallet_group_id uuid) RETURNS TABLE(id uuid, address text, name text, wallet_group_id uuid, has_key_pair boolean, created_at timestamp with time zone, updated_at timestamp with time zone)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
  RETURN QUERY
  SELECT
    w.id,
    w.address,
    w.name,
    w.wallet_group_id,
    w.wallet_key_pair_encrypted IS NOT NULL AS has_key_pair,
    w.created_at,
    w.updated_at
  FROM wallets w
  WHERE 
    w.wallet_group_id = p_wallet_group_id AND 
    w.user_id = auth.uid()
  ORDER BY w.created_at DESC;
END;
$$;


--
-- Name: increment_used_in_tasks(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.increment_used_in_tasks() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN COALESCE(NEW.used_in_tasks, 0) + 1; END; $$;


--
-- Name: insert_wallet_with_encrypted_key(text, text, uuid, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.insert_wallet_with_encrypted_key(p_address text, p_name text, p_wallet_group_id uuid, p_public_key text, p_encrypted_private_key text) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  wallet_id UUID;
BEGIN
  -- Insert wallet with encrypted key
  INSERT INTO wallets (
    address,
    name,
    wallet_group_id,
    user_id,
    public_key,
    encrypted_private_key
  ) VALUES (
    p_address,
    p_name,
    p_wallet_group_id,
    auth.uid(),
    p_public_key,
    p_encrypted_private_key
  ) RETURNING id INTO wallet_id;
  
  RETURN wallet_id;
END;
$$;


--
-- Name: insert_wallet_with_encrypted_key_pair(text, text, uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.insert_wallet_with_encrypted_key_pair(p_address text, p_name text, p_wallet_group_id uuid, p_wallet_key_pair_encrypted jsonb) RETURNS uuid
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  wallet_id UUID;
BEGIN
  -- Insert wallet with encrypted key pair
  INSERT INTO wallets (
    address,
    name,
    wallet_group_id,
    user_id,
    wallet_key_pair_encrypted
  ) VALUES (
    p_address,
    p_name,
    p_wallet_group_id,
    auth.uid(),
    p_wallet_key_pair_encrypted
  ) RETURNING id INTO wallet_id;
  
  -- Log the wallet creation in the audit log
  PERFORM add_wallet_audit_log(
    wallet_id, 
    'wallet_created', 
    jsonb_build_object('address', p_address)
  );
  
  RETURN wallet_id;
END;
$$;


--
-- Name: FUNCTION insert_wallet_with_encrypted_key_pair(p_address text, p_name text, p_wallet_group_id uuid, p_wallet_key_pair_encrypted jsonb); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.insert_wallet_with_encrypted_key_pair(p_address text, p_name text, p_wallet_group_id uuid, p_wallet_key_pair_encrypted jsonb) IS 'Securely adds a wallet with encrypted credentials using JSONB format. The TEXT parameter version was removed to eliminate ambiguity.';


--
-- Name: on_task_state_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.on_task_state_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: on_task_update(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.on_task_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: pause_task(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.pause_task(p_task_id bigint, p_reason text DEFAULT 'Paused by user'::text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  current_status task_status;
  runner_id TEXT;
BEGIN
  -- Get current task status
  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;
  
  -- Only allow pausing tasks that are in progress or retrying
  IF current_status NOT IN ('IN_PROGRESS', 'RETRYING', 'QUEUED') THEN
    RAISE EXCEPTION 'Cannot pause task with status %', current_status;
  END IF;
  
  -- Get the current runner ID if task is assigned
  SELECT tr.id INTO runner_id
  FROM task_runners tr
  WHERE tr.task_id = p_task_id;
  
  -- Update the task status to paused
  UPDATE tasks 
  SET 
    status = 'PAUSED',
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    'PAUSED'::task_status,
    runner_id,
    NULL::JSONB,
    json_build_object('reason', p_reason)::JSONB,
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task paused: ' || p_reason,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('reason', p_reason, 'previous_status', current_status)
      )
    ]::JSONB[]
  );
  
  -- Unassign from runner to prevent it from being picked up
  IF runner_id IS NOT NULL THEN
    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;
  END IF;
  
  RETURN TRUE;
END;
$$;


--
-- Name: FUNCTION pause_task(p_task_id bigint, p_reason text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.pause_task(p_task_id bigint, p_reason text) IS 'Pauses an active task. Fixed type casting issues.';


--
-- Name: register_task_runner(text, integer, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.register_task_runner(p_runner_id text, p_process_id integer, p_metadata jsonb DEFAULT '{}'::jsonb) RETURNS text
    LANGUAGE plpgsql
    AS $$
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
$$;


--
-- Name: resume_task(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.resume_task(p_task_id bigint, p_reason text DEFAULT 'Resumed by user'::text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  current_status task_status;
BEGIN
  -- Get current task status
  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;
  
  -- Only allow resuming paused tasks
  IF current_status != 'PAUSED' THEN
    RAISE EXCEPTION 'Cannot resume task with status %', current_status;
  END IF;
  
  -- Update the task status back to queued so it can be picked up by runners
  UPDATE tasks 
  SET 
    status = 'QUEUED',
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change
  PERFORM add_task_state_with_logs(
    p_task_id,
    'QUEUED'::task_status,
    NULL::TEXT,
    NULL::JSONB,
    json_build_object('reason', p_reason)::JSONB,
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task resumed: ' || p_reason,
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object('reason', p_reason, 'previous_status', current_status)
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$;


--
-- Name: FUNCTION resume_task(p_task_id bigint, p_reason text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.resume_task(p_task_id bigint, p_reason text) IS 'Resumes a paused task. Fixed type casting issues.';


--
-- Name: retry_task(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.retry_task(p_task_id bigint, p_reason text DEFAULT 'Retried by user'::text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
  current_status task_status;
  current_error_count INTEGER;
  task_max_retries INTEGER;  -- Renamed to avoid ambiguity
  task_user_id UUID;
BEGIN
  -- Get current task information
  SELECT status, error_count, max_retries, user_id 
  INTO current_status, current_error_count, task_max_retries, task_user_id
  FROM tasks WHERE id = p_task_id;
  
  -- Check if task exists
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Task % not found', p_task_id;
  END IF;
  
  -- Check user authorization
  IF task_user_id != auth.uid() THEN
    RAISE EXCEPTION 'Unauthorized to retry this task';
  END IF;
  
  -- Only allow retrying failed, cancelled, or errored tasks
  IF current_status NOT IN ('ERRORED', 'CANCELLED', 'STOPPED') THEN
    RAISE EXCEPTION 'Cannot retry task with status %', current_status;
  END IF;
  
  -- Check retry limits (if max_retries is set)
  IF task_max_retries IS NOT NULL AND current_error_count >= task_max_retries THEN
    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, task_max_retries;
  END IF;
  
  -- Reset task status and increment error count for tracking
  UPDATE tasks 
  SET 
    status = 'QUEUED',
    progress = 0,
    result = NULL,
    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_task_id;
  
  -- Add state change to indicate retry
  PERFORM add_task_state_with_logs(
    p_task_id,
    'QUEUED'::task_status,    -- Explicitly cast to task_status
    NULL::TEXT,               -- Explicitly cast to TEXT
    NULL::JSONB,              -- Explicitly cast to JSONB
    json_build_object(
      'reason', p_reason,
      'retry_attempt', current_error_count + 1,
      'max_retries', task_max_retries
    )::JSONB,                 -- Explicitly cast to JSONB
    ARRAY[
      json_build_object(
        'level', 'info',
        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || 
                   CASE WHEN task_max_retries IS NOT NULL THEN '/' || task_max_retries::TEXT ELSE '' END || ')',
        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,
        'context', json_build_object(
          'reason', p_reason, 
          'previous_status', current_status,
          'retry_attempt', current_error_count + 1,
          'max_retries', task_max_retries
        )
      )
    ]::JSONB[]
  );
  
  RETURN TRUE;
END;
$$;


--
-- Name: FUNCTION retry_task(p_task_id bigint, p_reason text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.retry_task(p_task_id bigint, p_reason text) IS 'Retries a failed task by resetting its status to QUEUED. Fixed ambiguous column reference and type casting issues.';


--
-- Name: safe_update_task_status(bigint, public.task_status, public.task_status); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.safe_update_task_status(p_task_id bigint, p_new_status public.task_status, p_expected_status public.task_status DEFAULT NULL::public.task_status) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_row_count INT;
BEGIN
    IF p_expected_status IS NOT NULL THEN
        UPDATE tasks
        SET status = p_new_status,
            updated_time = EXTRACT(epoch FROM NOW()) * 1000
        WHERE id = p_task_id 
        AND status = p_expected_status;
    ELSE
        UPDATE tasks
        SET status = p_new_status,
            updated_time = EXTRACT(epoch FROM NOW()) * 1000
        WHERE id = p_task_id;
    END IF;
    
    GET DIAGNOSTICS v_row_count = ROW_COUNT;
    RETURN v_row_count > 0;
END;
$$;


--
-- Name: update_task_runner_heartbeat(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_task_runner_heartbeat(p_runner_id text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  UPDATE task_runners 
  SET last_heartbeat = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT
  WHERE id = p_runner_id;
  
  RETURN FOUND;
END;
$$;


--
-- Name: update_task_updated_time(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_task_updated_time() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT;
  RETURN NEW;
END;
$$;


--
-- Name: update_token_updated_time(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_token_updated_time() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_time = (EXTRACT(epoch FROM now()) * 1000)::bigint;
  RETURN NEW;
END;
$$;


--
-- Name: update_wallet_key_pair_encrypted(uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_wallet_key_pair_encrypted(p_wallet_id uuid, p_wallet_key_pair_encrypted jsonb) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  affected_rows INTEGER;
BEGIN
  -- Update the wallet's encrypted key pair
  UPDATE wallets
  SET wallet_key_pair_encrypted = p_wallet_key_pair_encrypted
  WHERE id = p_wallet_id AND user_id = auth.uid()
  RETURNING 1 INTO affected_rows;
  
  -- Log the update in the audit log if successful
  IF affected_rows = 1 THEN
    PERFORM add_wallet_audit_log(
      p_wallet_id, 
      'key_pair_updated', 
      '{}'::jsonb
    );
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END;
$$;


--
-- Name: upsert_network_settings(public.network_type, text, text, text, text, text, boolean, boolean, integer, integer, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.upsert_network_settings(p_active_network public.network_type, p_mainnet_rpc_url text DEFAULT NULL::text, p_devnet_rpc_url text DEFAULT NULL::text, p_testnet_rpc_url text DEFAULT NULL::text, p_custom_rpc_url text DEFAULT NULL::text, p_custom_network_name text DEFAULT NULL::text, p_enable_jito_acceleration boolean DEFAULT true, p_enable_bloxroute_acceleration boolean DEFAULT true, p_priority_fee_unit_price integer DEFAULT 50000, p_priority_fee_unit_limit integer DEFAULT 300000, p_user_id uuid DEFAULT auth.uid()) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_network_settings_id bigint;
BEGIN
    -- Try to update existing record first
    UPDATE network_settings 
    SET 
        active_network = p_active_network,
        mainnet_rpc_url = p_mainnet_rpc_url,
        devnet_rpc_url = p_devnet_rpc_url,
        testnet_rpc_url = p_testnet_rpc_url,
        custom_rpc_url = p_custom_rpc_url,
        custom_network_name = p_custom_network_name,
        enable_jito_acceleration = p_enable_jito_acceleration,
        enable_bloxroute_acceleration = p_enable_bloxroute_acceleration,
        priority_fee_unit_price = p_priority_fee_unit_price,
        priority_fee_unit_limit = p_priority_fee_unit_limit,
        updated_at = NOW()
    WHERE user_id = p_user_id
    RETURNING id INTO v_network_settings_id;

    -- If no existing record, insert new one
    IF v_network_settings_id IS NULL THEN
        INSERT INTO network_settings (
            user_id,
            is_global,
            active_network,
            mainnet_rpc_url,
            devnet_rpc_url,
            testnet_rpc_url,
            custom_rpc_url,
            custom_network_name,
            enable_jito_acceleration,
            enable_bloxroute_acceleration,
            priority_fee_unit_price,
            priority_fee_unit_limit,
            updated_at
        )
        VALUES (
            p_user_id,
            false,
            p_active_network,
            p_mainnet_rpc_url,
            p_devnet_rpc_url,
            p_testnet_rpc_url,
            p_custom_rpc_url,
            p_custom_network_name,
            p_enable_jito_acceleration,
            p_enable_bloxroute_acceleration,
            p_priority_fee_unit_price,
            p_priority_fee_unit_limit,
            NOW()
        )
        RETURNING id INTO v_network_settings_id;
    END IF;

    RETURN v_network_settings_id;
END;
$$;


--
-- Name: upsert_wallet_balance(uuid, text, numeric, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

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


--
-- Name: validate_batch_transfer_metadata(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_batch_transfer_metadata(p_metadata jsonb) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (
    p_metadata ? 'rpc_endpoint' AND
    (p_metadata ? 'mode') AND
    (p_metadata->>'mode' IN ('distribute', 'collect'))
  );
END;
$$;


--
-- Name: FUNCTION validate_batch_transfer_metadata(p_metadata jsonb); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.validate_batch_transfer_metadata(p_metadata jsonb) IS 'Validates metadata for batch-transfer tasks. Mode can be "distribute" (分发) or "collect" (收集).';


--
-- Name: validate_pump_amm_swap_metadata(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_pump_amm_swap_metadata(p_metadata jsonb) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (
    p_metadata ? 'rpc_endpoint'
  );
END;
$$;


--
-- Name: FUNCTION validate_pump_amm_swap_metadata(p_metadata jsonb); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.validate_pump_amm_swap_metadata(p_metadata jsonb) IS 'Validates metadata for pump-amm-swap tasks using PumpAmmSdk.';


--
-- Name: validate_wallet_key_pair_structure(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_wallet_key_pair_structure(p_wallet_key_pair jsonb) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (
    p_wallet_key_pair ? 'version' AND
    (
      -- Version 1 (original RSA format)
      (
        p_wallet_key_pair->>'version' = '1' AND
        p_wallet_key_pair ? 'encryptedDataKey' AND
        p_wallet_key_pair ? 'iv' AND
        p_wallet_key_pair ? 'encryptedData' AND
        p_wallet_key_pair ? 'authTag'
      )
      OR
      -- Version 2 (secp256k1 format)
      (
        p_wallet_key_pair->>'version' = '2' AND
        p_wallet_key_pair ? 'publicKey' AND
        p_wallet_key_pair ? 'iv' AND
        p_wallet_key_pair ? 'encryptedData' AND
        p_wallet_key_pair ? 'authTag'
      )
    )
  );
END;
$$;


--
-- Name: verify_wallet_ownership(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.verify_wallet_ownership(p_wallet_id uuid) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
  wallet_exists BOOLEAN;
BEGIN
  SELECT EXISTS(
    SELECT 1 
    FROM wallets 
    WHERE id = p_wallet_id AND user_id = auth.uid()
  ) INTO wallet_exists;
  
  RETURN wallet_exists;
END;
$$;


--
-- Name: cleanup_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cleanup_history (
    id integer NOT NULL,
    cleanup_type text NOT NULL,
    records_deleted integer,
    execution_time timestamp without time zone DEFAULT now(),
    notes text
);


--
-- Name: cleanup_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cleanup_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cleanup_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cleanup_history_id_seq OWNED BY public.cleanup_history.id;


--
-- Name: network_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.network_settings (
    id bigint NOT NULL,
    user_id uuid,
    is_global boolean DEFAULT false NOT NULL,
    active_network public.network_type DEFAULT 'devnet'::public.network_type NOT NULL,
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
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    priority_fee_unit_price integer DEFAULT 50000 NOT NULL,
    priority_fee_unit_limit integer DEFAULT 300000 NOT NULL
);


--
-- Name: network_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.network_settings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: network_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.network_settings_id_seq OWNED BY public.network_settings.id;


--
-- Name: task_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_logs (
    id bigint NOT NULL,
    task_state_id bigint NOT NULL,
    level public.log_level NOT NULL,
    message text NOT NULL,
    "timestamp" bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    context jsonb,
    stack text
);

ALTER TABLE ONLY public.task_logs REPLICA IDENTITY FULL;


--
-- Name: task_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.task_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: task_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.task_logs_id_seq OWNED BY public.task_logs.id;


--
-- Name: task_runners; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_runners (
    id text NOT NULL,
    process_id integer NOT NULL,
    task_id bigint,
    started_at bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    last_heartbeat bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb
);


--
-- Name: task_states; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task_states (
    id bigint NOT NULL,
    task_id bigint NOT NULL,
    "timestamp" bigint DEFAULT ((EXTRACT(epoch FROM now()) * (1000)::numeric))::bigint NOT NULL,
    executor text,
    req jsonb,
    res jsonb,
    status public.task_status NOT NULL
);

ALTER TABLE ONLY public.task_states REPLICA IDENTITY FULL;


--
-- Name: task_states_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.task_states_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: task_states_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.task_states_id_seq OWNED BY public.task_states.id;


--
-- Name: tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tasks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tasks_id_seq OWNED BY public.tasks.id;


--
-- Name: tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tokens (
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
    status public.token_status DEFAULT 'initialized'::public.token_status NOT NULL,
    user_id uuid NOT NULL,
    deployed_at bigint,
    deployed_tx_id text,
    bonding_curve_address text,
    used_in_tasks integer DEFAULT 0,
    last_used_at bigint
);


--
-- Name: TABLE tokens; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.tokens IS 'Stores pre-initialized tokens with metadata and mint keypairs before blockchain deployment';


--
-- Name: COLUMN tokens.metadata_uri; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.tokens.metadata_uri IS 'IPFS URI pointing to uploaded token metadata JSON';


--
-- Name: COLUMN tokens.mint_private_key_encrypted; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.tokens.mint_private_key_encrypted IS 'Encrypted private key using the same encryption as wallets table';


--
-- Name: COLUMN tokens.used_in_tasks; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.tokens.used_in_tasks IS 'Counter tracking how many tasks have used this token';


--
-- Name: wallet_audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallet_audit_logs (
    id bigint NOT NULL,
    wallet_id uuid,
    user_id uuid,
    operation text NOT NULL,
    "timestamp" timestamp with time zone DEFAULT now(),
    metadata jsonb DEFAULT '{}'::jsonb
);


--
-- Name: wallet_audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.wallet_audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: wallet_audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.wallet_audit_logs_id_seq OWNED BY public.wallet_audit_logs.id;


--
-- Name: wallet_balances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallet_balances (
    id integer NOT NULL,
    wallet_id uuid NOT NULL,
    network text NOT NULL,
    sol_balance numeric(20,9) DEFAULT 0,
    token_balances jsonb DEFAULT '{}'::jsonb,
    last_updated timestamp with time zone DEFAULT now(),
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT wallet_balances_network_check CHECK ((network = ANY (ARRAY['mainnet'::text, 'devnet'::text])))
);


--
-- Name: wallet_balances_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.wallet_balances_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: wallet_balances_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.wallet_balances_id_seq OWNED BY public.wallet_balances.id;


--
-- Name: wallet_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallet_groups (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: wallets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wallets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    address text NOT NULL,
    name text,
    wallet_group_id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    wallet_key_pair_encrypted jsonb,
    CONSTRAINT wallet_key_pair_encrypted_valid_json CHECK (((wallet_key_pair_encrypted IS NULL) OR ((wallet_key_pair_encrypted ? 'version'::text) AND ((((wallet_key_pair_encrypted ->> 'version'::text) = '1'::text) AND (wallet_key_pair_encrypted ? 'encryptedDataKey'::text) AND (wallet_key_pair_encrypted ? 'iv'::text) AND (wallet_key_pair_encrypted ? 'encryptedData'::text) AND (wallet_key_pair_encrypted ? 'authTag'::text)) OR (((wallet_key_pair_encrypted ->> 'version'::text) = '2'::text) AND (wallet_key_pair_encrypted ? 'publicKey'::text) AND (wallet_key_pair_encrypted ? 'iv'::text) AND (wallet_key_pair_encrypted ? 'encryptedData'::text) AND (wallet_key_pair_encrypted ? 'authTag'::text))))))
);


--
-- Name: CONSTRAINT wallet_key_pair_encrypted_valid_json ON wallets; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT wallet_key_pair_encrypted_valid_json ON public.wallets IS 'Validates that wallet_key_pair_encrypted has the correct structure for encryption version 1 (RSA) or version 2 (secp256k1)';


--
-- Name: cleanup_history id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cleanup_history ALTER COLUMN id SET DEFAULT nextval('public.cleanup_history_id_seq'::regclass);


--
-- Name: network_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.network_settings ALTER COLUMN id SET DEFAULT nextval('public.network_settings_id_seq'::regclass);


--
-- Name: task_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_logs ALTER COLUMN id SET DEFAULT nextval('public.task_logs_id_seq'::regclass);


--
-- Name: task_states id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_states ALTER COLUMN id SET DEFAULT nextval('public.task_states_id_seq'::regclass);


--
-- Name: tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks ALTER COLUMN id SET DEFAULT nextval('public.tasks_id_seq'::regclass);


--
-- Name: wallet_audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_audit_logs ALTER COLUMN id SET DEFAULT nextval('public.wallet_audit_logs_id_seq'::regclass);


--
-- Name: wallet_balances id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_balances ALTER COLUMN id SET DEFAULT nextval('public.wallet_balances_id_seq'::regclass);


--
-- Name: cleanup_history cleanup_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cleanup_history
    ADD CONSTRAINT cleanup_history_pkey PRIMARY KEY (id);


--
-- Name: network_settings network_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.network_settings
    ADD CONSTRAINT network_settings_pkey PRIMARY KEY (id);


--
-- Name: task_logs task_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_logs
    ADD CONSTRAINT task_logs_pkey PRIMARY KEY (id);


--
-- Name: task_runners task_runners_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_runners
    ADD CONSTRAINT task_runners_pkey PRIMARY KEY (id);


--
-- Name: task_states task_states_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_states
    ADD CONSTRAINT task_states_pkey PRIMARY KEY (id);


--
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);


--
-- Name: tokens tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tokens
    ADD CONSTRAINT tokens_pkey PRIMARY KEY (id);


--
-- Name: wallet_audit_logs wallet_audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_audit_logs
    ADD CONSTRAINT wallet_audit_logs_pkey PRIMARY KEY (id);


--
-- Name: wallet_balances wallet_balances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_balances
    ADD CONSTRAINT wallet_balances_pkey PRIMARY KEY (id);


--
-- Name: wallet_balances wallet_balances_wallet_id_network_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_balances
    ADD CONSTRAINT wallet_balances_wallet_id_network_key UNIQUE (wallet_id, network);


--
-- Name: wallet_groups wallet_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_groups
    ADD CONSTRAINT wallet_groups_pkey PRIMARY KEY (id);


--
-- Name: wallets wallets_address_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_address_user_id_key UNIQUE (address, user_id);


--
-- Name: wallets wallets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_pkey PRIMARY KEY (id);


--
-- Name: idx_task_logs_task_state_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_logs_task_state_id ON public.task_logs USING btree (task_state_id);


--
-- Name: idx_task_runners_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_runners_task_id ON public.task_runners USING btree (task_id);


--
-- Name: idx_task_states_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_states_task_id ON public.task_states USING btree (task_id);


--
-- Name: idx_tasks_status_priority_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_status_priority_created ON public.tasks USING btree (status, priority, created_time) WHERE (status = ANY (ARRAY['SUBMITTED'::public.task_status, 'QUEUED'::public.task_status, 'RETRYING'::public.task_status, 'IN_PROGRESS'::public.task_status]));


--
-- Name: idx_tasks_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_type ON public.tasks USING btree (type);


--
-- Name: idx_tasks_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tasks_user_id ON public.tasks USING btree (user_id);


--
-- Name: idx_tokens_created_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tokens_created_time ON public.tokens USING btree (created_time);


--
-- Name: idx_tokens_mint_public_key; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tokens_mint_public_key ON public.tokens USING btree (mint_public_key);


--
-- Name: idx_tokens_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tokens_status ON public.tokens USING btree (status);


--
-- Name: idx_tokens_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tokens_user_id ON public.tokens USING btree (user_id);


--
-- Name: idx_wallet_balances_last_updated; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wallet_balances_last_updated ON public.wallet_balances USING btree (last_updated);


--
-- Name: idx_wallet_balances_wallet_network; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_wallet_balances_wallet_network ON public.wallet_balances USING btree (wallet_id, network);


--
-- Name: unique_global_network_settings; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX unique_global_network_settings ON public.network_settings USING btree (is_global) WHERE (is_global = true);


--
-- Name: unique_user_network_settings; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX unique_user_network_settings ON public.network_settings USING btree (user_id) WHERE (user_id IS NOT NULL);


--
-- Name: task_states task_state_change_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER task_state_change_trigger AFTER INSERT ON public.task_states FOR EACH ROW EXECUTE FUNCTION public.on_task_state_change();


--
-- Name: tasks task_update_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER task_update_trigger BEFORE UPDATE ON public.tasks FOR EACH ROW EXECUTE FUNCTION public.on_task_update();


--
-- Name: tasks trigger_update_task_updated_time; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_update_task_updated_time BEFORE UPDATE ON public.tasks FOR EACH ROW EXECUTE FUNCTION public.update_task_updated_time();


--
-- Name: tokens trigger_update_token_updated_time; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_update_token_updated_time BEFORE UPDATE ON public.tokens FOR EACH ROW EXECUTE FUNCTION public.update_token_updated_time();


--
-- Name: task_states fk_task; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_states
    ADD CONSTRAINT fk_task FOREIGN KEY (task_id) REFERENCES public.tasks(id) ON DELETE CASCADE;


--
-- Name: task_logs fk_task_state; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_logs
    ADD CONSTRAINT fk_task_state FOREIGN KEY (task_state_id) REFERENCES public.task_states(id) ON DELETE CASCADE;


--
-- Name: network_settings network_settings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.network_settings
    ADD CONSTRAINT network_settings_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: task_logs task_logs_task_state_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_logs
    ADD CONSTRAINT task_logs_task_state_id_fkey FOREIGN KEY (task_state_id) REFERENCES public.task_states(id) ON DELETE CASCADE;


--
-- Name: task_runners task_runners_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_runners
    ADD CONSTRAINT task_runners_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(id) ON DELETE SET NULL;


--
-- Name: task_states task_states_task_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task_states
    ADD CONSTRAINT task_states_task_id_fkey FOREIGN KEY (task_id) REFERENCES public.tasks(id) ON DELETE CASCADE;


--
-- Name: tasks tasks_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: tasks tasks_wallet_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tasks
    ADD CONSTRAINT tasks_wallet_group_id_fkey FOREIGN KEY (wallet_group_id) REFERENCES public.wallet_groups(id);


--
-- Name: tokens tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tokens
    ADD CONSTRAINT tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: wallet_audit_logs wallet_audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_audit_logs
    ADD CONSTRAINT wallet_audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: wallet_audit_logs wallet_audit_logs_wallet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_audit_logs
    ADD CONSTRAINT wallet_audit_logs_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES public.wallets(id) ON DELETE CASCADE;


--
-- Name: wallet_balances wallet_balances_wallet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_balances
    ADD CONSTRAINT wallet_balances_wallet_id_fkey FOREIGN KEY (wallet_id) REFERENCES public.wallets(id) ON DELETE CASCADE;


--
-- Name: wallet_groups wallet_groups_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallet_groups
    ADD CONSTRAINT wallet_groups_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: wallets wallets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: wallets wallets_wallet_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wallets
    ADD CONSTRAINT wallets_wallet_group_id_fkey FOREIGN KEY (wallet_group_id) REFERENCES public.wallet_groups(id) ON DELETE CASCADE;


--
-- Name: network_settings Admin can manage global network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin can manage global network settings" ON public.network_settings USING (((is_global = true) AND (user_id IS NULL) AND ((auth.jwt() ->> 'role'::text) = 'admin'::text))) WITH CHECK (((is_global = true) AND (user_id IS NULL) AND ((auth.jwt() ->> 'role'::text) = 'admin'::text)));


--
-- Name: network_settings Users can delete their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own network settings" ON public.network_settings FOR DELETE USING ((user_id = auth.uid()));


--
-- Name: network_settings Users can insert their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own network settings" ON public.network_settings FOR INSERT WITH CHECK (((user_id = auth.uid()) AND (is_global = false)));


--
-- Name: wallet_balances Users can only access their own wallet balances; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can only access their own wallet balances" ON public.wallet_balances USING ((wallet_id IN ( SELECT wallets.id
   FROM public.wallets
  WHERE (wallets.user_id = auth.uid()))));


--
-- Name: network_settings Users can update their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own network settings" ON public.network_settings FOR UPDATE USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));


--
-- Name: network_settings Users can view their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own network settings" ON public.network_settings FOR SELECT USING (((user_id = auth.uid()) OR ((is_global = true) AND (user_id IS NULL))));


--
-- Name: network_settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.network_settings ENABLE ROW LEVEL SECURITY;

--
-- Name: task_logs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.task_logs ENABLE ROW LEVEL SECURITY;

--
-- Name: task_logs task_logs_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY task_logs_user_policy ON public.task_logs USING (((task_state_id IN ( SELECT ts.id
   FROM (public.task_states ts
     JOIN public.tasks t ON ((ts.task_id = t.id)))
  WHERE (t.user_id = auth.uid()))) OR (auth.role() = 'service_role'::text)));


--
-- Name: task_runners; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.task_runners ENABLE ROW LEVEL SECURITY;

--
-- Name: task_runners task_runners_service_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY task_runners_service_policy ON public.task_runners USING ((auth.role() = 'service_role'::text));


--
-- Name: task_runners task_runners_user_read_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY task_runners_user_read_policy ON public.task_runners FOR SELECT USING ((task_id IN ( SELECT tasks.id
   FROM public.tasks
  WHERE (tasks.user_id = auth.uid()))));


--
-- Name: task_states; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.task_states ENABLE ROW LEVEL SECURITY;

--
-- Name: task_states task_states_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY task_states_user_policy ON public.task_states USING (((task_id IN ( SELECT tasks.id
   FROM public.tasks
  WHERE (tasks.user_id = auth.uid()))) OR (auth.role() = 'service_role'::text)));


--
-- Name: tasks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;

--
-- Name: tasks tasks_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tasks_user_policy ON public.tasks USING ((user_id = auth.uid()));


--
-- Name: tokens; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: tokens tokens_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tokens_user_policy ON public.tokens USING ((user_id = auth.uid()));


--
-- Name: wallet_audit_logs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wallet_audit_logs ENABLE ROW LEVEL SECURITY;

--
-- Name: wallet_audit_logs wallet_audit_logs_service_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY wallet_audit_logs_service_insert_policy ON public.wallet_audit_logs FOR INSERT TO service_role WITH CHECK (true);


--
-- Name: wallet_audit_logs wallet_audit_logs_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY wallet_audit_logs_user_policy ON public.wallet_audit_logs FOR SELECT USING (((user_id = auth.uid()) OR (auth.role() = 'service_role'::text)));


--
-- Name: wallet_balances; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wallet_balances ENABLE ROW LEVEL SECURITY;

--
-- Name: wallet_groups; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wallet_groups ENABLE ROW LEVEL SECURITY;

--
-- Name: wallet_groups wallet_groups_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY wallet_groups_user_policy ON public.wallet_groups USING ((user_id = auth.uid()));


--
-- Name: wallets; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;

--
-- Name: wallets wallets_user_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY wallets_user_policy ON public.wallets USING ((user_id = auth.uid()));


--
-- PostgreSQL database dump complete
--

