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

