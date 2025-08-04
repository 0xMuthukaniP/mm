'use client'

import { createClient } from '@/lib/supabase/client'
import { createContext, useContext, useEffect, useState } from 'react'

type SupabaseContextType = {
    supabase: ReturnType<typeof createClient>
    isLoading: boolean
}

const SupabaseContext = createContext<SupabaseContextType | undefined>(undefined)

export function SupabaseProvider({ children }: { children: React.ReactNode }) {
    const [supabase] = useState(() => createClient())
    const [isLoading, setIsLoading] = useState(true)

    useEffect(() => {
        const init = async () => {
            // Initialize the client and wait for auth to be ready
            try {
                const { data } = await supabase.auth.getSession()
                if (!data.session) {
                    // Handle non-authenticated state if needed
                }
            } catch (error) {
                console.error('Error initializing Supabase client:', error)
            } finally {
                setIsLoading(false)
            }
        }

        init()
    }, [supabase])

    return (
        <SupabaseContext.Provider
            value={{
                supabase,
                isLoading
            }}
        >
            {children}
        </SupabaseContext.Provider>
    )
}

export const useSupabase = () => {
    const context = useContext(SupabaseContext)
    if (context === undefined) {
        throw new Error('useSupabase must be used within a SupabaseProvider')
    }
    return context
} 