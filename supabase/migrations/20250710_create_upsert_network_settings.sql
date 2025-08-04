-- Create upsert_network_settings function
CREATE OR REPLACE FUNCTION public.upsert_network_settings(
  p_user_id uuid,
  p_active_network text DEFAULT NULL,
  p_mainnet_rpc_url text DEFAULT NULL,
  p_devnet_rpc_url text DEFAULT NULL,
  p_testnet_rpc_url text DEFAULT NULL,
  p_custom_rpc_url text DEFAULT NULL,
  p_custom_network_name text DEFAULT NULL,
  p_enable_jito_acceleration boolean DEFAULT NULL,
  p_enable_bloxroute_acceleration boolean DEFAULT NULL,
  p_priority_fee_unit_price bigint DEFAULT NULL,
  p_priority_fee_unit_limit bigint DEFAULT NULL
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_priority_fee_multiplier numeric(5,2);
  v_max_priority_fee_lamports bigint;
BEGIN
  -- Convert priority fee values if provided
  IF p_priority_fee_unit_price IS NOT NULL AND p_priority_fee_unit_limit IS NOT NULL THEN
    -- Calculate multiplier (assuming base is 1000000)
    v_priority_fee_multiplier := (p_priority_fee_unit_price::numeric / 1000000);
    -- Calculate max fee in lamports
    v_max_priority_fee_lamports := p_priority_fee_unit_limit;
  END IF;

  -- Insert or update network settings for the user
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
    priority_fee_multiplier,
    max_priority_fee_lamports,
    updated_at
  ) VALUES (
    p_user_id,
    false,
    COALESCE(p_active_network::network_type, 'devnet'::network_type),
    p_mainnet_rpc_url,
    p_devnet_rpc_url,
    p_testnet_rpc_url,
    p_custom_rpc_url,
    p_custom_network_name,
    COALESCE(p_enable_jito_acceleration, true),
    COALESCE(p_enable_bloxroute_acceleration, false),
    COALESCE(v_priority_fee_multiplier, 1.0),
    COALESCE(v_max_priority_fee_lamports, 1000000),
    now()
  )
  ON CONFLICT (user_id) WHERE user_id IS NOT NULL
  DO UPDATE SET
    active_network = COALESCE(EXCLUDED.active_network, network_settings.active_network),
    mainnet_rpc_url = COALESCE(EXCLUDED.mainnet_rpc_url, network_settings.mainnet_rpc_url),
    devnet_rpc_url = COALESCE(EXCLUDED.devnet_rpc_url, network_settings.devnet_rpc_url),
    testnet_rpc_url = COALESCE(EXCLUDED.testnet_rpc_url, network_settings.testnet_rpc_url),
    custom_rpc_url = COALESCE(EXCLUDED.custom_rpc_url, network_settings.custom_rpc_url),
    custom_network_name = COALESCE(EXCLUDED.custom_network_name, network_settings.custom_network_name),
    enable_jito_acceleration = COALESCE(EXCLUDED.enable_jito_acceleration, network_settings.enable_jito_acceleration),
    enable_bloxroute_acceleration = COALESCE(EXCLUDED.enable_bloxroute_acceleration, network_settings.enable_bloxroute_acceleration),
    priority_fee_multiplier = COALESCE(EXCLUDED.priority_fee_multiplier, network_settings.priority_fee_multiplier),
    max_priority_fee_lamports = COALESCE(EXCLUDED.max_priority_fee_lamports, network_settings.max_priority_fee_lamports),
    updated_at = now();
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION public.upsert_network_settings TO authenticated;

-- Add comment
COMMENT ON FUNCTION public.upsert_network_settings IS 'Insert or update network settings for a user';