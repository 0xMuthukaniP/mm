-- Drop existing objects if they exist (in correct order)
DROP FUNCTION IF EXISTS cleanup_old_wallet_balances(INTEGER);
DROP FUNCTION IF EXISTS get_wallet_balance_last_updated(UUID, TEXT);
DROP FUNCTION IF EXISTS batch_upsert_wallet_balances(JSONB);
DROP FUNCTION IF EXISTS get_wallet_balances_by_network(TEXT, UUID[]);
DROP FUNCTION IF EXISTS upsert_wallet_balance(UUID, TEXT, DECIMAL, JSONB);

-- Only drop policy and indexes if table exists
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'wallet_balances') THEN
        DROP POLICY IF EXISTS "Users can only access their own wallet balances" ON wallet_balances;
        DROP INDEX IF EXISTS idx_wallet_balances_last_updated;
        DROP INDEX IF EXISTS idx_wallet_balances_wallet_network;
    END IF;
END $$;

DROP TABLE IF EXISTS wallet_balances;

-- Create wallet balances table for network-specific balance storage
CREATE TABLE wallet_balances (
    id SERIAL PRIMARY KEY,
    wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
    network TEXT NOT NULL CHECK (network IN ('mainnet', 'devnet')),
    sol_balance DECIMAL(20,9) DEFAULT 0,
    token_balances JSONB DEFAULT '{}',
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Ensure unique wallet-network combination
    UNIQUE(wallet_id, network)
);

-- Create index for faster lookups
CREATE INDEX idx_wallet_balances_wallet_network ON wallet_balances(wallet_id, network);
CREATE INDEX idx_wallet_balances_last_updated ON wallet_balances(last_updated);

-- Enable RLS
ALTER TABLE wallet_balances ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
CREATE POLICY "Users can only access their own wallet balances"
ON wallet_balances FOR ALL
USING (
    wallet_id IN (
        SELECT id FROM wallets WHERE user_id = auth.uid()
    )
);

-- Function to upsert wallet balance
CREATE OR REPLACE FUNCTION upsert_wallet_balance(
    p_wallet_id UUID,
    p_network TEXT,
    p_sol_balance DECIMAL,
    p_token_balances JSONB DEFAULT '{}'
) RETURNS void AS $$
BEGIN
    INSERT INTO wallet_balances (wallet_id, network, sol_balance, token_balances, last_updated)
    VALUES (p_wallet_id, p_network, p_sol_balance, p_token_balances, NOW())
    ON CONFLICT (wallet_id, network)
    DO UPDATE SET
        sol_balance = EXCLUDED.sol_balance,
        token_balances = EXCLUDED.token_balances,
        last_updated = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get wallet balances for a specific network
CREATE OR REPLACE FUNCTION get_wallet_balances_by_network(
    p_network TEXT,
    p_wallet_ids UUID[] DEFAULT NULL
) RETURNS TABLE (
    wallet_id UUID,
    network TEXT,
    sol_balance DECIMAL,
    token_balances JSONB,
    last_updated TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        wb.wallet_id,
        wb.network,
        wb.sol_balance,
        wb.token_balances,
        wb.last_updated
    FROM wallet_balances wb
    INNER JOIN wallets w ON wb.wallet_id = w.id
    WHERE wb.network = p_network
    AND (p_wallet_ids IS NULL OR wb.wallet_id = ANY(p_wallet_ids))
    AND w.user_id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to batch update wallet balances
CREATE OR REPLACE FUNCTION batch_upsert_wallet_balances(
    p_balances JSONB
) RETURNS void AS $$
DECLARE
    balance_record JSONB;
BEGIN
    -- p_balances should be an array of objects with: wallet_id, network, sol_balance, token_balances
    FOR balance_record IN SELECT * FROM jsonb_array_elements(p_balances)
    LOOP
        PERFORM upsert_wallet_balance(
            (balance_record->>'wallet_id')::UUID,
            (balance_record->>'network')::TEXT,
            (balance_record->>'sol_balance')::DECIMAL,
            COALESCE(balance_record->'token_balances', '{}')
        );
    END LOOP;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get latest balance update time for a wallet
CREATE OR REPLACE FUNCTION get_wallet_balance_last_updated(
    p_wallet_id UUID,
    p_network TEXT
) RETURNS TIMESTAMP WITH TIME ZONE AS $$
DECLARE
    last_update TIMESTAMP WITH TIME ZONE;
BEGIN
    SELECT last_updated INTO last_update
    FROM wallet_balances
    WHERE wallet_id = p_wallet_id AND network = p_network;
    
    RETURN COALESCE(last_update, '1970-01-01'::TIMESTAMP WITH TIME ZONE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to clean old balance records (optional, for maintenance)
CREATE OR REPLACE FUNCTION cleanup_old_wallet_balances(
    p_days_to_keep INTEGER DEFAULT 30
) RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM wallet_balances
    WHERE last_updated < NOW() - INTERVAL '1 day' * p_days_to_keep;
    
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;