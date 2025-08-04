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
-- Name: _realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA _realtime;


--
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pg_net; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_net; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_net IS 'Async HTTP';


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: supabase_functions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA supabase_functions;


--
-- Name: supabase_migrations; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA supabase_migrations;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_graphql; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_graphql WITH SCHEMA graphql;


--
-- Name: EXTENSION pg_graphql; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_graphql IS 'pg_graphql: GraphQL support';


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: pgjwt; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgjwt WITH SCHEMA extensions;


--
-- Name: EXTENSION pgjwt; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgjwt IS 'JSON Web Token API for Postgresql';


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: EXTENSION supabase_vault; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION supabase_vault IS 'Supabase Vault Extension';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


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
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: FUNCTION email(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.email() IS 'Deprecated. Use auth.jwt() -> ''email'' instead.';


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: FUNCTION role(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.role() IS 'Deprecated. Use auth.jwt() -> ''role'' instead.';


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: FUNCTION uid(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.uid() IS 'Deprecated. Use auth.jwt() -> ''sub'' instead.';


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_cron_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_cron_access() IS 'Grants access to pg_cron';


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $_$
DECLARE
    func_is_graphql_resolve bool;
BEGIN
    func_is_graphql_resolve = (
        SELECT n.proname = 'resolve'
        FROM pg_event_trigger_ddl_commands() AS ev
        LEFT JOIN pg_catalog.pg_proc AS n
        ON ev.objid = n.oid
    );

    IF func_is_graphql_resolve
    THEN
        -- Update public wrapper to pass all arguments through to the pg_graphql resolve func
        DROP FUNCTION IF EXISTS graphql_public.graphql;
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language sql
        as $$
            select graphql.resolve(
                query := query,
                variables := coalesce(variables, '{}'),
                "operationName" := "operationName",
                extensions := extensions
            );
        $$;

        -- This hook executes when `graphql.resolve` is created. That is not necessarily the last
        -- function in the extension so we need to grant permissions on existing entities AND
        -- update default permissions to any others that are created after `graphql.resolve`
        grant usage on schema graphql to postgres, anon, authenticated, service_role;
        grant select on all tables in schema graphql to postgres, anon, authenticated, service_role;
        grant execute on all functions in schema graphql to postgres, anon, authenticated, service_role;
        grant all on all sequences in schema graphql to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on tables to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on functions to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on sequences to postgres, anon, authenticated, service_role;

        -- Allow postgres role to allow granting usage on graphql and graphql_public schemas to custom roles
        grant usage on schema graphql_public to postgres with grant option;
        grant usage on schema graphql to postgres with grant option;
    END IF;

END;
$_$;


--
-- Name: FUNCTION grant_pg_graphql_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_graphql_access() IS 'Grants access to pg_graphql';


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_net_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_net_access() IS 'Grants access to pg_net';


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    AND cmd.schema_name is distinct from 'pg_temp'
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  obj record;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: FUNCTION set_graphql_placeholder(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.set_graphql_placeholder() IS 'Reintroduces placeholder function for graphql_public.graphql';


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    RAISE WARNING 'PgBouncer auth request: %', p_usename;

    RETURN QUERY
    SELECT usename::TEXT, passwd::TEXT FROM pg_catalog.pg_shadow
    WHERE usename = p_usename;
END;
$$;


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
-- Name: get_orphaned_processes(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_orphaned_processes(p_heartbeat_timeout_seconds integer) RETURNS TABLE(id text, process_id integer, task_id bigint, started_at bigint, last_heartbeat bigint, status text, metadata jsonb)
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
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
-- Regclass of the table e.g. public.notes
entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

-- I, U, D, T: insert, update ...
action realtime.action = (
    case wal ->> 'action'
        when 'I' then 'INSERT'
        when 'U' then 'UPDATE'
        when 'D' then 'DELETE'
        else 'ERROR'
    end
);

-- Is row level security enabled for the table
is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

subscriptions realtime.subscription[] = array_agg(subs)
    from
        realtime.subscription subs
    where
        subs.entity = entity_;

-- Subscription vars
roles regrole[] = array_agg(distinct us.claims_role::text)
    from
        unnest(subscriptions) us;

working_role regrole;
claimed_role regrole;
claims jsonb;

subscription_id uuid;
subscription_has_access bool;
visible_to_subscription_ids uuid[] = '{}';

-- structured info for wal's columns
columns realtime.wal_column[];
-- previous identity values for update/delete
old_columns realtime.wal_column[];

error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

-- Primary jsonb output for record
output jsonb;

begin
perform set_config('role', null, true);

columns =
    array_agg(
        (
            x->>'name',
            x->>'type',
            x->>'typeoid',
            realtime.cast(
                (x->'value') #>> '{}',
                coalesce(
                    (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                    (x->>'type')::regtype
                )
            ),
            (pks ->> 'name') is not null,
            true
        )::realtime.wal_column
    )
    from
        jsonb_array_elements(wal -> 'columns') x
        left join jsonb_array_elements(wal -> 'pk') pks
            on (x ->> 'name') = (pks ->> 'name');

old_columns =
    array_agg(
        (
            x->>'name',
            x->>'type',
            x->>'typeoid',
            realtime.cast(
                (x->'value') #>> '{}',
                coalesce(
                    (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                    (x->>'type')::regtype
                )
            ),
            (pks ->> 'name') is not null,
            true
        )::realtime.wal_column
    )
    from
        jsonb_array_elements(wal -> 'identity') x
        left join jsonb_array_elements(wal -> 'pk') pks
            on (x ->> 'name') = (pks ->> 'name');

for working_role in select * from unnest(roles) loop

    -- Update `is_selectable` for columns and old_columns
    columns =
        array_agg(
            (
                c.name,
                c.type_name,
                c.type_oid,
                c.value,
                c.is_pkey,
                pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
            )::realtime.wal_column
        )
        from
            unnest(columns) c;

    old_columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(old_columns) c;

    if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
        return next (
            jsonb_build_object(
                'schema', wal ->> 'schema',
                'table', wal ->> 'table',
                'type', action
            ),
            is_rls_enabled,
            -- subscriptions is already filtered by entity
            (select array_agg(s.subscription_id) from unnest(subscriptions) as s where claims_role = working_role),
            array['Error 400: Bad Request, no primary key']
        )::realtime.wal_rls;

    -- The claims role does not have SELECT permission to the primary key of entity
    elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
        return next (
            jsonb_build_object(
                'schema', wal ->> 'schema',
                'table', wal ->> 'table',
                'type', action
            ),
            is_rls_enabled,
            (select array_agg(s.subscription_id) from unnest(subscriptions) as s where claims_role = working_role),
            array['Error 401: Unauthorized']
        )::realtime.wal_rls;

    else
        output = jsonb_build_object(
            'schema', wal ->> 'schema',
            'table', wal ->> 'table',
            'type', action,
            'commit_timestamp', to_char(
                ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
            ),
            'columns', (
                select
                    jsonb_agg(
                        jsonb_build_object(
                            'name', pa.attname,
                            'type', pt.typname
                        )
                        order by pa.attnum asc
                    )
                from
                    pg_attribute pa
                    join pg_type pt
                        on pa.atttypid = pt.oid
                where
                    attrelid = entity_
                    and attnum > 0
                    and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
            )
        )
        -- Add "record" key for insert and update
        || case
            when action in ('INSERT', 'UPDATE') then
                jsonb_build_object(
                    'record',
                    (
                        select
                            jsonb_object_agg(
                                -- if unchanged toast, get column name and value from old record
                                coalesce((c).name, (oc).name),
                                case
                                    when (c).name is null then (oc).value
                                    else (c).value
                                end
                            )
                        from
                            unnest(columns) c
                            full outer join unnest(old_columns) oc
                                on (c).name = (oc).name
                        where
                            coalesce((c).is_selectable, (oc).is_selectable)
                            and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                    )
                )
            else '{}'::jsonb
        end
        -- Add "old_record" key for update and delete
        || case
            when action = 'UPDATE' then
                jsonb_build_object(
                        'old_record',
                        (
                            select jsonb_object_agg((c).name, (c).value)
                            from unnest(old_columns) c
                            where
                                (c).is_selectable
                                and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                        )
                    )
            when action = 'DELETE' then
                jsonb_build_object(
                    'old_record',
                    (
                        select jsonb_object_agg((c).name, (c).value)
                        from unnest(old_columns) c
                        where
                            (c).is_selectable
                            and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                    )
                )
            else '{}'::jsonb
        end;

        -- Create the prepared statement
        if is_rls_enabled and action <> 'DELETE' then
            if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                deallocate walrus_rls_stmt;
            end if;
            execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
        end if;

        visible_to_subscription_ids = '{}';

        for subscription_id, claims in (
                select
                    subs.subscription_id,
                    subs.claims
                from
                    unnest(subscriptions) subs
                where
                    subs.entity = entity_
                    and subs.claims_role = working_role
                    and (
                        realtime.is_visible_through_filters(columns, subs.filters)
                        or (
                          action = 'DELETE'
                          and realtime.is_visible_through_filters(old_columns, subs.filters)
                        )
                    )
        ) loop

            if not is_rls_enabled or action = 'DELETE' then
                visible_to_subscription_ids = visible_to_subscription_ids || subscription_id;
            else
                -- Check if RLS allows the role to see the record
                perform
                    -- Trim leading and trailing quotes from working_role because set_config
                    -- doesn't recognize the role as valid if they are included
                    set_config('role', trim(both '"' from working_role::text), true),
                    set_config('request.jwt.claims', claims::text, true);

                execute 'execute walrus_rls_stmt' into subscription_has_access;

                if subscription_has_access then
                    visible_to_subscription_ids = visible_to_subscription_ids || subscription_id;
                end if;
            end if;
        end loop;

        perform set_config('role', null, true);

        return next (
            output,
            is_rls_enabled,
            visible_to_subscription_ids,
            case
                when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                else '{}'
            end
        )::realtime.wal_rls;

    end if;
end loop;

perform set_config('role', null, true);
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
    declare
      res jsonb;
    begin
      execute format('select to_jsonb(%L::'|| type_::text || ')', val)  into res;
      return res;
    end
    $$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
      /*
      Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
      */
      declare
          op_symbol text = (
              case
                  when op = 'eq' then '='
                  when op = 'neq' then '!='
                  when op = 'lt' then '<'
                  when op = 'lte' then '<='
                  when op = 'gt' then '>'
                  when op = 'gte' then '>='
                  when op = 'in' then '= any'
                  else 'UNKNOWN OP'
              end
          );
          res boolean;
      begin
          execute format(
              'select %L::'|| type_::text || ' ' || op_symbol
              || ' ( %L::'
              || (
                  case
                      when op = 'in' then type_::text || '[]'
                      else type_::text end
              )
              || ')', val_1, val_2) into res;
          return res;
      end;
      $$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql IMMUTABLE
    AS $_$
    /*
    Should the record be visible (true) or filtered out (false) after *filters* are applied
    */
        select
            -- Default to allowed when no filters present
            $2 is null -- no filters. this should not happen because subscriptions has a default
            or array_length($2, 1) is null -- array length of an empty array is null
            or bool_and(
                coalesce(
                    realtime.check_equality_op(
                        op:=f.op,
                        type_:=coalesce(
                            col.type_oid::regtype, -- null when wal2json version <= 2.4
                            col.type_name::regtype
                        ),
                        -- cast jsonb to text
                        val_1:=col.value #>> '{}',
                        val_2:=f.value
                    ),
                    false -- if null, filter does not match
                )
            )
        from
            unnest(filters) f
            join unnest(columns) col
                on f.column_name = col.name;
    $_$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS SETOF realtime.wal_rls
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
      with pub as (
        select
          concat_ws(
            ',',
            case when bool_or(pubinsert) then 'insert' else null end,
            case when bool_or(pubupdate) then 'update' else null end,
            case when bool_or(pubdelete) then 'delete' else null end
          ) as w2j_actions,
          coalesce(
            string_agg(
              realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
              ','
            ) filter (where ppt.tablename is not null and ppt.tablename not like '% %'),
            ''
          ) w2j_add_tables
        from
          pg_publication pp
          left join pg_publication_tables ppt
            on pp.pubname = ppt.pubname
        where
          pp.pubname = publication
        group by
          pp.pubname
        limit 1
      ),
      w2j as (
        select
          x.*, pub.w2j_add_tables
        from
          pub,
          pg_logical_slot_get_changes(
            slot_name, null, max_changes,
            'include-pk', 'true',
            'include-transaction', 'false',
            'include-timestamp', 'true',
            'include-type-oids', 'true',
            'format-version', '2',
            'actions', pub.w2j_actions,
            'add-tables', pub.w2j_add_tables
          ) x
      )
      select
        xyz.wal,
        xyz.is_rls_enabled,
        xyz.subscription_ids,
        xyz.errors
      from
        w2j,
        realtime.apply_rls(
          wal := w2j.data::jsonb,
          max_record_bytes := max_record_bytes
        ) xyz(wal, is_rls_enabled, subscription_ids, errors)
      where
        w2j.w2j_add_tables <> ''
        and xyz.subscription_ids[1] is not null
    $$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
      select
        (
          select string_agg('' || ch,'')
          from unnest(string_to_array(nsp.nspname::text, null)) with ordinality x(ch, idx)
          where
            not (x.idx = 1 and x.ch = '"')
            and not (
              x.idx = array_length(string_to_array(nsp.nspname::text, null), 1)
              and x.ch = '"'
            )
        )
        || '.'
        || (
          select string_agg('' || ch,'')
          from unnest(string_to_array(pc.relname::text, null)) with ordinality x(ch, idx)
          where
            not (x.idx = 1 and x.ch = '"')
            and not (
              x.idx = array_length(string_to_array(nsp.nspname::text, null), 1)
              and x.ch = '"'
            )
          )
      from
        pg_class pc
        join pg_namespace nsp
          on pc.relnamespace = nsp.oid
      where
        pc.oid = entity
    $$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  BEGIN
    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    -- Attempt to insert the message
    INSERT INTO realtime.messages (payload, event, topic, private, extension)
    VALUES (payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      -- Capture and notify the error
      PERFORM pg_notify(
          'realtime:system',
          jsonb_build_object(
              'error', SQLERRM,
              'function', 'realtime.send',
              'event', event,
              'topic', topic,
              'private', private
          )::text
      );
  END;
END;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    /*
    Validates that the user defined filters for a subscription:
    - refer to valid columns that the claimed role may access
    - values are coercable to the correct column type
    */
    declare
        col_names text[] = coalesce(
                array_agg(c.column_name order by c.ordinal_position),
                '{}'::text[]
            )
            from
                information_schema.columns c
            where
                format('%I.%I', c.table_schema, c.table_name)::regclass = new.entity
                and pg_catalog.has_column_privilege(
                    (new.claims ->> 'role'),
                    format('%I.%I', c.table_schema, c.table_name)::regclass,
                    c.column_name,
                    'SELECT'
                );
        filter realtime.user_defined_filter;
        col_type regtype;

        in_val jsonb;
    begin
        for filter in select * from unnest(new.filters) loop
            -- Filtered column is valid
            if not filter.column_name = any(col_names) then
                raise exception 'invalid column for filter %', filter.column_name;
            end if;

            -- Type is sanitized and safe for string interpolation
            col_type = (
                select atttypid::regtype
                from pg_catalog.pg_attribute
                where attrelid = new.entity
                      and attname = filter.column_name
            );
            if col_type is null then
                raise exception 'failed to lookup type for column %', filter.column_name;
            end if;

            -- Set maximum number of entries for in filter
            if filter.op = 'in'::realtime.equality_op then
                in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
                if coalesce(jsonb_array_length(in_val), 0) > 100 then
                    raise exception 'too many values for `in` filter. Maximum 100';
                end if;
            else
                -- raises an exception if value is not coercable to type
                perform realtime.cast(filter.value, col_type);
            end if;

        end loop;

        -- Apply consistent order to filters so the unique constraint on
        -- (subscription_id, entity, filters) can't be tricked by a different filter order
        new.filters = coalesce(
            array_agg(f order by f.column_name, f.op, f.value),
            '{}'
        ) from unnest(new.filters) f;

        return new;
    end;
    $$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: add_prefixes(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.add_prefixes(_bucket_id text, _name text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    prefixes text[];
BEGIN
    prefixes := "storage"."get_prefixes"("_name");

    IF array_length(prefixes, 1) > 0 THEN
        INSERT INTO storage.prefixes (name, bucket_id)
        SELECT UNNEST(prefixes) as name, "_bucket_id" ON CONFLICT DO NOTHING;
    END IF;
END;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_prefix(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_prefix(_bucket_id text, _name text) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    -- Check if we can delete the prefix
    IF EXISTS(
        SELECT FROM "storage"."prefixes"
        WHERE "prefixes"."bucket_id" = "_bucket_id"
          AND level = "storage"."get_level"("_name") + 1
          AND "prefixes"."name" COLLATE "C" LIKE "_name" || '/%'
        LIMIT 1
    )
    OR EXISTS(
        SELECT FROM "storage"."objects"
        WHERE "objects"."bucket_id" = "_bucket_id"
          AND "storage"."get_level"("objects"."name") = "storage"."get_level"("_name") + 1
          AND "objects"."name" COLLATE "C" LIKE "_name" || '/%'
        LIMIT 1
    ) THEN
    -- There are sub-objects, skip deletion
    RETURN false;
    ELSE
        DELETE FROM "storage"."prefixes"
        WHERE "prefixes"."bucket_id" = "_bucket_id"
          AND level = "storage"."get_level"("_name")
          AND "prefixes"."name" = "_name";
        RETURN true;
    END IF;
END;
$$;


--
-- Name: delete_prefix_hierarchy_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_prefix_hierarchy_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    prefix text;
BEGIN
    prefix := "storage"."get_prefix"(OLD."name");

    IF coalesce(prefix, '') != '' THEN
        PERFORM "storage"."delete_prefix"(OLD."bucket_id", prefix);
    END IF;

    RETURN OLD;
END;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
_parts text[];
_filename text;
BEGIN
	select string_to_array(name, '/') into _parts;
	select _parts[array_length(_parts,1)] into _filename;
	-- @todo return the last part instead of 2
	return reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
_parts text[];
BEGIN
	select string_to_array(name, '/') into _parts;
	return _parts[array_length(_parts,1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql
    AS $$
DECLARE
_parts text[];
BEGIN
	select string_to_array(name, '/') into _parts;
	return _parts[1:array_length(_parts,1)-1];
END
$$;


--
-- Name: get_level(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_level(name text) RETURNS integer
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
SELECT array_length(string_to_array("name", '/'), 1);
$$;


--
-- Name: get_prefix(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_prefix(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $_$
SELECT
    CASE WHEN strpos("name", '/') > 0 THEN
             regexp_replace("name", '[\/]{1}[^\/]+\/?$', '')
         ELSE
             ''
        END;
$_$;


--
-- Name: get_prefixes(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_prefixes(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE STRICT
    AS $$
DECLARE
    parts text[];
    prefixes text[];
    prefix text;
BEGIN
    -- Split the name into parts by '/'
    parts := string_to_array("name", '/');
    prefixes := '{}';

    -- Construct the prefixes, stopping one level below the last part
    FOR i IN 1..array_length(parts, 1) - 1 LOOP
            prefix := array_to_string(parts[1:i], '/');
            prefixes := array_append(prefixes, prefix);
    END LOOP;

    RETURN prefixes;
END;
$$;


--
-- Name: get_size_by_bucket(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket() RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql
    AS $$
BEGIN
    return query
        select sum((metadata->>'size')::int) as size, obj.bucket_id
        from "storage".objects as obj
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE plpgsql
    AS $_$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT DISTINCT ON(key COLLATE "C") * from (
            SELECT
                CASE
                    WHEN position($2 IN substring(key from length($1) + 1)) > 0 THEN
                        substring(key from 1 for length($1) + position($2 IN substring(key from length($1) + 1)))
                    ELSE
                        key
                END AS key, id, created_at
            FROM
                storage.s3_multipart_uploads
            WHERE
                bucket_id = $5 AND
                key ILIKE $1 || ''%'' AND
                CASE
                    WHEN $4 != '''' AND $6 = '''' THEN
                        CASE
                            WHEN position($2 IN substring(key from length($1) + 1)) > 0 THEN
                                substring(key from 1 for length($1) + position($2 IN substring(key from length($1) + 1))) COLLATE "C" > $4
                            ELSE
                                key COLLATE "C" > $4
                            END
                    ELSE
                        true
                END AND
                CASE
                    WHEN $6 != '''' THEN
                        id COLLATE "C" > $6
                    ELSE
                        true
                    END
            ORDER BY
                key COLLATE "C" ASC, created_at ASC) as e order by key COLLATE "C" LIMIT $3'
        USING prefix_param, delimiter_param, max_keys, next_key_token, bucket_id, next_upload_token;
END;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone)
    LANGUAGE plpgsql
    AS $_$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT DISTINCT ON(name COLLATE "C") * from (
            SELECT
                CASE
                    WHEN position($2 IN substring(name from length($1) + 1)) > 0 THEN
                        substring(name from 1 for length($1) + position($2 IN substring(name from length($1) + 1)))
                    ELSE
                        name
                END AS name, id, metadata, updated_at
            FROM
                storage.objects
            WHERE
                bucket_id = $5 AND
                name ILIKE $1 || ''%'' AND
                CASE
                    WHEN $6 != '''' THEN
                    name COLLATE "C" > $6
                ELSE true END
                AND CASE
                    WHEN $4 != '''' THEN
                        CASE
                            WHEN position($2 IN substring(name from length($1) + 1)) > 0 THEN
                                substring(name from 1 for length($1) + position($2 IN substring(name from length($1) + 1))) COLLATE "C" > $4
                            ELSE
                                name COLLATE "C" > $4
                            END
                    ELSE
                        true
                END
            ORDER BY
                name COLLATE "C" ASC) as e order by name COLLATE "C" LIMIT $3'
        USING prefix_param, delimiter_param, max_keys, next_token, bucket_id, start_after;
END;
$_$;


--
-- Name: objects_insert_prefix_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_insert_prefix_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM "storage"."add_prefixes"(NEW."bucket_id", NEW."name");
    NEW.level := "storage"."get_level"(NEW."name");

    RETURN NEW;
END;
$$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: prefixes_insert_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.prefixes_insert_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM "storage"."add_prefixes"(NEW."bucket_id", NEW."name");
    RETURN NEW;
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $$
declare
    can_bypass_rls BOOLEAN;
begin
    SELECT rolbypassrls
    INTO can_bypass_rls
    FROM pg_roles
    WHERE rolname = coalesce(nullif(current_setting('role', true), 'none'), current_user);

    IF can_bypass_rls THEN
        RETURN QUERY SELECT * FROM storage.search_v1_optimised(prefix, bucketname, limits, levels, offsets, search, sortcolumn, sortorder);
    ELSE
        RETURN QUERY SELECT * FROM storage.search_legacy_v1(prefix, bucketname, limits, levels, offsets, search, sortcolumn, sortorder);
    END IF;
end;
$$;


--
-- Name: search_legacy_v1(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_legacy_v1(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
declare
    v_order_by text;
    v_sort_order text;
begin
    case
        when sortcolumn = 'name' then
            v_order_by = 'name';
        when sortcolumn = 'updated_at' then
            v_order_by = 'updated_at';
        when sortcolumn = 'created_at' then
            v_order_by = 'created_at';
        when sortcolumn = 'last_accessed_at' then
            v_order_by = 'last_accessed_at';
        else
            v_order_by = 'name';
        end case;

    case
        when sortorder = 'asc' then
            v_sort_order = 'asc';
        when sortorder = 'desc' then
            v_sort_order = 'desc';
        else
            v_sort_order = 'asc';
        end case;

    v_order_by = v_order_by || ' ' || v_sort_order;

    return query execute
        'with folders as (
           select path_tokens[$1] as folder
           from storage.objects
             where objects.name ilike $2 || $3 || ''%''
               and bucket_id = $4
               and array_length(objects.path_tokens, 1) <> $1
           group by folder
           order by folder ' || v_sort_order || '
     )
     (select folder as "name",
            null as id,
            null as updated_at,
            null as created_at,
            null as last_accessed_at,
            null as metadata from folders)
     union all
     (select path_tokens[$1] as "name",
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata
     from storage.objects
     where objects.name ilike $2 || $3 || ''%''
       and bucket_id = $4
       and array_length(objects.path_tokens, 1) = $1
     order by ' || v_order_by || ')
     limit $5
     offset $6' using levels, prefix, search, bucketname, limits, offsets;
end;
$_$;


--
-- Name: search_v1_optimised(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v1_optimised(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
declare
    v_order_by text;
    v_sort_order text;
begin
    case
        when sortcolumn = 'name' then
            v_order_by = 'name';
        when sortcolumn = 'updated_at' then
            v_order_by = 'updated_at';
        when sortcolumn = 'created_at' then
            v_order_by = 'created_at';
        when sortcolumn = 'last_accessed_at' then
            v_order_by = 'last_accessed_at';
        else
            v_order_by = 'name';
        end case;

    case
        when sortorder = 'asc' then
            v_sort_order = 'asc';
        when sortorder = 'desc' then
            v_sort_order = 'desc';
        else
            v_sort_order = 'asc';
        end case;

    v_order_by = v_order_by || ' ' || v_sort_order;

    return query execute
        'with folders as (
           select (string_to_array(name, ''/''))[level] as name
           from storage.prefixes
             where lower(prefixes.name) like lower($2 || $3) || ''%''
               and bucket_id = $4
               and level = $1
           order by name ' || v_sort_order || '
     )
     (select name,
            null as id,
            null as updated_at,
            null as created_at,
            null as last_accessed_at,
            null as metadata from folders)
     union all
     (select path_tokens[level] as "name",
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata
     from storage.objects
     where lower(objects.name) like lower($2 || $3) || ''%''
       and bucket_id = $4
       and level = $1
     order by ' || v_order_by || ')
     limit $5
     offset $6' using levels, prefix, search, bucketname, limits, offsets;
end;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
BEGIN
    RETURN query EXECUTE
        $sql$
        SELECT * FROM (
            (
                SELECT
                    split_part(name, '/', $4) AS key,
                    name || '/' AS name,
                    NULL::uuid AS id,
                    NULL::timestamptz AS updated_at,
                    NULL::timestamptz AS created_at,
                    NULL::jsonb AS metadata
                FROM storage.prefixes
                WHERE name COLLATE "C" LIKE $1 || '%'
                AND bucket_id = $2
                AND level = $4
                AND name COLLATE "C" > $5
                ORDER BY prefixes.name COLLATE "C" LIMIT $3
            )
            UNION ALL
            (SELECT split_part(name, '/', $4) AS key,
                name,
                id,
                updated_at,
                created_at,
                metadata
            FROM storage.objects
            WHERE name COLLATE "C" LIKE $1 || '%'
                AND bucket_id = $2
                AND level = $4
                AND name COLLATE "C" > $5
            ORDER BY name COLLATE "C" LIMIT $3)
        ) obj
        ORDER BY name COLLATE "C" LIMIT $3;
        $sql$
        USING prefix, bucket_name, limits, levels, start_after;
END;
$_$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


--
-- Name: http_request(); Type: FUNCTION; Schema: supabase_functions; Owner: -
--

CREATE FUNCTION supabase_functions.http_request() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'supabase_functions'
    AS $$
    DECLARE
      request_id bigint;
      payload jsonb;
      url text := TG_ARGV[0]::text;
      method text := TG_ARGV[1]::text;
      headers jsonb DEFAULT '{}'::jsonb;
      params jsonb DEFAULT '{}'::jsonb;
      timeout_ms integer DEFAULT 1000;
    BEGIN
      IF url IS NULL OR url = 'null' THEN
        RAISE EXCEPTION 'url argument is missing';
      END IF;

      IF method IS NULL OR method = 'null' THEN
        RAISE EXCEPTION 'method argument is missing';
      END IF;

      IF TG_ARGV[2] IS NULL OR TG_ARGV[2] = 'null' THEN
        headers = '{"Content-Type": "application/json"}'::jsonb;
      ELSE
        headers = TG_ARGV[2]::jsonb;
      END IF;

      IF TG_ARGV[3] IS NULL OR TG_ARGV[3] = 'null' THEN
        params = '{}'::jsonb;
      ELSE
        params = TG_ARGV[3]::jsonb;
      END IF;

      IF TG_ARGV[4] IS NULL OR TG_ARGV[4] = 'null' THEN
        timeout_ms = 1000;
      ELSE
        timeout_ms = TG_ARGV[4]::integer;
      END IF;

      CASE
        WHEN method = 'GET' THEN
          SELECT http_get INTO request_id FROM net.http_get(
            url,
            params,
            headers,
            timeout_ms
          );
        WHEN method = 'POST' THEN
          payload = jsonb_build_object(
            'old_record', OLD,
            'record', NEW,
            'type', TG_OP,
            'table', TG_TABLE_NAME,
            'schema', TG_TABLE_SCHEMA
          );

          SELECT http_post INTO request_id FROM net.http_post(
            url,
            payload,
            params,
            headers,
            timeout_ms
          );
        ELSE
          RAISE EXCEPTION 'method argument % is invalid', method;
      END CASE;

      INSERT INTO supabase_functions.hooks
        (hook_table_id, hook_name, request_id)
      VALUES
        (TG_RELID, TG_NAME, request_id);

      RETURN NEW;
    END
  $$;


--
-- Name: extensions; Type: TABLE; Schema: _realtime; Owner: -
--

CREATE TABLE _realtime.extensions (
    id uuid NOT NULL,
    type text,
    settings jsonb,
    tenant_external_id text,
    inserted_at timestamp(0) without time zone NOT NULL,
    updated_at timestamp(0) without time zone NOT NULL
);


--
-- Name: schema_migrations; Type: TABLE; Schema: _realtime; Owner: -
--

CREATE TABLE _realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);


--
-- Name: tenants; Type: TABLE; Schema: _realtime; Owner: -
--

CREATE TABLE _realtime.tenants (
    id uuid NOT NULL,
    name text,
    external_id text,
    jwt_secret text,
    max_concurrent_users integer DEFAULT 200 NOT NULL,
    inserted_at timestamp(0) without time zone NOT NULL,
    updated_at timestamp(0) without time zone NOT NULL,
    max_events_per_second integer DEFAULT 100 NOT NULL,
    postgres_cdc_default text DEFAULT 'postgres_cdc_rls'::text,
    max_bytes_per_second integer DEFAULT 100000 NOT NULL,
    max_channels_per_client integer DEFAULT 100 NOT NULL,
    max_joins_per_second integer DEFAULT 500 NOT NULL,
    suspend boolean DEFAULT false,
    jwt_jwks jsonb,
    notify_private_alpha boolean DEFAULT false,
    private_only boolean DEFAULT false NOT NULL
);


--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: TABLE audit_log_entries; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.audit_log_entries IS 'Auth: Audit trail for user actions.';


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text NOT NULL,
    code_challenge_method auth.code_challenge_method NOT NULL,
    code_challenge text NOT NULL,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone
);


--
-- Name: TABLE flow_state; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.flow_state IS 'stores metadata for pkce logins';


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: TABLE identities; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.identities IS 'Auth: Stores identities associated to a user.';


--
-- Name: COLUMN identities.email; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.identities.email IS 'Auth: Email is a generated column that references the optional email property in the identity_data';


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: TABLE instances; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.instances IS 'Auth: Manages users across multiple sites.';


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: TABLE mfa_amr_claims; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_amr_claims IS 'auth: stores authenticator method reference claims for multi factor authentication';


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: TABLE mfa_challenges; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_challenges IS 'auth: stores metadata about challenge requests made';


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid
);


--
-- Name: TABLE mfa_factors; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_factors IS 'auth: stores metadata about factors';


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.refresh_tokens IS 'Auth: Store of tokens used to refresh JWT tokens once they expire.';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: TABLE saml_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_providers IS 'Auth: Manages SAML Identity Provider connections.';


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: TABLE saml_relay_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_relay_states IS 'Auth: Contains SAML Relay State information for each Service Provider initiated login.';


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: TABLE schema_migrations; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.schema_migrations IS 'Auth: Manages updates to the auth system.';


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text
);


--
-- Name: TABLE sessions; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sessions IS 'Auth: Stores session data associated to a user.';


--
-- Name: COLUMN sessions.not_after; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.not_after IS 'Auth: Not after is a nullable column that contains a timestamp after which the session should be regarded as expired.';


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: TABLE sso_domains; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_domains IS 'Auth: Manages SSO email address domain mapping to an SSO Identity Provider.';


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: TABLE sso_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_providers IS 'Auth: Manages SSO identity provider information; see saml_providers for SAML.';


--
-- Name: COLUMN sso_providers.resource_id; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sso_providers.resource_id IS 'Auth: Uniquely identifies a SSO provider according to a user-chosen resource ID (case insensitive), useful in infrastructure as code.';


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.users IS 'Auth: Stores user login data within a secure schema.';


--
-- Name: COLUMN users.is_sso_user; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.users.is_sso_user IS 'Auth: Set this column to true when the account comes from SSO. These accounts can have duplicate emails.';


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
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
)
PARTITION BY RANGE (inserted_at);


--
-- Name: messages_2025_07_05; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_05 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_06; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_06 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_07; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_07 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_08; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_08 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_09; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_09 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_10; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_10 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_11; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_11 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_12; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_12 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: messages_2025_07_13; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages_2025_07_13 (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text
);


--
-- Name: COLUMN buckets.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.buckets.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    level integer
);


--
-- Name: COLUMN objects.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.objects.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: prefixes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.prefixes (
    bucket_id text NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    level integer GENERATED ALWAYS AS (storage.get_level(name)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: hooks; Type: TABLE; Schema: supabase_functions; Owner: -
--

CREATE TABLE supabase_functions.hooks (
    id bigint NOT NULL,
    hook_table_id integer NOT NULL,
    hook_name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    request_id bigint
);


--
-- Name: TABLE hooks; Type: COMMENT; Schema: supabase_functions; Owner: -
--

COMMENT ON TABLE supabase_functions.hooks IS 'Supabase Functions Hooks: Audit trail for triggered hooks.';


--
-- Name: hooks_id_seq; Type: SEQUENCE; Schema: supabase_functions; Owner: -
--

CREATE SEQUENCE supabase_functions.hooks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: hooks_id_seq; Type: SEQUENCE OWNED BY; Schema: supabase_functions; Owner: -
--

ALTER SEQUENCE supabase_functions.hooks_id_seq OWNED BY supabase_functions.hooks.id;


--
-- Name: migrations; Type: TABLE; Schema: supabase_functions; Owner: -
--

CREATE TABLE supabase_functions.migrations (
    version text NOT NULL,
    inserted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: schema_migrations; Type: TABLE; Schema: supabase_migrations; Owner: -
--

CREATE TABLE supabase_migrations.schema_migrations (
    version text NOT NULL,
    statements text[],
    name text
);


--
-- Name: messages_2025_07_05; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_05 FOR VALUES FROM ('2025-07-05 00:00:00') TO ('2025-07-06 00:00:00');


--
-- Name: messages_2025_07_06; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_06 FOR VALUES FROM ('2025-07-06 00:00:00') TO ('2025-07-07 00:00:00');


--
-- Name: messages_2025_07_07; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_07 FOR VALUES FROM ('2025-07-07 00:00:00') TO ('2025-07-08 00:00:00');


--
-- Name: messages_2025_07_08; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_08 FOR VALUES FROM ('2025-07-08 00:00:00') TO ('2025-07-09 00:00:00');


--
-- Name: messages_2025_07_09; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_09 FOR VALUES FROM ('2025-07-09 00:00:00') TO ('2025-07-10 00:00:00');


--
-- Name: messages_2025_07_10; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_10 FOR VALUES FROM ('2025-07-10 00:00:00') TO ('2025-07-11 00:00:00');


--
-- Name: messages_2025_07_11; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_11 FOR VALUES FROM ('2025-07-11 00:00:00') TO ('2025-07-12 00:00:00');


--
-- Name: messages_2025_07_12; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_12 FOR VALUES FROM ('2025-07-12 00:00:00') TO ('2025-07-13 00:00:00');


--
-- Name: messages_2025_07_13; Type: TABLE ATTACH; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages ATTACH PARTITION realtime.messages_2025_07_13 FOR VALUES FROM ('2025-07-13 00:00:00') TO ('2025-07-14 00:00:00');


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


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
-- Name: hooks id; Type: DEFAULT; Schema: supabase_functions; Owner: -
--

ALTER TABLE ONLY supabase_functions.hooks ALTER COLUMN id SET DEFAULT nextval('supabase_functions.hooks_id_seq'::regclass);


--
-- Data for Name: extensions; Type: TABLE DATA; Schema: _realtime; Owner: -
--

COPY _realtime.extensions (id, type, settings, tenant_external_id, inserted_at, updated_at) FROM stdin;
02c30e75-a973-40a3-b948-9842ea3844b8	postgres_cdc_rls	{"region": "us-east-1", "db_host": "QhixI0o7PYIABziLUL4f0A==", "db_name": "sWBpZNdjggEPTQVlI52Zfw==", "db_port": "+enMDFi1J/3IrrquHHwUmA==", "db_user": "uxbEq/zz8DXVD53TOI1zmw==", "slot_name": "supabase_realtime_replication_slot", "db_password": "YpWMMjrki5pZmtPitQMiofxdjPYildawAMc1oLm6ss9PNrrhma6I8nd28t/mto4/", "publication": "supabase_realtime", "ssl_enforced": false, "poll_interval_ms": 100, "poll_max_changes": 100, "poll_max_record_bytes": 1048576}	realtime-dev	2025-07-10 13:51:31	2025-07-10 13:51:31
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: _realtime; Owner: -
--

COPY _realtime.schema_migrations (version, inserted_at) FROM stdin;
20210706140551	2025-06-23 02:52:36
20220329161857	2025-06-23 02:52:36
20220410212326	2025-06-23 02:52:36
20220506102948	2025-06-23 02:52:36
20220527210857	2025-06-23 02:52:36
20220815211129	2025-06-23 02:52:36
20220815215024	2025-06-23 02:52:36
20220818141501	2025-06-23 02:52:36
20221018173709	2025-06-23 02:52:36
20221102172703	2025-06-23 02:52:36
20221223010058	2025-06-23 02:52:36
20230110180046	2025-06-23 02:52:36
20230810220907	2025-06-23 02:52:36
20230810220924	2025-06-23 02:52:36
20231024094642	2025-06-23 02:52:36
20240306114423	2025-06-23 02:52:36
20240418082835	2025-06-23 02:52:36
20240625211759	2025-06-23 02:52:36
20240704172020	2025-06-23 02:52:36
20240902173232	2025-06-23 02:52:36
20241106103258	2025-06-23 02:52:36
\.


--
-- Data for Name: tenants; Type: TABLE DATA; Schema: _realtime; Owner: -
--

COPY _realtime.tenants (id, name, external_id, jwt_secret, max_concurrent_users, inserted_at, updated_at, max_events_per_second, postgres_cdc_default, max_bytes_per_second, max_channels_per_client, max_joins_per_second, suspend, jwt_jwks, notify_private_alpha, private_only) FROM stdin;
12a22919-7c19-46e2-8b0b-668ecea8e6ae	realtime-dev	realtime-dev	pj1afUxgSxWs7GkKkPp/VCbCS3H1wh++rWqRNoWkaIRtDdK5Y6LXF23ciwZSxWPXJTRSrfG3GNTEhTfDj065bE82uuGZrojyd3by3+a2jj8=	200	2025-07-10 13:51:31	2025-07-10 13:51:31	100	postgres_cdc_rls	100000	100	100	f	\N	f	f
\.


--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.audit_log_entries (instance_id, id, payload, created_at, ip_address) FROM stdin;
00000000-0000-0000-0000-000000000000	5ea4455a-ce0c-4d14-9c7d-1fff443f2670	{"action":"login","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-07-02 04:25:42.092948+00	
00000000-0000-0000-0000-000000000000	3c4ca269-e6fe-4cc1-b6d8-32548e0b3f45	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 05:59:37.89195+00	
00000000-0000-0000-0000-000000000000	27f94682-c7d5-4f56-8afc-c829a9251ae4	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 05:59:37.895192+00	
00000000-0000-0000-0000-000000000000	b23ff051-7a36-431c-890c-899da7bea1d4	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 07:33:52.472816+00	
00000000-0000-0000-0000-000000000000	5a88b08e-fdfb-491e-a211-e7c1897e18a8	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 07:33:52.474726+00	
00000000-0000-0000-0000-000000000000	e6015644-40e7-4bcf-973e-1b7896daabec	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 08:32:03.534433+00	
00000000-0000-0000-0000-000000000000	e5d4d3fe-2f8e-404c-a731-e9d9829d8e3d	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 08:32:03.537431+00	
00000000-0000-0000-0000-000000000000	cba0a75a-6ee3-425d-96a4-5e260cb1d50b	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 09:31:25.858761+00	
00000000-0000-0000-0000-000000000000	a9e77a96-4399-43b5-bee9-82ba495caf23	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 09:31:25.860807+00	
00000000-0000-0000-0000-000000000000	7a66e1ce-8af4-4d39-ad67-0d64091f3835	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 10:29:35.606972+00	
00000000-0000-0000-0000-000000000000	b2b70d35-1adc-4223-9d34-ecce12793cd1	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 10:29:35.610988+00	
00000000-0000-0000-0000-000000000000	d824684c-a831-4175-8f70-ef27152715d8	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 11:28:19.875873+00	
00000000-0000-0000-0000-000000000000	c073577c-c68f-4652-838d-1a77592b570c	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 11:28:19.881044+00	
00000000-0000-0000-0000-000000000000	2ee50ecd-3ac3-49e9-a9e4-d207ae5ad8c0	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 12:26:49.068113+00	
00000000-0000-0000-0000-000000000000	e4e2ac70-c630-4e40-bea8-01d9733fcbcc	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 12:26:49.07303+00	
00000000-0000-0000-0000-000000000000	92763669-4333-447e-b874-5941822794d8	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 13:50:09.32631+00	
00000000-0000-0000-0000-000000000000	14fbe512-3004-4145-9844-583275a87fab	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 13:50:09.328997+00	
00000000-0000-0000-0000-000000000000	5c3ce758-d04c-46e6-b68e-6db42248a844	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 14:48:22.219246+00	
00000000-0000-0000-0000-000000000000	709ba774-24fa-417a-ba74-cd1830371f24	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 14:48:22.220827+00	
00000000-0000-0000-0000-000000000000	cd3a8792-c44e-4e38-84ed-86f5c2fb4378	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 15:46:50.481448+00	
00000000-0000-0000-0000-000000000000	5ea5b4f0-0882-479b-b63b-ab82daed1ee4	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 15:46:50.48256+00	
00000000-0000-0000-0000-000000000000	c5694b3c-e955-4e7b-946f-72e1cc728816	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 16:45:19.729137+00	
00000000-0000-0000-0000-000000000000	ee80ab95-e2e2-49c8-9801-18bc383ab0eb	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 16:45:19.730939+00	
00000000-0000-0000-0000-000000000000	eea4c51b-c362-498d-a8db-b335aa18ec36	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 17:43:45.368921+00	
00000000-0000-0000-0000-000000000000	07396139-342c-47b2-b58c-83ea8c58b811	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 17:43:45.378643+00	
00000000-0000-0000-0000-000000000000	50a1f595-96aa-41aa-9a2f-69c8167b382f	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 18:41:59.518001+00	
00000000-0000-0000-0000-000000000000	c6a3e29c-9423-4791-94b8-4bfcc265854f	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 18:41:59.524422+00	
00000000-0000-0000-0000-000000000000	68c607f1-0803-4629-a809-1bf1ce5a0768	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 19:40:15.315278+00	
00000000-0000-0000-0000-000000000000	6d77e6b9-36ac-46e6-98a7-25513276065d	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 19:40:15.322708+00	
00000000-0000-0000-0000-000000000000	7bb714fa-747d-4b92-ae73-693145782136	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 20:38:30.233067+00	
00000000-0000-0000-0000-000000000000	1e6e5346-3421-4346-81d0-c65e98bfdbfd	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 20:38:30.243571+00	
00000000-0000-0000-0000-000000000000	fc014685-21a5-4279-a2ab-ca626d69b5af	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 21:36:32.6666+00	
00000000-0000-0000-0000-000000000000	290b37ad-c947-4e04-9aac-a30b6d29e0ce	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 21:36:32.669622+00	
00000000-0000-0000-0000-000000000000	d750a7df-4326-4fc1-a0c8-e7b1b0ae0301	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 23:42:41.112629+00	
00000000-0000-0000-0000-000000000000	72ba0fac-7ab4-4250-858c-90de1cefbd2a	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-02 23:42:41.118589+00	
00000000-0000-0000-0000-000000000000	3944dff4-c991-487d-88f9-de776cd96e31	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 06:21:24.414471+00	
00000000-0000-0000-0000-000000000000	fc237794-0674-410a-a61f-c6c43e31e268	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 06:21:24.421098+00	
00000000-0000-0000-0000-000000000000	1305545a-448e-472d-a520-cdd3ba28664a	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 06:21:25.455647+00	
00000000-0000-0000-0000-000000000000	664a258a-8a01-42f7-9428-11542315b109	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 07:34:38.4606+00	
00000000-0000-0000-0000-000000000000	95999267-02b8-484b-9022-61a61dda38cf	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 07:34:38.462995+00	
00000000-0000-0000-0000-000000000000	64bec8df-076a-4458-b9f5-6339b11ca3a9	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 07:34:38.499892+00	
00000000-0000-0000-0000-000000000000	aab896b6-e682-4b42-a527-b9bf897fc15f	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 07:34:38.597952+00	
00000000-0000-0000-0000-000000000000	9263de5c-ee04-48c4-a521-3932aa997d3c	{"action":"login","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-07-03 08:07:10.974541+00	
00000000-0000-0000-0000-000000000000	27904d75-f489-4b96-9e39-08e7c3939bb2	{"action":"login","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-07-03 08:11:40.030559+00	
00000000-0000-0000-0000-000000000000	7ddf5034-caa5-4848-8d77-c3f6a99e5158	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 10:12:14.752291+00	
00000000-0000-0000-0000-000000000000	992ff481-a1d0-4716-af43-1f32730aacb3	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 10:12:14.753192+00	
00000000-0000-0000-0000-000000000000	b365c2af-6fd9-4f66-9d4d-220e5000f43e	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 10:12:47.224801+00	
00000000-0000-0000-0000-000000000000	35881af7-8061-450b-9779-0ac18c64e208	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 10:12:47.225222+00	
00000000-0000-0000-0000-000000000000	b462a541-13dc-4fcb-b08e-1d62daebab94	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 12:25:38.835171+00	
00000000-0000-0000-0000-000000000000	97199d21-97c0-4046-8c67-f312d1917c93	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 12:25:38.836959+00	
00000000-0000-0000-0000-000000000000	d1074b91-16a9-42aa-a33d-bf43faea8853	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 13:27:14.480884+00	
00000000-0000-0000-0000-000000000000	c0c7fd32-5c82-47b7-9d3d-a26f0c9a74b1	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 13:27:14.48148+00	
00000000-0000-0000-0000-000000000000	8f81f4ac-ee0b-4038-b46d-4cbdd7a5f476	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 14:26:03.804459+00	
00000000-0000-0000-0000-000000000000	fc0abf84-7179-4b0f-92a8-a35df3ed8838	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-03 14:26:03.805581+00	
00000000-0000-0000-0000-000000000000	4d146e02-faa6-4d76-bf83-161d1fdf4671	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 02:01:39.261965+00	
00000000-0000-0000-0000-000000000000	45e15c8d-1401-4c37-a7ad-61ffafd8902a	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 02:01:39.262848+00	
00000000-0000-0000-0000-000000000000	d6eb2dbf-a40c-48d8-b847-fd3d25e299ba	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 03:00:19.564164+00	
00000000-0000-0000-0000-000000000000	9dc5571a-e2dc-4f5e-802f-be8e8b62d8f5	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 03:00:19.564868+00	
00000000-0000-0000-0000-000000000000	9ff46d47-8b71-49e5-9ade-f8b4129c27aa	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 04:31:17.57325+00	
00000000-0000-0000-0000-000000000000	8ac15db4-7726-4525-bff5-a77ae82f9195	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 04:31:17.577052+00	
00000000-0000-0000-0000-000000000000	82acc517-ed2f-4a7e-b9d9-e1cc3edb65d2	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 05:35:04.364574+00	
00000000-0000-0000-0000-000000000000	a774c504-9eb7-46aa-9049-b259f5b1a8a7	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 05:35:04.365686+00	
00000000-0000-0000-0000-000000000000	ca82c65e-46e3-41ef-a7ee-dd75d652dfe1	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 10:32:16.004398+00	
00000000-0000-0000-0000-000000000000	a1d174c4-e635-4e04-8cf1-37845e6e5004	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 10:32:16.005459+00	
00000000-0000-0000-0000-000000000000	2cdec19e-decc-4930-82e0-9474d261cfe4	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 10:32:59.605892+00	
00000000-0000-0000-0000-000000000000	4b27f83c-b24e-44ed-80f1-41680b0caca3	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 10:32:59.606865+00	
00000000-0000-0000-0000-000000000000	212d8ab0-96ef-4196-b006-6dbab3725659	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 11:55:14.611559+00	
00000000-0000-0000-0000-000000000000	f19d33a1-419d-473c-8b33-3d0f50c80b8c	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 11:55:14.612414+00	
00000000-0000-0000-0000-000000000000	44fc74cc-33da-4e31-9721-08e571fec813	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 12:53:51.191233+00	
00000000-0000-0000-0000-000000000000	34f7bde0-0070-486d-9ee8-23aaaac3f6d6	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-04 12:53:51.192258+00	
00000000-0000-0000-0000-000000000000	009683a7-1c11-4aca-8e0b-df1bf0a5382d	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 03:44:12.637134+00	
00000000-0000-0000-0000-000000000000	ce0c851a-784d-4417-8d3e-1fd5b9a75431	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 03:44:12.637731+00	
00000000-0000-0000-0000-000000000000	810cae7f-2713-43cf-9d18-cb61420c0d7e	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 04:48:03.931954+00	
00000000-0000-0000-0000-000000000000	d244d254-bb12-40b8-b0c2-923261c4eea1	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 04:48:03.93233+00	
00000000-0000-0000-0000-000000000000	69e86a8c-b994-4f32-8721-7c97033163d9	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:45.884964+00	
00000000-0000-0000-0000-000000000000	5ba6f887-2c2a-4f0f-b7fb-ed6ccb35e466	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:45.885513+00	
00000000-0000-0000-0000-000000000000	0cddd218-63d9-4fcd-8516-f7642f9ca61a	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:45.907695+00	
00000000-0000-0000-0000-000000000000	a9aefc2f-6cd2-44d7-b82f-4a883001263a	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:45.994659+00	
00000000-0000-0000-0000-000000000000	37307eef-ca89-489d-b0f0-5f647439d1fe	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:46.162976+00	
00000000-0000-0000-0000-000000000000	ecab4948-8c94-47df-b997-f636527d5922	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 07:53:46.948815+00	
00000000-0000-0000-0000-000000000000	15089d03-15da-4007-8856-66700fa2a376	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 12:12:35.761705+00	
00000000-0000-0000-0000-000000000000	a1638c3a-0630-409e-a5cf-1a0f201ddd02	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-06 12:12:35.762359+00	
00000000-0000-0000-0000-000000000000	b07fa79f-598d-481f-9952-d66e19607c9a	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 02:37:56.555074+00	
00000000-0000-0000-0000-000000000000	cc194fd2-8727-4855-aee6-6b485764a38e	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 02:37:56.556967+00	
00000000-0000-0000-0000-000000000000	078601af-7bd7-45cc-a1a9-0b53e110c100	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 03:44:43.823932+00	
00000000-0000-0000-0000-000000000000	9d302195-590b-401d-bb33-eaefdc455e71	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 03:44:43.824479+00	
00000000-0000-0000-0000-000000000000	8ef3fa67-636c-424b-81ac-32409c39e581	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 04:12:56.188484+00	
00000000-0000-0000-0000-000000000000	e0720f13-4066-43d5-9793-b570cc2fdcb2	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 04:12:56.190175+00	
00000000-0000-0000-0000-000000000000	8b62667a-0de6-4579-85c5-6377f1608e49	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 06:26:12.82586+00	
00000000-0000-0000-0000-000000000000	29881807-9c41-46f3-ac3f-80a9831a7d45	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 06:26:12.826741+00	
00000000-0000-0000-0000-000000000000	cef78463-cbcd-4147-8e4f-fc4439bd9bea	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 06:26:13.767834+00	
00000000-0000-0000-0000-000000000000	7b51f6d1-68dc-48a7-b7e0-f9c7a396b4ad	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 06:34:13.868656+00	
00000000-0000-0000-0000-000000000000	defeac4f-72fb-4cc7-bb10-ea1c8674c5cf	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 06:34:13.869124+00	
00000000-0000-0000-0000-000000000000	fb7535a7-85e5-4fa8-9529-8be09a0d14fd	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 07:24:58.052293+00	
00000000-0000-0000-0000-000000000000	ca4cefa8-e244-4fb7-aa62-6c823a69d14b	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 07:24:58.052934+00	
00000000-0000-0000-0000-000000000000	74e1fbf0-0ea3-466d-8814-eba6cc8c9737	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 07:34:54.498847+00	
00000000-0000-0000-0000-000000000000	8b4cff6b-d335-47c4-b74d-454252bd0c0e	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 07:34:54.504295+00	
00000000-0000-0000-0000-000000000000	cf26c7cd-a949-46d6-b75c-9cca72372866	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 09:46:56.964261+00	
00000000-0000-0000-0000-000000000000	f147d8bc-ec06-4f10-8a3e-dea9192e9479	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 09:46:56.969998+00	
00000000-0000-0000-0000-000000000000	3d0479f3-c658-461c-a0b7-a5771c6d1df9	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 09:46:57.246366+00	
00000000-0000-0000-0000-000000000000	52e1dba6-c3f6-41d0-87fc-9c2dcf3356cb	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 10:45:36.292424+00	
00000000-0000-0000-0000-000000000000	5fd75f47-26a4-4b92-8dfe-f55398a2b1f7	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 10:45:36.297786+00	
00000000-0000-0000-0000-000000000000	c352bac0-4c19-4ea8-9048-55b6754b181b	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 11:44:34.307224+00	
00000000-0000-0000-0000-000000000000	66efeae5-e36f-4316-b578-75e1520db6b6	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 11:44:34.316801+00	
00000000-0000-0000-0000-000000000000	42a281e3-dffb-4a5d-8f9d-36ce8dde791f	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 15:48:01.651435+00	
00000000-0000-0000-0000-000000000000	4219f94d-f350-4e48-8885-800984b99b34	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-07 15:48:01.652072+00	
00000000-0000-0000-0000-000000000000	1ce457fc-154d-4814-a1d4-326d24f1b045	{"action":"login","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-07-07 16:24:31.503864+00	
00000000-0000-0000-0000-000000000000	928844dd-e5e4-4b00-a924-4d26dab70e01	{"action":"token_refreshed","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-08 01:54:55.024729+00	
00000000-0000-0000-0000-000000000000	76578a76-2ea6-46af-a0c5-af4d1548df9a	{"action":"token_revoked","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"token"}	2025-07-08 01:54:55.030339+00	
00000000-0000-0000-0000-000000000000	31130537-42b3-4671-9f0d-b88fc3be78c7	{"action":"login","actor_id":"d3fcdc48-f322-4816-9b7c-d65178511313","actor_username":"test@stardust.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-07-10 13:54:57.075262+00	
\.


--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.flow_state (id, user_id, auth_code, code_challenge_method, code_challenge, provider_type, provider_access_token, provider_refresh_token, created_at, updated_at, authentication_method, auth_code_issued_at) FROM stdin;
\.


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at, id) FROM stdin;
test@stardust.com	d3fcdc48-f322-4816-9b7c-d65178511313	{"sub": "d3fcdc48-f322-4816-9b7c-d65178511313", "email": "test@stardust.com"}	email	2025-07-02 04:14:14.078436+00	2025-07-02 04:14:14.078436+00	2025-07-02 04:14:14.078436+00	8a2571fa-a40d-494e-b76b-7c6edf0e5ad0
\.


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.instances (id, uuid, raw_base_config, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_amr_claims (session_id, created_at, updated_at, authentication_method, id) FROM stdin;
dffd9735-ba21-4b5c-8677-baaa898fc369	2025-07-02 04:25:42.115017+00	2025-07-02 04:25:42.115017+00	password	168a8e75-a518-4f27-b0d3-eeef0d6964d1
7ae2e53f-081b-470b-8f57-9658b9f9774b	2025-07-03 08:07:10.982349+00	2025-07-03 08:07:10.982349+00	password	345e7354-6cde-4515-9eea-88d89e3d1814
99c76abe-1658-49a8-be6b-59750d10a0b3	2025-07-03 08:11:40.041483+00	2025-07-03 08:11:40.041483+00	password	8590faf6-748a-4c35-9ddd-d9d3df598752
0cb606ab-29af-42ba-ab9d-48427a4f0438	2025-07-07 16:24:31.512379+00	2025-07-07 16:24:31.512379+00	password	b4f74a96-efff-4764-a7d9-9c308bea1e1f
bdf41838-83db-4fb1-a1f7-2079c7a69298	2025-07-10 13:54:57.09985+00	2025-07-10 13:54:57.09985+00	password	c0004df8-4851-4463-b632-4ee1c7f0269d
\.


--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_challenges (id, factor_id, created_at, verified_at, ip_address, otp_code, web_authn_session_data) FROM stdin;
\.


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret, phone, last_challenged_at, web_authn_credential, web_authn_aaguid) FROM stdin;
\.


--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.refresh_tokens (instance_id, id, token, user_id, revoked, created_at, updated_at, parent, session_id) FROM stdin;
00000000-0000-0000-0000-000000000000	1	oAKNWrAysoK7xjK-IdOjvA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 04:25:42.105384+00	2025-07-02 05:59:37.895951+00	\N	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	2	cJcjBQEkiwgqH0xDry1vWg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 05:59:37.898756+00	2025-07-02 07:33:52.47515+00	oAKNWrAysoK7xjK-IdOjvA	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	3	Lp2tsZ7IWa4Md4Y1dxobtQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 07:33:52.478001+00	2025-07-02 08:32:03.538016+00	cJcjBQEkiwgqH0xDry1vWg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	4	k0sOI4LbBf5bqXdYCP1QKw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 08:32:03.540866+00	2025-07-02 09:31:25.861158+00	Lp2tsZ7IWa4Md4Y1dxobtQ	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	5	_Lc7xeb_Iq1ACOssO3xnfg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 09:31:25.864898+00	2025-07-02 10:29:35.611764+00	k0sOI4LbBf5bqXdYCP1QKw	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	6	KcYdwBnzSWhmzxUfXm5How	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 10:29:35.615397+00	2025-07-02 11:28:19.881576+00	_Lc7xeb_Iq1ACOssO3xnfg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	7	bKcoXalknBQKDg8MCss0wg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 11:28:19.886328+00	2025-07-02 12:26:49.073387+00	KcYdwBnzSWhmzxUfXm5How	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	8	FR6-ci_2pZOj7XbXP2G-jA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 12:26:49.079023+00	2025-07-02 13:50:09.329559+00	bKcoXalknBQKDg8MCss0wg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	9	oLrWvkwD4eLEfyF07atAlQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 13:50:09.332583+00	2025-07-02 14:48:22.221628+00	FR6-ci_2pZOj7XbXP2G-jA	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	10	8WDhPbxC_YhaB0FYSxpppg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 14:48:22.221915+00	2025-07-02 15:46:50.483598+00	oLrWvkwD4eLEfyF07atAlQ	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	11	nqH01BgvdvmxCMu3HIyu1g	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 15:46:50.484142+00	2025-07-02 16:45:19.731355+00	8WDhPbxC_YhaB0FYSxpppg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	12	mHqY_u_DGvAI8fK6U9voiQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 16:45:19.731751+00	2025-07-02 17:43:45.380048+00	nqH01BgvdvmxCMu3HIyu1g	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	13	ozLqM4K3ZdNXMk7kv7rmJA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 17:43:45.384133+00	2025-07-02 18:41:59.52481+00	mHqY_u_DGvAI8fK6U9voiQ	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	14	2hlj0L0-paahUmIjq5yHlA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 18:41:59.531038+00	2025-07-02 19:40:15.32379+00	ozLqM4K3ZdNXMk7kv7rmJA	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	15	Sytk5KLC2J73DwL2gnRjWQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 19:40:15.330888+00	2025-07-02 20:38:30.245806+00	2hlj0L0-paahUmIjq5yHlA	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	16	Nzf3JKzyMbhlOA7YUwB3Og	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 20:38:30.251046+00	2025-07-02 21:36:32.670233+00	Sytk5KLC2J73DwL2gnRjWQ	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	17	9OgKrwgo2PKf3_EZqXhSZw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 21:36:32.673966+00	2025-07-02 23:42:41.121421+00	Nzf3JKzyMbhlOA7YUwB3Og	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	18	Ca0pYEnwGExiFOaHJn2k6w	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-02 23:42:41.129396+00	2025-07-03 06:21:24.422157+00	9OgKrwgo2PKf3_EZqXhSZw	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	19	U46KOu4e3zVn9Ymyq4gsbQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 06:21:24.430664+00	2025-07-03 07:34:38.463383+00	Ca0pYEnwGExiFOaHJn2k6w	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	21	k6b9AKB9PrU9ZB0qDBALTA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 08:07:10.979205+00	2025-07-03 10:12:14.753457+00	\N	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	22	a6RKuMJPc9Y2aMoXD6lcjQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 08:11:40.036118+00	2025-07-03 10:12:47.226322+00	\N	99c76abe-1658-49a8-be6b-59750d10a0b3
00000000-0000-0000-0000-000000000000	23	Dsf784jR0YzJ5Bv0d-1FwA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 10:12:14.754659+00	2025-07-03 12:25:38.837426+00	k6b9AKB9PrU9ZB0qDBALTA	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	25	ToVBaF38hdM-mF8aQ0PfCg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 12:25:38.837841+00	2025-07-03 13:27:14.481828+00	Dsf784jR0YzJ5Bv0d-1FwA	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	26	cqnX-ciqqqhYxbnvOPvoFg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 13:27:14.482241+00	2025-07-03 14:26:03.806024+00	ToVBaF38hdM-mF8aQ0PfCg	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	27	HqXcLnbs2NValJvIpyshww	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 14:26:03.806559+00	2025-07-04 02:01:39.263153+00	cqnX-ciqqqhYxbnvOPvoFg	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	28	hd3_N71qDtiZ5pJclrOecw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 02:01:39.263869+00	2025-07-04 03:00:19.565205+00	HqXcLnbs2NValJvIpyshww	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	29	-ipDA3bJqaSsgP_5pPwbbQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 03:00:19.565724+00	2025-07-04 04:31:17.577521+00	hd3_N71qDtiZ5pJclrOecw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	30	oxc_kHO8BbRR_KF-iuvcfA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 04:31:17.578845+00	2025-07-04 05:35:04.366175+00	-ipDA3bJqaSsgP_5pPwbbQ	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	24	m6LVVTGQp06PA4c5hWbnuQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 10:12:47.226608+00	2025-07-04 10:32:16.005952+00	a6RKuMJPc9Y2aMoXD6lcjQ	99c76abe-1658-49a8-be6b-59750d10a0b3
00000000-0000-0000-0000-000000000000	31	gom42QZTZ8qbRE1eJhCwuw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 05:35:04.366401+00	2025-07-04 10:32:59.607307+00	oxc_kHO8BbRR_KF-iuvcfA	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	33	EkdaT4Z7kNvul74aA1Q3qw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 10:32:59.607709+00	2025-07-04 11:55:14.612833+00	gom42QZTZ8qbRE1eJhCwuw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	34	CKlENUzgjZT67vXhx_d2fA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 11:55:14.613046+00	2025-07-04 12:53:51.192651+00	EkdaT4Z7kNvul74aA1Q3qw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	35	iysdBMD6GOKlYoRPymBxoQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 12:53:51.193069+00	2025-07-06 03:44:12.638264+00	CKlENUzgjZT67vXhx_d2fA	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	36	t2Dwcp96NKeYxntFQR9cPw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-06 03:44:12.638685+00	2025-07-06 04:48:03.932615+00	iysdBMD6GOKlYoRPymBxoQ	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	37	NWu8wM_OIB_1xgGwIvLkEQ	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-06 04:48:03.932798+00	2025-07-06 07:53:45.886294+00	t2Dwcp96NKeYxntFQR9cPw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	38	Fi7VLn7lArtg_ptTerSP7A	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-06 07:53:45.886544+00	2025-07-06 12:12:35.763106+00	NWu8wM_OIB_1xgGwIvLkEQ	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	39	01Rh_zC5qtwJT8slp94TTA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-06 12:12:35.764019+00	2025-07-07 02:37:56.557461+00	Fi7VLn7lArtg_ptTerSP7A	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	40	bomngjgi6O5WpXQ_n2pkFg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 02:37:56.557903+00	2025-07-07 03:44:43.82484+00	01Rh_zC5qtwJT8slp94TTA	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	20	SyRE50SCaBf3dwHiWUmKZg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-03 07:34:38.469107+00	2025-07-07 04:12:56.190594+00	U46KOu4e3zVn9Ymyq4gsbQ	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	32	cGd65EPSvj-128mOJsutkA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-04 10:32:16.006887+00	2025-07-07 06:26:12.827148+00	m6LVVTGQp06PA4c5hWbnuQ	99c76abe-1658-49a8-be6b-59750d10a0b3
00000000-0000-0000-0000-000000000000	41	wu7jGNb1xl1kv10x8nwRtw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 03:44:43.825041+00	2025-07-07 06:34:13.86956+00	bomngjgi6O5WpXQ_n2pkFg	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	43	9I5ViLGlBQV3Dip45yaRUw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 06:26:12.827622+00	2025-07-07 07:24:58.053417+00	cGd65EPSvj-128mOJsutkA	99c76abe-1658-49a8-be6b-59750d10a0b3
00000000-0000-0000-0000-000000000000	45	f0AkqwrtnIg8evy4uoeYfw	d3fcdc48-f322-4816-9b7c-d65178511313	f	2025-07-07 07:24:58.053898+00	2025-07-07 07:24:58.053898+00	9I5ViLGlBQV3Dip45yaRUw	99c76abe-1658-49a8-be6b-59750d10a0b3
00000000-0000-0000-0000-000000000000	42	TQ4rer91Jn_NuFu_l13OCA	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 04:12:56.190821+00	2025-07-07 07:34:54.506436+00	SyRE50SCaBf3dwHiWUmKZg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	46	VfCUf7CwVgFDWTh05EI4Ew	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 07:34:54.513373+00	2025-07-07 09:46:56.970335+00	TQ4rer91Jn_NuFu_l13OCA	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	44	LwSMCbn6e4RXMeNYHmc73g	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 06:34:13.869963+00	2025-07-07 15:48:01.652624+00	wu7jGNb1xl1kv10x8nwRtw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	52	boPJ7I8JH9tKHS3wqaktSA	d3fcdc48-f322-4816-9b7c-d65178511313	f	2025-07-08 01:54:55.037582+00	2025-07-08 01:54:55.037582+00	CA0H-sQagCzYO_udxf8WZw	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	47	QFP0GSZpH1YiQKG4Rlnu2Q	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 09:46:56.977229+00	2025-07-07 10:45:36.298107+00	VfCUf7CwVgFDWTh05EI4Ew	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	48	GMdXOt_De2zH0lWWtx62sg	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 10:45:36.303151+00	2025-07-07 11:44:34.317499+00	QFP0GSZpH1YiQKG4Rlnu2Q	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	49	KXgM9OPh4J2HOdFw1h9oGQ	d3fcdc48-f322-4816-9b7c-d65178511313	f	2025-07-07 11:44:34.324937+00	2025-07-07 11:44:34.324937+00	GMdXOt_De2zH0lWWtx62sg	dffd9735-ba21-4b5c-8677-baaa898fc369
00000000-0000-0000-0000-000000000000	51	7rbgQavuFDUf4TVhRPT_5w	d3fcdc48-f322-4816-9b7c-d65178511313	f	2025-07-07 16:24:31.510639+00	2025-07-07 16:24:31.510639+00	\N	0cb606ab-29af-42ba-ab9d-48427a4f0438
00000000-0000-0000-0000-000000000000	50	CA0H-sQagCzYO_udxf8WZw	d3fcdc48-f322-4816-9b7c-d65178511313	t	2025-07-07 15:48:01.653304+00	2025-07-08 01:54:55.03158+00	LwSMCbn6e4RXMeNYHmc73g	7ae2e53f-081b-470b-8f57-9658b9f9774b
00000000-0000-0000-0000-000000000000	53	_loZ9sq4aMocQl3TXZWRhg	d3fcdc48-f322-4816-9b7c-d65178511313	f	2025-07-10 13:54:57.091587+00	2025-07-10 13:54:57.091587+00	\N	bdf41838-83db-4fb1-a1f7-2079c7a69298
\.


--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_providers (id, sso_provider_id, entity_id, metadata_xml, metadata_url, attribute_mapping, created_at, updated_at, name_id_format) FROM stdin;
\.


--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_relay_states (id, sso_provider_id, request_id, for_email, redirect_to, created_at, updated_at, flow_state_id) FROM stdin;
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.schema_migrations (version) FROM stdin;
20171026211738
20171026211808
20171026211834
20180103212743
20180108183307
20180119214651
20180125194653
00
20210710035447
20210722035447
20210730183235
20210909172000
20210927181326
20211122151130
20211124214934
20211202183645
20220114185221
20220114185340
20220224000811
20220323170000
20220429102000
20220531120530
20220614074223
20220811173540
20221003041349
20221003041400
20221011041400
20221020193600
20221021073300
20221021082433
20221027105023
20221114143122
20221114143410
20221125140132
20221208132122
20221215195500
20221215195800
20221215195900
20230116124310
20230116124412
20230131181311
20230322519590
20230402418590
20230411005111
20230508135423
20230523124323
20230818113222
20230914180801
20231027141322
20231114161723
20231117164230
20240115144230
20240214120130
20240306115329
20240314092811
20240427152123
20240612123726
20240729123726
20240802193726
20240806073726
20241009103726
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sessions (id, user_id, created_at, updated_at, factor_id, aal, not_after, refreshed_at, user_agent, ip, tag) FROM stdin;
99c76abe-1658-49a8-be6b-59750d10a0b3	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-03 08:11:40.032551+00	2025-07-07 07:24:58.05527+00	\N	aal1	\N	2025-07-07 07:24:58.055237	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	14.155.73.50	\N
dffd9735-ba21-4b5c-8677-baaa898fc369	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-02 04:25:42.100617+00	2025-07-07 11:44:34.338248+00	\N	aal1	\N	2025-07-07 11:44:34.338202	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	103.190.179.34	\N
0cb606ab-29af-42ba-ab9d-48427a4f0438	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 16:24:31.504382+00	2025-07-07 16:24:31.504382+00	\N	aal1	\N	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	104.28.243.105	\N
7ae2e53f-081b-470b-8f57-9658b9f9774b	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-03 08:07:10.976274+00	2025-07-08 01:54:55.048056+00	\N	aal1	\N	2025-07-08 01:54:55.048021	Next.js Middleware	66.42.96.109	\N
bdf41838-83db-4fb1-a1f7-2079c7a69298	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-10 13:54:57.077561+00	2025-07-10 13:54:57.077561+00	\N	aal1	\N	\N	Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36	205.198.86.39	\N
\.


--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_domains (id, sso_provider_id, domain, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_providers (id, resource_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, invited_at, confirmation_token, confirmation_sent_at, recovery_token, recovery_sent_at, email_change_token_new, email_change, email_change_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin, created_at, updated_at, phone, phone_confirmed_at, phone_change, phone_change_token, phone_change_sent_at, email_change_token_current, email_change_confirm_status, banned_until, reauthentication_token, reauthentication_sent_at, is_sso_user, deleted_at, is_anonymous) FROM stdin;
00000000-0000-0000-0000-000000000000	d3fcdc48-f322-4816-9b7c-d65178511313	authenticated	authenticated	test@stardust.com	$2a$06$zeKGvw9Cb4.PTWriTTm7c.XUalikmLAKXiCA8Xwlg7xis8eVf.mNC	2025-07-02 04:14:14.078436+00	\N		\N		\N			\N	2025-07-10 13:54:57.077273+00	{"provider": "email", "providers": ["email"]}	{}	f	2025-07-02 04:14:14.078436+00	2025-07-10 13:54:57.099094+00	\N	\N			\N		0	\N		\N	f	\N	f
\.


--
-- Data for Name: cleanup_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cleanup_history (id, cleanup_type, records_deleted, execution_time, notes) FROM stdin;
\.


--
-- Data for Name: network_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.network_settings (id, user_id, is_global, active_network, mainnet_rpc_url, devnet_rpc_url, testnet_rpc_url, custom_rpc_url, custom_network_name, enable_jito_acceleration, enable_bloxroute_acceleration, priority_fee_multiplier, max_priority_fee_lamports, created_at, updated_at, priority_fee_unit_price, priority_fee_unit_limit) FROM stdin;
1	\N	t	devnet	https://api.mainnet-beta.solana.com	https://api.devnet.solana.com	https://api.testnet.solana.com	\N	\N	t	t	1.00	1000000	2025-07-02 17:20:49.203291+00	2025-07-02 17:20:49.203291+00	50000	1000000
6	\N	f	devnet	\N	\N	\N	\N	\N	t	f	1.00	1000000	2025-07-02 20:05:24.86+00	2025-07-02 20:05:24.86+00	75000	400000
2	d3fcdc48-f322-4816-9b7c-d65178511313	f	mainnet	https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6	\N	\N	\N	\N	f	f	0.10	200000	2025-07-02 18:10:37.396137+00	2025-07-10 13:55:49.309565+00	1000000	1000000
\.


--
-- Data for Name: task_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.task_logs (id, task_state_id, level, message, "timestamp", context, stack) FROM stdin;
205	47	info	Token release task created via UI	1751857295489	{"source": "release-view.tsx", "created_by": "web-ui"}	\N
206	48	info	Task runner starting for task 23	1751857294574	\N	\N
207	48	info	Task loaded: token-release	1751857294625	{"taskId": 23, "taskType": "token-release"}	\N
208	48	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857294655	{"processId": "2e8ekbcl5j9", "timestamp": 1751857294655}	\N
209	48	info	Heartbeat manager started for process 2e8ekbcl5j9	1751857294657	{"processId": "2e8ekbcl5j9", "intervalMs": 5000}	\N
210	48	info	Heartbeat established for process 2e8ekbcl5j9	1751857294658	{"processId": "2e8ekbcl5j9"}	\N
211	48	info	Executing token-release task	1751857294658	{"taskId": 23}	\N
212	48	info	Token release request	1751857294658	{"req": {"amount": 0.03, "slippage": 0.01, "dev_amount": 0.03, "environment": "mainnet", "sniper_amount": 0.03, "dev_wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "create_token_params": {"name": "50L", "symbol": "50L", "twitter": "", "website": "", "telegram": "", "description": "SOL", "icon_base64": "data:image/jpeg;base64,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/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9P93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1P3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//V/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9b93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1/3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Q/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9H93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/0v3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Z"}, "dev_sell_percentage": 0, "priority_fee_config": {"jitoConfig": {"useJito": false, "tipLamports": 300000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}, "sniper_sell_percentage": 0, "sniper_wallet_addresses": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"]}}	\N
213	48	info	Preparing token release	1751857294669	{"taskId": 23, "use_jito": false, "timestamp": "2025-07-07T03:01:34.669Z", "dev_amount": 0.03, "environment": "mainnet", "sniper_amount": 0.03, "dev_wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "create_token_params": {"name": "50L", "symbol": "50L", "twitter": "", "website": "", "telegram": "", "description": "SOL", "icon_base64": "data:image/jpeg;base64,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/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9P93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1P3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//V/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9b93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1/3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Q/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9H93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/0v3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Z"}, "sniper_wallet_addresses": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"]}	\N
214	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857294727	{"processId": "2e8ekbcl5j9", "timestamp": 1751857294727}	\N
215	49	info	Generated new mint address	1751857294728	{"taskId": 23, "mintAddress": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq"}	\N
216	49	info	Creating token and buying with dev wallet	1751857294728	{"amount": 30000000, "taskId": 23, "dev_wallet": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6"}	\N
217	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857294750	{"processId": "2e8ekbcl5j9", "timestamp": 1751857294750}	\N
218	49	info	💰 Wallet balance check	1751857294878	{"taskId": 23, "balance_sol": "0.5314", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "amount_to_buy": 0.03, "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "balance_lamports": 531362126}	\N
219	49	info	✅ Balance check passed. Proceeding with transaction...	1751857294879	{"taskId": 23, "required_balance": "0.0301", "available_balance": "0.5314"}	\N
220	49	info	Token params validation passed	1751857294879	{"taskId": 23, "hasIcon": true, "hasName": true, "hasSymbol": true, "iconLength": 6659}	\N
221	49	info	Starting long operation: createAndBuyOnPumpFun	1751857294879	{"processId": "2e8ekbcl5j9"}	\N
222	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857294884	{"processId": "2e8ekbcl5j9", "timestamp": 1751857294884}	\N
223	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857299667	{"processId": "2e8ekbcl5j9", "timestamp": 1751857299667}	\N
224	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857304671	{"processId": "2e8ekbcl5j9", "timestamp": 1751857304671}	\N
225	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857309668	{"processId": "2e8ekbcl5j9", "timestamp": 1751857309668}	\N
226	49	info	Completed long operation: createAndBuyOnPumpFun	1751857310153	{"processId": "2e8ekbcl5j9"}	\N
227	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857310158	{"processId": "2e8ekbcl5j9", "timestamp": 1751857310158}	\N
228	49	info	Executing sniper wallet transactions	1751857310158	{"amount": 0.03, "taskId": 23, "snipers": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"], "sniper_count": 1}	\N
229	49	info	Executing sniper wallet transactions	1751857310158	{"amount": 0.03, "taskId": 23, "snipers": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"], "sniper_count": 1}	\N
230	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857310172	{"processId": "2e8ekbcl5j9", "timestamp": 1751857310172}	\N
231	49	info	✅ Balance check passed. Proceeding with transaction...	1751857310228	{"taskId": 23, "required_balance": "0.0400", "available_balance": "0.1000"}	\N
232	49	info	Starting long operation: buyOnPumpFun-AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH	1751857310228	{"processId": "2e8ekbcl5j9"}	\N
233	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857310236	{"processId": "2e8ekbcl5j9", "timestamp": 1751857310236}	\N
234	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857314670	{"processId": "2e8ekbcl5j9", "timestamp": 1751857314670}	\N
235	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857319672	{"processId": "2e8ekbcl5j9", "timestamp": 1751857319672}	\N
236	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857324669	{"processId": "2e8ekbcl5j9", "timestamp": 1751857324669}	\N
237	49	info	Completed long operation: buyOnPumpFun-AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH	1751857325391	{"processId": "2e8ekbcl5j9"}	\N
238	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857325396	{"processId": "2e8ekbcl5j9", "timestamp": 1751857325396}	\N
239	49	info	Sniper wallet transaction successful	1751857325396	{"tx_id": "3Quiuz2FWVW5JRkqRaXKE2CTPHogMGfzbYpzt8Rd5za6e4JsgUmA4zpcuqQMc5KG8m6N9hAStiH9i4BL9GARukcM", "taskId": 23, "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}	\N
240	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857325900	{"processId": "2e8ekbcl5j9", "timestamp": 1751857325900}	\N
241	49	debug	Heartbeat sent for process 2e8ekbcl5j9	1751857325908	{"processId": "2e8ekbcl5j9", "timestamp": 1751857325908}	\N
242	49	info	Token release completed successfully	1751857325908	{"result": {"mint": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "owner": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "tx_id": "3rAeDcu4CPmX2X7y6NBE5sbJrVTeKUn7D4aEbu1ktxWGKhkbVrGED1cdisyyyHd5Po5AHmSdrm5aYcRchYKgqVvZ", "success": true, "sniper_results": [{"tx_id": "3Quiuz2FWVW5JRkqRaXKE2CTPHogMGfzbYpzt8Rd5za6e4JsgUmA4zpcuqQMc5KG8m6N9hAStiH9i4BL9GARukcM", "success": true, "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}]}, "taskId": 23, "duration": "31186ms"}	\N
243	51	info	Pump swap task created	1751857538544	{"amount": 10000000, "is_buy": true, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"}	\N
245	53	info	Task runner starting for task 24	1751857539544	\N	\N
246	53	info	Task loaded: single-pump-swap	1751857539619	{"taskId": 24, "taskType": "single-pump-swap"}	\N
247	53	debug	Heartbeat sent for process 9gqlntp82fb	1751857539649	{"processId": "9gqlntp82fb", "timestamp": 1751857539649}	\N
248	53	info	Heartbeat manager started for process 9gqlntp82fb	1751857539649	{"processId": "9gqlntp82fb", "intervalMs": 5000}	\N
249	53	info	Heartbeat established for process 9gqlntp82fb	1751857539649	{"processId": "9gqlntp82fb"}	\N
250	53	info	Executing pump-swap task	1751857539650	{"taskId": 24}	\N
251	53	info	Pump swap request	1751857539650	{"req": {"wallet_address": ["FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
252	53	info	Using global network configuration: mainnet	1751857539684	\N	\N
253	53	info	Preparing pump swap	1751857539684	{"taskId": 24, "timestamp": "2025-07-07T03:05:39.684Z", "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ", "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
254	54	info	Task runner starting for task 25	1751857539648	\N	\N
255	54	info	Task loaded: single-pump-swap	1751857539718	{"taskId": 25, "taskType": "single-pump-swap"}	\N
256	54	debug	Heartbeat sent for process 8ohx2f6egx9	1751857539751	{"processId": "8ohx2f6egx9", "timestamp": 1751857539751}	\N
257	54	info	Heartbeat manager started for process 8ohx2f6egx9	1751857539753	{"processId": "8ohx2f6egx9", "intervalMs": 5000}	\N
258	54	info	Heartbeat established for process 8ohx2f6egx9	1751857539755	{"processId": "8ohx2f6egx9"}	\N
259	54	info	Executing pump-swap task	1751857539757	{"taskId": 25}	\N
260	54	info	Pump swap request	1751857539757	{"req": {"wallet_address": ["EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
261	54	info	Using global network configuration: mainnet	1751857539801	\N	\N
262	54	info	Preparing pump swap	1751857539801	{"taskId": 25, "timestamp": "2025-07-07T03:05:39.801Z", "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo", "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
263	55	error	Pump swap failed	1751857540450	{"stack": "Error: [object Object]\\n    at SinglePumpSwapHandler.execute (/root/market-maker/packages/task-runner/dist/handlers/single-pump-swap.js:118:60)\\n    at process.processTicksAndRejections (node:internal/process/task_queues:95:5)\\n    at async runTaskRunner (/root/market-maker/packages/task-runner/dist/runner.js:37:9)\\n    at async main (/root/market-maker/packages/task-runner/dist/index.js:16:9)", "taskId": 24, "error_type": "TransactionError", "errorMessage": "[object Object]"}	\N
264	57	error	Pump swap failed	1751857540511	{"stack": "Error: [object Object]\\n    at SinglePumpSwapHandler.execute (/root/market-maker/packages/task-runner/dist/handlers/single-pump-swap.js:118:60)\\n    at process.processTicksAndRejections (node:internal/process/task_queues:95:5)\\n    at async runTaskRunner (/root/market-maker/packages/task-runner/dist/runner.js:37:9)\\n    at async main (/root/market-maker/packages/task-runner/dist/index.js:16:9)", "taskId": 25, "error_type": "TransactionError", "errorMessage": "[object Object]"}	\N
244	52	info	Pump swap task created	1751857538550	{"amount": 10000000, "is_buy": true, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"}	\N
265	59	info	Pump swap task created	1751858037402	{"amount": 10000000, "is_buy": true, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"}	\N
266	60	info	Task runner starting for task 26	1751858037945	\N	\N
267	60	info	Task loaded: single-pump-swap	1751858037994	{"taskId": 26, "taskType": "single-pump-swap"}	\N
268	60	debug	Heartbeat sent for process 2flpe98qesa	1751858038019	{"processId": "2flpe98qesa", "timestamp": 1751858038019}	\N
269	60	info	Heartbeat manager started for process 2flpe98qesa	1751858038019	{"processId": "2flpe98qesa", "intervalMs": 5000}	\N
270	60	info	Heartbeat established for process 2flpe98qesa	1751858038019	{"processId": "2flpe98qesa"}	\N
271	60	info	Executing pump-swap task	1751858038020	{"taskId": 26}	\N
272	60	info	Pump swap request	1751858038020	{"req": {"wallet_address": ["FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
273	60	info	Using global network configuration: mainnet	1751858038042	\N	\N
274	60	info	Preparing pump swap	1751858038042	{"taskId": 26, "timestamp": "2025-07-07T03:13:58.042Z", "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ", "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
275	61	info	Pump swap task created	1751858038632	{"amount": 10000000, "is_buy": true, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"}	\N
276	62	error	Pump swap failed	1751858038989	{"stack": "Error: [object Object]\\n    at SinglePumpSwapHandler.execute (/root/market-maker/packages/task-runner/dist/handlers/single-pump-swap.js:118:60)\\n    at process.processTicksAndRejections (node:internal/process/task_queues:95:5)\\n    at async runTaskRunner (/root/market-maker/packages/task-runner/dist/runner.js:37:9)\\n    at async main (/root/market-maker/packages/task-runner/dist/index.js:16:9)", "taskId": 26, "error_type": "TransactionError", "errorMessage": "[object Object]"}	\N
277	64	info	Task runner starting for task 27	1751858039309	\N	\N
278	64	info	Task loaded: single-pump-swap	1751858039350	{"taskId": 27, "taskType": "single-pump-swap"}	\N
279	64	debug	Heartbeat sent for process akc7uzk50db	1751858039384	{"processId": "akc7uzk50db", "timestamp": 1751858039384}	\N
280	64	info	Heartbeat manager started for process akc7uzk50db	1751858039385	{"processId": "akc7uzk50db", "intervalMs": 5000}	\N
281	64	info	Heartbeat established for process akc7uzk50db	1751858039386	{"processId": "akc7uzk50db"}	\N
282	64	info	Executing pump-swap task	1751858039386	{"taskId": 27}	\N
283	64	info	Pump swap request	1751858039386	{"req": {"wallet_address": ["EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
284	64	info	Using global network configuration: mainnet	1751858039407	\N	\N
285	64	info	Preparing pump swap	1751858039408	{"taskId": 27, "timestamp": "2025-07-07T03:13:59.408Z", "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo", "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
286	65	error	Pump swap failed	1751858040285	{"stack": "Error: [object Object]\\n    at SinglePumpSwapHandler.execute (/root/market-maker/packages/task-runner/dist/handlers/single-pump-swap.js:118:60)\\n    at process.processTicksAndRejections (node:internal/process/task_queues:95:5)\\n    at async runTaskRunner (/root/market-maker/packages/task-runner/dist/runner.js:37:9)\\n    at async main (/root/market-maker/packages/task-runner/dist/index.js:16:9)", "taskId": 27, "error_type": "TransactionError", "errorMessage": "[object Object]"}	\N
287	67	info	Pump swap task created	1751858253891	{"amount": 1071928071928, "is_buy": false, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"}	\N
288	68	info	Pump swap task created	1751858253936	{"amount": 1069788494938, "is_buy": false, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}	\N
289	69	info	Task runner starting for task 28	1751858254825	\N	\N
290	69	info	Task loaded: single-pump-swap	1751858254884	{"taskId": 28, "taskType": "single-pump-swap"}	\N
291	69	debug	Heartbeat sent for process jmlmkftav9k	1751858254921	{"processId": "jmlmkftav9k", "timestamp": 1751858254921}	\N
292	69	info	Heartbeat manager started for process jmlmkftav9k	1751858254922	{"processId": "jmlmkftav9k", "intervalMs": 5000}	\N
293	69	info	Heartbeat established for process jmlmkftav9k	1751858254923	{"processId": "jmlmkftav9k"}	\N
294	69	info	Executing pump-swap task	1751858254925	{"taskId": 28}	\N
295	69	info	Pump swap request	1751858254928	{"req": {"wallet_address": ["67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1071928071928, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
296	69	info	Using global network configuration: mainnet	1751858254951	\N	\N
297	69	info	Preparing pump swap	1751858254951	{"taskId": 28, "timestamp": "2025-07-07T03:17:34.951Z", "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1071928071928, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
298	70	info	Task runner starting for task 29	1751858254863	\N	\N
299	70	info	Task loaded: single-pump-swap	1751858254922	{"taskId": 29, "taskType": "single-pump-swap"}	\N
300	70	debug	Heartbeat sent for process thae6ynhtc	1751858254970	{"processId": "thae6ynhtc", "timestamp": 1751858254970}	\N
301	70	info	Heartbeat manager started for process thae6ynhtc	1751858254970	{"processId": "thae6ynhtc", "intervalMs": 5000}	\N
302	70	info	Heartbeat established for process thae6ynhtc	1751858254971	{"processId": "thae6ynhtc"}	\N
303	70	info	Executing pump-swap task	1751858254972	{"taskId": 29}	\N
304	70	info	Pump swap request	1751858254972	{"req": {"wallet_address": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1069788494938, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
305	70	info	Using global network configuration: mainnet	1751858255024	\N	\N
306	70	info	Preparing pump swap	1751858255025	{"taskId": 29, "timestamp": "2025-07-07T03:17:35.025Z", "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH", "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1069788494938, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
310	72	debug	Heartbeat sent for process thae6ynhtc	1751858259982	{"processId": "thae6ynhtc", "timestamp": 1751858259982}	\N
311	72	debug	Heartbeat sent for process thae6ynhtc	1751858264981	{"processId": "thae6ynhtc", "timestamp": 1751858264981}	\N
312	72	info	Script execution completed successfully	1751858269651	{"result": {"from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "owner": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH", "tx_id": "s3qBLheCnPiU8qjPEmfbuFSBZEsYmp6aCRwV1xzVrMxEjq9UdNCz8yTQ9FEgLeJYuJqPEyHAiYdwGiDTzv4EoEC", "amount": 1069788494938, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "success": true}, "taskId": 29, "duration": "149s"}	\N
307	71	debug	Heartbeat sent for process jmlmkftav9k	1751858259935	{"processId": "jmlmkftav9k", "timestamp": 1751858259935}	\N
308	71	debug	Heartbeat sent for process jmlmkftav9k	1751858264931	{"processId": "jmlmkftav9k", "timestamp": 1751858264931}	\N
309	71	info	Script execution completed successfully	1751858269643	{"result": {"from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "owner": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "tx_id": "3CqwBjf3rE2thRkP8Pnq6Jw5pqrN9vtXhSgkpzUh7A6HZuMkSJkBytXYDc1cgF8ugnJoEuecJKxcfLidFSuhg5ve", "amount": 1071928071928, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "success": true}, "taskId": 28, "duration": "112s"}	\N
313	75	info	Pump swap task created	1751874638700	{"amount": 10719280719, "is_buy": false, "task_type": "single-pump-swap", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"}	\N
314	76	info	Task runner starting for task 30	1751874640194	\N	\N
315	76	info	Task loaded: single-pump-swap	1751874640252	{"taskId": 30, "taskType": "single-pump-swap"}	\N
316	76	debug	Heartbeat sent for process kubc9sc6in	1751874640284	{"processId": "kubc9sc6in", "timestamp": 1751874640284}	\N
317	76	info	Heartbeat manager started for process kubc9sc6in	1751874640284	{"processId": "kubc9sc6in", "intervalMs": 5000}	\N
318	76	info	Heartbeat established for process kubc9sc6in	1751874640285	{"processId": "kubc9sc6in"}	\N
319	76	info	Executing pump-swap task	1751874640286	{"taskId": 30}	\N
320	76	info	Pump swap request	1751874640286	{"req": {"wallet_address": ["67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 10719280719, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}}	\N
321	76	info	Using global network configuration: mainnet	1751874640334	\N	\N
322	76	info	Preparing pump swap	1751874640334	{"taskId": 30, "timestamp": "2025-07-07T07:50:40.334Z", "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 10719280719, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}}	\N
323	77	debug	Heartbeat sent for process kubc9sc6in	1751874645300	{"processId": "kubc9sc6in", "timestamp": 1751874645300}	\N
324	77	debug	Heartbeat sent for process kubc9sc6in	1751874650301	{"processId": "kubc9sc6in", "timestamp": 1751874650301}	\N
325	77	info	Script execution completed successfully	1751874654812	{"result": {"from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "owner": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "tx_id": "SvBd7zywXEmA2xkdTrawmNUQN7yC3KaQoEiUy24DMV2va7ya95ypS19E2TevvpgbXTHcnomaZyZC5ATyiEmfSR2", "amount": 10719280719, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "success": true}, "taskId": 30, "duration": "63s"}	\N
\.


--
-- Data for Name: task_runners; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.task_runners (id, process_id, task_id, started_at, last_heartbeat, status, metadata) FROM stdin;
\.


--
-- Data for Name: task_states; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.task_states (id, task_id, "timestamp", executor, req, res, status) FROM stdin;
47	23	1751857293717	\N	{"amount": 0.03, "slippage": 0.01, "dev_amount": 0.03, "environment": "mainnet", "sniper_amount": 0.03, "dev_wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU", "create_token_params": {"name": "50L", "symbol": "50L", "twitter": "", "website": "", "telegram": "", "description": "SOL", "icon_base64": "data:image/jpeg;base64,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/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9P93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1P3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//V/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9b93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/1/3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Q/dygAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgD/9H93KACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKAP/0v3coAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoAKACgAoA//Z"}, "dev_sell_percentage": 0, "priority_fee_config": {"jitoConfig": {"useJito": false, "tipLamports": 300000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}, "sniper_sell_percentage": 0, "sniper_wallet_addresses": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"]}	\N	SUBMITTED
48	23	1751857294672	2764110	{"started": true}	\N	IN_PROGRESS
49	23	1751857325911	2764110	\N	{"txIds": ["3rAeDcu4CPmX2X7y6NBE5sbJrVTeKUn7D4aEbu1ktxWGKhkbVrGED1cdisyyyHd5Po5AHmSdrm5aYcRchYKgqVvZ", "3Quiuz2FWVW5JRkqRaXKE2CTPHogMGfzbYpzt8Rd5za6e4JsgUmA4zpcuqQMc5KG8m6N9hAStiH9i4BL9GARukcM"], "success": true, "failed_count": 0, "mint_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "success_count": 2, "execution_time": 31186, "sniper_results": [{"tx_id": "3Quiuz2FWVW5JRkqRaXKE2CTPHogMGfzbYpzt8Rd5za6e4JsgUmA4zpcuqQMc5KG8m6N9hAStiH9i4BL9GARukcM", "success": true, "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}]}	SUCCESS
50	23	1751857325917	2764110	\N	{"tx_ids": ["3rAeDcu4CPmX2X7y6NBE5sbJrVTeKUn7D4aEbu1ktxWGKhkbVrGED1cdisyyyHd5Po5AHmSdrm5aYcRchYKgqVvZ", "3Quiuz2FWVW5JRkqRaXKE2CTPHogMGfzbYpzt8Rd5za6e4JsgUmA4zpcuqQMc5KG8m6N9hAStiH9i4BL9GARukcM"], "failed_count": 0, "mint_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "success_count": 2, "execution_time": 31186}	SUCCESS
51	24	1751857538547	\N	{"wallet_address": ["FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
52	25	1751857538553	\N	{"wallet_address": ["EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
53	24	1751857539692	2774364	{"started": true}	\N	IN_PROGRESS
54	25	1751857539803	2774371	{"started": true}	\N	IN_PROGRESS
55	24	1751857540453	2774364	\N	{"error": "[object Object]", "error_stack": "TransactionError: [object Object]\\n    at SwapExecutor.executeStep (swap-executor.js:66:38)\\n    at processTicksAndRejections (node:internal/process/task_queues:96:5)\\n    at async SwapExecutor.run (swap-executor.js:116:11)\\n    at async SwapExecutionHandler.simulateSwapExecution (swap-execution.ts:168:36)\\n    at async SwapExecutionHandler.execute (swap-execution.ts:170:40)\\n    at async TaskRunner.processTask (task-runner.js:82:25)\\n    at async TaskRunner.start (task-runner.js:165:25)\\n    at async main (index.js:152:26)", "failed_count": 1, "success_count": 0}	ERRORED
56	24	1751857540459	2774364	\N	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	ERRORED
57	25	1751857540515	2774371	\N	{"error": "[object Object]", "error_stack": "TransactionError: [object Object]\\n    at SwapExecutor.executeStep (swap-executor.js:92:20)\\n    at processTicksAndRejections (node:internal/process/task_queues:96:5)\\n    at async SwapExecutor.run (swap-executor.js:214:34)\\n    at async SwapExecutionHandler.simulateSwapExecution (swap-execution.ts:127:42)\\n    at async SwapExecutionHandler.execute (swap-execution.ts:214:13)\\n    at async TaskRunner.processTask (task-runner.js:121:5)\\n    at async TaskRunner.start (task-runner.js:98:44)\\n    at async main (index.js:78:5)", "failed_count": 1, "success_count": 0}	ERRORED
58	25	1751857540527	2774371	\N	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	ERRORED
59	26	1751858037405	\N	{"wallet_address": ["FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
60	26	1751858038054	2795191	{"started": true}	\N	IN_PROGRESS
61	27	1751858038643	\N	{"wallet_address": ["EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"], "pump_swap_params": {"buy": true, "from": "So11111111111111111111111111111111111111112", "amount": 10000000, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
62	26	1751858038994	2795191	\N	{"error": "[object Object]", "error_stack": "TransactionError: [object Object]\\n    at SwapExecutor.executeStep (swap-executor.js:90:42)\\n    at processTicksAndRejections (node:internal/process/task_queues:96:5)\\n    at async SwapExecutor.run (swap-executor.js:214:9)\\n    at async SwapExecutionHandler.simulateSwapExecution (swap-execution.ts:80:36)\\n    at async SwapExecutionHandler.execute (swap-execution.ts:83:39)\\n    at async TaskRunner.processTask (task-runner.js:120:6)\\n    at async TaskRunner.start (task-runner.js:232:33)\\n    at async main (index.js:90:16)", "failed_count": 1, "success_count": 0}	ERRORED
63	26	1751858039001	2795191	\N	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	ERRORED
64	27	1751858039418	2795262	{"started": true}	\N	IN_PROGRESS
69	28	1751858254957	2804326	{"started": true}	\N	IN_PROGRESS
70	29	1751858255029	2804333	{"started": true}	\N	IN_PROGRESS
65	27	1751858040288	2795262	\N	{"error": "[object Object]", "error_stack": "TransactionError: [object Object]\\n    at SwapExecutor.executeStep (swap-executor.js:179:16)\\n    at processTicksAndRejections (node:internal/process/task_queues:96:5)\\n    at async SwapExecutor.run (swap-executor.js:243:23)\\n    at async SwapExecutionHandler.simulateSwapExecution (swap-execution.ts:165:13)\\n    at async SwapExecutionHandler.execute (swap-execution.ts:171:29)\\n    at async TaskRunner.processTask (task-runner.js:82:10)\\n    at async TaskRunner.start (task-runner.js:211:34)\\n    at async main (index.js:228:38)", "failed_count": 1, "success_count": 0}	ERRORED
66	27	1751858040295	2795262	\N	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	ERRORED
73	28	1751858269675	2804326	\N	{"tx_ids": ["3CqwBjf3rE2thRkP8Pnq6Jw5pqrN9vtXhSgkpzUh7A6HZuMkSJkBytXYDc1cgF8ugnJoEuecJKxcfLidFSuhg5ve"], "failed_count": 0, "success_count": 1, "execution_time": 14680}	SUCCESS
67	28	1751858253895	\N	{"wallet_address": ["67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1071928071928, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
68	29	1751858253938	\N	{"wallet_address": ["AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 1069788494938, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
71	28	1751858269654	2804326	\N	{"txIds": ["3CqwBjf3rE2thRkP8Pnq6Jw5pqrN9vtXhSgkpzUh7A6HZuMkSJkBytXYDc1cgF8ugnJoEuecJKxcfLidFSuhg5ve"], "success": true, "failed_count": 0, "success_count": 1, "execution_time": 14680}	SUCCESS
72	29	1751858269663	2804333	\N	{"txIds": ["s3qBLheCnPiU8qjPEmfbuFSBZEsYmp6aCRwV1xzVrMxEjq9UdNCz8yTQ9FEgLeJYuJqPEyHAiYdwGiDTzv4EoEC"], "success": true, "failed_count": 0, "success_count": 1, "execution_time": 14617}	SUCCESS
74	29	1751858269680	2804333	\N	{"tx_ids": ["s3qBLheCnPiU8qjPEmfbuFSBZEsYmp6aCRwV1xzVrMxEjq9UdNCz8yTQ9FEgLeJYuJqPEyHAiYdwGiDTzv4EoEC"], "failed_count": 0, "success_count": 1, "execution_time": 14617}	SUCCESS
75	30	1751874638702	\N	{"wallet_address": ["67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"], "pump_swap_params": {"buy": false, "from": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "amount": 10719280719, "target": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "slippage": 0.01}, "priority_fee_config": {"jitoConfig": {"useJito": true, "tipLamports": 10000}, "priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}	null	SUBMITTED
76	30	1751874640345	3507907	{"started": true}	\N	IN_PROGRESS
77	30	1751874654822	3507907	\N	{"txIds": ["SvBd7zywXEmA2xkdTrawmNUQN7yC3KaQoEiUy24DMV2va7ya95ypS19E2TevvpgbXTHcnomaZyZC5ATyiEmfSR2"], "success": true, "failed_count": 0, "success_count": 1, "execution_time": 14461}	SUCCESS
\.


--
-- Data for Name: tasks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tasks (id, created_time, updated_time, type, priority, user_id, wallet_group_id, target_token, metadata, progress, result, error_count, max_retries, estimated_completion_time, dependencies, process_info, status) FROM stdin;
2	1751436136941	1751437639777	sol-transfer	3	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": "0.001", "description": "点对点SOL转账: 0.001 -> 9bJqfP3G1wHHojaALXAus6WPN2mBUWxozoX1hfeUMVak", "rpc_endpoint": "https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "transfer_type": "SOL", "target_address": "9bJqfP3G1wHHojaALXAus6WPN2mBUWxozoX1hfeUMVak", "source_wallet_address": "7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex"}	0	\N	0	3	\N	{}	\N	CANCELLED
3	1751436136952	1751437637363	sol-transfer	3	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 0.000931, "batch_info": {"index": 2, "total": 2, "is_batch": true}, "description": "点对多SOL转账 (2/2): 0.000931 -> 9bJqfP3G...", "rpc_endpoint": "https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "transfer_type": "SOL", "target_address": "9bJqfP3G1wHHojaALXAus6WPN2mBUWxozoX1hfeUMVak", "source_wallet_address": "7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex"}	0	\N	0	3	\N	{}	\N	CANCELLED
4	1751437689968	1751441646603	sol-transfer	3	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 0.000332, "batch_info": {"index": 2, "total": 3, "is_batch": true}, "description": "点对多SOL转账 (2/3): 0.000332 -> 9bJqfP3G...", "rpc_endpoint": "https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "transfer_type": "SOL", "target_address": "9bJqfP3G1wHHojaALXAus6WPN2mBUWxozoX1hfeUMVak", "source_wallet_address": "7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex"}	0	\N	0	3	\N	{}	\N	CANCELLED
7	1751437690255	1751441642462	sol-transfer	3	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 0.000332, "batch_info": {"index": 3, "total": 3, "is_batch": true}, "description": "点对多SOL转账 (3/3): 0.000332 -> 9bJqfP3G...", "rpc_endpoint": "https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "transfer_type": "SOL", "target_address": "9bJqfP3G1wHHojaALXAus6WPN2mBUWxozoX1hfeUMVak", "source_wallet_address": "7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex"}	0	\N	0	3	\N	{}	\N	CANCELLED
24	1751857538547	1751857540459	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 10000000, "is_buy": true, "slippage": 0.01, "description": "Pump swap: Buy H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"}	0	\N	0	3	\N	{}	\N	ERRORED
23	1751857293717	1751857325917	token-release	5	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"description": "Token release: 50L (50L)", "script_name": "token-release", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6"}	0	\N	0	3	\N	{}	\N	SUCCESS
25	1751857538553	1751857540527	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 10000000, "is_buy": true, "slippage": 0.01, "description": "Pump swap: Buy H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"}	0	\N	0	3	\N	{}	\N	ERRORED
26	1751858037405	1751858039006	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 10000000, "is_buy": true, "slippage": 0.01, "description": "Pump swap: Buy H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"}	59	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	0	3	\N	{}	\N	ERRORED
27	1751858038643	1751858040300	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 10000000, "is_buy": true, "slippage": 0.01, "description": "Pump swap: Buy H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"}	48	{"error": "[object Object]", "failed_count": 1, "success_count": 0}	0	3	\N	{}	\N	ERRORED
28	1751858253895	1751858269680	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 1071928071928, "is_buy": false, "slippage": 0.01, "description": "Pump swap: Sell H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"}	100	{"tx_ids": ["3CqwBjf3rE2thRkP8Pnq6Jw5pqrN9vtXhSgkpzUh7A6HZuMkSJkBytXYDc1cgF8ugnJoEuecJKxcfLidFSuhg5ve"], "failed_count": 0, "success_count": 1, "execution_time": 14680}	0	3	\N	{}	\N	SUCCESS
30	1751874638702	1751874654822	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 10719280719, "is_buy": false, "slippage": 0.01, "description": "Pump swap: Sell H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"}	0	\N	0	3	\N	{}	\N	SUCCESS
29	1751858253938	1751858269691	single-pump-swap	1	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	{"amount": 1069788494938, "is_buy": false, "slippage": 0.01, "description": "Pump swap: Sell H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "token_address": "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq", "network_config": {"network": "mainnet", "jito_config": {"enabled": true}, "rpc_endpoint": "https://mainnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6", "bloxroute_config": {"enabled": false}, "priority_fee_config": {"priorityFee": {"unitLimit": 1000000, "unitPrice": 1000000}}}, "wallet_address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}	100	{"tx_ids": ["s3qBLheCnPiU8qjPEmfbuFSBZEsYmp6aCRwV1xzVrMxEjq9UdNCz8yTQ9FEgLeJYuJqPEyHAiYdwGiDTzv4EoEC"], "failed_count": 0, "success_count": 1, "execution_time": 14617}	0	3	\N	{}	\N	SUCCESS
\.


--
-- Data for Name: tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tokens (id, created_time, updated_time, name, symbol, description, metadata_uri, image_base64, twitter, telegram, website, mint_public_key, mint_private_key_encrypted, status, user_id, deployed_at, deployed_tx_id, bonding_curve_address, used_in_tasks, last_used_at) FROM stdin;
6f216c4d-fe89-4b6a-960c-f5e7b6d34290	1751458624598	1751459250096	Market Maker Test Token	MMT	A test token created by the Market Maker Bot platform for testing purposes.	\N		https://twitter.com/marketmaker	https://t.me/marketmaker	https://marketmaker.bot	GPUQDB2s9r96oCzSfAv7pzqK6yZEtQ7Tc8ZHAgEE7kpJ	\\x7b2276657273696f6e223a322c227075626c69634b6579223a22424a35492b416d48314c386a4b6a57445168794e2b67667272425038364b46494b38544978314a376c6e423545696b4c424b6d3967765461354c386d4e4d742b43356a2f436277522f50426f64716a544c523036467a633d222c226976223a2254635550543630366765324c787336494967722b63513d3d222c22656e6372797074656444617461223a226e317051646648575055314564643062395569627a3943637a704e78326b7265684f7a2b2b4635384736646c6f41596e336d45797438654c74534150766d6e35784b75765a6f58424f61657852707742704e434230546950467a2f6a7274506a55692f5546382b4e304a4552787773716a75535a47673d3d222c2261757468546167223a22337953797436647843552f6972464e5a4e445a3341673d3d227d	initialized	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	\N	1	1751459250094
24e078e7-c723-4ba2-ad6d-f2dde53de9e3	1751458118113	1751459844833	Market Maker Test Token	MMT	A test token created by the Market Maker Bot platform for testing purposes.	\N	data:image/png;base64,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	https://twitter.com/marketmaker	https://t.me/marketmaker	https://marketmaker.bot	CssHjQr64xhuWU4WD7USd5x9ujKjzRRrqKYzC65kDB5r	\\x7b2276657273696f6e223a322c227075626c69634b6579223a22424d57466e504d4634624e4437774e3469574d5337624a524b2f4142335a75546a583842414a6d626774385a624b624e484e644e524b3956662b745a35482f325654302b3148397650314534554a666c4e74306d78486b3d222c226976223a2256736d505953474f6a6d4742653936793330534d4e673d3d222c22656e6372797074656444617461223a2263622b565476674f36306d46787448782b632b7639533333785430686c684833396b3775787278527a3350476c7341734731535a576e396f3253423759626472427078306e4f3461456c714c5378462f45465270666b704645776d4a7145364833397454544566734545672b46616a6a4d62455739773d3d222c2261757468546167223a227a694736697675325647516b4d342b33313135677a773d3d227d	initialized	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	\N	1	1751459844830
cff1588b-4543-414f-b5b4-4e0abb0a2af8	1751468732024	1751468732024	Market Maker Test Token	MMT	A test token created by the Market Maker Bot platform for testing purposes.	\N	data:image/png;base64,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	https://twitter.com/marketmaker	https://t.me/marketmaker	https://marketmaker.bot	ahTL4cZbgqPvpFzaVndU1JzCXmrj1nLQrtrXyhWZChR	\\x7b2276657273696f6e223a322c227075626c69634b6579223a2242414639336843704f2b507437394f486a38482b79755a55544e6f726137517538523139755249702f664e38744a565256704853426b32716a36544d47665a4d6971587530496d624d744b5153345561327830434842413d222c226976223a224448436e58797673626f473769397a304265535431773d3d222c22656e6372797074656444617461223a226272446272516959324d62697762774b527a62706a6a366b51424671496c6131334a3767577866593974714b6f4c795077426e4f744b687836444b7a797a6441796f716e5a4776744c59593535514237536c54477654682b414738386d51573641636c597a776c6b43396570336b5871486434394f413d3d222c2261757468546167223a22777564636d2f424464744a4c6f336f4e324c683845673d3d227d	initialized	d3fcdc48-f322-4816-9b7c-d65178511313	\N	\N	\N	0	\N
\.


--
-- Data for Name: wallet_audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wallet_audit_logs (id, wallet_id, user_id, operation, "timestamp", metadata) FROM stdin;
5	a270476a-6f9d-4ac3-89e4-b0eb7cdb51c9	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-03 06:24:50.651782+00	{"address": "7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex"}
8	02a2ba40-31e4-4f3b-9d64-8cecd236342d	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-03 10:21:21.95365+00	{"address": "67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU"}
9	de1c18c5-93fe-4db4-a8de-79d16e631d67	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 02:54:05.864982+00	{"address": "AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH"}
10	88bda044-138d-44ac-a9ff-a4e078360794	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 02:56:11.247334+00	{"address": "FXPtXrkQfP3TtpR6TNukFfBEs1ze52CGzxcBbxZiWv6d"}
11	8f4b18b7-2ab2-4b42-930d-5f374de6305a	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 02:56:34.598945+00	{"address": "EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo"}
12	a73ba74c-e243-4f61-ab71-4343abeafe09	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 02:56:50.139042+00	{"address": "FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ"}
13	71e017a8-cf6c-4ffc-992e-8271fd4e89fa	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 03:45:33.1065+00	{"address": "48f3z9bbG5LN7w6d7jngvMGhcSKcacy6GY3GdiaYK7qB"}
14	bc0c33e6-98d6-475a-ada4-0e23e413f8b7	d3fcdc48-f322-4816-9b7c-d65178511313	wallet_created	2025-07-07 03:45:33.116911+00	{"address": "kdnzDhh6KPwYuSRj6BkfqzxQ56Dyft4kmkMbxsvGhyJ"}
\.


--
-- Data for Name: wallet_balances; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wallet_balances (id, wallet_id, network, sol_balance, token_balances, last_updated, created_at) FROM stdin;
15	88bda044-138d-44ac-a9ff-a4e078360794	mainnet	0.100000000	{}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
16	de1c18c5-93fe-4db4-a8de-79d16e631d67	mainnet	0.066635725	{"H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq": 1069788.494938}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
17	bc0c33e6-98d6-475a-ada4-0e23e413f8b7	mainnet	0.000000000	{}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
18	71e017a8-cf6c-4ffc-992e-8271fd4e89fa	mainnet	0.000000000	{}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
19	a73ba74c-e243-4f61-ab71-4343abeafe09	mainnet	0.100000000	{}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
20	8f4b18b7-2ab2-4b42-930d-5f374de6305a	mainnet	0.110000000	{}	2025-07-07 10:20:52.525314+00	2025-07-07 09:51:25.694085+00
1	02a2ba40-31e4-4f3b-9d64-8cecd236342d	mainnet	0.477719578	{"FbvXnFAic43TuLHta2U89FsV4BJhgn2w2i1LCFrUAw4z": 35765.474484, "FyreYYEFuM6od4g7MxASFUhN39mYxdHPeXf6xEnnAPEs": 286057.051452, "H5Vefc5L7ZPWFDH9SdmRPUwbwmeAqtzybnugCL7xgXyq": 1061208.791209}	2025-07-08 01:55:21.632258+00	2025-07-07 07:35:39.251743+00
2	a270476a-6f9d-4ac3-89e4-b0eb7cdb51c9	mainnet	0.001000000	{}	2025-07-08 01:55:21.632258+00	2025-07-07 07:35:39.251743+00
\.


--
-- Data for Name: wallet_groups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wallet_groups (id, name, description, user_id, created_at, updated_at) FROM stdin;
5fc319dc-6627-439f-8a7d-e2b13f12c543	默认分组	\N	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-02 04:14:14.078436+00	2025-07-02 04:14:14.078436+00
3029cee9-53d7-469b-a1ef-1ee56e361a67	DEV	\N	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-02 06:00:32.410352+00	2025-07-02 06:00:32.410352+00
d3b2cd1c-d172-4bc4-84d8-ae9215d6c45c	SNIPER	\N	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-02 06:00:53.832748+00	2025-07-02 06:00:53.832748+00
2a1ff17b-6ace-4abc-a1de-9b85462e322b	Trade	\N	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 02:56:33.426452+00	2025-07-07 02:56:33.426452+00
\.


--
-- Data for Name: wallets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wallets (id, address, name, wallet_group_id, user_id, created_at, updated_at, wallet_key_pair_encrypted) FROM stdin;
a270476a-6f9d-4ac3-89e4-b0eb7cdb51c9	7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex	dev	3029cee9-53d7-469b-a1ef-1ee56e361a67	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-03 06:24:50.651782+00	2025-07-03 06:24:50.651782+00	{"iv": "RUoHcSEk9OZQmzXCdysFAw==", "authTag": "X3babmgFfqrziinLFhm1pQ==", "version": 2, "publicKey": "BA2k+h0QqayfT4RI2sDzZoXZJoqeGjcPVzePsOYH8UflJJac/YqCWFPVLoOshEi5zcW3KP+xuqAkl2jB0EKnLGE=", "encryptedData": "xwIz308QEaIHxoReG+ER9eL1Wm5g2woJqt1lZiN7BONH7rSjIalgeU4Ai6UucdKpRoKvvkwuPkGWcdQ+aqfSbM74a5wVJUYqKflsbDtIU3FmdfmTUmg1Ag=="}
02a2ba40-31e4-4f3b-9d64-8cecd236342d	67cEpNXRgBYBGEqHsrHnaSYiyRMA7iqk2S5aNxD59pXU	DEV 1	3029cee9-53d7-469b-a1ef-1ee56e361a67	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-03 10:21:21.95365+00	2025-07-03 10:21:21.95365+00	{"iv": "q+396efITIIP78Y2nJDchA==", "authTag": "Cekqd5cONc+iyejwXCCXfA==", "version": 2, "publicKey": "BNi+owXKP34KnPVZXaIdEV9cPaJ7mPrxraVcrqNWQU3UI5qV9FIE1V50Ul7ssWzxTfRunPfyp0+oXnjfIFYqLYE=", "encryptedData": "Y0hn04Rr+nCQcl1LUVrp5xy2wn0Q8F7TMfH0RuFHYuXOe9iTESVku7KeOv2tbUlfCo38QPrTKf0lfPPyrAMPUj1t8Ryn/f68mKSnKtYOVoFXKK+SzTS/ug=="}
de1c18c5-93fe-4db4-a8de-79d16e631d67	AG9gp9NpLsEmz76GzLP2K8i2S1ugVjNrW2zFjvbEFTPH	snp1	d3b2cd1c-d172-4bc4-84d8-ae9215d6c45c	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 02:54:05.864982+00	2025-07-07 02:54:05.864982+00	{"iv": "UHK2CCuEzaKzkRWhxVx4Ig==", "authTag": "H8AhGafTkn+LKU5vRgyuFg==", "version": 2, "publicKey": "BOBeCSIgfI0/GeMlHoiTcu6fZNZ2gaxSTuUbXFpijmFuo2IQ7Z5Ds/FCb7HHPcEl/f8SeaToc7QIrJ+HbtqL1g0=", "encryptedData": "Gu3U3G8WpaCpL6ML6ppZ30H1/vSBm9bJWfWvrfxHezMquy7qbarw8ViReAhXGvXWx3ATg1rmg8BlMeOlI8dYvc8t2+kHsPmkUv02lBJm4Gpa95Zh0WlL"}
88bda044-138d-44ac-a9ff-a4e078360794	FXPtXrkQfP3TtpR6TNukFfBEs1ze52CGzxcBbxZiWv6d	snp2	d3b2cd1c-d172-4bc4-84d8-ae9215d6c45c	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 02:56:11.247334+00	2025-07-07 02:56:11.247334+00	{"iv": "qdh0bOeZO/1r+kF5xheN6A==", "authTag": "BxV5CMnEGXidZysK3arFMQ==", "version": 2, "publicKey": "BFYENlTS+KOLDd6/mMwk+viV+eSE2igxX8X3iLWmMb8PKLnoX1cizhPbv1mvu5d1Svj56SFDTSOmdmvzNJcuAwM=", "encryptedData": "r/TL8B6OrBiKECC+mb2E16o7YXYi6j8T2ASS0L28bda+yC0YPb16X8WPEVAW1d0Ik3NdnfEFbOapBp2OGyhXYEgjTBShc6C68OPz4ypW42gGVj3/Dy4CLA=="}
8f4b18b7-2ab2-4b42-930d-5f374de6305a	EmYFv4GkzP2kLtr18Swm1cVQt7KXUfA1bwH36r8CNpoo	Trade1	2a1ff17b-6ace-4abc-a1de-9b85462e322b	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 02:56:34.598945+00	2025-07-07 02:56:34.598945+00	{"iv": "mGrn0jdPZ01gHjiPmZMnbw==", "authTag": "96BVaiDd5EyIKbgkLdNLBQ==", "version": 2, "publicKey": "BFj362Si/uFyGqgW74G+IXs+3U69Ky/fhL2ahcdsfkk85HYEgBbBKjhk1ibsuA5v09NGt/8MbJI2LnltCHB68dQ=", "encryptedData": "6Ju8Vs6N7kZmrFJc+D6b5grM8eLpV3iaPT8fgi52kkcPH6B+aEmSpO0qBXUfuIytYIVyI5Kr9pnbHqhJhksvRgsUCPC/lw0XcJDSj3AW3G+3NBlrERNADg=="}
a73ba74c-e243-4f61-ab71-4343abeafe09	FSyYzRyFfEKSncyVuYE3y6ZuhXaBGMwtVpGzURuS1LoZ	Trade2	2a1ff17b-6ace-4abc-a1de-9b85462e322b	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 02:56:50.139042+00	2025-07-07 02:56:50.139042+00	{"iv": "msATFtSWF150fG/casrzzg==", "authTag": "9qZfPZbSxoPMO+UlQUJaKQ==", "version": 2, "publicKey": "BI+N7N5uxcCwgWwtiSQd3DKQndQa/A9a3OLCB7QnTb6hsFyWpigUy9YOCdksDDlOKT0k2teeOZNrZOAyzxmxObE=", "encryptedData": "Jr1pfJ6oHdKsX25zTnRm1wUowILgq1yjuJQk4X6dpRKMpPrduXjctnD39MefAkB8ll6H5CTi63S6tHVNUir0ia4gPY1gVbd02KwxIjHa17UMrbaijf/5nw=="}
71e017a8-cf6c-4ffc-992e-8271fd4e89fa	48f3z9bbG5LN7w6d7jngvMGhcSKcacy6GY3GdiaYK7qB	Trade2	2a1ff17b-6ace-4abc-a1de-9b85462e322b	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 03:45:33.1065+00	2025-07-07 03:45:33.1065+00	{"iv": "kB6oG6BKtlyLbP/juhxg8A==", "authTag": "Ui1iVk1Q5FUBkNwkoyhRSA==", "version": 2, "publicKey": "BKt8kR/tSUErwE2RMa8nMncRXAhQSVcIXDi7AZl0hRtivuTEtcNZ7pF9fRfZjxpQnNSAWaxtwK2zsHIgpCLF7yU=", "encryptedData": "Tz4OBiNOnzOIEu3IdcSFPyHrxQps42usjDecHSN/GoArRwSUowmoc10mGD84/UKB/zyWWLig4Mb3YYLRnvQ6sMcNtJz/gYYxph4rI1fUgLKbUvSTf1puqA=="}
bc0c33e6-98d6-475a-ada4-0e23e413f8b7	kdnzDhh6KPwYuSRj6BkfqzxQ56Dyft4kmkMbxsvGhyJ	Trade1	2a1ff17b-6ace-4abc-a1de-9b85462e322b	d3fcdc48-f322-4816-9b7c-d65178511313	2025-07-07 03:45:33.116911+00	2025-07-07 03:45:33.116911+00	{"iv": "dwO9fmUNKPSjpVb1dinfTA==", "authTag": "BmFPE5KFBqCsFnMfeNT1Fg==", "version": 2, "publicKey": "BKCy8kzbGYCVWeqNfN/lwcyT/ayMXxvx5zV1g+plK4OxFBG7cqmkq+cQOkHaLAEBIFZtQqElZL+K28QQUzBhpzE=", "encryptedData": "XT3yZSJYiyoQ4w62pSXxTqFcqYZYHZ6cgQhkkO/4ol7xVJdOXsvZH8eCNzHxq2sRzBfReZmzBH+FMl4/AGgveHF38lYSKyJAEpmjVx5fEtTkkQEvM2JNbw=="}
\.


--
-- Data for Name: messages_2025_07_05; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_05 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_06; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_06 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_07; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_07 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_08; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_08 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_09; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_09 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_10; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_10 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_11; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_11 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_12; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_12 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: messages_2025_07_13; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.messages_2025_07_13 (topic, extension, payload, event, private, updated_at, inserted_at, id) FROM stdin;
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.schema_migrations (version, inserted_at) FROM stdin;
20211116024918	2025-06-23 02:52:47
20211116045059	2025-06-23 02:52:47
20211116050929	2025-06-23 02:52:47
20211116051442	2025-06-23 02:52:47
20211116212300	2025-06-23 02:52:47
20211116213355	2025-06-23 02:52:47
20211116213934	2025-06-23 02:52:47
20211116214523	2025-06-23 02:52:47
20211122062447	2025-06-23 02:52:47
20211124070109	2025-06-23 02:52:47
20211202204204	2025-06-23 02:52:47
20211202204605	2025-06-23 02:52:47
20211210212804	2025-06-23 02:52:47
20211228014915	2025-06-23 02:52:47
20220107221237	2025-06-23 02:52:47
20220228202821	2025-06-23 02:52:47
20220312004840	2025-06-23 02:52:47
20220603231003	2025-06-23 02:52:47
20220603232444	2025-06-23 02:52:47
20220615214548	2025-06-23 02:52:47
20220712093339	2025-06-23 02:52:47
20220908172859	2025-06-23 02:52:47
20220916233421	2025-06-23 02:52:47
20230119133233	2025-06-23 02:52:47
20230128025114	2025-06-23 02:52:47
20230128025212	2025-06-23 02:52:47
20230227211149	2025-06-23 02:52:47
20230228184745	2025-06-23 02:52:47
20230308225145	2025-06-23 02:52:47
20230328144023	2025-06-23 02:52:47
20231018144023	2025-06-23 02:52:47
20231204144023	2025-06-23 02:52:47
20231204144024	2025-06-23 02:52:47
20231204144025	2025-06-23 02:52:47
20240108234812	2025-06-23 02:52:47
20240109165339	2025-06-23 02:52:47
20240227174441	2025-06-23 02:52:47
20240311171622	2025-06-23 02:52:47
20240321100241	2025-06-23 02:52:47
20240401105812	2025-06-23 02:52:47
20240418121054	2025-06-23 02:52:47
20240523004032	2025-06-23 02:52:48
20240618124746	2025-06-23 02:52:48
20240801235015	2025-06-23 02:52:48
20240805133720	2025-06-23 02:52:48
20240827160934	2025-06-23 02:52:48
20240919163303	2025-06-23 02:52:48
20240919163305	2025-06-23 02:52:48
20241019105805	2025-06-23 02:52:48
20241030150047	2025-06-23 02:52:48
20241108114728	2025-06-23 02:52:48
20241121104152	2025-06-23 02:52:48
20241130184212	2025-06-23 02:52:48
20241220035512	2025-06-23 02:52:48
20241220123912	2025-06-23 02:52:48
20241224161212	2025-06-23 02:52:48
20250107150512	2025-06-23 02:52:48
20250110162412	2025-06-23 02:52:48
20250123174212	2025-06-23 02:52:48
20250128220012	2025-06-23 02:52:48
\.


--
-- Data for Name: subscription; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.subscription (id, subscription_id, entity, filters, claims, created_at) FROM stdin;
1190	8976eeb8-5d95-11f0-96d6-0abf05fbfee1	public.network_settings	{"(user_id,eq,d3fcdc48-f322-4816-9b7c-d65178511313)"}	{"aal": "aal1", "amr": [{"method": "password", "timestamp": 1752155697}], "aud": "authenticated", "exp": 1752159297, "iat": 1752155697, "sub": "d3fcdc48-f322-4816-9b7c-d65178511313", "role": "authenticated", "email": "test@stardust.com", "phone": "", "session_id": "bdf41838-83db-4fb1-a1f7-2079c7a69298", "app_metadata": {"provider": "email", "providers": ["email"]}, "is_anonymous": false, "user_metadata": {}}	2025-07-10 13:55:31.20954
\.


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets (id, name, owner, created_at, updated_at, public, avif_autodetection, file_size_limit, allowed_mime_types, owner_id) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.migrations (id, name, hash, executed_at) FROM stdin;
0	create-migrations-table	e18db593bcde2aca2a408c4d1100f6abba2195df	2025-06-23 02:52:39.58214
1	initialmigration	6ab16121fbaa08bbd11b712d05f358f9b555d777	2025-06-23 02:52:39.598963
2	storage-schema	5c7968fd083fcea04050c1b7f6253c9771b99011	2025-06-23 02:52:39.602254
3	pathtoken-column	2cb1b0004b817b29d5b0a971af16bafeede4b70d	2025-06-23 02:52:39.618097
4	add-migrations-rls	427c5b63fe1c5937495d9c635c263ee7a5905058	2025-06-23 02:52:39.662252
5	add-size-functions	79e081a1455b63666c1294a440f8ad4b1e6a7f84	2025-06-23 02:52:39.665513
6	change-column-name-in-get-size	f93f62afdf6613ee5e7e815b30d02dc990201044	2025-06-23 02:52:39.672838
7	add-rls-to-buckets	e7e7f86adbc51049f341dfe8d30256c1abca17aa	2025-06-23 02:52:39.682558
8	add-public-to-buckets	fd670db39ed65f9d08b01db09d6202503ca2bab3	2025-06-23 02:52:39.685291
9	fix-search-function	3a0af29f42e35a4d101c259ed955b67e1bee6825	2025-06-23 02:52:39.708506
10	search-files-search-function	68dc14822daad0ffac3746a502234f486182ef6e	2025-06-23 02:52:39.715315
11	add-trigger-to-auto-update-updated_at-column	7425bdb14366d1739fa8a18c83100636d74dcaa2	2025-06-23 02:52:39.729193
12	add-automatic-avif-detection-flag	8e92e1266eb29518b6a4c5313ab8f29dd0d08df9	2025-06-23 02:52:39.738347
13	add-bucket-custom-limits	cce962054138135cd9a8c4bcd531598684b25e7d	2025-06-23 02:52:39.740111
14	use-bytes-for-max-size	941c41b346f9802b411f06f30e972ad4744dad27	2025-06-23 02:52:39.746245
15	add-can-insert-object-function	934146bc38ead475f4ef4b555c524ee5d66799e5	2025-06-23 02:52:39.81794
16	add-version	76debf38d3fd07dcfc747ca49096457d95b1221b	2025-06-23 02:52:39.832855
17	drop-owner-foreign-key	f1cbb288f1b7a4c1eb8c38504b80ae2a0153d101	2025-06-23 02:52:39.840207
18	add_owner_id_column_deprecate_owner	e7a511b379110b08e2f214be852c35414749fe66	2025-06-23 02:52:39.853889
19	alter-default-value-objects-id	02e5e22a78626187e00d173dc45f58fa66a4f043	2025-06-23 02:52:39.861734
20	list-objects-with-delimiter	cd694ae708e51ba82bf012bba00caf4f3b6393b7	2025-06-23 02:52:39.867978
21	s3-multipart-uploads	8c804d4a566c40cd1e4cc5b3725a664a9303657f	2025-06-23 02:52:39.881026
22	s3-multipart-uploads-big-ints	9737dc258d2397953c9953d9b86920b8be0cdb73	2025-06-23 02:52:39.94273
23	optimize-search-function	9d7e604cddc4b56a5422dc68c9313f4a1b6f132c	2025-06-23 02:52:40.014301
24	operation-function	8312e37c2bf9e76bbe841aa5fda889206d2bf8aa	2025-06-23 02:52:40.024469
25	custom-metadata	d974c6057c3db1c1f847afa0e291e6165693b990	2025-06-23 02:52:40.034707
26	objects-prefixes	ef3f7871121cdc47a65308e6702519e853422ae2	2025-06-23 02:52:40.047281
27	search-v2	33b8f2a7ae53105f028e13e9fcda9dc4f356b4a2	2025-06-23 02:52:40.125604
28	object-bucket-name-sorting	8f385d71c72f7b9f6388e22f6e393e3b78bf8617	2025-06-23 02:52:40.289035
29	create-prefixes	8416491709bbd2b9f849405d5a9584b4f78509fb	2025-06-23 02:52:40.291788
30	update-object-levels	f5899485e3c9d05891d177787d10c8cb47bae08a	2025-06-23 02:52:40.293414
31	objects-level-index	33f1fef7ec7fea08bb892222f4f0f5d79bab5eb8	2025-06-23 02:52:40.301468
32	backward-compatible-index-on-objects	2d51eeb437a96868b36fcdfb1ddefdf13bef1647	2025-06-23 02:52:40.307686
33	backward-compatible-index-on-prefixes	fe473390e1b8c407434c0e470655945b110507bf	2025-06-23 02:52:40.312155
34	optimize-search-function-v1	82b0e469a00e8ebce495e29bfa70a0797f7ebd2c	2025-06-23 02:52:40.312552
35	add-insert-trigger-prefixes	63bb9fd05deb3dc5e9fa66c83e82b152f0caf589	2025-06-23 02:52:40.320897
\.


--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.objects (id, bucket_id, name, owner, created_at, updated_at, last_accessed_at, metadata, version, owner_id, user_metadata, level) FROM stdin;
\.


--
-- Data for Name: prefixes; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.prefixes (bucket_id, name, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads (id, in_progress_size, upload_signature, bucket_id, key, version, owner_id, created_at, user_metadata) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads_parts (id, upload_id, size, part_number, bucket_id, key, etag, owner_id, version, created_at) FROM stdin;
\.


--
-- Data for Name: hooks; Type: TABLE DATA; Schema: supabase_functions; Owner: -
--

COPY supabase_functions.hooks (id, hook_table_id, hook_name, created_at, request_id) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: supabase_functions; Owner: -
--

COPY supabase_functions.migrations (version, inserted_at) FROM stdin;
initial	2025-06-23 02:51:53.872267+00
20210809183423_update_grants	2025-06-23 02:51:53.872267+00
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: supabase_migrations; Owner: -
--

COPY supabase_migrations.schema_migrations (version, statements, name) FROM stdin;
20250120000001	{"-- 自动清理任务的数据库函数和触发器\n\n-- 创建清理任务日志的函数\nCREATE OR REPLACE FUNCTION cleanup_old_task_logs()\nRETURNS void AS $$\nBEGIN\n    -- 删除30天前的任务日志\n    DELETE FROM task_logs \n    WHERE created_at < NOW() - INTERVAL '30 days';\n    \n    -- 删除7天前的成功/失败任务\n    DELETE FROM tasks \n    WHERE status IN ('SUCCESS', 'ERRORED') \n    AND updated_at < NOW() - INTERVAL '7 days';\n    \n    -- 记录清理操作\n    RAISE NOTICE '清理完成：删除了过期的任务日志和任务记录';\nEND;\n$$ LANGUAGE plpgsql","-- 创建清理分析日志的函数（如果存在 _analytics 模式）\nCREATE OR REPLACE FUNCTION cleanup_old_analytics_logs()\nRETURNS void AS $$\nBEGIN\n    -- 检查是否存在 _analytics.log_entries 表\n    IF EXISTS (\n        SELECT 1 FROM information_schema.tables \n        WHERE table_schema = '_analytics' \n        AND table_name = 'log_entries'\n    ) THEN\n        -- 删除7天前的分析日志\n        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';\n        RAISE NOTICE '清理完成：删除了过期的分析日志';\n    ELSE\n        RAISE NOTICE '跳过：_analytics.log_entries 表不存在';\n    END IF;\nEND;\n$$ LANGUAGE plpgsql","-- 创建综合清理函数\nCREATE OR REPLACE FUNCTION auto_cleanup()\nRETURNS void AS $$\nBEGIN\n    PERFORM cleanup_old_task_logs();\n    PERFORM cleanup_old_analytics_logs();\n    \n    -- 执行 VACUUM 和 ANALYZE\n    VACUUM ANALYZE;\n    \n    RAISE NOTICE '自动清理任务完成';\nEND;\n$$ LANGUAGE plpgsql","-- 创建清理历史表，记录清理操作\nCREATE TABLE IF NOT EXISTS cleanup_history (\n    id SERIAL PRIMARY KEY,\n    cleanup_type TEXT NOT NULL,\n    records_deleted INTEGER,\n    execution_time TIMESTAMP DEFAULT NOW(),\n    notes TEXT\n)","-- 创建改进的清理函数，带统计功能\nCREATE OR REPLACE FUNCTION auto_cleanup_with_stats()\nRETURNS void AS $$\nDECLARE\n    task_logs_deleted INTEGER;\n    tasks_deleted INTEGER;\n    analytics_deleted INTEGER := 0;\nBEGIN\n    -- 清理任务日志并记录删除数量\n    DELETE FROM task_logs \n    WHERE created_at < NOW() - INTERVAL '30 days';\n    GET DIAGNOSTICS task_logs_deleted = ROW_COUNT;\n    \n    -- 清理过期任务并记录删除数量\n    DELETE FROM tasks \n    WHERE status IN ('SUCCESS', 'ERRORED') \n    AND updated_at < NOW() - INTERVAL '7 days';\n    GET DIAGNOSTICS tasks_deleted = ROW_COUNT;\n    \n    -- 尝试清理分析日志\n    IF EXISTS (\n        SELECT 1 FROM information_schema.tables \n        WHERE table_schema = '_analytics' \n        AND table_name = 'log_entries'\n    ) THEN\n        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';\n        GET DIAGNOSTICS analytics_deleted = ROW_COUNT;\n    END IF;\n    \n    -- 记录清理历史\n    INSERT INTO cleanup_history (cleanup_type, records_deleted, notes) VALUES \n    ('task_logs', task_logs_deleted, '删除30天前的任务日志'),\n    ('tasks', tasks_deleted, '删除7天前的成功/失败任务'),\n    ('analytics', analytics_deleted, '删除7天前的分析日志');\n    \n    -- 执行 VACUUM 和 ANALYZE\n    VACUUM ANALYZE;\n    \n    RAISE NOTICE '自动清理完成：task_logs删除%行，tasks删除%行，analytics删除%行', \n                 task_logs_deleted, tasks_deleted, analytics_deleted;\nEND;\n$$ LANGUAGE plpgsql"}	auto_cleanup_jobs
20250427145735	{"-- Create wallet groups tables first\nCREATE TABLE wallet_groups (\n  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),\n  name TEXT NOT NULL,\n  description TEXT,\n  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,\n  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),\n  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()\n)","CREATE TABLE wallets (\n  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),\n  address TEXT NOT NULL,\n  name TEXT,\n  wallet_group_id UUID NOT NULL REFERENCES wallet_groups(id) ON DELETE CASCADE,\n  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,\n  private_key_encrypted TEXT,\n  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),\n  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),\n  UNIQUE(address, user_id)\n)","-- Create RLS policies for wallet tables\nALTER TABLE wallet_groups ENABLE ROW LEVEL SECURITY","ALTER TABLE wallets ENABLE ROW LEVEL SECURITY","CREATE POLICY wallet_groups_user_policy ON wallet_groups\n  FOR ALL USING (user_id = auth.uid())","CREATE POLICY wallets_user_policy ON wallets\n  FOR ALL USING (user_id = auth.uid())","-- Create task status enum\nCREATE TYPE task_status AS ENUM (\n  'SUBMITTED',\n  'IN_PROGRESS',\n  'CANCELLED',\n  'ERRORED',\n  'SUCCESS'\n)","-- Create task type enum\nCREATE TYPE task_type AS ENUM (\n  'token-release',\n  'token-snipe',\n  'batch-buy',\n  'batch-sell',\n  'auto-maker',\n  'random-trading',\n  'address-gen',\n  'auto-transfer',\n  'sol-transfer',\n  'token-transfer',\n  'script-execution'\n)","-- Create log level enum\nCREATE TYPE log_level AS ENUM (\n  'debug',\n  'info',\n  'warning',\n  'error'\n)","-- Create tasks table\nCREATE TABLE tasks (\n  id BIGSERIAL PRIMARY KEY,\n  created_time BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  updated_time BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  status task_status NOT NULL DEFAULT 'SUBMITTED',\n  type task_type NOT NULL,\n  priority INTEGER NOT NULL DEFAULT 5, -- 0-10, higher priority first\n  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,\n  wallet_group_id UUID REFERENCES wallet_groups(id),\n  target_token TEXT,\n  \n  -- Task metadata as JSONB to store flexible data\n  metadata JSONB NOT NULL DEFAULT '{}'::JSONB,\n  \n  -- Progress and result\n  progress INTEGER DEFAULT 0, -- 0-100 percentage\n  result JSONB DEFAULT NULL,\n  \n  -- Error handling\n  error_count INTEGER DEFAULT 0,\n  max_retries INTEGER DEFAULT 3,\n  estimated_completion_time BIGINT,\n  \n  -- Dependencies (array of task IDs)\n  dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  \n  -- Add a JSON array to store task runner process information\n  process_info JSONB DEFAULT NULL\n)","-- Create task_states table to track state history\nCREATE TABLE task_states (\n  id BIGSERIAL PRIMARY KEY,\n  task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,\n  timestamp BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  status task_status NOT NULL,\n  executor TEXT, -- Task runner ID\n  \n  -- Request and response data\n  req JSONB DEFAULT NULL,\n  res JSONB DEFAULT NULL,\n  \n  -- Logs will be stored in a separate table for better performance\n  CONSTRAINT fk_task FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE\n)","-- Create logs table for detailed logging\nCREATE TABLE task_logs (\n  id BIGSERIAL PRIMARY KEY,\n  task_state_id BIGINT NOT NULL REFERENCES task_states(id) ON DELETE CASCADE,\n  level log_level NOT NULL,\n  message TEXT NOT NULL,\n  timestamp BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  context JSONB DEFAULT NULL,\n  stack TEXT,\n  \n  CONSTRAINT fk_task_state FOREIGN KEY (task_state_id) REFERENCES task_states(id) ON DELETE CASCADE\n)","-- Create task_runner table to track active task runners\nCREATE TABLE task_runners (\n  id TEXT PRIMARY KEY, -- Task runner unique ID\n  process_id INTEGER NOT NULL, -- OS process ID\n  task_id BIGINT REFERENCES tasks(id) ON DELETE SET NULL,\n  started_at BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  last_heartbeat BIGINT NOT NULL DEFAULT (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n  status TEXT NOT NULL DEFAULT 'active',\n  metadata JSONB DEFAULT '{}'::JSONB\n)","-- Create indexes for better query performance\nCREATE INDEX idx_tasks_status ON tasks(status)","CREATE INDEX idx_tasks_user_id ON tasks(user_id)","CREATE INDEX idx_tasks_type ON tasks(type)","CREATE INDEX idx_task_states_task_id ON task_states(task_id)","CREATE INDEX idx_task_logs_task_state_id ON task_logs(task_state_id)","CREATE INDEX idx_task_runners_task_id ON task_runners(task_id)","-- Add a trigger to update the updated_time field automatically\nCREATE OR REPLACE FUNCTION update_task_updated_time()\nRETURNS TRIGGER AS $$\nBEGIN\n  NEW.updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT;\n  RETURN NEW;\nEND;\n$$ LANGUAGE plpgsql","CREATE TRIGGER trigger_update_task_updated_time\nBEFORE UPDATE ON tasks\nFOR EACH ROW\nEXECUTE FUNCTION update_task_updated_time()","-- Create a function to add a task state with logs\nCREATE OR REPLACE FUNCTION add_task_state_with_logs(\n  p_task_id BIGINT,\n  p_status task_status,\n  p_executor TEXT,\n  p_req JSONB,\n  p_res JSONB,\n  p_logs JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  state_id BIGINT;\nBEGIN\n  -- Insert the task state\n  INSERT INTO task_states (task_id, status, executor, req, res)\n  VALUES (p_task_id, p_status, p_executor, p_req, p_res)\n  RETURNING id INTO state_id;\n  \n  -- Insert logs if provided\n  IF p_logs IS NOT NULL AND array_length(p_logs, 1) > 0 THEN\n    FOR i IN 1..array_length(p_logs, 1) LOOP\n      INSERT INTO task_logs (\n        task_state_id,\n        level,\n        message,\n        timestamp,\n        context,\n        stack\n      )\n      VALUES (\n        state_id,\n        (p_logs[i]->>'level')::log_level,\n        p_logs[i]->>'message',\n        COALESCE((p_logs[i]->>'timestamp')::BIGINT, (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT),\n        p_logs[i]->'context',\n        p_logs[i]->>'stack'\n      );\n    END LOOP;\n  END IF;\n  \n  -- Update the task status\n  UPDATE tasks SET status = p_status WHERE id = p_task_id;\n  \n  RETURN state_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create function to create a new task with initial state\nCREATE OR REPLACE FUNCTION create_task(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_wallet_group_id UUID DEFAULT NULL,\n  p_target_token TEXT DEFAULT NULL,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_logs JSONB[] DEFAULT ARRAY[]::JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  initial_log JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    wallet_group_id,\n    target_token,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    auth.uid(),\n    p_wallet_group_id,\n    p_target_token,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- Create default initial log if none provided\n  IF p_initial_logs IS NULL OR array_length(p_initial_logs, 1) = 0 THEN\n    initial_log := json_build_object(\n      'level', 'info',\n      'message', 'Task created',\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'context', json_build_object('task_id', task_id, 'task_type', p_type)\n    );\n    p_initial_logs := ARRAY[initial_log];\n  END IF;\n  \n  -- Add initial state with logs\n  PERFORM add_task_state_with_logs(\n    task_id,\n    'SUBMITTED',\n    NULL,\n    NULL,\n    NULL,\n    p_initial_logs\n  );\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create RLS policies\nALTER TABLE tasks ENABLE ROW LEVEL SECURITY","ALTER TABLE task_states ENABLE ROW LEVEL SECURITY","ALTER TABLE task_logs ENABLE ROW LEVEL SECURITY","ALTER TABLE task_runners ENABLE ROW LEVEL SECURITY","-- Users can only see their own tasks\nCREATE POLICY tasks_user_policy ON tasks\n  FOR ALL USING (user_id = auth.uid())","-- For task states, logs, and runners we'll allow system access\n-- but restrict user access to only their tasks\nCREATE POLICY task_states_user_policy ON task_states\n  FOR ALL USING (\n    task_id IN (SELECT id FROM tasks WHERE user_id = auth.uid())\n    OR auth.role() = 'service_role'\n  )","CREATE POLICY task_logs_user_policy ON task_logs\n  FOR ALL USING (\n    task_state_id IN (\n      SELECT ts.id FROM task_states ts\n      JOIN tasks t ON ts.task_id = t.id\n      WHERE t.user_id = auth.uid()\n    )\n    OR auth.role() = 'service_role'\n  )","CREATE POLICY task_runners_service_policy ON task_runners\n  FOR ALL USING (auth.role() = 'service_role')","CREATE POLICY task_runners_user_read_policy ON task_runners\n  FOR SELECT USING (\n    task_id IN (SELECT id FROM tasks WHERE user_id = auth.uid())\n  )","-- Function to register a task runner\nCREATE OR REPLACE FUNCTION register_task_runner(\n  p_runner_id TEXT,\n  p_process_id INTEGER,\n  p_metadata JSONB DEFAULT '{}'::JSONB\n) RETURNS TEXT AS $$\nBEGIN\n  INSERT INTO task_runners (id, process_id, metadata)\n  VALUES (p_runner_id, p_process_id, p_metadata)\n  ON CONFLICT (id) \n  DO UPDATE SET \n    process_id = p_process_id,\n    last_heartbeat = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n    metadata = p_metadata;\n  \n  RETURN p_runner_id;\nEND;\n$$ LANGUAGE plpgsql","-- Function to update task runner heartbeat\nCREATE OR REPLACE FUNCTION update_task_runner_heartbeat(\n  p_runner_id TEXT\n) RETURNS BOOLEAN AS $$\nBEGIN\n  UPDATE task_runners \n  SET last_heartbeat = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_runner_id;\n  \n  RETURN FOUND;\nEND;\n$$ LANGUAGE plpgsql","-- Function to assign a task to a runner\nCREATE OR REPLACE FUNCTION assign_task_to_runner(\n  p_task_id BIGINT,\n  p_runner_id TEXT\n) RETURNS BOOLEAN AS $$\nBEGIN\n  -- Check if the task is in SUBMITTED status\n  IF NOT EXISTS (SELECT 1 FROM tasks WHERE id = p_task_id AND status = 'SUBMITTED') THEN\n    RETURN FALSE;\n  END IF;\n  \n  -- Check if the runner exists and is active\n  IF NOT EXISTS (SELECT 1 FROM task_runners WHERE id = p_runner_id AND status = 'active') THEN\n    RETURN FALSE;\n  END IF;\n  \n  -- Assign the task to the runner\n  UPDATE task_runners SET task_id = p_task_id WHERE id = p_runner_id;\n  \n  -- Add a state transition\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'IN_PROGRESS',\n    p_runner_id,\n    NULL,\n    NULL,\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task assigned to runner ' || p_runner_id,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('runner_id', p_runner_id)\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Function to find and assign highest priority task to a runner\nCREATE OR REPLACE FUNCTION assign_next_task_to_runner(\n  p_runner_id TEXT\n) RETURNS BIGINT AS $$\nDECLARE\n  next_task_id BIGINT;\nBEGIN\n  -- Find the highest priority task that is in SUBMITTED status\n  SELECT id INTO next_task_id\n  FROM tasks\n  WHERE status = 'SUBMITTED'\n  AND (\n    -- Check if any dependencies exist\n    array_length(dependencies, 1) IS NULL \n    OR \n    -- Or if they all have status SUCCESS\n    NOT EXISTS (\n      SELECT 1 FROM tasks dependent\n      WHERE dependent.id = ANY(tasks.dependencies)\n      AND dependent.status != 'SUCCESS'\n    )\n  )\n  ORDER BY priority DESC, created_time ASC\n  LIMIT 1;\n  \n  -- If no task found, return null\n  IF next_task_id IS NULL THEN\n    RETURN NULL;\n  END IF;\n  \n  -- Assign the task to the runner\n  IF assign_task_to_runner(next_task_id, p_runner_id) THEN\n    RETURN next_task_id;\n  ELSE\n    RETURN NULL;\n  END IF;\nEND;\n$$ LANGUAGE plpgsql","-- Function to mark a task as complete\nCREATE OR REPLACE FUNCTION complete_task(\n  p_task_id BIGINT,\n  p_runner_id TEXT,\n  p_success BOOLEAN,\n  p_result JSONB DEFAULT NULL,\n  p_progress INTEGER DEFAULT 100,\n  p_logs JSONB[] DEFAULT NULL\n) RETURNS BOOLEAN AS $$\nDECLARE\n  task_status task_status;\n  log_message TEXT;\nBEGIN\n  -- Determine the new status\n  IF p_success THEN\n    task_status := 'SUCCESS';\n    log_message := 'Task completed successfully';\n  ELSE\n    task_status := 'ERRORED';\n    log_message := 'Task failed';\n  END IF;\n  \n  -- Create default log if none provided\n  IF p_logs IS NULL OR array_length(p_logs, 1) = 0 THEN\n    p_logs := ARRAY[\n      json_build_object(\n        'level', CASE WHEN p_success THEN 'info' ELSE 'error' END,\n        'message', log_message,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('runner_id', p_runner_id, 'result', p_result)\n      )\n    ]::JSONB[];\n  END IF;\n  \n  -- Update the task\n  UPDATE tasks \n  SET \n    status = task_status,\n    progress = p_progress,\n    result = p_result,\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    task_status,\n    p_runner_id,\n    NULL,\n    p_result,\n    p_logs\n  );\n  \n  -- Unassign the runner\n  UPDATE task_runners \n  SET task_id = NULL \n  WHERE id = p_runner_id AND task_id = p_task_id;\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Function to cancel a task\nCREATE OR REPLACE FUNCTION cancel_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Cancelled by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  runner_id TEXT;\nBEGIN\n  -- Get the current runner ID if task is in progress\n  SELECT tr.id INTO runner_id\n  FROM task_runners tr\n  WHERE tr.task_id = p_task_id;\n  \n  -- Update the task status\n  UPDATE tasks SET status = 'CANCELLED' WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'CANCELLED',\n    runner_id,\n    NULL,\n    NULL,\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task cancelled: ' || p_reason,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('reason', p_reason)\n      )\n    ]::JSONB[]\n  );\n  \n  -- Unassign from any runner\n  IF runner_id IS NOT NULL THEN\n    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;\n  END IF;\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- View to get the latest state for each task\nCREATE VIEW tasks_with_latest_state AS\nSELECT \n  t.*,\n  ts.status AS latest_status,\n  ts.timestamp AS latest_status_timestamp,\n  ts.executor AS latest_executor,\n  ts.req AS latest_req,\n  ts.res AS latest_res\nFROM \n  tasks t\nLEFT JOIN LATERAL (\n  SELECT * FROM task_states\n  WHERE task_id = t.id\n  ORDER BY timestamp DESC\n  LIMIT 1\n) ts ON true","-- View to get active tasks for a user\nCREATE VIEW active_user_tasks AS\nSELECT *\nFROM tasks_with_latest_state\nWHERE status IN ('SUBMITTED', 'IN_PROGRESS')\nORDER BY priority DESC, created_time ASC","-- View to get completed tasks for a user\nCREATE VIEW completed_user_tasks AS\nSELECT *\nFROM tasks_with_latest_state\nWHERE status IN ('SUCCESS', 'CANCELLED', 'ERRORED')\nORDER BY updated_time DESC","-- View to get task runners with their current assigned task\nCREATE VIEW task_runners_with_tasks AS\nSELECT \n  tr.*,\n  t.id AS current_task_id,\n  t.type AS current_task_type,\n  t.status AS current_task_status,\n  t.progress AS current_task_progress,\n  t.updated_time AS current_task_updated,\n  extract(epoch from now()) * 1000 - tr.last_heartbeat AS heartbeat_age_ms\nFROM \n  task_runners tr\nLEFT JOIN tasks t ON tr.task_id = t.id","-- View to get inactive runners (no heartbeat for over 30 seconds)\nCREATE VIEW inactive_runners AS\nSELECT *\nFROM task_runners_with_tasks\nWHERE extract(epoch from now()) * 1000 - last_heartbeat > 30000","-- Create triggers for realtime subscriptions\nCREATE OR REPLACE FUNCTION on_task_update()\nRETURNS TRIGGER AS $$\nBEGIN\n  NEW.updated_time := (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT;\n  \n  -- Notify subscribers about the change\n  PERFORM pg_notify(\n    'task_updates',\n    json_build_object(\n      'task_id', NEW.id,\n      'status', NEW.status,\n      'user_id', NEW.user_id,\n      'progress', NEW.progress\n    )::text\n  );\n  \n  RETURN NEW;\nEND;\n$$ LANGUAGE plpgsql","CREATE TRIGGER task_update_trigger\nBEFORE UPDATE ON tasks\nFOR EACH ROW\nEXECUTE FUNCTION on_task_update()","-- Create trigger for task state changes\nCREATE OR REPLACE FUNCTION on_task_state_change()\nRETURNS TRIGGER AS $$\nBEGIN\n  -- Notify subscribers about state change\n  PERFORM pg_notify(\n    'task_state_changes',\n    json_build_object(\n      'task_id', NEW.task_id,\n      'status', NEW.status,\n      'timestamp', NEW.timestamp\n    )::text\n  );\n  \n  RETURN NEW;\nEND;\n$$ LANGUAGE plpgsql","CREATE TRIGGER task_state_change_trigger\nAFTER INSERT ON task_states\nFOR EACH ROW\nEXECUTE FUNCTION on_task_state_change()"}	initial
20250428000000	{"-- First, drop all related functions and types\nDROP FUNCTION IF EXISTS pause_task(BIGINT, TEXT)","DROP FUNCTION IF EXISTS resume_task(BIGINT, TEXT)","DROP FUNCTION IF EXISTS retry_task(BIGINT, TEXT)","DROP TYPE IF EXISTS task_status CASCADE","-- Recreate task_status enum with all required states\nCREATE TYPE task_status AS ENUM (\n  'SUBMITTED',\n  'IN_PROGRESS',\n  'CANCELLED',\n  'ERRORED',\n  'SUCCESS',\n  'PAUSED',\n  'RETRYING',\n  'QUEUED',\n  'STOPPED'\n)","-- Recreate the status columns that were dropped with CASCADE\nALTER TABLE tasks ADD COLUMN status task_status NOT NULL DEFAULT 'SUBMITTED'","ALTER TABLE task_states ADD COLUMN status task_status NOT NULL","-- Function to pause a task\nCREATE OR REPLACE FUNCTION pause_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Paused by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\n  runner_id TEXT;\nBEGIN\n  -- Get current task status\n  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;\n  \n  -- Only allow pausing tasks that are in progress or retrying\n  IF current_status NOT IN ('IN_PROGRESS', 'RETRYING', 'QUEUED') THEN\n    RAISE EXCEPTION 'Cannot pause task with status %', current_status;\n  END IF;\n  \n  -- Get the current runner ID if task is assigned\n  SELECT tr.id INTO runner_id\n  FROM task_runners tr\n  WHERE tr.task_id = p_task_id;\n  \n  -- Update the task status to paused\n  UPDATE tasks \n  SET \n    status = 'PAUSED',\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'PAUSED',\n    runner_id,\n    NULL,\n    json_build_object('reason', p_reason),\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task paused: ' || p_reason,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('reason', p_reason, 'previous_status', current_status)\n      )\n    ]::JSONB[]\n  );\n  \n  -- Unassign from runner to prevent it from being picked up\n  IF runner_id IS NOT NULL THEN\n    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;\n  END IF;\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Function to resume a paused task\nCREATE OR REPLACE FUNCTION resume_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Resumed by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\nBEGIN\n  -- Get current task status\n  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;\n  \n  -- Only allow resuming paused tasks\n  IF current_status != 'PAUSED' THEN\n    RAISE EXCEPTION 'Cannot resume task with status %', current_status;\n  END IF;\n  \n  -- Update the task status back to queued so it can be picked up by runners\n  UPDATE tasks \n  SET \n    status = 'QUEUED',\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'QUEUED',\n    NULL,\n    NULL,\n    json_build_object('reason', p_reason),\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task resumed: ' || p_reason,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('reason', p_reason, 'previous_status', current_status)\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Function to retry a failed task\nCREATE OR REPLACE FUNCTION retry_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Retried by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\n  current_error_count INTEGER;\n  max_retries INTEGER;\n  task_user_id UUID;\nBEGIN\n  -- Get current task information\n  SELECT status, error_count, max_retries, user_id \n  INTO current_status, current_error_count, max_retries, task_user_id\n  FROM tasks WHERE id = p_task_id;\n  \n  -- Check if task exists\n  IF NOT FOUND THEN\n    RAISE EXCEPTION 'Task % not found', p_task_id;\n  END IF;\n  \n  -- Check user authorization\n  IF task_user_id != auth.uid() THEN\n    RAISE EXCEPTION 'Unauthorized to retry this task';\n  END IF;\n  \n  -- Only allow retrying failed, cancelled, or errored tasks\n  IF current_status NOT IN ('ERRORED', 'CANCELLED', 'STOPPED') THEN\n    RAISE EXCEPTION 'Cannot retry task with status %', current_status;\n  END IF;\n  \n  -- Check retry limits (if max_retries is set)\n  IF max_retries IS NOT NULL AND current_error_count >= max_retries THEN\n    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, max_retries;\n  END IF;\n  \n  -- Reset task status and increment error count for tracking\n  UPDATE tasks \n  SET \n    status = 'QUEUED',\n    progress = 0,\n    result = NULL,\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change to indicate retry\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'QUEUED',\n    NULL,\n    NULL,\n    json_build_object(\n      'reason', p_reason,\n      'retry_attempt', current_error_count + 1,\n      'max_retries', max_retries\n    ),\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || \n                   CASE WHEN max_retries IS NOT NULL THEN '/' || max_retries::TEXT ELSE '' END || ')',\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object(\n          'reason', p_reason, \n          'previous_status', current_status,\n          'retry_attempt', current_error_count + 1,\n          'max_retries', max_retries\n        )\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Grant execute permissions on the new functions\nGRANT EXECUTE ON FUNCTION pause_task(BIGINT, TEXT) TO authenticated","GRANT EXECUTE ON FUNCTION resume_task(BIGINT, TEXT) TO authenticated","GRANT EXECUTE ON FUNCTION retry_task(BIGINT, TEXT) TO authenticated","-- Recreate tables that depend on task_status\nALTER TABLE tasks ALTER COLUMN status TYPE task_status USING status::text::task_status","ALTER TABLE task_states ALTER COLUMN status TYPE task_status USING status::text::task_status"}	recreate_task_system
20250428015947	{"-- First, drop the functions if they already exist\nDROP FUNCTION IF EXISTS create_task_unsafe","DROP FUNCTION IF EXISTS create_task","-- Create function to create a new task with initial state with specific user_id (unsafe)\nCREATE OR REPLACE FUNCTION create_task_unsafe(\n  p_user_id UUID,\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_wallet_group_id UUID DEFAULT NULL,\n  p_target_token TEXT DEFAULT NULL,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_logs JSONB[] DEFAULT ARRAY[]::JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  initial_log JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    wallet_group_id,\n    target_token,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    p_user_id,\n    p_wallet_group_id,\n    p_target_token,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- Create default initial log if none provided\n  IF p_initial_logs IS NULL OR array_length(p_initial_logs, 1) = 0 THEN\n    initial_log := json_build_object(\n      'level', 'info',\n      'message', 'Task created',\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'context', json_build_object('task_id', task_id, 'task_type', p_type)\n    );\n    p_initial_logs := ARRAY[initial_log];\n  END IF;\n  \n  -- Add initial state with logs\n  PERFORM add_task_state_with_logs(\n    task_id,\n    'SUBMITTED',\n    NULL,\n    NULL,\n    NULL,\n    p_initial_logs\n  );\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Modify the existing create_task function to be a wrapper around create_task_unsafe\nCREATE OR REPLACE FUNCTION create_task(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_wallet_group_id UUID DEFAULT NULL,\n  p_target_token TEXT DEFAULT NULL,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_logs JSONB[] DEFAULT ARRAY[]::JSONB[]\n) RETURNS BIGINT AS $$\nBEGIN\n  RETURN create_task_unsafe(\n    auth.uid(),\n    p_type,\n    p_priority,\n    p_wallet_group_id,\n    p_target_token,\n    p_metadata,\n    p_max_retries,\n    p_dependencies,\n    p_initial_logs\n  );\nEND;\n$$ LANGUAGE plpgsql"}	add_create_task_unsafe
20250428120000	{"-- Create function to get tasks by status array\nCREATE OR REPLACE FUNCTION get_tasks_by_status(\n  p_status task_status[]\n) RETURNS SETOF tasks AS $$\nBEGIN\n  RETURN QUERY\n  SELECT *\n  FROM tasks\n  WHERE status = ANY(p_status)\n  ORDER BY priority DESC, created_time ASC;\nEND;\n$$ LANGUAGE plpgsql"}	add_get_tasks_by_status
20250501000000	{"-- Migration for adding asymmetric encryption to wallet key handling\n\n-- Modify wallets table to store encrypted private key and public key\nALTER TABLE wallets\n  ADD COLUMN IF NOT EXISTS public_key TEXT,\n  ADD COLUMN IF NOT EXISTS encrypted_private_key TEXT,\n  DROP COLUMN IF EXISTS private_key_encrypted","-- Add a function to securely insert wallet with encrypted keys\nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_public_key TEXT,\n  p_encrypted_private_key TEXT\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\nBEGIN\n  -- Insert wallet with encrypted key\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    public_key,\n    encrypted_private_key\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    p_public_key,\n    p_encrypted_private_key\n  ) RETURNING id INTO wallet_id;\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create an audit log for sensitive wallet operations\nCREATE TABLE IF NOT EXISTS wallet_audit_logs (\n  id BIGSERIAL PRIMARY KEY,\n  wallet_id UUID REFERENCES wallets(id) ON DELETE CASCADE,\n  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,\n  operation TEXT NOT NULL,\n  timestamp TIMESTAMPTZ DEFAULT now(),\n  metadata JSONB DEFAULT '{}'::JSONB\n)","-- Add Row Level Security to the audit logs\nALTER TABLE wallet_audit_logs ENABLE ROW LEVEL SECURITY","-- Only allow service_role and the user to view their own audit logs\nCREATE POLICY wallet_audit_logs_user_policy ON wallet_audit_logs\n  FOR SELECT USING (user_id = auth.uid() OR auth.role() = 'service_role')","-- Only allow service_role to insert audit logs\nCREATE POLICY wallet_audit_logs_service_insert_policy ON wallet_audit_logs\n  FOR INSERT TO service_role WITH CHECK (true)","-- Create a function to add wallet audit log\nCREATE OR REPLACE FUNCTION add_wallet_audit_log(\n  p_wallet_id UUID,\n  p_operation TEXT,\n  p_metadata JSONB DEFAULT '{}'::JSONB\n) RETURNS BIGINT AS $$\nDECLARE\n  log_id BIGINT;\nBEGIN\n  INSERT INTO wallet_audit_logs (\n    wallet_id,\n    user_id,\n    operation,\n    metadata\n  ) VALUES (\n    p_wallet_id,\n    auth.uid(),\n    p_operation,\n    p_metadata\n  ) RETURNING id INTO log_id;\n  \n  RETURN log_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER"}	asymmetric_encryption
20250502000000	{"-- Migration for updating wallet encryption schema\n\n-- Modify wallets table to use wallet_key_pair_encrypted instead of separate keys\nALTER TABLE wallets\n  -- Remove columns from previous migration if they exist\n  DROP COLUMN IF EXISTS public_key,\n  DROP COLUMN IF EXISTS encrypted_private_key,\n  DROP COLUMN IF EXISTS private_key_encrypted,\n  -- Add the new wallet_key_pair_encrypted column\n  ADD COLUMN IF NOT EXISTS wallet_key_pair_encrypted TEXT","-- Update the function to securely insert wallet with encrypted key pair\nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_wallet_key_pair_encrypted TEXT\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\nBEGIN\n  -- Insert wallet with encrypted key pair\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    wallet_key_pair_encrypted\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    p_wallet_key_pair_encrypted\n  ) RETURNING id INTO wallet_id;\n  \n  -- Log the wallet creation in the audit log\n  PERFORM add_wallet_audit_log(\n    wallet_id, \n    'wallet_created', \n    jsonb_build_object('address', p_address)\n  );\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create or update function to update an existing wallet's encrypted key pair\nCREATE OR REPLACE FUNCTION update_wallet_key_pair_encrypted(\n  p_wallet_id UUID,\n  p_wallet_key_pair_encrypted TEXT\n) RETURNS BOOLEAN AS $$\nDECLARE\n  affected_rows INTEGER;\nBEGIN\n  -- Update the wallet's encrypted key pair\n  UPDATE wallets\n  SET wallet_key_pair_encrypted = p_wallet_key_pair_encrypted\n  WHERE id = p_wallet_id AND user_id = auth.uid()\n  RETURNING 1 INTO affected_rows;\n  \n  -- Log the update in the audit log if successful\n  IF affected_rows = 1 THEN\n    PERFORM add_wallet_audit_log(\n      p_wallet_id, \n      'key_pair_updated', \n      '{}'::jsonb\n    );\n    RETURN TRUE;\n  ELSE\n    RETURN FALSE;\n  END IF;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Additional wallet-related functions\n\n-- Create a function to get a wallet with its encrypted key pair\nCREATE OR REPLACE FUNCTION get_wallet_with_key_pair(\n  p_wallet_id UUID\n) RETURNS TABLE (\n  id UUID,\n  address TEXT,\n  name TEXT,\n  wallet_group_id UUID,\n  wallet_key_pair_encrypted TEXT,\n  created_at TIMESTAMP WITH TIME ZONE,\n  updated_at TIMESTAMP WITH TIME ZONE\n) AS $$\nBEGIN\n  RETURN QUERY\n  SELECT\n    w.id,\n    w.address,\n    w.name,\n    w.wallet_group_id,\n    w.wallet_key_pair_encrypted,\n    w.created_at,\n    w.updated_at\n  FROM wallets w\n  WHERE w.id = p_wallet_id AND w.user_id = auth.uid();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create a function to get all wallets in a group with their encrypted key pairs\nCREATE OR REPLACE FUNCTION get_wallets_by_group(\n  p_wallet_group_id UUID\n) RETURNS TABLE (\n  id UUID,\n  address TEXT,\n  name TEXT,\n  wallet_group_id UUID,\n  has_key_pair BOOLEAN,\n  created_at TIMESTAMP WITH TIME ZONE,\n  updated_at TIMESTAMP WITH TIME ZONE\n) AS $$\nBEGIN\n  RETURN QUERY\n  SELECT\n    w.id,\n    w.address,\n    w.name,\n    w.wallet_group_id,\n    w.wallet_key_pair_encrypted IS NOT NULL AS has_key_pair,\n    w.created_at,\n    w.updated_at\n  FROM wallets w\n  WHERE \n    w.wallet_group_id = p_wallet_group_id AND \n    w.user_id = auth.uid()\n  ORDER BY w.created_at DESC;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create a function to safely delete a wallet and log the operation\nCREATE OR REPLACE FUNCTION delete_wallet(\n  p_wallet_id UUID\n) RETURNS BOOLEAN AS $$\nDECLARE\n  affected_rows INTEGER;\n  wallet_address TEXT;\nBEGIN\n  -- Get the wallet address for logging\n  SELECT address INTO wallet_address\n  FROM wallets\n  WHERE id = p_wallet_id AND user_id = auth.uid();\n  \n  -- Only proceed if the wallet exists and belongs to the user\n  IF wallet_address IS NOT NULL THEN\n    -- Log the deletion in the audit log\n    PERFORM add_wallet_audit_log(\n      p_wallet_id, \n      'wallet_deleted', \n      jsonb_build_object('address', wallet_address)\n    );\n    \n    -- Delete the wallet\n    DELETE FROM wallets\n    WHERE id = p_wallet_id AND user_id = auth.uid()\n    RETURNING 1 INTO affected_rows;\n    \n    RETURN TRUE;\n  ELSE\n    RETURN FALSE;\n  END IF;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create a function to verify if a wallet belongs to the current user\nCREATE OR REPLACE FUNCTION verify_wallet_ownership(\n  p_wallet_id UUID\n) RETURNS BOOLEAN AS $$\nDECLARE\n  wallet_exists BOOLEAN;\nBEGIN\n  SELECT EXISTS(\n    SELECT 1 \n    FROM wallets \n    WHERE id = p_wallet_id AND user_id = auth.uid()\n  ) INTO wallet_exists;\n  \n  RETURN wallet_exists;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER"}	update_wallet_encryption
20250503000000	{"-- Migration for changing wallet_key_pair_encrypted from TEXT to JSONB type\n\n-- Add a comment to explain the migration\nCOMMENT ON DATABASE postgres IS 'Migration 20250503000000: Change wallet_key_pair_encrypted from TEXT to JSONB type for better data handling and validation'","-- Add a temporary column to store the JSON version of the data during migration\nALTER TABLE wallets ADD COLUMN wallet_key_pair_encrypted_jsonb JSONB","-- Migrate existing data from TEXT to JSONB\n-- This will convert any valid JSON string in wallet_key_pair_encrypted to JSONB\nUPDATE wallets \nSET wallet_key_pair_encrypted_jsonb = wallet_key_pair_encrypted::JSONB\nWHERE wallet_key_pair_encrypted IS NOT NULL","-- Drop the old TEXT column\nALTER TABLE wallets DROP COLUMN wallet_key_pair_encrypted","-- Rename the new JSONB column to the original name\nALTER TABLE wallets RENAME COLUMN wallet_key_pair_encrypted_jsonb TO wallet_key_pair_encrypted","-- First, drop functions to avoid the \\"cannot change return type\\" error\nDROP FUNCTION IF EXISTS insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, TEXT)","DROP FUNCTION IF EXISTS update_wallet_key_pair_encrypted(UUID, TEXT)","DROP FUNCTION IF EXISTS get_wallet_with_key_pair(UUID)","-- Update the function to securely insert wallet with encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_wallet_key_pair_encrypted JSONB\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\nBEGIN\n  -- Insert wallet with encrypted key pair\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    wallet_key_pair_encrypted\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    p_wallet_key_pair_encrypted\n  ) RETURNING id INTO wallet_id;\n  \n  -- Log the wallet creation in the audit log\n  PERFORM add_wallet_audit_log(\n    wallet_id, \n    'wallet_created', \n    jsonb_build_object('address', p_address)\n  );\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Update function to update an existing wallet's encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION update_wallet_key_pair_encrypted(\n  p_wallet_id UUID,\n  p_wallet_key_pair_encrypted JSONB\n) RETURNS BOOLEAN AS $$\nDECLARE\n  affected_rows INTEGER;\nBEGIN\n  -- Update the wallet's encrypted key pair\n  UPDATE wallets\n  SET wallet_key_pair_encrypted = p_wallet_key_pair_encrypted\n  WHERE id = p_wallet_id AND user_id = auth.uid()\n  RETURNING 1 INTO affected_rows;\n  \n  -- Log the update in the audit log if successful\n  IF affected_rows = 1 THEN\n    PERFORM add_wallet_audit_log(\n      p_wallet_id, \n      'key_pair_updated', \n      '{}'::jsonb\n    );\n    RETURN TRUE;\n  ELSE\n    RETURN FALSE;\n  END IF;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Update function to get a wallet with its encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION get_wallet_with_key_pair(\n  p_wallet_id UUID\n) RETURNS TABLE (\n  id UUID,\n  address TEXT,\n  name TEXT,\n  wallet_group_id UUID,\n  wallet_key_pair_encrypted JSONB,\n  created_at TIMESTAMP WITH TIME ZONE,\n  updated_at TIMESTAMP WITH TIME ZONE\n) AS $$\nBEGIN\n  RETURN QUERY\n  SELECT\n    w.id,\n    w.address,\n    w.name,\n    w.wallet_group_id,\n    w.wallet_key_pair_encrypted,\n    w.created_at,\n    w.updated_at\n  FROM wallets w\n  WHERE w.id = p_wallet_id AND w.user_id = auth.uid();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Add a schema validation check to ensure proper JSON structure\nALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json\nCHECK (\n  wallet_key_pair_encrypted IS NULL OR (\n    wallet_key_pair_encrypted ? 'version' AND\n    wallet_key_pair_encrypted ? 'publicKey' AND\n    wallet_key_pair_encrypted ? 'encryptedDataKey' AND\n    wallet_key_pair_encrypted ? 'iv' AND\n    wallet_key_pair_encrypted ? 'encryptedData' AND\n    wallet_key_pair_encrypted ? 'authTag'\n  )\n)","-- Add an index on the public key for faster lookups\nCREATE INDEX idx_wallets_public_key ON wallets ((wallet_key_pair_encrypted->>'publicKey'))","-- Create a helper function to validate wallet key pair structure\nCREATE OR REPLACE FUNCTION validate_wallet_key_pair_structure(\n  p_wallet_key_pair JSONB\n) RETURNS BOOLEAN AS $$\nBEGIN\n  RETURN (\n    p_wallet_key_pair ? 'version' AND\n    p_wallet_key_pair ? 'publicKey' AND\n    p_wallet_key_pair ? 'encryptedDataKey' AND\n    p_wallet_key_pair ? 'iv' AND\n    p_wallet_key_pair ? 'encryptedData' AND\n    p_wallet_key_pair ? 'authTag'\n  );\nEND;\n$$ LANGUAGE plpgsql"}	wallet_json_type
20250510174759	{"-- Copyright 2025 jinlong\n-- \n-- Licensed under the Apache License, Version 2.0 (the \\"License\\");\n-- you may not use this file except in compliance with the License.\n-- You may obtain a copy of the License at\n-- \n--     https://www.apache.org/licenses/LICENSE-2.0\n-- \n-- Unless required by applicable law or agreed to in writing, software\n-- distributed under the License is distributed on an \\"AS IS\\" BASIS,\n-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.\n-- See the License for the specific language governing permissions and\n-- limitations under the License."}	postgres
20250510233152	{"-- Migration for changing wallet_key_pair_encrypted from TEXT to JSONB type\n\n-- Add a temporary column to store the JSON version of the data during migration\nALTER TABLE wallets ADD COLUMN wallet_key_pair_encrypted_jsonb JSONB","-- Migrate existing data from TEXT to JSONB\n-- This will convert any valid JSON string in wallet_key_pair_encrypted to JSONB\nUPDATE wallets \nSET wallet_key_pair_encrypted_jsonb = wallet_key_pair_encrypted::JSONB\nWHERE wallet_key_pair_encrypted IS NOT NULL","-- First, drop existing functions that use the old column type\nDROP FUNCTION IF EXISTS insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, TEXT)","DROP FUNCTION IF EXISTS update_wallet_key_pair_encrypted(UUID, TEXT)","DROP FUNCTION IF EXISTS get_wallet_with_key_pair(UUID)","-- Drop the old TEXT column\nALTER TABLE wallets DROP COLUMN wallet_key_pair_encrypted","-- Rename the new JSONB column to the original name\nALTER TABLE wallets RENAME COLUMN wallet_key_pair_encrypted_jsonb TO wallet_key_pair_encrypted","-- Update the function to securely insert wallet with encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_wallet_key_pair_encrypted JSONB\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\nBEGIN\n  -- Insert wallet with encrypted key pair\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    wallet_key_pair_encrypted\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    p_wallet_key_pair_encrypted\n  ) RETURNING id INTO wallet_id;\n  \n  -- Log the wallet creation in the audit log\n  PERFORM add_wallet_audit_log(\n    wallet_id, \n    'wallet_created', \n    jsonb_build_object('address', p_address)\n  );\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Update function to update an existing wallet's encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION update_wallet_key_pair_encrypted(\n  p_wallet_id UUID,\n  p_wallet_key_pair_encrypted JSONB\n) RETURNS BOOLEAN AS $$\nDECLARE\n  affected_rows INTEGER;\nBEGIN\n  -- Update the wallet's encrypted key pair\n  UPDATE wallets\n  SET wallet_key_pair_encrypted = p_wallet_key_pair_encrypted\n  WHERE id = p_wallet_id AND user_id = auth.uid()\n  RETURNING 1 INTO affected_rows;\n  \n  -- Log the update in the audit log if successful\n  IF affected_rows = 1 THEN\n    PERFORM add_wallet_audit_log(\n      p_wallet_id, \n      'key_pair_updated', \n      '{}'::jsonb\n    );\n    RETURN TRUE;\n  ELSE\n    RETURN FALSE;\n  END IF;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Update function to get a wallet with its encrypted key pair (now using JSONB)\nCREATE OR REPLACE FUNCTION get_wallet_with_key_pair(\n  p_wallet_id UUID\n) RETURNS TABLE (\n  id UUID,\n  address TEXT,\n  name TEXT,\n  wallet_group_id UUID,\n  wallet_key_pair_encrypted JSONB,\n  created_at TIMESTAMP WITH TIME ZONE,\n  updated_at TIMESTAMP WITH TIME ZONE\n) AS $$\nBEGIN\n  RETURN QUERY\n  SELECT\n    w.id,\n    w.address,\n    w.name,\n    w.wallet_group_id,\n    w.wallet_key_pair_encrypted,\n    w.created_at,\n    w.updated_at\n  FROM wallets w\n  WHERE w.id = p_wallet_id AND w.user_id = auth.uid();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Add a schema validation check to ensure proper JSON structure\nALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json\nCHECK (\n  wallet_key_pair_encrypted IS NULL OR (\n    wallet_key_pair_encrypted ? 'version' AND\n    wallet_key_pair_encrypted ? 'encryptedDataKey' AND\n    wallet_key_pair_encrypted ? 'iv' AND\n    wallet_key_pair_encrypted ? 'encryptedData' AND\n    wallet_key_pair_encrypted ? 'authTag'\n  )\n)","-- Create a helper function to validate wallet key pair structure\nCREATE OR REPLACE FUNCTION validate_wallet_key_pair_structure(\n  p_wallet_key_pair JSONB\n) RETURNS BOOLEAN AS $$\nBEGIN\n  RETURN (\n    p_wallet_key_pair ? 'version' AND\n    p_wallet_key_pair ? 'encryptedDataKey' AND\n    p_wallet_key_pair ? 'iv' AND\n    p_wallet_key_pair ? 'encryptedData' AND\n    p_wallet_key_pair ? 'authTag'\n  );\nEND;\n$$ LANGUAGE plpgsql"}	wallet_json_type_improved
20250511174800	{"-- Create function to create a new task with custom initial states\n-- This allows setting custom req and res fields in the initial state\nCREATE OR REPLACE FUNCTION create_task_with_states(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB[] DEFAULT ARRAY[]::JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    auth.uid(),\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR array_length(p_initial_states, 1) = 0 THEN\n    initial_state := json_build_object(\n      'status', 'SUBMITTED'::task_status,\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'req', NULL,\n      'res', NULL,\n      'logs', ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n    p_initial_states := ARRAY[initial_state];\n  END IF;\n  \n  -- Process each initial state\n  FOREACH state IN ARRAY p_initial_states\n  LOOP\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      (state->>'status')::task_status,\n      state->>'executor',\n      state->'req',\n      state->'res',\n      COALESCE((state->'logs')::JSONB[], ARRAY[]::JSONB[])\n    );\n  END LOOP;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create an unsafe version of create_task_with_states that allows specifying the user_id\nCREATE OR REPLACE FUNCTION create_task_with_states_unsafe(\n  p_user_id UUID,\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB[] DEFAULT ARRAY[]::JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    p_user_id,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR array_length(p_initial_states, 1) = 0 THEN\n    initial_state := json_build_object(\n      'status', 'SUBMITTED'::task_status,\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'req', NULL,\n      'res', NULL,\n      'logs', ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n    p_initial_states := ARRAY[initial_state];\n  END IF;\n  \n  -- Process each initial state\n  FOREACH state IN ARRAY p_initial_states\n  LOOP\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      (state->>'status')::task_status,\n      state->>'executor',\n      state->'req',\n      state->'res',\n      COALESCE((state->'logs')::JSONB[], ARRAY[]::JSONB[])\n    );\n  END LOOP;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.'","COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'"}	add_create_task_with_states
20250511174836	\N	postgres
20250511174900	{"-- Drop existing functions and recreate them with fixed type casting\nDROP FUNCTION IF EXISTS create_task_with_states","DROP FUNCTION IF EXISTS create_task_with_states_unsafe","-- Create function to create a new task with custom initial states\n-- This allows setting custom req and res fields in the initial state\nCREATE OR REPLACE FUNCTION create_task_with_states(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB DEFAULT '[]'::JSONB\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    auth.uid(),\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR p_initial_states = '[]'::JSONB THEN\n    initial_state := json_build_object(\n      'status', 'SUBMITTED'::task_status,\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'req', NULL,\n      'res', NULL,\n      'logs', json_build_array(\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      )\n    );\n    \n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(p_initial_states) - 1 LOOP\n      state := p_initial_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create an unsafe version of create_task_with_states that allows specifying the user_id\nCREATE OR REPLACE FUNCTION create_task_with_states_unsafe(\n  p_user_id UUID,\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB DEFAULT '[]'::JSONB\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    p_user_id,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR p_initial_states = '[]'::JSONB THEN\n    initial_state := json_build_object(\n      'status', 'SUBMITTED'::task_status,\n      'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n      'req', NULL,\n      'res', NULL,\n      'logs', json_build_array(\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      )\n    );\n    \n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(p_initial_states) - 1 LOOP\n      state := p_initial_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.'","COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'"}	fix_create_task_with_states
20250511175000	{"-- Drop existing functions and recreate them with fixed array checks\nDROP FUNCTION IF EXISTS create_task_with_states","DROP FUNCTION IF EXISTS create_task_with_states_unsafe","-- Create function to create a new task with custom initial states\n-- This allows setting custom req and res fields in the initial state\nCREATE OR REPLACE FUNCTION create_task_with_states(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB DEFAULT '[]'::JSONB\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    auth.uid(),\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided or not an array, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR jsonb_typeof(p_initial_states) != 'array' OR jsonb_array_length(p_initial_states) = 0 THEN\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(p_initial_states) - 1 LOOP\n      state := p_initial_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create an unsafe version of create_task_with_states that allows specifying the user_id\nCREATE OR REPLACE FUNCTION create_task_with_states_unsafe(\n  p_user_id UUID,\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states JSONB DEFAULT '[]'::JSONB\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    p_user_id,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- If no initial states provided or not an array, create a default SUBMITTED state\n  IF p_initial_states IS NULL OR jsonb_typeof(p_initial_states) != 'array' OR jsonb_array_length(p_initial_states) = 0 THEN\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(p_initial_states) - 1 LOOP\n      state := p_initial_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.'","COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'"}	fix_array_length_issue
20250511175100	{"-- Drop existing functions and recreate them with fixed JSON parsing\nDROP FUNCTION IF EXISTS create_task_with_states","DROP FUNCTION IF EXISTS create_task_with_states_unsafe","-- Create function to create a new task with custom initial states\n-- This allows setting custom req and res fields in the initial state\nCREATE OR REPLACE FUNCTION create_task_with_states(\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states TEXT DEFAULT '[]'::TEXT\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\n  parsed_states JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    auth.uid(),\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- Parse the initial states from text to JSONB\n  BEGIN\n    parsed_states := p_initial_states::JSONB;\n  EXCEPTION WHEN OTHERS THEN\n    parsed_states := '[]'::JSONB;\n  END;\n  \n  -- If no initial states provided or not an array, create a default SUBMITTED state\n  IF parsed_states IS NULL OR jsonb_typeof(parsed_states) != 'array' OR jsonb_array_length(parsed_states) = 0 THEN\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(parsed_states) - 1 LOOP\n      state := parsed_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","-- Create an unsafe version of create_task_with_states that allows specifying the user_id\nCREATE OR REPLACE FUNCTION create_task_with_states_unsafe(\n  p_user_id UUID,\n  p_type task_type,\n  p_priority INTEGER DEFAULT 5,\n  p_metadata JSONB DEFAULT '{}'::JSONB,\n  p_max_retries INTEGER DEFAULT 3,\n  p_dependencies BIGINT[] DEFAULT ARRAY[]::BIGINT[],\n  p_initial_states TEXT DEFAULT '[]'::TEXT\n) RETURNS BIGINT AS $$\nDECLARE\n  task_id BIGINT;\n  state JSONB;\n  state_id BIGINT;\n  initial_state JSONB;\n  parsed_states JSONB;\nBEGIN\n  -- Create the task\n  INSERT INTO tasks (\n    type,\n    priority,\n    user_id,\n    metadata,\n    max_retries,\n    dependencies\n  ) VALUES (\n    p_type,\n    p_priority,\n    p_user_id,\n    p_metadata,\n    p_max_retries,\n    p_dependencies\n  ) RETURNING id INTO task_id;\n  \n  -- Parse the initial states from text to JSONB\n  BEGIN\n    parsed_states := p_initial_states::JSONB;\n  EXCEPTION WHEN OTHERS THEN\n    parsed_states := '[]'::JSONB;\n  END;\n  \n  -- If no initial states provided or not an array, create a default SUBMITTED state\n  IF parsed_states IS NULL OR jsonb_typeof(parsed_states) != 'array' OR jsonb_array_length(parsed_states) = 0 THEN\n    -- Add state with logs\n    state_id := add_task_state_with_logs(\n      task_id,\n      'SUBMITTED',\n      NULL,\n      NULL,\n      NULL,\n      ARRAY[\n        json_build_object(\n          'level', 'info',\n          'message', 'Task created',\n          'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n          'context', json_build_object('task_id', task_id, 'task_type', p_type)\n        )\n      ]::JSONB[]\n    );\n  ELSE\n    -- Process each initial state from the JSONB array\n    FOR i IN 0..jsonb_array_length(parsed_states) - 1 LOOP\n      state := parsed_states->i;\n      \n      -- Extract logs array or create empty array if not provided\n      DECLARE\n        logs_array JSONB[] := ARRAY[]::JSONB[];\n        log_item JSONB;\n        logs_jsonb JSONB := state->'logs';\n      BEGIN\n        IF logs_jsonb IS NOT NULL AND jsonb_typeof(logs_jsonb) = 'array' THEN\n          FOR j IN 0..jsonb_array_length(logs_jsonb) - 1 LOOP\n            log_item := logs_jsonb->j;\n            logs_array := array_append(logs_array, log_item);\n          END LOOP;\n        END IF;\n        \n        -- Add state with logs\n        state_id := add_task_state_with_logs(\n          task_id,\n          (state->>'status')::task_status,\n          state->>'executor',\n          state->'req',\n          state->'res',\n          logs_array\n        );\n      END;\n    END LOOP;\n  END IF;\n  \n  RETURN task_id;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION create_task_with_states IS 'Creates a task with custom initial states. This allows setting custom req and res fields in the initial states.'","COMMENT ON FUNCTION create_task_with_states_unsafe IS 'Creates a task with custom initial states for a specific user. For admin/service use only!'"}	fix_json_parse_issue
20250511175200	{"-- Create a function to get task by ID with all related states and logs\nCREATE OR REPLACE FUNCTION get_task_by_id(\n  p_task_id BIGINT\n) RETURNS JSON AS $$\nDECLARE\n  task_json JSON;\n  states_json JSON;\n  task_record RECORD;\n  task_states RECORD;\n  result JSON;\nBEGIN\n  -- Get the task record\n  SELECT * INTO task_record FROM tasks WHERE id = p_task_id;\n  \n  -- Return null if task not found\n  IF task_record IS NULL THEN\n    RETURN NULL;\n  END IF;\n  \n  -- Convert task to JSON\n  task_json = row_to_json(task_record);\n  \n  -- Get task states with logs as a nested JSON structure\n  WITH states_with_logs AS (\n    SELECT \n      ts.id,\n      ts.task_id,\n      ts.timestamp,\n      ts.status,\n      ts.executor,\n      ts.req,\n      ts.res,\n      COALESCE(\n        (\n          SELECT json_agg(\n            json_build_object(\n              'id', tl.id,\n              'level', tl.level,\n              'message', tl.message,\n              'timestamp', tl.timestamp,\n              'context', tl.context,\n              'stack', tl.stack\n            )\n          )\n          FROM task_logs tl\n          WHERE tl.task_state_id = ts.id\n          ORDER BY tl.timestamp ASC\n        ),\n        '[]'::json\n      ) AS logs\n    FROM task_states ts\n    WHERE ts.task_id = p_task_id\n    ORDER BY ts.timestamp ASC\n  )\n  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json\n  FROM states_with_logs;\n  \n  -- Handle null states\n  IF states_json IS NULL THEN\n    states_json = '[]'::json;\n  END IF;\n  \n  -- Combine task and states into a single JSON object\n  result = json_build_object(\n    'task', task_json,\n    'states', states_json\n  );\n  \n  RETURN result;\nEND;\n$$ LANGUAGE plpgsql","-- Create a version that ensures row-level security\nCREATE OR REPLACE FUNCTION get_my_task_by_id(\n  p_task_id BIGINT\n) RETURNS JSON AS $$\nDECLARE\n  task_json JSON;\n  states_json JSON;\n  task_record RECORD;\n  task_states RECORD;\n  result JSON;\nBEGIN\n  -- Get the task record with user_id check for security\n  SELECT * INTO task_record FROM tasks WHERE id = p_task_id AND user_id = auth.uid();\n  \n  -- Return null if task not found or not owned by user\n  IF task_record IS NULL THEN\n    RETURN NULL;\n  END IF;\n  \n  -- Convert task to JSON\n  task_json = row_to_json(task_record);\n  \n  -- Get task states with logs as a nested JSON structure\n  WITH states_with_logs AS (\n    SELECT \n      ts.id,\n      ts.task_id,\n      ts.timestamp,\n      ts.status,\n      ts.executor,\n      ts.req,\n      ts.res,\n      COALESCE(\n        (\n          SELECT json_agg(\n            json_build_object(\n              'id', tl.id,\n              'level', tl.level,\n              'message', tl.message,\n              'timestamp', tl.timestamp,\n              'context', tl.context,\n              'stack', tl.stack\n            )\n          )\n          FROM task_logs tl\n          WHERE tl.task_state_id = ts.id\n          ORDER BY tl.timestamp ASC\n        ),\n        '[]'::json\n      ) AS logs\n    FROM task_states ts\n    WHERE ts.task_id = p_task_id\n    ORDER BY ts.timestamp ASC\n  )\n  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json\n  FROM states_with_logs;\n  \n  -- Handle null states\n  IF states_json IS NULL THEN\n    states_json = '[]'::json;\n  END IF;\n  \n  -- Combine task and states into a single JSON object\n  result = json_build_object(\n    'task', task_json,\n    'states', states_json\n  );\n  \n  RETURN result;\nEND;\n$$ LANGUAGE plpgsql","-- Comment on functions\nCOMMENT ON FUNCTION get_task_by_id IS 'Gets a task by ID with all related states and logs. For admin/service use only.'","COMMENT ON FUNCTION get_my_task_by_id IS 'Gets a task by ID with all related states and logs, with row-level security applied. For authenticated users to access their own tasks.'"}	add_get_task_by_id
20250511175300	{"-- Fix the GROUP BY issue in task query functions\nDROP FUNCTION IF EXISTS get_task_by_id","DROP FUNCTION IF EXISTS get_my_task_by_id","-- Create a function to get task by ID with all related states and logs\nCREATE OR REPLACE FUNCTION get_task_by_id(\n  p_task_id BIGINT\n) RETURNS JSON AS $$\nDECLARE\n  task_json JSON;\n  states_json JSON;\n  task_record RECORD;\n  task_states RECORD;\n  result JSON;\nBEGIN\n  -- Get the task record\n  SELECT * INTO task_record FROM tasks WHERE id = p_task_id;\n  \n  -- Return null if task not found\n  IF task_record IS NULL THEN\n    RETURN NULL;\n  END IF;\n  \n  -- Convert task to JSON\n  task_json = row_to_json(task_record);\n  \n  -- Get task states with logs as a nested JSON structure\n  WITH states_with_logs AS (\n    SELECT \n      ts.id,\n      ts.task_id,\n      ts.timestamp,\n      ts.status,\n      ts.executor,\n      ts.req,\n      ts.res,\n      COALESCE(\n        (\n          SELECT json_agg(\n            json_build_object(\n              'id', tl.id,\n              'task_state_id', tl.task_state_id,\n              'level', tl.level,\n              'message', tl.message,\n              'timestamp', tl.timestamp,\n              'context', tl.context,\n              'stack', tl.stack\n            )\n            ORDER BY tl.timestamp ASC\n          )\n          FROM task_logs tl\n          WHERE tl.task_state_id = ts.id\n        ),\n        '[]'::json\n      ) AS logs\n    FROM task_states ts\n    WHERE ts.task_id = p_task_id\n    ORDER BY ts.timestamp ASC\n  )\n  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json\n  FROM states_with_logs;\n  \n  -- Handle null states\n  IF states_json IS NULL THEN\n    states_json = '[]'::json;\n  END IF;\n  \n  -- Combine task and states into a single JSON object\n  result = json_build_object(\n    'task', task_json,\n    'states', states_json\n  );\n  \n  RETURN result;\nEND;\n$$ LANGUAGE plpgsql","-- Create a version that ensures row-level security\nCREATE OR REPLACE FUNCTION get_my_task_by_id(\n  p_task_id BIGINT\n) RETURNS JSON AS $$\nDECLARE\n  task_json JSON;\n  states_json JSON;\n  task_record RECORD;\n  task_states RECORD;\n  result JSON;\nBEGIN\n  -- Get the task record with user_id check for security\n  SELECT * INTO task_record FROM tasks WHERE id = p_task_id AND user_id = auth.uid();\n  \n  -- Return null if task not found or not owned by user\n  IF task_record IS NULL THEN\n    RETURN NULL;\n  END IF;\n  \n  -- Convert task to JSON\n  task_json = row_to_json(task_record);\n  \n  -- Get task states with logs as a nested JSON structure\n  WITH states_with_logs AS (\n    SELECT \n      ts.id,\n      ts.task_id,\n      ts.timestamp,\n      ts.status,\n      ts.executor,\n      ts.req,\n      ts.res,\n      COALESCE(\n        (\n          SELECT json_agg(\n            json_build_object(\n              'id', tl.id,\n              'task_state_id', tl.task_state_id,\n              'level', tl.level,\n              'message', tl.message,\n              'timestamp', tl.timestamp,\n              'context', tl.context,\n              'stack', tl.stack\n            )\n            ORDER BY tl.timestamp ASC\n          )\n          FROM task_logs tl\n          WHERE tl.task_state_id = ts.id\n        ),\n        '[]'::json\n      ) AS logs\n    FROM task_states ts\n    WHERE ts.task_id = p_task_id\n    ORDER BY ts.timestamp ASC\n  )\n  SELECT json_agg(row_to_json(states_with_logs)) INTO states_json\n  FROM states_with_logs;\n  \n  -- Handle null states\n  IF states_json IS NULL THEN\n    states_json = '[]'::json;\n  END IF;\n  \n  -- Combine task and states into a single JSON object\n  result = json_build_object(\n    'task', task_json,\n    'states', states_json\n  );\n  \n  RETURN result;\nEND;\n$$ LANGUAGE plpgsql","-- Comment on functions\nCOMMENT ON FUNCTION get_task_by_id IS 'Gets a task by ID with all related states and logs. For admin/service use only.'","COMMENT ON FUNCTION get_my_task_by_id IS 'Gets a task by ID with all related states and logs, with row-level security applied. For authenticated users to access their own tasks.'"}	fix_get_task_by_id
20250511175400	{"-- Enable Realtime for task logs\n-- Create a publication specifically for task logs\nDROP PUBLICATION IF EXISTS supabase_realtime","CREATE PUBLICATION supabase_realtime FOR TABLE task_logs","-- Set the replication identity to FULL for task_logs to ensure all data is included in change events\nALTER TABLE task_logs REPLICA IDENTITY FULL"}	enable_realtime_for_task_logs
20250511175500	{"-- Enable Realtime for all task-related tables\n-- This migration builds upon 20250511175400_enable_realtime_for_task_logs.sql to include all task tables\n\n-- Update the publication to include all task-related tables\nDROP PUBLICATION IF EXISTS supabase_realtime","CREATE PUBLICATION supabase_realtime FOR TABLE tasks, task_states, task_logs","-- Set replica identity to FULL for tasks and task_states tables to ensure all data is included in change events\n-- (task_logs already set in previous migration)\nALTER TABLE tasks REPLICA IDENTITY FULL","ALTER TABLE task_states REPLICA IDENTITY FULL"}	enable_realtime_for_task_tables
20250511175600	{"-- Migration to update wallet key pair constraint for secp256k1 encryption format\n-- This migration updates the check constraint to support both v1 (RSA) and v2 (secp256k1) formats\n\n-- First, drop the existing constraint\nALTER TABLE wallets DROP CONSTRAINT IF EXISTS wallet_key_pair_encrypted_valid_json","-- Add an updated constraint that supports both v1 and v2 wallet key pair encrypted formats\nALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json\nCHECK (\n  wallet_key_pair_encrypted IS NULL OR (\n    wallet_key_pair_encrypted ? 'version' AND\n    (\n      -- Version 1 (original RSA format)\n      (\n        wallet_key_pair_encrypted->>'version' = '1' AND\n        wallet_key_pair_encrypted ? 'encryptedDataKey' AND\n        wallet_key_pair_encrypted ? 'iv' AND\n        wallet_key_pair_encrypted ? 'encryptedData' AND\n        wallet_key_pair_encrypted ? 'authTag'\n      )\n      OR\n      -- Version 2 (secp256k1 format)\n      (\n        wallet_key_pair_encrypted->>'version' = '2' AND\n        wallet_key_pair_encrypted ? 'publicKey' AND\n        wallet_key_pair_encrypted ? 'iv' AND\n        wallet_key_pair_encrypted ? 'encryptedData' AND\n        wallet_key_pair_encrypted ? 'authTag'\n      )\n    )\n  )\n)","-- Also update the validate_wallet_key_pair_structure function to match\nDROP FUNCTION IF EXISTS validate_wallet_key_pair_structure","CREATE OR REPLACE FUNCTION validate_wallet_key_pair_structure(\n  p_wallet_key_pair JSONB\n) RETURNS BOOLEAN AS $$\nBEGIN\n  RETURN (\n    p_wallet_key_pair ? 'version' AND\n    (\n      -- Version 1 (original RSA format)\n      (\n        p_wallet_key_pair->>'version' = '1' AND\n        p_wallet_key_pair ? 'encryptedDataKey' AND\n        p_wallet_key_pair ? 'iv' AND\n        p_wallet_key_pair ? 'encryptedData' AND\n        p_wallet_key_pair ? 'authTag'\n      )\n      OR\n      -- Version 2 (secp256k1 format)\n      (\n        p_wallet_key_pair->>'version' = '2' AND\n        p_wallet_key_pair ? 'publicKey' AND\n        p_wallet_key_pair ? 'iv' AND\n        p_wallet_key_pair ? 'encryptedData' AND\n        p_wallet_key_pair ? 'authTag'\n      )\n    )\n  );\nEND;\n$$ LANGUAGE plpgsql","-- Update the existing function to handle string or JSONB \nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_wallet_key_pair_encrypted TEXT\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\n  parsed_json JSONB;\nBEGIN\n  -- Try to parse the input as JSON if it's a string\n  BEGIN\n    parsed_json := p_wallet_key_pair_encrypted::JSONB;\n  EXCEPTION WHEN others THEN\n    RAISE EXCEPTION 'Invalid JSON format for wallet_key_pair_encrypted: %', SQLERRM;\n  END;\n  \n  -- Insert wallet with encrypted key pair\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    wallet_key_pair_encrypted\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    parsed_json\n  ) RETURNING id INTO wallet_id;\n  \n  -- Log the wallet creation in the audit log\n  PERFORM add_wallet_audit_log(\n    wallet_id, \n    'wallet_created', \n    jsonb_build_object('address', p_address)\n  );\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Add a comment to explain the update\nCOMMENT ON CONSTRAINT wallet_key_pair_encrypted_valid_json ON wallets IS 'Validates that wallet_key_pair_encrypted has the correct structure for encryption version 1 (RSA) or version 2 (secp256k1)'"}	update_wallet_encryption_constraint
20250511175700	{"-- Migration to add a test user for development and testing purposes\n\n-- This function creates a test user if it doesn't exist already\n-- It will be executed as part of the migration\nCREATE OR REPLACE FUNCTION create_test_user()\nRETURNS VOID AS $$\nDECLARE\n    test_user_id UUID := 'd3fcdc48-f322-4816-9b7c-d65178511313'; -- Use a fixed UUID for consistency\n    test_user_email TEXT := 'test@stardust.com';\n    test_user_password TEXT := 'stardust';\n    test_user_hashed_password TEXT;\nBEGIN\n    -- Check if the test user already exists\n    SELECT id INTO test_user_id FROM auth.users WHERE email = test_user_email;\n    \n    -- If the user doesn't exist, create it\n    IF test_user_id IS NULL THEN\n        -- Set a fixed ID for the test user\n        test_user_id := 'd3fcdc48-f322-4816-9b7c-d65178511313';\n        \n        -- Generate a hashed password (using Supabase's pgcrypto extension)\n        test_user_hashed_password := crypt(test_user_password, gen_salt('bf'));\n        \n        -- Insert the user into auth.users table\n        INSERT INTO auth.users (\n            id,\n            instance_id,\n            email,\n            encrypted_password,\n            email_confirmed_at,\n            created_at,\n            updated_at,\n            aud,\n            role,\n            raw_app_meta_data,\n            raw_user_meta_data,\n            is_super_admin,\n            confirmation_token\n        ) VALUES (\n            test_user_id,\n            '00000000-0000-0000-0000-000000000000',\n            test_user_email,\n            test_user_hashed_password,\n            NOW(),\n            NOW(),\n            NOW(),\n            'authenticated',\n            'authenticated',\n            '{\\"provider\\":\\"email\\",\\"providers\\":[\\"email\\"]}',\n            '{}',\n            FALSE,\n            ''\n        );\n        \n        -- Create a new auth.identities entry for the user\n        -- Make sure to include provider_id which was missing\n        INSERT INTO auth.identities (\n            id,\n            user_id,\n            identity_data,\n            provider,\n            provider_id,\n            last_sign_in_at,\n            created_at,\n            updated_at\n        ) VALUES (\n            gen_random_uuid(),\n            test_user_id,\n            jsonb_build_object('sub', test_user_id, 'email', test_user_email),\n            'email',\n            test_user_email,\n            NOW(),\n            NOW(),\n            NOW()\n        );\n        \n        -- Log that we created the test user\n        RAISE NOTICE 'Created test user with ID: %', test_user_id;\n    ELSE\n        -- Update the password for the existing user\n        UPDATE auth.users\n        SET encrypted_password = crypt(test_user_password, gen_salt('bf')),\n            updated_at = NOW()\n        WHERE id = test_user_id;\n        \n        -- Log that we updated the test user\n        RAISE NOTICE 'Updated password for existing test user with ID: %', test_user_id;\n    END IF;\n    \n    -- Create a default wallet group for the test user if it doesn't exist\n    INSERT INTO public.wallet_groups (\n        name,\n        user_id,\n        created_at,\n        updated_at\n    )\n    SELECT \n        '默认分组',\n        test_user_id,\n        NOW(),\n        NOW()\n    WHERE NOT EXISTS (\n        SELECT 1 FROM public.wallet_groups WHERE user_id = test_user_id AND name = 'Default Group'\n    );\n    \n    -- Refresh Supabase permissions\n    -- This ensures the new user has the correct RLS permissions\n    PERFORM auth.uid();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Execute the function to create the test user\nSELECT create_test_user()","-- Drop the function after it has been executed\nDROP FUNCTION IF EXISTS create_test_user()","-- Add a comment to explain the migration\nCOMMENT ON DATABASE postgres IS 'Migration 20250511175700: Added a test user for development and testing purposes'"}	add_test_user
20250511175800	{"-- Migration to fix NULL values in test user that are causing login issues\n\n-- Update the test user to set empty strings for nullable text columns that should not be NULL\nUPDATE auth.users\nSET \n    confirmation_token = COALESCE(confirmation_token, ''),\n    email_change = COALESCE(email_change, ''),\n    email_change_token_new = COALESCE(email_change_token_new, ''),\n    email_change_token_current = COALESCE(email_change_token_current, ''),\n    recovery_token = COALESCE(recovery_token, ''),\n    phone_change = COALESCE(phone_change, ''),\n    phone_change_token = COALESCE(phone_change_token, ''),\n    reauthentication_token = COALESCE(reauthentication_token, '')\nWHERE id = 'd3fcdc48-f322-4816-9b7c-d65178511313' \nAND email = 'test@stardust.com'","-- Add comment to describe the migration\nCOMMENT ON DATABASE postgres IS 'Migration 20250511175800: Fixed NULL values in test user record causing login issues'"}	fix_test_user_nulls
20250512034911	{"-- Migration to resolve ambiguity between insert_wallet_with_encrypted_key_pair functions\n-- This migration drops the TEXT parameter version to eliminate \\"could not choose the best candidate function\\" errors\n\n-- Drop the TEXT parameter version of the function\nDROP FUNCTION IF EXISTS insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, TEXT)","-- Ensure we have the JSONB version of the function\nCREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(\n  p_address TEXT,\n  p_name TEXT,\n  p_wallet_group_id UUID,\n  p_wallet_key_pair_encrypted JSONB\n) RETURNS UUID AS $$\nDECLARE\n  wallet_id UUID;\nBEGIN\n  -- Insert wallet with encrypted key pair\n  INSERT INTO wallets (\n    address,\n    name,\n    wallet_group_id,\n    user_id,\n    wallet_key_pair_encrypted\n  ) VALUES (\n    p_address,\n    p_name,\n    p_wallet_group_id,\n    auth.uid(),\n    p_wallet_key_pair_encrypted\n  ) RETURNING id INTO wallet_id;\n  \n  -- Log the wallet creation in the audit log\n  PERFORM add_wallet_audit_log(\n    wallet_id, \n    'wallet_created', \n    jsonb_build_object('address', p_address)\n  );\n  \n  RETURN wallet_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Add a comment explaining the function\nCOMMENT ON FUNCTION insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, JSONB) IS 'Securely adds a wallet with encrypted credentials using JSONB format. The TEXT parameter version was removed to eliminate ambiguity.'","-- Update the database.types.ts TypeScript definition by running:\n-- bun supabase gen types typescript --project-id \\"your-project-id\\" --schema public > packages/app/src/lib/database.types.ts"}	drop_text_wallet_function
20250515082453	\N	postgres
20250516000000	{"-- Add 'single-pump-swap' to the task_type enum\nALTER TYPE task_type ADD VALUE 'single-pump-swap'","COMMENT ON TYPE task_type IS 'Task types supported by the system. Updated to include single-pump-swap for individual pump.fun swap operations.'"}	add_single_pump_swap_task_type
20250520000000	{"-- Migration to add new task types: batch-transfer and pump-amm-swap\n\n-- Add new task types to the enum\nALTER TYPE task_type ADD VALUE 'batch-transfer'","ALTER TYPE task_type ADD VALUE 'pump-amm-swap'","-- Add comment to explain the new task types\nCOMMENT ON TYPE task_type IS 'Task types for the market maker system. Updated to include batch-transfer (批量转账) and pump-amm-swap (AMM交换) task types.'","-- Update comments on the tasks table to reflect new task types\nCOMMENT ON TABLE tasks IS 'Tasks table updated to support batch-transfer and pump-amm-swap operations'","-- Create function to validate batch-transfer task metadata\nCREATE OR REPLACE FUNCTION validate_batch_transfer_metadata(\n  p_metadata JSONB\n) RETURNS BOOLEAN AS $$\nBEGIN\n  RETURN (\n    p_metadata ? 'rpc_endpoint' AND\n    (p_metadata ? 'mode') AND\n    (p_metadata->>'mode' IN ('distribute', 'collect'))\n  );\nEND;\n$$ LANGUAGE plpgsql","-- Create function to validate pump-amm-swap task metadata\nCREATE OR REPLACE FUNCTION validate_pump_amm_swap_metadata(\n  p_metadata JSONB\n) RETURNS BOOLEAN AS $$\nBEGIN\n  RETURN (\n    p_metadata ? 'rpc_endpoint'\n  );\nEND;\n$$ LANGUAGE plpgsql","-- Add comments explaining the new task types\nCOMMENT ON FUNCTION validate_batch_transfer_metadata IS 'Validates metadata for batch-transfer tasks. Mode can be \\"distribute\\" (分发) or \\"collect\\" (收集).'","COMMENT ON FUNCTION validate_pump_amm_swap_metadata IS 'Validates metadata for pump-amm-swap tasks using PumpAmmSdk.'","-- Log the migration completion\nDO $$\nBEGIN\n  RAISE NOTICE 'Migration completed: Added batch-transfer and pump-amm-swap task types';\nEND\n$$"}	add_new_task_types
20250527092320	\N	postgres
20250527092411	\N	postgres
20250603094426	\N	postgres
20250603094654	\N	postgres
20250603094723	\N	postgres
20250603095244	\N	postgres
20250603095422	\N	postgres
20250603095637	\N	postgres
20250603100017	\N	postgres
20250603100113	\N	postgres
20250603100328	\N	postgres
20250610041104	{"-- Restore missing add_task_state_with_logs function\n-- This function was accidentally removed in 20250428000000_recreate_task_system.sql\n\nCREATE OR REPLACE FUNCTION add_task_state_with_logs(\n  p_task_id BIGINT,\n  p_status task_status,\n  p_executor TEXT,\n  p_req JSONB,\n  p_res JSONB,\n  p_logs JSONB[]\n) RETURNS BIGINT AS $$\nDECLARE\n  state_id BIGINT;\nBEGIN\n  -- Insert the task state\n  INSERT INTO task_states (task_id, status, executor, req, res)\n  VALUES (p_task_id, p_status, p_executor, p_req, p_res)\n  RETURNING id INTO state_id;\n  \n  -- Insert logs if provided\n  IF p_logs IS NOT NULL AND array_length(p_logs, 1) > 0 THEN\n    FOR i IN 1..array_length(p_logs, 1) LOOP\n      INSERT INTO task_logs (\n        task_state_id,\n        level,\n        message,\n        timestamp,\n        context,\n        stack\n      )\n      VALUES (\n        state_id,\n        (p_logs[i]->>'level')::log_level,\n        p_logs[i]->>'message',\n        COALESCE((p_logs[i]->>'timestamp')::BIGINT, (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT),\n        p_logs[i]->'context',\n        p_logs[i]->>'stack'\n      );\n    END LOOP;\n  END IF;\n  \n  -- Update the task status\n  UPDATE tasks SET status = p_status WHERE id = p_task_id;\n  \n  RETURN state_id;\nEND;\n$$ LANGUAGE plpgsql","-- Grant execute permissions\nGRANT EXECUTE ON FUNCTION add_task_state_with_logs(BIGINT, task_status, TEXT, JSONB, JSONB, JSONB[]) TO authenticated","GRANT EXECUTE ON FUNCTION add_task_state_with_logs(BIGINT, task_status, TEXT, JSONB, JSONB, JSONB[]) TO service_role","COMMENT ON FUNCTION add_task_state_with_logs IS 'Adds a task state with associated logs and updates the task status'"}	restore_add_task_state_with_logs
20250610041252	\N	postgres
20250610042123	{"-- Fix ambiguous column reference in retry_task function\n-- The max_retries variable name conflicts with the table column name\n\nCREATE OR REPLACE FUNCTION retry_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Retried by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\n  current_error_count INTEGER;\n  task_max_retries INTEGER;  -- Renamed to avoid ambiguity\n  task_user_id UUID;\nBEGIN\n  -- Get current task information\n  SELECT status, error_count, max_retries, user_id \n  INTO current_status, current_error_count, task_max_retries, task_user_id\n  FROM tasks WHERE id = p_task_id;\n  \n  -- Check if task exists\n  IF NOT FOUND THEN\n    RAISE EXCEPTION 'Task % not found', p_task_id;\n  END IF;\n  \n  -- Check user authorization\n  IF task_user_id != auth.uid() THEN\n    RAISE EXCEPTION 'Unauthorized to retry this task';\n  END IF;\n  \n  -- Only allow retrying failed, cancelled, or errored tasks\n  IF current_status NOT IN ('ERRORED', 'CANCELLED', 'STOPPED') THEN\n    RAISE EXCEPTION 'Cannot retry task with status %', current_status;\n  END IF;\n  \n  -- Check retry limits (if max_retries is set)\n  IF task_max_retries IS NOT NULL AND current_error_count >= task_max_retries THEN\n    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, task_max_retries;\n  END IF;\n  \n  -- Reset task status and increment error count for tracking\n  UPDATE tasks \n  SET \n    status = 'QUEUED',\n    progress = 0,\n    result = NULL,\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change to indicate retry\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'QUEUED',\n    NULL,\n    NULL,\n    json_build_object(\n      'reason', p_reason,\n      'retry_attempt', current_error_count + 1,\n      'max_retries', task_max_retries\n    ),\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || \n                   CASE WHEN task_max_retries IS NOT NULL THEN '/' || task_max_retries::TEXT ELSE '' END || ')',\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object(\n          'reason', p_reason, \n          'previous_status', current_status,\n          'retry_attempt', current_error_count + 1,\n          'max_retries', task_max_retries\n        )\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION retry_task IS 'Retries a failed task by resetting its status to QUEUED. Fixed ambiguous column reference issue.'"}	fix_retry_task_ambiguous_column
20250610042243	\N	postgres
20250610042410	{"-- Fix type casting issues in retry_task function when calling add_task_state_with_logs\n-- Explicitly cast parameters to the correct types\n\nCREATE OR REPLACE FUNCTION retry_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Retried by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\n  current_error_count INTEGER;\n  task_max_retries INTEGER;  -- Renamed to avoid ambiguity\n  task_user_id UUID;\nBEGIN\n  -- Get current task information\n  SELECT status, error_count, max_retries, user_id \n  INTO current_status, current_error_count, task_max_retries, task_user_id\n  FROM tasks WHERE id = p_task_id;\n  \n  -- Check if task exists\n  IF NOT FOUND THEN\n    RAISE EXCEPTION 'Task % not found', p_task_id;\n  END IF;\n  \n  -- Check user authorization\n  IF task_user_id != auth.uid() THEN\n    RAISE EXCEPTION 'Unauthorized to retry this task';\n  END IF;\n  \n  -- Only allow retrying failed, cancelled, or errored tasks\n  IF current_status NOT IN ('ERRORED', 'CANCELLED', 'STOPPED') THEN\n    RAISE EXCEPTION 'Cannot retry task with status %', current_status;\n  END IF;\n  \n  -- Check retry limits (if max_retries is set)\n  IF task_max_retries IS NOT NULL AND current_error_count >= task_max_retries THEN\n    RAISE EXCEPTION 'Task has exceeded maximum retry count (% >= %)', current_error_count, task_max_retries;\n  END IF;\n  \n  -- Reset task status and increment error count for tracking\n  UPDATE tasks \n  SET \n    status = 'QUEUED',\n    progress = 0,\n    result = NULL,\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change to indicate retry\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'QUEUED'::task_status,    -- Explicitly cast to task_status\n    NULL::TEXT,               -- Explicitly cast to TEXT\n    NULL::JSONB,              -- Explicitly cast to JSONB\n    json_build_object(\n      'reason', p_reason,\n      'retry_attempt', current_error_count + 1,\n      'max_retries', task_max_retries\n    )::JSONB,                 -- Explicitly cast to JSONB\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task retried: ' || p_reason || ' (attempt ' || (current_error_count + 1)::TEXT || \n                   CASE WHEN task_max_retries IS NOT NULL THEN '/' || task_max_retries::TEXT ELSE '' END || ')',\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object(\n          'reason', p_reason, \n          'previous_status', current_status,\n          'retry_attempt', current_error_count + 1,\n          'max_retries', task_max_retries\n        )\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION retry_task IS 'Retries a failed task by resetting its status to QUEUED. Fixed ambiguous column reference and type casting issues.'"}	fix_retry_task_type_casting
20250610042504	{"-- Fix type casting issues in pause_task and resume_task functions when calling add_task_state_with_logs\n-- Explicitly cast parameters to the correct types\n\n-- Fix pause_task function\nCREATE OR REPLACE FUNCTION pause_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Paused by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\n  runner_id TEXT;\nBEGIN\n  -- Get current task status\n  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;\n  \n  -- Only allow pausing tasks that are in progress or retrying\n  IF current_status NOT IN ('IN_PROGRESS', 'RETRYING', 'QUEUED') THEN\n    RAISE EXCEPTION 'Cannot pause task with status %', current_status;\n  END IF;\n  \n  -- Get the current runner ID if task is assigned\n  SELECT tr.id INTO runner_id\n  FROM task_runners tr\n  WHERE tr.task_id = p_task_id;\n  \n  -- Update the task status to paused\n  UPDATE tasks \n  SET \n    status = 'PAUSED',\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'PAUSED'::task_status,\n    runner_id,\n    NULL::JSONB,\n    json_build_object('reason', p_reason)::JSONB,\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task paused: ' || p_reason,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('reason', p_reason, 'previous_status', current_status)\n      )\n    ]::JSONB[]\n  );\n  \n  -- Unassign from runner to prevent it from being picked up\n  IF runner_id IS NOT NULL THEN\n    UPDATE task_runners SET task_id = NULL WHERE id = runner_id;\n  END IF;\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","-- Fix resume_task function\nCREATE OR REPLACE FUNCTION resume_task(\n  p_task_id BIGINT,\n  p_reason TEXT DEFAULT 'Resumed by user'\n) RETURNS BOOLEAN AS $$\nDECLARE\n  current_status task_status;\nBEGIN\n  -- Get current task status\n  SELECT status INTO current_status FROM tasks WHERE id = p_task_id;\n  \n  -- Only allow resuming paused tasks\n  IF current_status != 'PAUSED' THEN\n    RAISE EXCEPTION 'Cannot resume task with status %', current_status;\n  END IF;\n  \n  -- Update the task status back to queued so it can be picked up by runners\n  UPDATE tasks \n  SET \n    status = 'QUEUED',\n    updated_time = (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT\n  WHERE id = p_task_id;\n  \n  -- Add state change\n  PERFORM add_task_state_with_logs(\n    p_task_id,\n    'QUEUED'::task_status,\n    NULL::TEXT,\n    NULL::JSONB,\n    json_build_object('reason', p_reason)::JSONB,\n    ARRAY[\n      json_build_object(\n        'level', 'info',\n        'message', 'Task resumed: ' || p_reason,\n        'timestamp', (EXTRACT(EPOCH FROM NOW()) * 1000)::BIGINT,\n        'context', json_build_object('reason', p_reason, 'previous_status', current_status)\n      )\n    ]::JSONB[]\n  );\n  \n  RETURN TRUE;\nEND;\n$$ LANGUAGE plpgsql","COMMENT ON FUNCTION pause_task IS 'Pauses an active task. Fixed type casting issues.'","COMMENT ON FUNCTION resume_task IS 'Resumes a paused task. Fixed type casting issues.'"}	fix_pause_resume_task_type_casting
20250610042607	\N	postgres
20250611035254	\N	postgres
20250619065932	\N	postgres
20250620033407	\N	postgres
20250623063623	\N	postgres
20250623071924	\N	postgres
20250623074420	\N	postgres
20250624120616	\N	postgres
20250624120626	\N	postgres
20250624120650	\N	postgres
20250624120823	\N	postgres
20250701034954	\N	postgres
20250701055026	\N	postgres
20250701055509	\N	postgres
20250701064623	\N	postgres
20250701072416	\N	postgres
20250701075339	\N	postgres
20250701143022	\N	postgres
20250701151000	{"-- Create atomic task assignment function to prevent concurrent conflicts\nCREATE OR REPLACE FUNCTION assign_tasks_to_runners(\n    p_max_concurrent INT,\n    p_limit INT DEFAULT 10\n)\nRETURNS TABLE (\n    task_id BIGINT,\n    task_type task_type,\n    task_status task_status\n) AS $$\nDECLARE\n    v_current_running INT;\n    v_available_slots INT;\nBEGIN\n    -- Lock the tasks table to prevent concurrent modifications\n    LOCK TABLE tasks IN SHARE UPDATE EXCLUSIVE MODE;\n    \n    -- Count currently running tasks (IN_PROGRESS status)\n    SELECT COUNT(*) INTO v_current_running\n    FROM tasks\n    WHERE status = 'IN_PROGRESS';\n    \n    -- Calculate available slots\n    v_available_slots := GREATEST(0, p_max_concurrent - v_current_running);\n    \n    -- If no slots available, return empty\n    IF v_available_slots = 0 THEN\n        RETURN;\n    END IF;\n    \n    -- Limit the number of tasks to assign\n    v_available_slots := LEAST(v_available_slots, p_limit);\n    \n    -- Update tasks atomically and return the assigned ones\n    RETURN QUERY\n    WITH assignable_tasks AS (\n        SELECT t.id\n        FROM tasks t\n        WHERE t.status IN ('SUBMITTED', 'QUEUED', 'RETRYING')\n        ORDER BY \n            -- Priority order: RETRYING > SUBMITTED > QUEUED\n            CASE t.status \n                WHEN 'RETRYING' THEN 1\n                WHEN 'SUBMITTED' THEN 2\n                WHEN 'QUEUED' THEN 3\n            END,\n            -- Within same status, order by priority (lower number = higher priority)\n            t.priority ASC,\n            -- Finally by creation time\n            t.created_time ASC\n        LIMIT v_available_slots\n        FOR UPDATE SKIP LOCKED  -- Skip rows locked by other transactions\n    ),\n    updated_tasks AS (\n        UPDATE tasks\n        SET status = 'IN_PROGRESS',\n            updated_time = EXTRACT(epoch FROM NOW()) * 1000\n        FROM assignable_tasks\n        WHERE tasks.id = assignable_tasks.id\n        RETURNING tasks.id, tasks.type, tasks.status\n    )\n    SELECT * FROM updated_tasks;\nEND;\n$$ LANGUAGE plpgsql","-- Create function to atomically count running tasks\nCREATE OR REPLACE FUNCTION count_running_tasks()\nRETURNS INT AS $$\nDECLARE\n    v_count INT;\nBEGIN\n    SELECT COUNT(*) INTO v_count\n    FROM tasks\n    WHERE status = 'IN_PROGRESS';\n    \n    RETURN v_count;\nEND;\n$$ LANGUAGE plpgsql STABLE","-- Create function to safely update task status with concurrency check\nCREATE OR REPLACE FUNCTION safe_update_task_status(\n    p_task_id BIGINT,\n    p_new_status task_status,\n    p_expected_status task_status DEFAULT NULL\n)\nRETURNS BOOLEAN AS $$\nDECLARE\n    v_row_count INT;\nBEGIN\n    IF p_expected_status IS NOT NULL THEN\n        -- Update only if current status matches expected\n        UPDATE tasks\n        SET status = p_new_status,\n            updated_time = EXTRACT(epoch FROM NOW()) * 1000\n        WHERE id = p_task_id \n        AND status = p_expected_status;\n    ELSE\n        -- Update regardless of current status\n        UPDATE tasks\n        SET status = p_new_status,\n            updated_time = EXTRACT(epoch FROM NOW()) * 1000\n        WHERE id = p_task_id;\n    END IF;\n    \n    GET DIAGNOSTICS v_row_count = ROW_COUNT;\n    RETURN v_row_count > 0;\nEND;\n$$ LANGUAGE plpgsql","-- Add index to improve concurrent task queries\nCREATE INDEX IF NOT EXISTS idx_tasks_status_priority_created \nON tasks(status, priority, created_time) \nWHERE status IN ('SUBMITTED', 'QUEUED', 'RETRYING', 'IN_PROGRESS')","-- Comment on functions\nCOMMENT ON FUNCTION assign_tasks_to_runners IS 'Atomically assigns available tasks to runners, preventing concurrent conflicts'","COMMENT ON FUNCTION count_running_tasks IS 'Returns the count of currently running tasks'","COMMENT ON FUNCTION safe_update_task_status IS 'Safely updates task status with optional expected status check'"}	atomic_task_assignment
20250701153602	\N	postgres
20250702024117	\N	postgres
20250702025528	\N	postgres
20250702035136	\N	postgres
20250702040431	\N	postgres
20250702042248	\N	postgres
20250702055755	\N	postgres
20250702060849	\N	postgres
20250702061126	\N	postgres
20250702062401	\N	postgres
20250702073210	\N	postgres
20250702074025	\N	postgres
20250702075439	\N	postgres
20250702080055	\N	postgres
20250702082258	\N	postgres
20250702084154	\N	postgres
20250702091732	\N	postgres
20250702092842	\N	postgres
20250702093332	\N	postgres
20250702094248	\N	postgres
20250702100449	\N	postgres
20250702101720	\N	postgres
20250702101810	\N	postgres
20250702102659	\N	postgres
20250702104439	\N	postgres
20250702112022	{"-- Create tokens table for pre-initialized token storage\n-- This table stores tokens that have been initialized (metadata created) \n-- but not yet deployed to the blockchain\n\nDO $$ BEGIN\n  CREATE TYPE token_status AS ENUM (\n    'initialized',    -- Token metadata created, mint keypair generated\n    'deployed',       -- Token deployed to blockchain\n    'archived'        -- Token archived/removed\n  );\nEXCEPTION\n  WHEN duplicate_object THEN null;\nEND $$","DO $$ BEGIN\n  CREATE TABLE tokens (\n    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),\n    created_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,\n    updated_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,\n    \n    -- Basic token information\n    name TEXT NOT NULL,\n    symbol TEXT NOT NULL,\n    description TEXT NOT NULL DEFAULT '',\n    \n    -- Metadata and image\n    metadata_uri TEXT, -- IPFS URI after metadata upload\n    image_base64 TEXT, -- Base64 encoded image data\n    \n    -- Social links (optional)\n    twitter TEXT DEFAULT '',\n    telegram TEXT DEFAULT '',\n    website TEXT DEFAULT '',\n    \n    -- Blockchain data\n    mint_public_key TEXT, -- Public key of the mint keypair\n    mint_private_key_encrypted BYTEA, -- Encrypted private key of mint keypair\n    \n    -- Status and ownership\n    status token_status NOT NULL DEFAULT 'initialized',\n    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,\n    \n    -- Deployment information (filled when deployed)\n    deployed_at BIGINT, -- Timestamp when deployed to blockchain\n    deployed_tx_id TEXT, -- Transaction ID of deployment\n    bonding_curve_address TEXT, -- PDA address of bonding curve\n    \n    -- Usage tracking\n    used_in_tasks INTEGER DEFAULT 0, -- Count of tasks that used this token\n    last_used_at BIGINT -- Last time this token was used\n  );\nEXCEPTION\n  WHEN duplicate_table THEN null;\nEND $$","-- Create indexes for performance\nCREATE INDEX IF NOT EXISTS idx_tokens_user_id ON tokens(user_id)","CREATE INDEX IF NOT EXISTS idx_tokens_status ON tokens(status)","CREATE INDEX IF NOT EXISTS idx_tokens_created_time ON tokens(created_time)","CREATE INDEX IF NOT EXISTS idx_tokens_mint_public_key ON tokens(mint_public_key)","-- Create function to update updated_time automatically\nCREATE OR REPLACE FUNCTION update_token_updated_time()\nRETURNS TRIGGER AS $$\nBEGIN\n  NEW.updated_time = (EXTRACT(epoch FROM now()) * 1000)::bigint;\n  RETURN NEW;\nEND;\n$$ LANGUAGE plpgsql","-- Create trigger to automatically update updated_time\nDO $$ BEGIN\n  CREATE TRIGGER trigger_update_token_updated_time\n    BEFORE UPDATE ON tokens\n    FOR EACH ROW\n    EXECUTE FUNCTION update_token_updated_time();\nEXCEPTION\n  WHEN duplicate_object THEN null;\nEND $$","-- Enable Row Level Security\nALTER TABLE tokens ENABLE ROW LEVEL SECURITY","-- Create RLS policies\nDO $$ BEGIN\n  CREATE POLICY \\"tokens_user_policy\\"\n    ON tokens\n    USING (user_id = auth.uid());\nEXCEPTION\n  WHEN duplicate_object THEN null;\nEND $$","-- Enable realtime for tokens table\nDO $$ BEGIN\n  ALTER PUBLICATION supabase_realtime ADD TABLE tokens;\nEXCEPTION\n  WHEN duplicate_object THEN null;\nEND $$","-- Add comment to document the table purpose\nCOMMENT ON TABLE tokens IS 'Stores pre-initialized tokens with metadata and mint keypairs before blockchain deployment'","COMMENT ON COLUMN tokens.mint_private_key_encrypted IS 'Encrypted private key using the same encryption as wallets table'","COMMENT ON COLUMN tokens.metadata_uri IS 'IPFS URI pointing to uploaded token metadata JSON'","COMMENT ON COLUMN tokens.used_in_tasks IS 'Counter tracking how many tasks have used this token'"}	create_tokens_table
20250702113000	{"-- Create network settings table for global network configuration\nCREATE TYPE network_type AS ENUM ('mainnet', 'devnet', 'testnet', 'custom')","CREATE TABLE network_settings (\n    id BIGSERIAL PRIMARY KEY,\n    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,\n    is_global BOOLEAN NOT NULL DEFAULT false,\n    active_network network_type NOT NULL DEFAULT 'devnet',\n    \n    -- RPC endpoint configurations\n    mainnet_rpc_url TEXT,\n    devnet_rpc_url TEXT,\n    testnet_rpc_url TEXT,\n    custom_rpc_url TEXT,\n    custom_network_name TEXT,\n    \n    -- Additional network settings\n    enable_jito_acceleration BOOLEAN NOT NULL DEFAULT true,\n    enable_bloxroute_acceleration BOOLEAN NOT NULL DEFAULT true,\n    priority_fee_multiplier DECIMAL(5,2) NOT NULL DEFAULT 1.0,\n    max_priority_fee_lamports BIGINT NOT NULL DEFAULT 1000000,\n    \n    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),\n    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()\n)","-- Create unique constraint for global settings (only one global setting allowed)\nCREATE UNIQUE INDEX unique_global_network_settings ON network_settings (is_global) WHERE is_global = true","-- Create unique constraint for user settings (one setting per user)\nCREATE UNIQUE INDEX unique_user_network_settings ON network_settings (user_id) WHERE user_id IS NOT NULL","-- Enable RLS\nALTER TABLE network_settings ENABLE ROW LEVEL SECURITY","-- RLS Policies\nCREATE POLICY \\"Users can view their own network settings\\"\n    ON network_settings FOR SELECT\n    USING (\n        user_id = auth.uid() OR \n        (is_global = true AND user_id IS NULL)\n    )","CREATE POLICY \\"Users can insert their own network settings\\"\n    ON network_settings FOR INSERT\n    WITH CHECK (\n        user_id = auth.uid() AND \n        is_global = false\n    )","CREATE POLICY \\"Users can update their own network settings\\"\n    ON network_settings FOR UPDATE\n    USING (user_id = auth.uid())\n    WITH CHECK (user_id = auth.uid())","CREATE POLICY \\"Users can delete their own network settings\\"\n    ON network_settings FOR DELETE\n    USING (user_id = auth.uid())","-- Only allow admins to manage global settings (this would need admin role setup)\nCREATE POLICY \\"Admin can manage global network settings\\"\n    ON network_settings FOR ALL\n    USING (\n        is_global = true AND \n        user_id IS NULL AND\n        auth.jwt() ->> 'role' = 'admin'\n    )\n    WITH CHECK (\n        is_global = true AND \n        user_id IS NULL AND\n        auth.jwt() ->> 'role' = 'admin'\n    )","-- Create function to get effective network settings for a user\nCREATE OR REPLACE FUNCTION get_effective_network_settings(p_user_id UUID DEFAULT auth.uid())\nRETURNS TABLE (\n    id BIGINT,\n    active_network network_type,\n    mainnet_rpc_url TEXT,\n    devnet_rpc_url TEXT,\n    testnet_rpc_url TEXT,\n    custom_rpc_url TEXT,\n    custom_network_name TEXT,\n    enable_jito_acceleration BOOLEAN,\n    enable_bloxroute_acceleration BOOLEAN,\n    priority_fee_multiplier DECIMAL(5,2),\n    max_priority_fee_lamports BIGINT,\n    is_from_global BOOLEAN\n) AS $$\nBEGIN\n    -- First try to get user-specific settings\n    RETURN QUERY\n    SELECT \n        ns.id,\n        ns.active_network,\n        ns.mainnet_rpc_url,\n        ns.devnet_rpc_url,\n        ns.testnet_rpc_url,\n        ns.custom_rpc_url,\n        ns.custom_network_name,\n        ns.enable_jito_acceleration,\n        ns.enable_bloxroute_acceleration,\n        ns.priority_fee_multiplier,\n        ns.max_priority_fee_lamports,\n        false as is_from_global\n    FROM network_settings ns\n    WHERE ns.user_id = p_user_id;\n    \n    -- If no user settings found, get global settings\n    IF NOT FOUND THEN\n        RETURN QUERY\n        SELECT \n            ns.id,\n            ns.active_network,\n            ns.mainnet_rpc_url,\n            ns.devnet_rpc_url,\n            ns.testnet_rpc_url,\n            ns.custom_rpc_url,\n            ns.custom_network_name,\n            ns.enable_jito_acceleration,\n            ns.enable_bloxroute_acceleration,\n            ns.priority_fee_multiplier,\n            ns.max_priority_fee_lamports,\n            true as is_from_global\n        FROM network_settings ns\n        WHERE ns.is_global = true AND ns.user_id IS NULL;\n    END IF;\n    \n    -- If still no settings found, return default values\n    IF NOT FOUND THEN\n        RETURN QUERY\n        SELECT \n            NULL::BIGINT as id,\n            'devnet'::network_type as active_network,\n            NULL::TEXT as mainnet_rpc_url,\n            NULL::TEXT as devnet_rpc_url,\n            NULL::TEXT as testnet_rpc_url,\n            NULL::TEXT as custom_rpc_url,\n            NULL::TEXT as custom_network_name,\n            true as enable_jito_acceleration,\n            true as enable_bloxroute_acceleration,\n            1.0::DECIMAL(5,2) as priority_fee_multiplier,\n            1000000::BIGINT as max_priority_fee_lamports,\n            true as is_from_global;\n    END IF;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create function to get current RPC URL based on active network\nCREATE OR REPLACE FUNCTION get_current_rpc_url(p_user_id UUID DEFAULT auth.uid())\nRETURNS TEXT AS $$\nDECLARE\n    settings RECORD;\n    result_url TEXT;\nBEGIN\n    -- Get effective network settings\n    SELECT * INTO settings FROM get_effective_network_settings(p_user_id) LIMIT 1;\n    \n    -- Return RPC URL based on active network\n    CASE settings.active_network\n        WHEN 'mainnet' THEN\n            result_url := COALESCE(settings.mainnet_rpc_url, 'https://api.mainnet-beta.solana.com');\n        WHEN 'devnet' THEN\n            result_url := COALESCE(settings.devnet_rpc_url, 'https://api.devnet.solana.com');\n        WHEN 'testnet' THEN\n            result_url := COALESCE(settings.testnet_rpc_url, 'https://api.testnet.solana.com');\n        WHEN 'custom' THEN\n            result_url := settings.custom_rpc_url;\n        ELSE\n            result_url := 'https://api.devnet.solana.com';\n    END CASE;\n    \n    RETURN result_url;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Create function to update network settings\nCREATE OR REPLACE FUNCTION upsert_network_settings(\n    p_active_network network_type,\n    p_mainnet_rpc_url TEXT DEFAULT NULL,\n    p_devnet_rpc_url TEXT DEFAULT NULL,\n    p_testnet_rpc_url TEXT DEFAULT NULL,\n    p_custom_rpc_url TEXT DEFAULT NULL,\n    p_custom_network_name TEXT DEFAULT NULL,\n    p_enable_jito_acceleration BOOLEAN DEFAULT true,\n    p_enable_bloxroute_acceleration BOOLEAN DEFAULT true,\n    p_priority_fee_multiplier DECIMAL(5,2) DEFAULT 1.0,\n    p_max_priority_fee_lamports BIGINT DEFAULT 1000000,\n    p_user_id UUID DEFAULT auth.uid()\n) RETURNS BIGINT AS $$\nDECLARE\n    result_id BIGINT;\nBEGIN\n    INSERT INTO network_settings (\n        user_id,\n        is_global,\n        active_network,\n        mainnet_rpc_url,\n        devnet_rpc_url,\n        testnet_rpc_url,\n        custom_rpc_url,\n        custom_network_name,\n        enable_jito_acceleration,\n        enable_bloxroute_acceleration,\n        priority_fee_multiplier,\n        max_priority_fee_lamports,\n        updated_at\n    ) VALUES (\n        p_user_id,\n        false,\n        p_active_network,\n        p_mainnet_rpc_url,\n        p_devnet_rpc_url,\n        p_testnet_rpc_url,\n        p_custom_rpc_url,\n        p_custom_network_name,\n        p_enable_jito_acceleration,\n        p_enable_bloxroute_acceleration,\n        p_priority_fee_multiplier,\n        p_max_priority_fee_lamports,\n        NOW()\n    )\n    ON CONFLICT (user_id) WHERE user_id IS NOT NULL\n    DO UPDATE SET\n        active_network = p_active_network,\n        mainnet_rpc_url = COALESCE(p_mainnet_rpc_url, network_settings.mainnet_rpc_url),\n        devnet_rpc_url = COALESCE(p_devnet_rpc_url, network_settings.devnet_rpc_url),\n        testnet_rpc_url = COALESCE(p_testnet_rpc_url, network_settings.testnet_rpc_url),\n        custom_rpc_url = COALESCE(p_custom_rpc_url, network_settings.custom_rpc_url),\n        custom_network_name = COALESCE(p_custom_network_name, network_settings.custom_network_name),\n        enable_jito_acceleration = p_enable_jito_acceleration,\n        enable_bloxroute_acceleration = p_enable_bloxroute_acceleration,\n        priority_fee_multiplier = p_priority_fee_multiplier,\n        max_priority_fee_lamports = p_max_priority_fee_lamports,\n        updated_at = NOW()\n    RETURNING id INTO result_id;\n    \n    RETURN result_id;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Insert default global settings\nINSERT INTO network_settings (\n    user_id,\n    is_global,\n    active_network,\n    mainnet_rpc_url,\n    devnet_rpc_url,\n    testnet_rpc_url,\n    enable_jito_acceleration,\n    enable_bloxroute_acceleration,\n    priority_fee_multiplier,\n    max_priority_fee_lamports\n) VALUES (\n    NULL,\n    true,\n    'devnet',\n    'https://api.mainnet-beta.solana.com',\n    'https://api.devnet.solana.com', \n    'https://api.testnet.solana.com',\n    true,\n    true,\n    1.0,\n    1000000\n) ON CONFLICT DO NOTHING","-- Enable realtime for network_settings table\nALTER PUBLICATION supabase_realtime ADD TABLE network_settings"}	create_network_settings_table
20250703000000	{"-- Drop existing objects if they exist (in correct order)\nDROP FUNCTION IF EXISTS cleanup_old_wallet_balances(INTEGER)","DROP FUNCTION IF EXISTS get_wallet_balance_last_updated(UUID, TEXT)","DROP FUNCTION IF EXISTS batch_upsert_wallet_balances(JSONB)","DROP FUNCTION IF EXISTS get_wallet_balances_by_network(TEXT, UUID[])","DROP FUNCTION IF EXISTS upsert_wallet_balance(UUID, TEXT, DECIMAL, JSONB)","-- Only drop policy and indexes if table exists\nDO $$ \nBEGIN\n    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'wallet_balances') THEN\n        DROP POLICY IF EXISTS \\"Users can only access their own wallet balances\\" ON wallet_balances;\n        DROP INDEX IF EXISTS idx_wallet_balances_last_updated;\n        DROP INDEX IF EXISTS idx_wallet_balances_wallet_network;\n    END IF;\nEND $$","DROP TABLE IF EXISTS wallet_balances","-- Create wallet balances table for network-specific balance storage\nCREATE TABLE wallet_balances (\n    id SERIAL PRIMARY KEY,\n    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,\n    network TEXT NOT NULL CHECK (network IN ('mainnet', 'devnet')),\n    sol_balance DECIMAL(20,9) DEFAULT 0,\n    token_balances JSONB DEFAULT '{}',\n    last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),\n    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),\n    \n    -- Ensure unique wallet-network combination\n    UNIQUE(wallet_id, network)\n)","-- Create index for faster lookups\nCREATE INDEX idx_wallet_balances_wallet_network ON wallet_balances(wallet_id, network)","CREATE INDEX idx_wallet_balances_last_updated ON wallet_balances(last_updated)","-- Enable RLS\nALTER TABLE wallet_balances ENABLE ROW LEVEL SECURITY","-- Create RLS policies\nCREATE POLICY \\"Users can only access their own wallet balances\\"\nON wallet_balances FOR ALL\nUSING (\n    wallet_id IN (\n        SELECT id FROM wallets WHERE user_id = auth.uid()\n    )\n)","-- Function to upsert wallet balance\nCREATE OR REPLACE FUNCTION upsert_wallet_balance(\n    p_wallet_id UUID,\n    p_network TEXT,\n    p_sol_balance DECIMAL,\n    p_token_balances JSONB DEFAULT '{}'\n) RETURNS void AS $$\nBEGIN\n    INSERT INTO wallet_balances (wallet_id, network, sol_balance, token_balances, last_updated)\n    VALUES (p_wallet_id, p_network, p_sol_balance, p_token_balances, NOW())\n    ON CONFLICT (wallet_id, network)\n    DO UPDATE SET\n        sol_balance = EXCLUDED.sol_balance,\n        token_balances = EXCLUDED.token_balances,\n        last_updated = NOW();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Function to get wallet balances for a specific network\nCREATE OR REPLACE FUNCTION get_wallet_balances_by_network(\n    p_network TEXT,\n    p_wallet_ids UUID[] DEFAULT NULL\n) RETURNS TABLE (\n    wallet_id UUID,\n    network TEXT,\n    sol_balance DECIMAL,\n    token_balances JSONB,\n    last_updated TIMESTAMP WITH TIME ZONE\n) AS $$\nBEGIN\n    RETURN QUERY\n    SELECT \n        wb.wallet_id,\n        wb.network,\n        wb.sol_balance,\n        wb.token_balances,\n        wb.last_updated\n    FROM wallet_balances wb\n    INNER JOIN wallets w ON wb.wallet_id = w.id\n    WHERE wb.network = p_network\n    AND (p_wallet_ids IS NULL OR wb.wallet_id = ANY(p_wallet_ids))\n    AND w.user_id = auth.uid();\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Function to batch update wallet balances\nCREATE OR REPLACE FUNCTION batch_upsert_wallet_balances(\n    p_balances JSONB\n) RETURNS void AS $$\nDECLARE\n    balance_record JSONB;\nBEGIN\n    -- p_balances should be an array of objects with: wallet_id, network, sol_balance, token_balances\n    FOR balance_record IN SELECT * FROM jsonb_array_elements(p_balances)\n    LOOP\n        PERFORM upsert_wallet_balance(\n            (balance_record->>'wallet_id')::UUID,\n            (balance_record->>'network')::TEXT,\n            (balance_record->>'sol_balance')::DECIMAL,\n            COALESCE(balance_record->'token_balances', '{}')\n        );\n    END LOOP;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Function to get latest balance update time for a wallet\nCREATE OR REPLACE FUNCTION get_wallet_balance_last_updated(\n    p_wallet_id UUID,\n    p_network TEXT\n) RETURNS TIMESTAMP WITH TIME ZONE AS $$\nDECLARE\n    last_update TIMESTAMP WITH TIME ZONE;\nBEGIN\n    SELECT last_updated INTO last_update\n    FROM wallet_balances\n    WHERE wallet_id = p_wallet_id AND network = p_network;\n    \n    RETURN COALESCE(last_update, '1970-01-01'::TIMESTAMP WITH TIME ZONE);\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER","-- Function to clean old balance records (optional, for maintenance)\nCREATE OR REPLACE FUNCTION cleanup_old_wallet_balances(\n    p_days_to_keep INTEGER DEFAULT 30\n) RETURNS INTEGER AS $$\nDECLARE\n    deleted_count INTEGER;\nBEGIN\n    DELETE FROM wallet_balances\n    WHERE last_updated < NOW() - INTERVAL '1 day' * p_days_to_keep;\n    \n    GET DIAGNOSTICS deleted_count = ROW_COUNT;\n    RETURN deleted_count;\nEND;\n$$ LANGUAGE plpgsql SECURITY DEFINER"}	wallet_balances_multi_network_fixed
\.


--
-- Data for Name: secrets; Type: TABLE DATA; Schema: vault; Owner: -
--

COPY vault.secrets (id, name, description, secret, key_id, nonce, created_at, updated_at) FROM stdin;
\.


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: -
--

SELECT pg_catalog.setval('auth.refresh_tokens_id_seq', 53, true);


--
-- Name: cleanup_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cleanup_history_id_seq', 1, false);


--
-- Name: network_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.network_settings_id_seq', 8, true);


--
-- Name: task_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.task_logs_id_seq', 325, true);


--
-- Name: task_states_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.task_states_id_seq', 77, true);


--
-- Name: tasks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tasks_id_seq', 30, true);


--
-- Name: wallet_audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.wallet_audit_logs_id_seq', 14, true);


--
-- Name: wallet_balances_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.wallet_balances_id_seq', 84, true);


--
-- Name: subscription_id_seq; Type: SEQUENCE SET; Schema: realtime; Owner: -
--

SELECT pg_catalog.setval('realtime.subscription_id_seq', 1191, true);


--
-- Name: hooks_id_seq; Type: SEQUENCE SET; Schema: supabase_functions; Owner: -
--

SELECT pg_catalog.setval('supabase_functions.hooks_id_seq', 1, false);


--
-- Name: extensions extensions_pkey; Type: CONSTRAINT; Schema: _realtime; Owner: -
--

ALTER TABLE ONLY _realtime.extensions
    ADD CONSTRAINT extensions_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: _realtime; Owner: -
--

ALTER TABLE ONLY _realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: tenants tenants_pkey; Type: CONSTRAINT; Schema: _realtime; Owner: -
--

ALTER TABLE ONLY _realtime.tenants
    ADD CONSTRAINT tenants_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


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
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_05 messages_2025_07_05_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_05
    ADD CONSTRAINT messages_2025_07_05_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_06 messages_2025_07_06_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_06
    ADD CONSTRAINT messages_2025_07_06_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_07 messages_2025_07_07_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_07
    ADD CONSTRAINT messages_2025_07_07_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_08 messages_2025_07_08_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_08
    ADD CONSTRAINT messages_2025_07_08_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_09 messages_2025_07_09_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_09
    ADD CONSTRAINT messages_2025_07_09_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_10 messages_2025_07_10_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_10
    ADD CONSTRAINT messages_2025_07_10_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_11 messages_2025_07_11_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_11
    ADD CONSTRAINT messages_2025_07_11_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_12 messages_2025_07_12_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_12
    ADD CONSTRAINT messages_2025_07_12_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: messages_2025_07_13 messages_2025_07_13_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages_2025_07_13
    ADD CONSTRAINT messages_2025_07_13_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: prefixes prefixes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.prefixes
    ADD CONSTRAINT prefixes_pkey PRIMARY KEY (bucket_id, level, name);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: hooks hooks_pkey; Type: CONSTRAINT; Schema: supabase_functions; Owner: -
--

ALTER TABLE ONLY supabase_functions.hooks
    ADD CONSTRAINT hooks_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: supabase_functions; Owner: -
--

ALTER TABLE ONLY supabase_functions.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (version);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: supabase_migrations; Owner: -
--

ALTER TABLE ONLY supabase_migrations.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: extensions_tenant_external_id_index; Type: INDEX; Schema: _realtime; Owner: -
--

CREATE INDEX extensions_tenant_external_id_index ON _realtime.extensions USING btree (tenant_external_id);


--
-- Name: extensions_tenant_external_id_type_index; Type: INDEX; Schema: _realtime; Owner: -
--

CREATE UNIQUE INDEX extensions_tenant_external_id_type_index ON _realtime.extensions USING btree (tenant_external_id, type);


--
-- Name: tenants_external_id_index; Type: INDEX; Schema: _realtime; Owner: -
--

CREATE UNIQUE INDEX tenants_external_id_index ON _realtime.tenants USING btree (external_id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: INDEX identities_email_idx; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.identities_email_idx IS 'Auth: Ensures indexed queries on the email column';


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: INDEX users_email_partial_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.users_email_partial_key IS 'Auth: A partial unique index that applies only when is_sso_user is false';


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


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
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: subscription_subscription_id_entity_filters_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_key ON realtime.subscription USING btree (subscription_id, entity, filters);


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucketid_objname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bucketid_objname ON storage.objects USING btree (bucket_id, name);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_name_bucket_unique; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_name_bucket_unique ON storage.objects USING btree (name COLLATE "C", bucket_id);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_lower_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_lower_name ON storage.objects USING btree ((path_tokens[level]), lower(name) text_pattern_ops, bucket_id, level);


--
-- Name: idx_prefixes_lower_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_prefixes_lower_name ON storage.prefixes USING btree (bucket_id, level, ((string_to_array(name, '/'::text))[level]), lower(name) text_pattern_ops);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_bucket_id_level_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_level_idx ON storage.objects USING btree (bucket_id, level, name COLLATE "C");


--
-- Name: supabase_functions_hooks_h_table_id_h_name_idx; Type: INDEX; Schema: supabase_functions; Owner: -
--

CREATE INDEX supabase_functions_hooks_h_table_id_h_name_idx ON supabase_functions.hooks USING btree (hook_table_id, hook_name);


--
-- Name: supabase_functions_hooks_request_id_idx; Type: INDEX; Schema: supabase_functions; Owner: -
--

CREATE INDEX supabase_functions_hooks_request_id_idx ON supabase_functions.hooks USING btree (request_id);


--
-- Name: messages_2025_07_05_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_05_pkey;


--
-- Name: messages_2025_07_06_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_06_pkey;


--
-- Name: messages_2025_07_07_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_07_pkey;


--
-- Name: messages_2025_07_08_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_08_pkey;


--
-- Name: messages_2025_07_09_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_09_pkey;


--
-- Name: messages_2025_07_10_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_10_pkey;


--
-- Name: messages_2025_07_11_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_11_pkey;


--
-- Name: messages_2025_07_12_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_12_pkey;


--
-- Name: messages_2025_07_13_pkey; Type: INDEX ATTACH; Schema: realtime; Owner: -
--

ALTER INDEX realtime.messages_pkey ATTACH PARTITION realtime.messages_2025_07_13_pkey;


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
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: objects objects_delete_delete_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_delete_delete_prefix AFTER DELETE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger();


--
-- Name: objects objects_insert_create_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_insert_create_prefix BEFORE INSERT ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.objects_insert_prefix_trigger();


--
-- Name: objects objects_update_create_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_update_create_prefix BEFORE UPDATE ON storage.objects FOR EACH ROW WHEN ((new.name <> old.name)) EXECUTE FUNCTION storage.objects_insert_prefix_trigger();


--
-- Name: prefixes prefixes_create_hierarchy; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER prefixes_create_hierarchy BEFORE INSERT ON storage.prefixes FOR EACH ROW WHEN ((pg_trigger_depth() < 1)) EXECUTE FUNCTION storage.prefixes_insert_trigger();


--
-- Name: prefixes prefixes_delete_hierarchy; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER prefixes_delete_hierarchy AFTER DELETE ON storage.prefixes FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: extensions extensions_tenant_external_id_fkey; Type: FK CONSTRAINT; Schema: _realtime; Owner: -
--

ALTER TABLE ONLY _realtime.extensions
    ADD CONSTRAINT extensions_tenant_external_id_fkey FOREIGN KEY (tenant_external_id) REFERENCES _realtime.tenants(external_id) ON DELETE CASCADE;


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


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
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: prefixes prefixes_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.prefixes
    ADD CONSTRAINT "prefixes_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: network_settings Admin can manage global network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin can manage global network settings" ON public.network_settings USING (((is_global = true) AND (user_id IS NULL) AND ((auth.jwt() ->> 'role'::text) = 'admin'::text))) WITH CHECK (((is_global = true) AND (user_id IS NULL) AND ((auth.jwt() ->> 'role'::text) = 'admin'::text)));


--
-- Name: task_runners Authenticated users can insert task runners; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Authenticated users can insert task runners" ON public.task_runners FOR INSERT TO authenticated WITH CHECK (true);


--
-- Name: task_runners Authenticated users can update task runners; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Authenticated users can update task runners" ON public.task_runners FOR UPDATE TO authenticated USING (true);


--
-- Name: task_runners Authenticated users can view task runners; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Authenticated users can view task runners" ON public.task_runners FOR SELECT TO authenticated USING (true);


--
-- Name: network_settings Users can delete their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own network settings" ON public.network_settings FOR DELETE USING ((user_id = auth.uid()));


--
-- Name: tasks Users can delete their own tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own tasks" ON public.tasks FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: wallet_groups Users can delete their own wallet groups; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own wallet groups" ON public.wallet_groups FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: wallets Users can delete their own wallets; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own wallets" ON public.wallets FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: task_states Users can insert task states for their tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert task states for their tasks" ON public.task_states FOR INSERT WITH CHECK ((EXISTS ( SELECT 1
   FROM public.tasks
  WHERE ((tasks.id = task_states.task_id) AND (tasks.user_id = auth.uid())))));


--
-- Name: network_settings Users can insert their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own network settings" ON public.network_settings FOR INSERT WITH CHECK (((user_id = auth.uid()) OR ((is_global = true) AND (user_id IS NULL))));


--
-- Name: tasks Users can insert their own tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own tasks" ON public.tasks FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: wallet_audit_logs Users can insert their own wallet audit logs; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own wallet audit logs" ON public.wallet_audit_logs FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: wallet_groups Users can insert their own wallet groups; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own wallet groups" ON public.wallet_groups FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: wallets Users can insert their own wallets; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own wallets" ON public.wallets FOR INSERT WITH CHECK ((auth.uid() = user_id));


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
-- Name: tasks Users can update their own tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own tasks" ON public.tasks FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: wallet_groups Users can update their own wallet groups; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own wallet groups" ON public.wallet_groups FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: wallets Users can update their own wallets; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own wallets" ON public.wallets FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: task_states Users can view task states for their tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view task states for their tasks" ON public.task_states FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.tasks
  WHERE ((tasks.id = task_states.task_id) AND (tasks.user_id = auth.uid())))));


--
-- Name: network_settings Users can view their own network settings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own network settings" ON public.network_settings FOR SELECT USING (((user_id = auth.uid()) OR ((is_global = true) AND (user_id IS NULL))));


--
-- Name: tasks Users can view their own tasks; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own tasks" ON public.tasks FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: wallet_audit_logs Users can view their own wallet audit logs; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own wallet audit logs" ON public.wallet_audit_logs FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: wallet_groups Users can view their own wallet groups; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own wallet groups" ON public.wallet_groups FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: wallets Users can view their own wallets; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own wallets" ON public.wallets FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: cleanup_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cleanup_history ENABLE ROW LEVEL SECURITY;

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
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: prefixes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.prefixes ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: supabase_realtime_messages_publication; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime_messages_publication WITH (publish = 'insert, update, delete, truncate');


--
-- Name: supabase_realtime network_settings; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.network_settings;


--
-- Name: supabase_realtime task_logs; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.task_logs;


--
-- Name: supabase_realtime task_states; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.task_states;


--
-- Name: supabase_realtime tasks; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.tasks;


--
-- Name: supabase_realtime tokens; Type: PUBLICATION TABLE; Schema: public; Owner: -
--

ALTER PUBLICATION supabase_realtime ADD TABLE ONLY public.tokens;


--
-- Name: supabase_realtime_messages_publication messages; Type: PUBLICATION TABLE; Schema: realtime; Owner: -
--

ALTER PUBLICATION supabase_realtime_messages_publication ADD TABLE ONLY realtime.messages;


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE FUNCTION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

