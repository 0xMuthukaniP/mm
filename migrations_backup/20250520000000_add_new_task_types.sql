-- Migration to add new task types: batch-transfer and pump-amm-swap

-- Add new task types to the enum
ALTER TYPE task_type ADD VALUE 'batch-transfer';
ALTER TYPE task_type ADD VALUE 'pump-amm-swap';

-- Add comment to explain the new task types
COMMENT ON TYPE task_type IS 'Task types for the market maker system. Updated to include batch-transfer (批量转账) and pump-amm-swap (AMM交换) task types.';

-- Update comments on the tasks table to reflect new task types
COMMENT ON TABLE tasks IS 'Tasks table updated to support batch-transfer and pump-amm-swap operations';

-- Create function to validate batch-transfer task metadata
CREATE OR REPLACE FUNCTION validate_batch_transfer_metadata(
  p_metadata JSONB
) RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    p_metadata ? 'rpc_endpoint' AND
    (p_metadata ? 'mode') AND
    (p_metadata->>'mode' IN ('distribute', 'collect'))
  );
END;
$$ LANGUAGE plpgsql;

-- Create function to validate pump-amm-swap task metadata
CREATE OR REPLACE FUNCTION validate_pump_amm_swap_metadata(
  p_metadata JSONB
) RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    p_metadata ? 'rpc_endpoint'
  );
END;
$$ LANGUAGE plpgsql;

-- Add comments explaining the new task types
COMMENT ON FUNCTION validate_batch_transfer_metadata IS 'Validates metadata for batch-transfer tasks. Mode can be "distribute" (分发) or "collect" (收集).';
COMMENT ON FUNCTION validate_pump_amm_swap_metadata IS 'Validates metadata for pump-amm-swap tasks using PumpAmmSdk.';

-- Log the migration completion
DO $$
BEGIN
  RAISE NOTICE 'Migration completed: Added batch-transfer and pump-amm-swap task types';
END
$$; 
