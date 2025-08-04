-- Add overloaded version of get_effective_network_settings that accepts p_user_id parameter

-- Create function that accepts p_user_id parameter
CREATE OR REPLACE FUNCTION public.get_effective_network_settings(p_user_id uuid)
RETURNS TABLE (
  user_id uuid,
  is_global boolean,
  active_network network_type,
  custom_network_name text,
  enable_jito_acceleration boolean,
  enable_bloxroute_acceleration boolean,
  priority_fee_unit_price bigint,
  priority_fee_unit_limit bigint,
  updated_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid;
BEGIN
  -- Use the provided user_id parameter
  v_user_id := p_user_id;
  
  -- If no user_id provided, try to get from auth context
  IF v_user_id IS NULL THEN
    v_user_id := auth.uid();
  END IF;
  
  -- If still no user_id, return nothing
  IF v_user_id IS NULL THEN
    RETURN;
  END IF;
  
  -- Try to get user-specific settings first
  RETURN QUERY
  SELECT 
    ns.user_id,
    ns.is_global,
    ns.active_network,
    ns.custom_network_name,
    ns.enable_jito_acceleration,
    ns.enable_bloxroute_acceleration,
    ns.priority_fee_unit_price,
    ns.priority_fee_unit_limit,
    ns.updated_at
  FROM network_settings ns
  WHERE ns.user_id = v_user_id
  LIMIT 1;
  
  -- If no user-specific settings found, return global defaults
  IF NOT FOUND THEN
    RETURN QUERY
    SELECT 
      ns.user_id,
      ns.is_global,
      ns.active_network,
      ns.custom_network_name,
      ns.enable_jito_acceleration,
      ns.enable_bloxroute_acceleration,
      ns.priority_fee_unit_price,
      ns.priority_fee_unit_limit,
      ns.updated_at
    FROM network_settings ns
    WHERE ns.is_global = true
    LIMIT 1;
  END IF;
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION public.get_effective_network_settings(uuid) TO authenticated;

-- Add comment
COMMENT ON FUNCTION public.get_effective_network_settings(uuid) IS 'Get the effective network settings for a specific user. Returns user-specific settings if available, otherwise returns global defaults.';