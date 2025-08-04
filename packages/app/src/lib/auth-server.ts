import { createServerClient as createSupabaseServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'
import { redirect } from 'next/navigation'

export async function createServerClient() {
  const cookieStore = await cookies()

  return createSupabaseServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll()
        },
        setAll(cookiesToSet) {
          try {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options)
            )
          } catch {
            // The `setAll` method was called from a Server Component.
            // This can be ignored if you have middleware refreshing
            // user sessions.
          }
        }
      }
    }
  )
}

// Server-side authentication checks
export async function checkServerSession() {
  const supabase = await createServerClient()
  const { data } = await supabase.auth.getUser()
  return data?.user ? (await supabase.auth.getSession()).data.session : null
}

// Middleware-like functions to protect routes
export async function requireAuth() {
  const session = await checkServerSession()

  if (!session) {
    // Current path to redirect back after login
    const currentPath = '/dashboard' // Default fallback
    return redirect(`/signin?returnTo=${encodeURIComponent(currentPath)}`)
  }

  return session
}

export async function requireGuest() {
  const session = await checkServerSession()

  if (session) {
    return redirect('/dashboard')
  }

  return null
}
