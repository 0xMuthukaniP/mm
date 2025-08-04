-- Migration to add a test user for development and testing purposes

-- This function creates a test user if it doesn't exist already
-- It will be executed as part of the migration
CREATE OR REPLACE FUNCTION create_test_user()
RETURNS VOID AS $$
DECLARE
    test_user_id UUID := 'd3fcdc48-f322-4816-9b7c-d65178511313'; -- Use a fixed UUID for consistency
    test_user_email TEXT := 'test@stardust.com';
    test_user_password TEXT := 'stardust';
    test_user_hashed_password TEXT;
BEGIN
    -- Check if the test user already exists
    SELECT id INTO test_user_id FROM auth.users WHERE email = test_user_email;
    
    -- If the user doesn't exist, create it
    IF test_user_id IS NULL THEN
        -- Set a fixed ID for the test user
        test_user_id := 'd3fcdc48-f322-4816-9b7c-d65178511313';
        
        -- Generate a hashed password (using Supabase's pgcrypto extension)
        test_user_hashed_password := crypt(test_user_password, gen_salt('bf'));
        
        -- Insert the user into auth.users table
        INSERT INTO auth.users (
            id,
            instance_id,
            email,
            encrypted_password,
            email_confirmed_at,
            created_at,
            updated_at,
            aud,
            role,
            raw_app_meta_data,
            raw_user_meta_data,
            is_super_admin,
            confirmation_token
        ) VALUES (
            test_user_id,
            '00000000-0000-0000-0000-000000000000',
            test_user_email,
            test_user_hashed_password,
            NOW(),
            NOW(),
            NOW(),
            'authenticated',
            'authenticated',
            '{"provider":"email","providers":["email"]}',
            '{}',
            FALSE,
            ''
        );
        
        -- Create a new auth.identities entry for the user
        -- Make sure to include provider_id which was missing
        INSERT INTO auth.identities (
            id,
            user_id,
            identity_data,
            provider,
            provider_id,
            last_sign_in_at,
            created_at,
            updated_at
        ) VALUES (
            gen_random_uuid(),
            test_user_id,
            jsonb_build_object('sub', test_user_id, 'email', test_user_email),
            'email',
            test_user_email,
            NOW(),
            NOW(),
            NOW()
        );
        
        -- Log that we created the test user
        RAISE NOTICE 'Created test user with ID: %', test_user_id;
    ELSE
        -- Update the password for the existing user
        UPDATE auth.users
        SET encrypted_password = crypt(test_user_password, gen_salt('bf')),
            updated_at = NOW()
        WHERE id = test_user_id;
        
        -- Log that we updated the test user
        RAISE NOTICE 'Updated password for existing test user with ID: %', test_user_id;
    END IF;
    
    -- Create a default wallet group for the test user if it doesn't exist
    INSERT INTO public.wallet_groups (
        name,
        user_id,
        created_at,
        updated_at
    )
    SELECT 
        '默认分组',
        test_user_id,
        NOW(),
        NOW()
    WHERE NOT EXISTS (
        SELECT 1 FROM public.wallet_groups WHERE user_id = test_user_id AND name = 'Default Group'
    );
    
    -- Refresh Supabase permissions
    -- This ensures the new user has the correct RLS permissions
    PERFORM auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Execute the function to create the test user
SELECT create_test_user();

-- Drop the function after it has been executed
DROP FUNCTION IF EXISTS create_test_user();

-- Add a comment to explain the migration
COMMENT ON DATABASE postgres IS 'Migration 20250511175700: Added a test user for development and testing purposes'; 