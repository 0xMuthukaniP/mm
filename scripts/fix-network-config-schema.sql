-- Fix network configuration schema mismatch
-- This script updates the database functions to match TypeScript types

-- Drop existing functions that have schema mismatches
DROP FUNCTION IF EXISTS get_effective_network_settings(uuid);
DROP FUNCTION IF EXISTS get_current_rpc_url(uuid);
DROP FUNCTION IF EXISTS upsert_network_settings(network_type, text, text, text, text, boolean, boolean, numeric, bigint, uuid);

-- First, let's check if we need to rename columns in the table
DO $$
BEGIN
    -- Check if old column names exist and rename them
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'network_settings' 
               AND column_name = 'priority_fee_multiplier') THEN
        ALTER TABLE network_settings 
        RENAME COLUMN priority_fee_multiplier TO priority_fee_unit_price;
    END IF;
    
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'network_settings' 
               AND column_name = 'max_priority_fee_lamports') THEN
        ALTER TABLE network_settings 
        RENAME COLUMN max_priority_fee_lamports TO priority_fee_unit_limit;
    END IF;
    
    -- Add testnet_rpc_url if it doesn't exist (for compatibility)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'network_settings' 
                   AND column_name = 'testnet_rpc_url') THEN
        ALTER TABLE network_settings ADD COLUMN testnet_rpc_url TEXT;
    END IF;
END $$;

-- Recreate get_effective_network_settings function with correct field names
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
    priority_fee_unit_price NUMERIC,
    priority_fee_unit_limit BIGINT,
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
        ns.priority_fee_unit_price,
        ns.priority_fee_unit_limit,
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
            ns.priority_fee_unit_price,
            ns.priority_fee_unit_limit,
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
            'https://api.mainnet-beta.solana.com'::TEXT as mainnet_rpc_url,
            'https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6'::TEXT as devnet_rpc_url,
            'https://api.testnet.solana.com'::TEXT as testnet_rpc_url,
            NULL::TEXT as custom_rpc_url,
            NULL::TEXT as custom_network_name,
            false as enable_jito_acceleration,
            true as enable_bloxroute_acceleration,
            50000::NUMERIC as priority_fee_unit_price,
            300000::BIGINT as priority_fee_unit_limit,
            true as is_from_global;
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Recreate get_current_rpc_url function
CREATE OR REPLACE FUNCTION get_current_rpc_url(p_user_id UUID DEFAULT auth.uid())
RETURNS TEXT AS $$
DECLARE
    current_settings RECORD;
BEGIN
    -- Get the effective network settings
    SELECT * INTO current_settings 
    FROM get_effective_network_settings(p_user_id) 
    LIMIT 1;
    
    -- Return the appropriate RPC URL based on active network
    CASE current_settings.active_network
        WHEN 'mainnet' THEN
            RETURN COALESCE(current_settings.mainnet_rpc_url, 'https://api.mainnet-beta.solana.com');
        WHEN 'devnet' THEN
            RETURN COALESCE(current_settings.devnet_rpc_url, 'https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6');
        WHEN 'testnet' THEN
            RETURN COALESCE(current_settings.testnet_rpc_url, 'https://api.testnet.solana.com');
        WHEN 'custom' THEN
            RETURN current_settings.custom_rpc_url;
        ELSE
            RETURN 'https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6';
    END CASE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Recreate upsert_network_settings function with correct parameters
