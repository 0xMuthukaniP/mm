-- Create tokens table for pre-initialized token storage
-- This table stores tokens that have been initialized (metadata created) 
-- but not yet deployed to the blockchain

DO $$ BEGIN
  CREATE TYPE token_status AS ENUM (
    'initialized',    -- Token metadata created, mint keypair generated
    'deployed',       -- Token deployed to blockchain
    'archived'        -- Token archived/removed
  );
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TABLE tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    created_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,
    updated_time BIGINT NOT NULL DEFAULT (EXTRACT(epoch FROM now()) * 1000)::bigint,
    
    -- Basic token information
    name TEXT NOT NULL,
    symbol TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    
    -- Metadata and image
    metadata_uri TEXT, -- IPFS URI after metadata upload
    image_base64 TEXT, -- Base64 encoded image data
    
    -- Social links (optional)
    twitter TEXT DEFAULT '',
    telegram TEXT DEFAULT '',
    website TEXT DEFAULT '',
    
    -- Blockchain data
    mint_public_key TEXT, -- Public key of the mint keypair
    mint_private_key_encrypted BYTEA, -- Encrypted private key of mint keypair
    
    -- Status and ownership
    status token_status NOT NULL DEFAULT 'initialized',
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Deployment information (filled when deployed)
    deployed_at BIGINT, -- Timestamp when deployed to blockchain
    deployed_tx_id TEXT, -- Transaction ID of deployment
    bonding_curve_address TEXT, -- PDA address of bonding curve
    
    -- Usage tracking
    used_in_tasks INTEGER DEFAULT 0, -- Count of tasks that used this token
    last_used_at BIGINT -- Last time this token was used
  );
EXCEPTION
  WHEN duplicate_table THEN null;
END $$;

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_tokens_user_id ON tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_tokens_status ON tokens(status);
CREATE INDEX IF NOT EXISTS idx_tokens_created_time ON tokens(created_time);
CREATE INDEX IF NOT EXISTS idx_tokens_mint_public_key ON tokens(mint_public_key);

-- Create function to update updated_time automatically
CREATE OR REPLACE FUNCTION update_token_updated_time()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_time = (EXTRACT(epoch FROM now()) * 1000)::bigint;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_time
DO $$ BEGIN
  CREATE TRIGGER trigger_update_token_updated_time
    BEFORE UPDATE ON tokens
    FOR EACH ROW
    EXECUTE FUNCTION update_token_updated_time();
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- Enable Row Level Security
ALTER TABLE tokens ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
DO $$ BEGIN
  CREATE POLICY "tokens_user_policy"
    ON tokens
    USING (user_id = auth.uid());
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- Enable realtime for tokens table
DO $$ BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE tokens;
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- Add comment to document the table purpose
COMMENT ON TABLE tokens IS 'Stores pre-initialized tokens with metadata and mint keypairs before blockchain deployment';
COMMENT ON COLUMN tokens.mint_private_key_encrypted IS 'Encrypted private key using the same encryption as wallets table';
COMMENT ON COLUMN tokens.metadata_uri IS 'IPFS URI pointing to uploaded token metadata JSON';
COMMENT ON COLUMN tokens.used_in_tasks IS 'Counter tracking how many tasks have used this token';