import { createClient as createSupabaseClient } from '@/utils/supabase/client'
import { type Session, type User } from '@supabase/supabase-js'

// Create a Supabase client for use in client components
export const createClient = () => {
  return createSupabaseClient()
}

// Client-side authentication
export async function signIn(email: string, password: string) {
  const supabase = createClient()
  return supabase.auth.signInWithPassword({
    email,
    password
  })
}

export async function signUp(email: string, password: string) {
  const supabase = createClient()
  return supabase.auth.signUp({
    email,
    password,
    options: {
      emailRedirectTo: `${window.location.origin}/auth/callback`,
      data: {
        email_confirmed: false
      }
    }
  })
}

export async function signOut() {
  const supabase = createClient()
  return supabase.auth.signOut()
}

export async function updatePassword(password: string) {
  const supabase = createClient()
  return supabase.auth.updateUser({
    password
  })
}

export async function getSession(): Promise<Session | null> {
  const supabase = createClient()
  const { data, error } = await supabase.auth.getSession()
  if (error) {
    console.error('Error getting session:', error.message)
    return null
  }
  return data.session
}

export async function getUser(): Promise<User | null> {
  const supabase = createClient()
  const { data, error } = await supabase.auth.getUser()
  if (error) {
    console.error('Error getting user:', error.message)
    return null
  }
  return data.user
}
