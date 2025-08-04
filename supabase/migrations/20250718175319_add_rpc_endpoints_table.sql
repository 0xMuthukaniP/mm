-- Create RPC endpoints table for multi-RPC support per network per user
CREATE TABLE rpc_endpoints (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  network_type network_type NOT NULL, -- 'mainnet', 'devnet', 'custom'
  name text NOT NULL, -- RPC node name (e.g., "Helius", "Alchemy", "Custom")
  url text NOT NULL, -- RPC URL
  is_active boolean DEFAULT false, -- Whether this is the active RPC for the network
  priority integer DEFAULT 0, -- Priority order (lower number = higher priority)
  health_status text DEFAULT 'unknown', -- 'healthy', 'unhealthy', 'unknown'
  last_health_check timestamp with time zone,
  average_latency integer, -- Average latency in milliseconds
  metadata jsonb DEFAULT '{}', -- Extra configuration info
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT unique_user_network_url UNIQUE(user_id, network_type, url)
);

-- Create partial unique index to ensure only one active RPC per user per network
CREATE UNIQUE INDEX idx_rpc_endpoints_active_unique 
ON rpc_endpoints(user_id, network_type) 
WHERE is_active = true;

-- Create index for efficient queries
CREATE INDEX idx_rpc_endpoints_user_network ON rpc_endpoints(user_id, network_type);

-- Add updated_at trigger
CREATE OR REPLACE FUNCTION update_rpc_endpoints_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER rpc_endpoints_updated_at
BEFORE UPDATE ON rpc_endpoints
FOR EACH ROW
EXECUTE FUNCTION update_rpc_endpoints_updated_at();

-- Modify network_settings table to remove individual RPC URLs
ALTER TABLE network_settings 
  DROP COLUMN IF EXISTS mainnet_rpc_url,
  DROP COLUMN IF EXISTS devnet_rpc_url,
  DROP COLUMN IF EXISTS testnet_rpc_url,
  DROP COLUMN IF EXISTS custom_rpc_url;

-- Add priority fee columns if they don't exist
ALTER TABLE network_settings 
  ADD COLUMN IF NOT EXISTS priority_fee_unit_price integer DEFAULT 50000,
  ADD COLUMN IF NOT EXISTS priority_fee_unit_limit integer DEFAULT 300000;

-- Migrate existing RPC configurations to the new table
-- Note: This assumes we're migrating from the existing network_settings structure
DO $$
DECLARE
  rec RECORD;
BEGIN
  -- Check if the columns exist before trying to migrate
  IF EXISTS (
    SELECT 1 
    FROM information_schema.columns 
    WHERE table_name = 'network_settings' 
    AND column_name IN ('mainnet_rpc_url', 'devnet_rpc_url', 'custom_rpc_url')
  ) THEN
    -- Migrate existing RPC configurations
    FOR rec IN 
      SELECT 
        ns.user_id,
        ns.active_network,
        ns.mainnet_rpc_url,
        ns.devnet_rpc_url,
        ns.custom_rpc_url,
        ns.custom_network_name
      FROM network_settings ns
      WHERE ns.user_id IS NOT NULL
    LOOP
      -- Migrate mainnet RPC
      IF rec.mainnet_rpc_url IS NOT NULL AND rec.mainnet_rpc_url != '' THEN
        INSERT INTO rpc_endpoints (user_id, network_type, name, url, is_active)
        VALUES (
          rec.user_id, 
          'mainnet', 
          'Migrated Mainnet RPC', 
          rec.mainnet_rpc_url,
          rec.active_network = 'mainnet'
        )
        ON CONFLICT (user_id, network_type, url) DO NOTHING;
      END IF;

      -- Migrate devnet RPC
      IF rec.devnet_rpc_url IS NOT NULL AND rec.devnet_rpc_url != '' THEN
        INSERT INTO rpc_endpoints (user_id, network_type, name, url, is_active)
        VALUES (
          rec.user_id, 
          'devnet', 
          'Migrated Devnet RPC', 
          rec.devnet_rpc_url,
          rec.active_network = 'devnet'
        )
        ON CONFLICT (user_id, network_type, url) DO NOTHING;
      END IF;

      -- Migrate custom RPC
      IF rec.custom_rpc_url IS NOT NULL AND rec.custom_rpc_url != '' THEN
        INSERT INTO rpc_endpoints (user_id, network_type, name, url, is_active)
        VALUES (
          rec.user_id, 
          'custom', 
          COALESCE(rec.custom_network_name, 'Migrated Custom RPC'), 
          rec.custom_rpc_url,
          rec.active_network = 'custom'
        )
        ON CONFLICT (user_id, network_type, url) DO NOTHING;
      END IF;
    END LOOP;
  END IF;
