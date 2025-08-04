-- Fix upsert_network_settings function overloading issue by dropping all versions and creating a clean one

-- Drop ALL existing versions of the function
DROP FUNCTION IF EXISTS public.upsert_network_settings(
  p_active_network network_type,
  p_mainnet_rpc_url text,
  p_devnet_rpc_url text,
  p_testnet_rpc_url text,
  p_custom_rpc_url text,
  p_custom_network_name text,
  p_enable_jito_acceleration boolean,
  p_enable_bloxroute_acceleration boolean,
  p_priority_fee_multiplier numeric,
  p_max_priority_fee_lamports bigint,
  p_priority_fee_unit_price bigint,
  p_priority_fee_unit_limit bigint,
  p_user_id uuid
);

DROP FUNCTION IF EXISTS public.upsert_network_settings(
  p_user_id uuid,
  p_active_network text,
  p_mainnet_rpc_url text,
  p_devnet_rpc_url text,
  p_testnet_rpc_url text,
  p_custom_rpc_url text,
  p_custom_network_name text,
  p_enable_jito_acceleration boolean,
  p_enable_bloxroute_acceleration boolean,
  p_priority_fee_unit_price bigint,
  p_priority_fee_unit_limit bigint
);

-- Drop any other possible versions (generic drop)
DO $$ 
BEGIN
  -- Drop all functions named upsert_network_settings regardless of parameters
  EXECUTE (
    SELECT string_agg('DROP FUNCTION IF EXISTS ' || oid::regprocedure || ';', E'\n')
    FROM pg_proc
    WHERE proname = 'upsert_network_settings'
    AND pronamespace = 'public'::regnamespace
  );
END $$;

-- Create a single, clean version of the function without RPC URL parameters
CREATE OR REPLACE FUNCTION public.upsert_network_settings(
  p_user_id uuid,
  p_active_network text DEFAULT NULL,
  p_custom_network_name text DEFAULT NULL,
  p_enable_jito_acceleration boolean DEFAULT NULL,
  p_enable_bloxroute_acceleration boolean DEFAULT NULL,
  p_priority_fee_unit_price bigint DEFAULT NULL,
  p_priority_fee_unit_limit bigint DEFAULT NULL
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Validate user_id
  IF p_user_id IS NULL THEN
    RAISE EXCEPTION 'User ID cannot be null';
  END IF;

  -- Insert or update network settings for the user
  INSERT INTO network_settings (
    user_id,
    is_global,
    active_network,
    custom_network_name,
    enable_jito_acceleration,
    enable_bloxroute_acceleration,
    priority_fee_unit_price,
    priority_fee_unit_limit,
    updated_at
  ) VALUES (
    p_user_id,
    false,
    COALESCE(p_active_network::network_type, 'devnet'::network_type),
    p_custom_network_name,
    COALESCE(p_enable_jito_acceleration, true),
    COALESCE(p_enable_bloxroute_acceleration, false),
    COALESCE(p_priority_fee_unit_price, 50000),
    COALESCE(p_priority_fee_unit_limit, 300000),
    now()
  )
  ON CONFLICT (user_id) WHERE user_id IS NOT NULL
  DO UPDATE SET
    active_network = COALESCE(EXCLUDED.active_network, network_settings.active_network),
    custom_network_name = COALESCE(EXCLUDED.custom_network_name, network_settings.custom_network_name),
    enable_jito_acceleration = COALESCE(EXCLUDED.enable_jito_acceleration, network_settings.enable_jito_acceleration),
    enable_bloxroute_acceleration = COALESCE(EXCLUDED.enable_bloxroute_acceleration, network_settings.enable_bloxroute_acceleration),
    priority_fee_unit_price = COALESCE(EXCLUDED.priority_fee_unit_price, network_settings.priority_fee_unit_price),
    priority_fee_unit_limit = COALESCE(EXCLUDED.priority_fee_unit_limit, network_settings.priority_fee_unit_limit),
    updated_at = now();
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION public.upsert_network_settings TO authenticated;

-- Add comment
COMMENT ON FUNCTION public.upsert_network_settings IS 'Insert or update network settings for a user. RPC URLs are now managed separately in the rpc_endpoints table.';