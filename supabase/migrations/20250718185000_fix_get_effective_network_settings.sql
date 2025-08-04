-- Fix get_effective_network_settings function to remove references to deleted RPC URL columns

-- Drop the old function if it exists
DROP FUNCTION IF EXISTS public.get_effective_network_settings();

-- Create the updated function without RPC URL columns
CREATE OR REPLACE FUNCTION public.get_effective_network_settings()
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
  -- Get the current user ID
  v_user_id := auth.uid();
  
  -- If no user is authenticated, return nothing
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
GRANT EXECUTE ON FUNCTION public.get_effective_network_settings TO authenticated;

-- Add comment
COMMENT ON FUNCTION public.get_effective_network_settings IS 'Get the effective network settings for the current user. Returns user-specific settings if available, otherwise returns global defaults.';