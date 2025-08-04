import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import path from 'path'

// Load environment variables from the root .env file
dotenv.config({ path: path.resolve(process.cwd(), '../../.env') })

// Supabase configuration
const supabaseUrl = process.env.SUPABASE_URL || 'https://supabase.starstarlight.work'
// Specifically use the service role key
const supabaseServiceKey = process.env.SUPABASE_SERVICE_KEY

if (!supabaseUrl || !supabaseServiceKey) {
  console.error('Missing Supabase URL or SERVICE key in environment variables')
  console.error('Make sure SUPABASE_SERVICE_KEY is defined in your .env file')
  process.exit(1)
}

// Create Supabase client with service role key
export const supabase = createClient(supabaseUrl, supabaseServiceKey, {
  auth: {
    autoRefreshToken: false,
    persistSession: false
  }
})

/**
 * Get user ID for test@stardust.com, creating the user if it doesn't exist
 */
export async function getUserId(): Promise<string> {
  try {
    const testEmail = 'test@stardust.com'

    // First try to find the user with the test email
    const { data: existingUsers, error: userError } = await supabase.auth.admin.listUsers({})

    if (userError) {
      console.error('Error searching for users:', userError)
      throw userError
    }

    // Find the test user if it exists
    const testUser = existingUsers?.users.find(user => user.email === testEmail)

    if (testUser) {
      // Update the existing user's password to 'stardust' using password_hash
      await supabase.auth.admin.updateUserById(testUser.id, { password: 'stardust' })
      return testUser.id
    }

    const { data: newUser, error: createError } = await supabase.auth.admin.createUser({
      email: testEmail,
      password: 'stardust',
      email_confirm: true
    })

    if (createError) {
      throw createError
    }

    if (newUser?.user) {
      return newUser.user.id
    }

    throw new Error('Failed to create or find user')
  } catch (error) {
    const hardcodedUserId = '00000000-0000-0000-0000-000000000000'
    return hardcodedUserId
  }
}
