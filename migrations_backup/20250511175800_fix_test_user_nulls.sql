-- Migration to fix NULL values in test user that are causing login issues

-- Update the test user to set empty strings for nullable text columns that should not be NULL
UPDATE auth.users
SET 
    confirmation_token = COALESCE(confirmation_token, ''),
    email_change = COALESCE(email_change, ''),
    email_change_token_new = COALESCE(email_change_token_new, ''),
    email_change_token_current = COALESCE(email_change_token_current, ''),
    recovery_token = COALESCE(recovery_token, ''),
    phone_change = COALESCE(phone_change, ''),
    phone_change_token = COALESCE(phone_change_token, ''),
    reauthentication_token = COALESCE(reauthentication_token, '')
WHERE id = 'd3fcdc48-f322-4816-9b7c-d65178511313' 
AND email = 'test@stardust.com';

-- Add comment to describe the migration
COMMENT ON DATABASE postgres IS 'Migration 20250511175800: Fixed NULL values in test user record causing login issues'; 