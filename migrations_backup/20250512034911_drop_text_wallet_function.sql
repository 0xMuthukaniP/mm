-- Migration to resolve ambiguity between insert_wallet_with_encrypted_key_pair functions
-- This migration drops the TEXT parameter version to eliminate "could not choose the best candidate function" errors

-- Drop the TEXT parameter version of the function
DROP FUNCTION IF EXISTS insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, TEXT);

-- Ensure we have the JSONB version of the function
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

-- Add a comment explaining the function
COMMENT ON FUNCTION insert_wallet_with_encrypted_key_pair(TEXT, TEXT, UUID, JSONB) IS 'Securely adds a wallet with encrypted credentials using JSONB format. The TEXT parameter version was removed to eliminate ambiguity.';

-- Update the database.types.ts TypeScript definition by running:
-- bun supabase gen types typescript --project-id "your-project-id" --schema public > packages/app/src/lib/database.types.ts 