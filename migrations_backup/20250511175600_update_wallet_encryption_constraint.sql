-- Migration to update wallet key pair constraint for secp256k1 encryption format
-- This migration updates the check constraint to support both v1 (RSA) and v2 (secp256k1) formats

-- First, drop the existing constraint
ALTER TABLE wallets DROP CONSTRAINT IF EXISTS wallet_key_pair_encrypted_valid_json;

-- Add an updated constraint that supports both v1 and v2 wallet key pair encrypted formats
ALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json
CHECK (
  wallet_key_pair_encrypted IS NULL OR (
    wallet_key_pair_encrypted ? 'version' AND
    (
      -- Version 1 (original RSA format)
      (
        wallet_key_pair_encrypted->>'version' = '1' AND
        wallet_key_pair_encrypted ? 'encryptedDataKey' AND
        wallet_key_pair_encrypted ? 'iv' AND
        wallet_key_pair_encrypted ? 'encryptedData' AND
        wallet_key_pair_encrypted ? 'authTag'
      )
      OR
      -- Version 2 (secp256k1 format)
      (
        wallet_key_pair_encrypted->>'version' = '2' AND
        wallet_key_pair_encrypted ? 'publicKey' AND
        wallet_key_pair_encrypted ? 'iv' AND
        wallet_key_pair_encrypted ? 'encryptedData' AND
        wallet_key_pair_encrypted ? 'authTag'
      )
    )
  )
);

-- Also update the validate_wallet_key_pair_structure function to match
DROP FUNCTION IF EXISTS validate_wallet_key_pair_structure;

CREATE OR REPLACE FUNCTION validate_wallet_key_pair_structure(
  p_wallet_key_pair JSONB
) RETURNS BOOLEAN AS $$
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
$$ LANGUAGE plpgsql;

-- Update the existing function to handle string or JSONB 
CREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(
  p_address TEXT,
  p_name TEXT,
  p_wallet_group_id UUID,
  p_wallet_key_pair_encrypted TEXT
) RETURNS UUID AS $$
DECLARE
  wallet_id UUID;
  parsed_json JSONB;
BEGIN
  -- Try to parse the input as JSON if it's a string
  BEGIN
    parsed_json := p_wallet_key_pair_encrypted::JSONB;
  EXCEPTION WHEN others THEN
    RAISE EXCEPTION 'Invalid JSON format for wallet_key_pair_encrypted: %', SQLERRM;
  END;
  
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
    parsed_json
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

-- Add a comment to explain the update
COMMENT ON CONSTRAINT wallet_key_pair_encrypted_valid_json ON wallets IS 'Validates that wallet_key_pair_encrypted has the correct structure for encryption version 1 (RSA) or version 2 (secp256k1)'; 