END $$;

-- Create function to get active RPC for a user and network
CREATE OR REPLACE FUNCTION get_active_rpc_endpoint(p_user_id uuid, p_network_type network_type)
RETURNS TABLE (
  id uuid,
  name text,
  url text,
  health_status text,
  average_latency integer
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    re.id,
    re.name,
    re.url,
    re.health_status,
    re.average_latency
  FROM rpc_endpoints re
  WHERE re.user_id = p_user_id
    AND re.network_type = p_network_type
    AND re.is_active = true
  LIMIT 1;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create function to set active RPC endpoint
CREATE OR REPLACE FUNCTION set_active_rpc_endpoint(
  p_user_id uuid, 
  p_network_type network_type, 
  p_endpoint_id uuid
)
RETURNS boolean AS $$
DECLARE
  v_exists boolean;
BEGIN
  -- Check if the endpoint exists and belongs to the user
  SELECT EXISTS(
    SELECT 1 FROM rpc_endpoints 
    WHERE id = p_endpoint_id 
      AND user_id = p_user_id 
      AND network_type = p_network_type
  ) INTO v_exists;

  IF NOT v_exists THEN
    RETURN false;
  END IF;

  -- Deactivate all other endpoints for this user and network
  UPDATE rpc_endpoints 
  SET is_active = false 
  WHERE user_id = p_user_id 
    AND network_type = p_network_type;

  -- Activate the specified endpoint
  UPDATE rpc_endpoints 
  SET is_active = true 
  WHERE id = p_endpoint_id;

  RETURN true;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Update get_current_rpc_url function to use new table
CREATE OR REPLACE FUNCTION get_current_rpc_url(p_user_id uuid DEFAULT NULL)
RETURNS text AS $$
DECLARE
  v_rpc_url text;
  v_active_network network_type;
BEGIN
  -- Get user's active network
  SELECT active_network INTO v_active_network
  FROM network_settings
  WHERE (user_id = p_user_id OR (p_user_id IS NULL AND is_global = true))
  ORDER BY is_global ASC
  LIMIT 1;

  -- Get active RPC for the network
  SELECT url INTO v_rpc_url
  FROM rpc_endpoints
  WHERE user_id = p_user_id
    AND network_type = v_active_network
    AND is_active = true
  LIMIT 1;

  -- Fallback to default RPC URLs if no active RPC found
  IF v_rpc_url IS NULL THEN
    CASE v_active_network
      WHEN 'mainnet' THEN v_rpc_url := 'https://api.mainnet-beta.solana.com';
      WHEN 'devnet' THEN v_rpc_url := 'https://api.devnet.solana.com';
      WHEN 'custom' THEN v_rpc_url := 'http://localhost:8899';
      ELSE v_rpc_url := 'https://api.devnet.solana.com';
    END CASE;
  END IF;

  RETURN v_rpc_url;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RLS policies for rpc_endpoints
ALTER TABLE rpc_endpoints ENABLE ROW LEVEL SECURITY;

-- Users can only see their own RPC endpoints
CREATE POLICY "Users can view own rpc endpoints" ON rpc_endpoints
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own RPC endpoints
CREATE POLICY "Users can insert own rpc endpoints" ON rpc_endpoints
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own RPC endpoints
CREATE POLICY "Users can update own rpc endpoints" ON rpc_endpoints
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Users can delete their own RPC endpoints
CREATE POLICY "Users can delete own rpc endpoints" ON rpc_endpoints
  FOR DELETE
  USING (auth.uid() = user_id);

-- Grant necessary permissions
GRANT ALL ON rpc_endpoints TO authenticated;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO authenticated;