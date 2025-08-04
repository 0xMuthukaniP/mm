-- Migration for changing wallet_key_pair_encrypted from TEXT to JSONB type

-- Add a comment to explain the migration
COMMENT ON DATABASE postgres IS 'Migration 20250503000000: Change wallet_key_pair_encrypted from TEXT to JSONB type for better data handling and validation';

-- Add a temporary column to store the JSON version of the data during migration
ALTER TABLE wallets ADD COLUMN wallet_key_pair_encrypted_jsonb JSONB;

-- Migrate existing data from TEXT to JSONB
-- This will convert any valid JSON string in wallet_key_pair_encrypted to JSONB
UPDATE wallets 
SET wallet_key_pair_encrypted_jsonb = wallet_key_pair_encrypted::JSONB
WHERE wallet_key_pair_encrypted IS NOT NULL;

-- Drop the old TEXT column
ALTER TABLE wallets DROP COLUMN wallet_key_pair_encrypted;

-- Rename the new JSONB column to the original name
ALTER TABLE wallets RENAME COLUMN wallet_key_pair_encrypted_jsonb TO wallet_key_pair_encrypted;

-- First, drop functions to avoid the "cannot change return type" error
DROP FUNCTION IF EXISTS insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, TEXT);
DROP FUNCTION IF EXISTS update_wallet_key_pair_encrypted(UUID, TEXT);
DROP FUNCTION IF EXISTS get_wallet_with_key_pair(UUID);

-- Update the function to securely insert wallet with encrypted key pair (now using JSONB)
CREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(
  p_address TEXT,
  p_name TEXT,
  p_wallet_group_id UUID,
  p_wallet_key_pair_encrypted JSONB
) RETURNS UUID AS $$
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
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Update function to update an existing wallet's encrypted key pair (now using JSONB)
CREATE OR REPLACE FUNCTION update_wallet_key_pair_encrypted(
  p_wallet_id UUID,
  p_wallet_key_pair_encrypted JSONB
) RETURNS BOOLEAN AS $$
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
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Update function to get a wallet with its encrypted key pair (now using JSONB)
CREATE OR REPLACE FUNCTION get_wallet_with_key_pair(
  p_wallet_id UUID
) RETURNS TABLE (
  id UUID,
  address TEXT,
  name TEXT,
  wallet_group_id UUID,
  wallet_key_pair_encrypted JSONB,
  created_at TIMESTAMP WITH TIME ZONE,
  updated_at TIMESTAMP WITH TIME ZONE
) AS $$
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
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Add a schema validation check to ensure proper JSON structure
ALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json
CHECK (
  wallet_key_pair_encrypted IS NULL OR (
    wallet_key_pair_encrypted ? 'version' AND
    wallet_key_pair_encrypted ? 'publicKey' AND
    wallet_key_pair_encrypted ? 'encryptedDataKey' AND
    wallet_key_pair_encrypted ? 'iv' AND
    wallet_key_pair_encrypted ? 'encryptedData' AND
    wallet_key_pair_encrypted ? 'authTag'
  )
);

-- Add an index on the public key for faster lookups
CREATE INDEX idx_wallets_public_key ON wallets ((wallet_key_pair_encrypted->>'publicKey'));

-- Create a helper function to validate wallet key pair structure
CREATE OR REPLACE FUNCTION validate_wallet_key_pair_structure(
  p_wallet_key_pair JSONB
) RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    p_wallet_key_pair ? 'version' AND
    p_wallet_key_pair ? 'publicKey' AND
    p_wallet_key_pair ? 'encryptedDataKey' AND
    p_wallet_key_pair ? 'iv' AND
    p_wallet_key_pair ? 'encryptedData' AND
    p_wallet_key_pair ? 'authTag'
  );
END;
$$ LANGUAGE plpgsql; 