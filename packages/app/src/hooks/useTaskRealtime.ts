import { createClient } from '@/utils/supabase/client'
import { Task, TaskLog } from '@stardust-labs/shared'
import { RealtimeChannel } from '@supabase/supabase-js'
import { useCallback, useEffect, useRef, useState } from 'react'
import { toast } from 'sonner'

interface UseTaskRealtimeProps {
    taskId: number
    initialTask: Task | null
}

interface UseTaskRealtimeResult {
    task: Task | null
    isRealtime: boolean
    refreshTask: () => Promise<void>
}

/**
 * Hook to subscribe to real-time updates for a task, its states, and its logs
 */
export function useTaskRealtime({
    taskId,
    initialTask
}: UseTaskRealtimeProps): UseTaskRealtimeResult {
    const [task, setTask] = useState<Task | null>(initialTask)
    const [isRealtime, setIsRealtime] = useState<boolean>(false)
    const supabase = createClient()
    const realtimeChannelRef = useRef<RealtimeChannel | null>(null)
    const processedLogIdsRef = useRef<Set<number>>(new Set())
    const processingTaskUpdateRef = useRef<boolean>(false)

    // Initialize processed log IDs from initial task
    useEffect(() => {
        if (initialTask?.logs) {
            const logIds = initialTask.logs
                .map(log => log.id)
                .filter((id): id is number => id !== undefined)

            processedLogIdsRef.current = new Set(logIds)
        }
    }, [initialTask])

    // Fetch the complete task data
    const refreshTask = useCallback(async () => {
        if (!taskId || processingTaskUpdateRef.current) return

        processingTaskUpdateRef.current = true

        try {
            // Fetch task from Supabase using the RPC function
            const { data, error } = await supabase.rpc('get_my_task_by_id', {
                p_task_id: taskId
            })

            if (error) {
                throw error
            }

            if (!data) {
                throw new Error('Task not found')
            }

            // Extract task and states from the returned JSON
            const taskData = data.task
            const statesData = data.states || []

            // Map logs from all states into a single array
            const logsData = statesData.flatMap((state: any) => state.logs || [])

            // Update the processed log IDs set
            logsData.forEach((log: TaskLog) => {
                if (log.id) processedLogIdsRef.current.add(log.id)
            })

            // Process data and add title if not present
            const processedTask = {
                ...taskData,
                title: taskData.metadata?.description || `Task #${taskData.id}`,
                states: statesData,
                logs: logsData
            } as Task

            setTask(processedTask)
        } catch (error: any) {
            console.error('Failed to load task:', error)
            toast.error('加载任务失败', {
                description: error.message || '无法获取任务详情，请重试',
                duration: 3000
            })
        } finally {
            processingTaskUpdateRef.current = false
        }
    }, [taskId, supabase])

    // Helper to show the real-time indicator
    const showRealtimeIndicator = useCallback(() => {
        setIsRealtime(true)
        // Clear real-time indicator after 2 seconds
        setTimeout(() => {
            setIsRealtime(false)
        }, 2000)
    }, [])

    // Subscribe to real-time updates
    useEffect(() => {
        if (!taskId) return

        // Clean up any existing subscription
        if (realtimeChannelRef.current) {
            realtimeChannelRef.current.unsubscribe()
        }

        console.log(`Setting up realtime channel for task ${taskId}`)

        // Create a new real-time subscription
        const channel = supabase
            .channel(`task-${taskId}-realtime`)
            // Listen for task updates
            .on(
                'postgres_changes',
                {
                    event: 'UPDATE',
                    schema: 'public',
                    table: 'tasks',
                    filter: `id=eq.${taskId}`
                },
                async () => {
                    console.log('Task updated - refreshing complete task')
                    showRealtimeIndicator()
                    await refreshTask()
                }
            )
            // Listen for new task states
            .on(
                'postgres_changes',
                {
                    event: 'INSERT',
                    schema: 'public',
                    table: 'task_states',
                    filter: `task_id=eq.${taskId}`
                },
                async () => {
                    console.log('New state added - refreshing complete task')
                    showRealtimeIndicator()
                    await refreshTask()
                }
            )
            // Listen for updated task states
            .on(
                'postgres_changes',
                {
                    event: 'UPDATE',
                    schema: 'public',
                    table: 'task_states',
                    filter: `task_id=eq.${taskId}`
                },
                async () => {
                    console.log('State updated - refreshing complete task')
                    showRealtimeIndicator()
                    await refreshTask()
                }
            )
            // Listen for new task logs
            .on(
                'postgres_changes',
                {
                    event: 'INSERT',
                    schema: 'public',
                    table: 'task_logs'
                },
                async (payload) => {
                    const newLog = payload.new as TaskLog

                    // Skip if no task_state_id (shouldn't happen)
                    if (!newLog.task_state_id) return

                    // Check if this log belongs to our task
                    const belongsToThisTask = task?.states?.some(
                        state => state.id === newLog.task_state_id
                    )

                    if (!belongsToThisTask) return

                    // Skip if we've already processed this log or if it doesn't have an ID
                    if (!newLog.id || processedLogIdsRef.current.has(newLog.id)) {
                        return
                    }

                    console.log('New log received:', newLog)
                    showRealtimeIndicator()

                    // Add to our tracking set to prevent duplicates
                    processedLogIdsRef.current.add(newLog.id)

                    // Update the task with the new log
                    setTask(prevTask => {
                        if (!prevTask) return null

                        return {
                            ...prevTask,
                            logs: [...(prevTask.logs || []), newLog]
                        }
                    })
                }
            )
            .subscribe((status) => {
                console.log(`Subscription status: ${status}`)
            })

        realtimeChannelRef.current = channel

        // Initial task load
        refreshTask()

        // Cleanup function to unsubscribe when component unmounts
        return () => {
            console.log('Cleaning up subscription')
            channel.unsubscribe()
        }
    }, [taskId, supabase, refreshTask, showRealtimeIndicator])

    return { task, isRealtime, refreshTask }
} 