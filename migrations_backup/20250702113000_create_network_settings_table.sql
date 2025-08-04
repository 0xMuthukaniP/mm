-- Create network settings table for global network configuration
CREATE TYPE network_type AS ENUM ('mainnet', 'devnet', 'testnet', 'custom');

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

-- Create unique constraint for global settings (only one global setting allowed)
CREATE UNIQUE INDEX unique_global_network_settings ON network_settings (is_global) WHERE is_global = true;

-- Create unique constraint for user settings (one setting per user)
CREATE UNIQUE INDEX unique_user_network_settings ON network_settings (user_id) WHERE user_id IS NOT NULL;

-- Enable RLS
ALTER TABLE network_settings ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view their own network settings"
    ON network_settings FOR SELECT
    USING (
        user_id = auth.uid() OR 
        (is_global = true AND user_id IS NULL)
    );

CREATE POLICY "Users can insert their own network settings"
    ON network_settings FOR INSERT
    WITH CHECK (
        user_id = auth.uid() AND 
        is_global = false
    );

CREATE POLICY "Users can update their own network settings"
    ON network_settings FOR UPDATE
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can delete their own network settings"
    ON network_settings FOR DELETE
    USING (user_id = auth.uid());

-- Only allow admins to manage global settings (this would need admin role setup)
CREATE POLICY "Admin can manage global network settings"
    ON network_settings FOR ALL
    USING (
        is_global = true AND 
        user_id IS NULL AND
        auth.jwt() ->> 'role' = 'admin'
    )
    WITH CHECK (
        is_global = true AND 
        user_id IS NULL AND
        auth.jwt() ->> 'role' = 'admin'
    );

-- Create function to get effective network settings for a user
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

-- Create function to get current RPC URL based on active network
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

-- Create function to update network settings
CREATE OR REPLACE FUNCTION upsert_network_settings(
    p_active_network network_type,
    p_mainnet_rpc_url TEXT DEFAULT NULL,
    p_devnet_rpc_url TEXT DEFAULT NULL,
    p_testnet_rpc_url TEXT DEFAULT NULL,
    p_custom_rpc_url TEXT DEFAULT NULL,
    p_custom_network_name TEXT DEFAULT NULL,
    p_enable_jito_acceleration BOOLEAN DEFAULT true,
    p_enable_bloxroute_acceleration BOOLEAN DEFAULT true,
    p_priority_fee_multiplier DECIMAL(5,2) DEFAULT 1.0,
    p_max_priority_fee_lamports BIGINT DEFAULT 1000000,
    p_user_id UUID DEFAULT auth.uid()
) RETURNS BIGINT AS $$
DECLARE
    result_id BIGINT;
BEGIN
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
        p_active_network,
        p_mainnet_rpc_url,
        p_devnet_rpc_url,
        p_testnet_rpc_url,
        p_custom_rpc_url,
        p_custom_network_name,
        p_enable_jito_acceleration,
        p_enable_bloxroute_acceleration,
        p_priority_fee_multiplier,
        p_max_priority_fee_lamports,
        NOW()
    )
    ON CONFLICT (user_id) WHERE user_id IS NOT NULL
    DO UPDATE SET
        active_network = p_active_network,
        mainnet_rpc_url = COALESCE(p_mainnet_rpc_url, network_settings.mainnet_rpc_url),
        devnet_rpc_url = COALESCE(p_devnet_rpc_url, network_settings.devnet_rpc_url),
        testnet_rpc_url = COALESCE(p_testnet_rpc_url, network_settings.testnet_rpc_url),
        custom_rpc_url = COALESCE(p_custom_rpc_url, network_settings.custom_rpc_url),
        custom_network_name = COALESCE(p_custom_network_name, network_settings.custom_network_name),
        enable_jito_acceleration = p_enable_jito_acceleration,
        enable_bloxroute_acceleration = p_enable_bloxroute_acceleration,
        priority_fee_multiplier = p_priority_fee_multiplier,
        max_priority_fee_lamports = p_max_priority_fee_lamports,
        updated_at = NOW()
    RETURNING id INTO result_id;
    
    RETURN result_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Insert default global settings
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

-- Enable realtime for network_settings table
ALTER PUBLICATION supabase_realtime ADD TABLE network_settings;