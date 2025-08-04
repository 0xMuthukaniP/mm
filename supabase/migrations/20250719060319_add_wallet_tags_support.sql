-- Add tags column to wallets table
ALTER TABLE wallets ADD COLUMN IF NOT EXISTS tags text[] DEFAULT '{}';

-- Create index for efficient tag queries
CREATE INDEX IF NOT EXISTS idx_wallets_tags ON wallets USING GIN (tags);

-- Create or replace the function to insert wallet with encrypted key pair and tags
CREATE OR REPLACE FUNCTION insert_wallet_with_encrypted_key_pair(
    p_address text,
    p_name text,
    p_wallet_group_id uuid,
    p_wallet_key_pair_encrypted jsonb,
    p_tags text[] DEFAULT NULL
) RETURNS uuid AS $$
DECLARE
    v_wallet_id uuid;
    v_user_id uuid;
BEGIN
    -- Get the authenticated user's ID
    v_user_id := auth.uid();
    
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'User not authenticated';
    END IF;
    
    -- Verify the user owns the wallet group
    IF NOT EXISTS (
        SELECT 1 FROM wallet_groups 
        WHERE id = p_wallet_group_id AND user_id = v_user_id
    ) THEN
        RAISE EXCEPTION 'Wallet group not found or not owned by user';
    END IF;
    
    -- Insert the wallet
    INSERT INTO wallets (
        address,
        name,
        wallet_group_id,
        user_id,
        wallet_key_pair_encrypted,
        tags
    ) VALUES (
        p_address,
        p_name,
        p_wallet_group_id,
        v_user_id,
        p_wallet_key_pair_encrypted,
        COALESCE(p_tags, '{}')
    ) RETURNING id INTO v_wallet_id;
    
    RETURN v_wallet_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION insert_wallet_with_encrypted_key_pair TO authenticated;

-- Create function to get wallets by tags
CREATE OR REPLACE FUNCTION get_wallets_by_tags(
    p_tags text[]
) RETURNS SETOF wallets AS $$
BEGIN
    RETURN QUERY
    SELECT * FROM wallets
    WHERE user_id = auth.uid()
    AND tags && p_tags  -- && operator checks for array overlap
    ORDER BY created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION get_wallets_by_tags TO authenticated;

-- Create function to update wallet tags
CREATE OR REPLACE FUNCTION update_wallet_tags(
    p_wallet_id uuid,
    p_tags text[]
) RETURNS void AS $$
BEGIN
    UPDATE wallets
    SET tags = COALESCE(p_tags, '{}'),
        updated_at = now()
    WHERE id = p_wallet_id
    AND user_id = auth.uid();
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Wallet not found or not owned by user';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION update_wallet_tags TO authenticated;

-- Create function to add tags to wallet (append to existing)
CREATE OR REPLACE FUNCTION add_wallet_tags(
    p_wallet_id uuid,
    p_new_tags text[]
) RETURNS void AS $$
BEGIN
    UPDATE wallets
    SET tags = array_cat(tags, p_new_tags),
        updated_at = now()
    WHERE id = p_wallet_id
    AND user_id = auth.uid();
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Wallet not found or not owned by user';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION add_wallet_tags TO authenticated;

-- Create function to remove tags from wallet
CREATE OR REPLACE FUNCTION remove_wallet_tags(
    p_wallet_id uuid,
    p_tags_to_remove text[]
) RETURNS void AS $$
BEGIN
    UPDATE wallets
    SET tags = ARRAY(
        SELECT unnest(tags) 
        EXCEPT 
        SELECT unnest(p_tags_to_remove)
    ),
    updated_at = now()
    WHERE id = p_wallet_id
    AND user_id = auth.uid();
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Wallet not found or not owned by user';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION remove_wallet_tags TO authenticated;