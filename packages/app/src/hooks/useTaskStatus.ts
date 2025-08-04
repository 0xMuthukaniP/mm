import { createClient } from '@/utils/supabase/client'
import { TaskStatus } from '@stardust-labs/shared'
import { RealtimeChannel } from '@supabase/supabase-js'
import { useCallback, useEffect, useRef, useState } from 'react'

interface UseTaskStatusProps {
    taskId: number | undefined
}

interface UseTaskStatusResult {
    status: TaskStatus | null
    isRealtime: boolean
    refreshStatus: () => Promise<void>
}

/**
 * Hook to subscribe to real-time status updates for a specific task
 */
export function useTaskStatus({ taskId }: UseTaskStatusProps): UseTaskStatusResult {
    const [status, setStatus] = useState<TaskStatus | null>(null)
    const [isRealtime, setIsRealtime] = useState<boolean>(false)
    const supabase = createClient()
    const realtimeChannelRef = useRef<RealtimeChannel | null>(null)

    // Fetch the current task status
    const refreshStatus = useCallback(async () => {
        if (!taskId) return

        try {
            const { data, error } = await supabase
                .from('tasks')
                .select('status')
                .eq('id', taskId)
                .single()

            if (error) {
                console.error('Failed to fetch task status:', error)
                return
            }

            if (data) {
                setStatus(data.status as TaskStatus)
            }
        } catch (error) {
            console.error('Error fetching task status:', error)
        }
    }, [taskId, supabase])

    // Helper to show the real-time indicator
    const showRealtimeIndicator = useCallback(() => {
        setIsRealtime(true)
        // Clear real-time indicator after 1 second
        setTimeout(() => {
            setIsRealtime(false)
        }, 1000)
    }, [])

    // Subscribe to real-time updates
    useEffect(() => {
        if (!taskId) {
            setStatus(null)
            return
        }

        // Initial fetch
        refreshStatus()

        // Clean up any existing subscription
        if (realtimeChannelRef.current) {
            realtimeChannelRef.current.unsubscribe()
        }

        // Create a new real-time subscription
        const channel = supabase
            .channel(`task-status-${taskId}`)
            .on(
                'postgres_changes',
                {
                    event: 'UPDATE',
                    schema: 'public',
                    table: 'tasks',
                    filter: `id=eq.${taskId}`
                },
                (payload) => {
                    const updatedTask = payload.new as { status: TaskStatus }
                    setStatus(updatedTask.status)
                    showRealtimeIndicator()
                }
            )
            .subscribe()

        realtimeChannelRef.current = channel

        return () => {
            if (realtimeChannelRef.current) {
                realtimeChannelRef.current.unsubscribe()
                realtimeChannelRef.current = null
            }
        }
    }, [taskId, supabase, refreshStatus, showRealtimeIndicator])

    return {
        status,
        isRealtime,
        refreshStatus
    }
} 