-- Migration for updating wallet encryption schema

-- Modify wallets table to use wallet_key_pair_encrypted instead of separate keys
ALTER TABLE wallets
  -- Remove columns from previous migration if they exist
  DROP COLUMN IF EXISTS public_key,
  DROP COLUMN IF EXISTS encrypted_private_key,
  DROP COLUMN IF EXISTS private_key_encrypted,
  -- Add the new wallet_key_pair_encrypted column
  ADD COLUMN IF NOT EXISTS wallet_key_pair_encrypted TEXT;

-- Update the function to securely insert wallet with encrypted key pair
CREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(
  p_address TEXT,
  p_name TEXT,
  p_wallet_group_id UUID,
  p_wallet_key_pair_encrypted TEXT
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

-- Create or update function to update an existing wallet's encrypted key pair
CREATE OR REPLACE FUNCTION update_wallet_key_pair_encrypted(
  p_wallet_id UUID,
  p_wallet_key_pair_encrypted TEXT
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

-- Additional wallet-related functions

-- Create a function to get a wallet with its encrypted key pair
CREATE OR REPLACE FUNCTION get_wallet_with_key_pair(
  p_wallet_id UUID
) RETURNS TABLE (
  id UUID,
  address TEXT,
  name TEXT,
  wallet_group_id UUID,
  wallet_key_pair_encrypted TEXT,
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

-- Create a function to get all wallets in a group with their encrypted key pairs
CREATE OR REPLACE FUNCTION get_wallets_by_group(
  p_wallet_group_id UUID
) RETURNS TABLE (
  id UUID,
  address TEXT,
  name TEXT,
  wallet_group_id UUID,
  has_key_pair BOOLEAN,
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
    w.wallet_key_pair_encrypted IS NOT NULL AS has_key_pair,
    w.created_at,
    w.updated_at
  FROM wallets w
  WHERE 
    w.wallet_group_id = p_wallet_group_id AND 
    w.user_id = auth.uid()
  ORDER BY w.created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create a function to safely delete a wallet and log the operation
CREATE OR REPLACE FUNCTION delete_wallet(
  p_wallet_id UUID
) RETURNS BOOLEAN AS $$
DECLARE
  affected_rows INTEGER;
  wallet_address TEXT;
BEGIN
  -- Get the wallet address for logging
  SELECT address INTO wallet_address
  FROM wallets
  WHERE id = p_wallet_id AND user_id = auth.uid();
  
  -- Only proceed if the wallet exists and belongs to the user
  IF wallet_address IS NOT NULL THEN
    -- Log the deletion in the audit log
    PERFORM add_wallet_audit_log(
      p_wallet_id, 
      'wallet_deleted', 
      jsonb_build_object('address', wallet_address)
    );
    
    -- Delete the wallet
    DELETE FROM wallets
    WHERE id = p_wallet_id AND user_id = auth.uid()
    RETURNING 1 INTO affected_rows;
    
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create a function to verify if a wallet belongs to the current user
CREATE OR REPLACE FUNCTION verify_wallet_ownership(
  p_wallet_id UUID
) RETURNS BOOLEAN AS $$
DECLARE
  wallet_exists BOOLEAN;
BEGIN
  SELECT EXISTS(
    SELECT 1 
    FROM wallets 
    WHERE id = p_wallet_id AND user_id = auth.uid()
  ) INTO wallet_exists;
  
  RETURN wallet_exists;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER; 