CREATE OR REPLACE FUNCTION upsert_network_settings(
    p_active_network network_type DEFAULT NULL,
    p_mainnet_rpc_url TEXT DEFAULT NULL,
    p_devnet_rpc_url TEXT DEFAULT NULL,
    p_custom_rpc_url TEXT DEFAULT NULL,
    p_custom_network_name TEXT DEFAULT NULL,
    p_enable_jito_acceleration BOOLEAN DEFAULT NULL,
    p_enable_bloxroute_acceleration BOOLEAN DEFAULT NULL,
    p_priority_fee_unit_price NUMERIC DEFAULT NULL,
    p_priority_fee_unit_limit BIGINT DEFAULT NULL,
    p_user_id UUID DEFAULT auth.uid()
) RETURNS VOID AS $$
BEGIN
    INSERT INTO network_settings (
        user_id,
        is_global,
        active_network,
        mainnet_rpc_url,
        devnet_rpc_url,
        custom_rpc_url,
        custom_network_name,
        enable_jito_acceleration,
        enable_bloxroute_acceleration,
        priority_fee_unit_price,
        priority_fee_unit_limit
    ) VALUES (
        p_user_id,
        false,
        COALESCE(p_active_network, 'devnet'),
        p_mainnet_rpc_url,
        p_devnet_rpc_url,
        p_custom_rpc_url,
        p_custom_network_name,
        COALESCE(p_enable_jito_acceleration, false),
        COALESCE(p_enable_bloxroute_acceleration, true),
        COALESCE(p_priority_fee_unit_price, 50000),
        COALESCE(p_priority_fee_unit_limit, 300000)
    )
    ON CONFLICT (user_id) WHERE user_id IS NOT NULL AND is_global = false
    DO UPDATE SET
        active_network = COALESCE(p_active_network, network_settings.active_network),
        mainnet_rpc_url = COALESCE(p_mainnet_rpc_url, network_settings.mainnet_rpc_url),
        devnet_rpc_url = COALESCE(p_devnet_rpc_url, network_settings.devnet_rpc_url),
        custom_rpc_url = COALESCE(p_custom_rpc_url, network_settings.custom_rpc_url),
        custom_network_name = COALESCE(p_custom_network_name, network_settings.custom_network_name),
        enable_jito_acceleration = COALESCE(p_enable_jito_acceleration, network_settings.enable_jito_acceleration),
        enable_bloxroute_acceleration = COALESCE(p_enable_bloxroute_acceleration, network_settings.enable_bloxroute_acceleration),
        priority_fee_unit_price = COALESCE(p_priority_fee_unit_price, network_settings.priority_fee_unit_price),
        priority_fee_unit_limit = COALESCE(p_priority_fee_unit_limit, network_settings.priority_fee_unit_limit),
        updated_at = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant permissions to authenticated users
GRANT EXECUTE ON FUNCTION get_effective_network_settings(UUID) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION get_current_rpc_url(UUID) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION upsert_network_settings(network_type, TEXT, TEXT, TEXT, TEXT, BOOLEAN, BOOLEAN, NUMERIC, BIGINT, UUID) TO authenticated;

-- Also grant to service role if it exists
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN
        GRANT EXECUTE ON FUNCTION get_effective_network_settings(UUID) TO service_role;
        GRANT EXECUTE ON FUNCTION get_current_rpc_url(UUID) TO service_role;
        GRANT EXECUTE ON FUNCTION upsert_network_settings(network_type, TEXT, TEXT, TEXT, TEXT, BOOLEAN, BOOLEAN, NUMERIC, BIGINT, UUID) TO service_role;
    END IF;
END $$;

-- Create default global settings if they don't exist
INSERT INTO network_settings (
    user_id,
    is_global,
    active_network,
    mainnet_rpc_url,
    devnet_rpc_url,
    testnet_rpc_url,
    enable_jito_acceleration,
    enable_bloxroute_acceleration,
    priority_fee_unit_price,
    priority_fee_unit_limit
) VALUES (
    NULL,
    true,
    'devnet',
    'https://api.mainnet-beta.solana.com',
    'https://devnet.helius-rpc.com/?api-key=18af29d4-8b74-45d2-8ebd-99ed7bdd19a6',
    'https://api.testnet.solana.com',
    false,
    true,
    50000,
    300000
) ON CONFLICT (user_id) WHERE user_id IS NULL AND is_global = true DO NOTHING;

-- Restart PostgREST to refresh schema cache
NOTIFY pgrst, 'reload schema';