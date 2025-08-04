-- Migration for adding asymmetric encryption to wallet key handling

-- Modify wallets table to store encrypted private key and public key
ALTER TABLE wallets
  ADD COLUMN IF NOT EXISTS public_key TEXT,
  ADD COLUMN IF NOT EXISTS encrypted_private_key TEXT,
  DROP COLUMN IF EXISTS private_key_encrypted;

-- Add a function to securely insert wallet with encrypted keys
CREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key(
  p_address TEXT,
  p_name TEXT,
  p_wallet_group_id UUID,
  p_public_key TEXT,
  p_encrypted_private_key TEXT
) RETURNS UUID AS $$
DECLARE
  wallet_id UUID;
BEGIN
  -- Insert wallet with encrypted key
  INSERT INTO wallets (
    address,
    name,
    wallet_group_id,
    user_id,
    public_key,
    encrypted_private_key
  ) VALUES (
    p_address,
    p_name,
    p_wallet_group_id,
    auth.uid(),
    p_public_key,
    p_encrypted_private_key
  ) RETURNING id INTO wallet_id;
  
  RETURN wallet_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create an audit log for sensitive wallet operations
CREATE TABLE IF NOT EXISTS wallet_audit_logs (
  id BIGSERIAL PRIMARY KEY,
  wallet_id UUID REFERENCES wallets(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  operation TEXT NOT NULL,
  timestamp TIMESTAMPTZ DEFAULT now(),
  metadata JSONB DEFAULT '{}'::JSONB
);

-- Add Row Level Security to the audit logs
ALTER TABLE wallet_audit_logs ENABLE ROW LEVEL SECURITY;

-- Only allow service_role and the user to view their own audit logs
CREATE POLICY wallet_audit_logs_user_policy ON wallet_audit_logs
  FOR SELECT USING (user_id = auth.uid() OR auth.role() = 'service_role');

-- Only allow service_role to insert audit logs
CREATE POLICY wallet_audit_logs_service_insert_policy ON wallet_audit_logs
  FOR INSERT TO service_role WITH CHECK (true);

-- Create a function to add wallet audit log
CREATE OR REPLACE FUNCTION add_wallet_audit_log(
  p_wallet_id UUID,
  p_operation TEXT,
  p_metadata JSONB DEFAULT '{}'::JSONB
) RETURNS BIGINT AS $$
DECLARE
  log_id BIGINT;
BEGIN
  INSERT INTO wallet_audit_logs (
    wallet_id,
    user_id,
    operation,
    metadata
  ) VALUES (
    p_wallet_id,
    auth.uid(),
    p_operation,
    p_metadata
  ) RETURNING id INTO log_id;
  
  RETURN log_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER; 