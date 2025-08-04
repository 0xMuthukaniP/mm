-- Add 'single-pump-swap' to the task_type enum
ALTER TYPE task_type ADD VALUE 'single-pump-swap';

COMMENT ON TYPE task_type IS 'Task types supported by the system. Updated to include single-pump-swap for individual pump.fun swap operations.'; 