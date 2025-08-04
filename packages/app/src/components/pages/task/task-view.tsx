'use client'

import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger
} from '@/components/ui/alert-dialog'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@/components/ui/collapsible'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow
} from '@/components/ui/table'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { useTaskRealtime } from '@/hooks/useTaskRealtime'
import { createClient } from '@/utils/supabase/client'
import { Task, TaskLog, TaskStatus, TaskType } from '@stardust-labs/shared'
import {
  AlertCircle,
  AlertTriangle,
  ArrowLeft,
  CheckCircle2,
  ChevronDown,
  Clock,
  Copy,
  ExternalLink,
  Info,
  LayoutList,
  Loader2,
  Pause,
  Play,
  RefreshCw,
  StopCircle,
  Trash,
  XCircle
} from 'lucide-react'
import { useParams, useRouter } from 'next/navigation'
import { useEffect, useState } from 'react'
import { toast } from 'sonner'
import { TaskLogsView } from './task-logs-view'

// Helper functions for transaction links and network detection
const detectNetworkFromRpc = (rpcEndpoint?: string): 'mainnet' | 'devnet' | 'unknown' => {
  if (!rpcEndpoint) return 'unknown'
  
  if (rpcEndpoint.includes('devnet')) {
    return 'devnet'
  } else if (rpcEndpoint.includes('mainnet') || rpcEndpoint.includes('api.mainnet-beta.solana.com')) {
    return 'mainnet'
  } else {
    return 'mainnet' // Default to mainnet for most endpoints
  }
}

const getSolscanUrl = (txId: string, network: 'mainnet' | 'devnet' | 'unknown'): string => {
  const cluster = network === 'devnet' ? '?cluster=devnet' : ''
  return `https://solscan.io/tx/${txId}${cluster}`
}

const getExplorerUrl = (txId: string, network: 'mainnet' | 'devnet' | 'unknown'): string => {
  const cluster = network === 'devnet' ? '?cluster=devnet' : ''
  return `https://explorer.solana.com/tx/${txId}${cluster}`
}

const shortenTxId = (txId: string): string => {
  return `${txId.slice(0, 8)}...${txId.slice(-8)}`
}

const copyToClipboard = async (text: string) => {
  try {
    await navigator.clipboard.writeText(text)
    toast.success('已复制到剪贴板')
  } catch (error) {
    toast.error('复制失败')
  }
}

// Alias LogEntry for backwards compatibility
type LogEntry = TaskLog

export function TaskDetailView() {
  const router = useRouter()
  const params = useParams()
  const taskId = parseInt(params.id as string, 10)
  const [loading, setLoading] = useState<boolean>(true)
  const [activeTab, setActiveTab] = useState<string>('overview')
  const supabase = createClient()

  // Load the initial task data
  const loadInitialTask = async () => {
    setLoading(true)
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

      // Process data and add title if not present
      const processedTask = {
        ...taskData,
        title: taskData.metadata?.description || `Task #${taskData.id}`,
        states: statesData,
        logs: logsData
      } as Task

      return processedTask
    } catch (error) {
      console.error('Failed to load task:', error)
      toast.error('加载任务失败', {
        description: '无法获取任务详情，请重试',
        duration: 3000
      })
      return null
    } finally {
      setLoading(false)
    }
  }

  // Get initial task data
  const [initialTask, setInitialTask] = useState<Task | null>(null)
  useEffect(() => {
    const fetchInitialTask = async () => {
      const task = await loadInitialTask()
      setInitialTask(task)
    }
    fetchInitialTask()
  }, [taskId])

  // Use the task realtime hook
  const { task, isRealtime, refreshTask } = useTaskRealtime({
    taskId,
    initialTask
  })

  // Go back to task list
  const handleBack = () => {
    router.push('/tasks')
  }

  // Task actions with Supabase integration
  const pauseTask = async () => {
    try {
      // Call Supabase RPC to pause the task
      const { error } = await supabase.rpc('pause_task', { p_task_id: taskId })

      if (error) throw error

      toast.info(`已暂停任务 #${taskId}`, {
        description: '您可以随时恢复此任务',
        duration: 3000
      })

      // Refetch task data
      refreshTask()
    } catch (error) {
      console.error('Error pausing task:', error)
      toast.error('暂停任务失败', {
        description: '请稍后重试',
        duration: 3000
      })
    }
  }

  const resumeTask = async () => {
    try {
      // Call Supabase RPC to resume the task
      const { error } = await supabase.rpc('resume_task', { p_task_id: taskId })

      if (error) throw error

      toast.success(`已恢复任务 #${taskId}`, {
        description: '任务将继续执行',
        duration: 3000
      })

      // Refetch task data
      refreshTask()
    } catch (error) {
      console.error('Error resuming task:', error)
      toast.error('恢复任务失败', {
        description: '请稍后重试',
        duration: 3000
      })
    }
  }

  const stopTask = async () => {
    try {
      // Call Supabase RPC to stop/cancel the task
      const { error } = await supabase.rpc('cancel_task', { p_task_id: taskId })

      if (error) throw error

      toast.warning(`已停止任务 #${taskId}`, {
        description: '任务已被终止，无法恢复',
        duration: 3000
      })

      // Refetch task data
      refreshTask()
    } catch (error) {
      console.error('Error stopping task:', error)
      toast.error('停止任务失败', {
        description: '请稍后重试',
        duration: 3000
      })
    }
  }

  const retryTask = async () => {
    try {
      // Call Supabase RPC to retry the task
      const { error } = await supabase.rpc('retry_task', { p_task_id: taskId })

      if (error) throw error

      toast.info(`正在重试任务 #${taskId}`, {
        description: '系统将尝试重新执行该任务',
        duration: 3000
      })

      // Refetch task data
      refreshTask()
    } catch (error) {
      console.error('Error retrying task:', error)
      toast.error('重试任务失败', {
        description: '请稍后重试',
        duration: 3000
      })
    }
  }

  const deleteTask = async () => {
    try {
      // First delete task states
      const { error: statesError } = await supabase
        .from('task_states')
        .delete()
        .eq('task_id', taskId)

      if (statesError) throw statesError

      // Then delete the task itself
      const { error: taskError } = await supabase.from('tasks').delete().eq('id', taskId)

      if (taskError) throw taskError

      toast.success(`已删除任务 #${taskId}`, {
        description: '任务记录已被删除',
        duration: 3000
      })

      router.push('/tasks')
    } catch (error) {
      console.error('Error deleting task:', error)
      toast.error('删除任务失败', {
        description: '请稍后重试',
        duration: 3000
      })
    }
  }

  // If task not found, show error
  if (!task && !loading) {
    return (
      <div className='container py-6 px-4'>
        <Button variant='outline' onClick={handleBack} className='mb-6'>
          <ArrowLeft className='mr-2 h-4 w-4' /> 返回任务列表
        </Button>

        <Card>
          <CardContent className='flex flex-col items-center justify-center py-12'>
            <AlertCircle className='h-12 w-12 text-muted-foreground mb-4' />
            <h2 className='text-xl font-semibold mb-2'>未找到任务</h2>
            <p className='text-muted-foreground'>任务 #{taskId} 不存在或已被删除</p>
            <Button onClick={handleBack} className='mt-6'>
              返回任务列表
            </Button>
          </CardContent>
        </Card>
      </div>
    )
  }

  // Fix type error in renderTypeBadge
  const renderTypeBadgeWithDefault = (type: TaskType | undefined) => {
    if (!type) {
      return <Badge variant='secondary'>未知类型</Badge>
    }
    return renderTypeBadge(type)
  }

  // Fix type error in renderStatusBadge
  const renderStatusBadgeWithDefault = (status: TaskStatus | undefined) => {
    if (!status) {
      return <Badge variant='outline'>未知</Badge>
    }
    return renderStatusBadge(status)
  }

  // Render task status badge
  const renderStatusBadge = (status: TaskStatus) => {
    switch (status) {
      case 'SUBMITTED':
        return (
          <Badge variant='outline' className='flex items-center gap-1'>
            <Clock className='h-3.5 w-3.5' />
            <span>已提交</span>
          </Badge>
        )
      case 'QUEUED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-blue-500 bg-blue-50'>
            <Clock className='h-3.5 w-3.5' />
            <span>排队中</span>
          </Badge>
        )
      case 'IN_PROGRESS':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-amber-500 bg-amber-50'>
            <RefreshCw className='h-3.5 w-3.5 animate-spin' />
            <span>处理中</span>
          </Badge>
        )
      case 'PARTIALLY_COMPLETED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-lime-600 bg-lime-50'>
            <CheckCircle2 className='h-3.5 w-3.5' />
            <span>部分完成</span>
          </Badge>
        )
      case 'PAUSED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-indigo-500 bg-indigo-50'>
            <Pause className='h-3.5 w-3.5' />
            <span>已暂停</span>
          </Badge>
        )
      case 'ERRORED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-red-500 bg-red-50'>
            <AlertCircle className='h-3.5 w-3.5' />
            <span>错误</span>
          </Badge>
        )
      case 'RETRYING':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-orange-500 bg-orange-50'>
            <RefreshCw className='h-3.5 w-3.5' />
            <span>重试中</span>
          </Badge>
        )
      case 'SUCCESS':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-green-500 bg-green-50'>
            <CheckCircle2 className='h-3.5 w-3.5' />
            <span>成功</span>
          </Badge>
        )
      case 'STOPPED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-slate-500 bg-slate-50'>
            <StopCircle className='h-3.5 w-3.5' />
            <span>已停止</span>
          </Badge>
        )
      case 'CANCELLED':
        return (
          <Badge variant='outline' className='flex items-center gap-1 text-purple-500 bg-purple-50'>
            <StopCircle className='h-3.5 w-3.5' />
            <span>已取消</span>
          </Badge>
        )
      default:
        return <Badge variant='outline'>未知</Badge>
    }
  }

  // Render task type badge
  const renderTypeBadge = (type: TaskType) => {
    switch (type) {
      case 'token-release':
        return <Badge variant='secondary'>代币发行</Badge>
      case 'token-snipe':
        return <Badge variant='secondary'>代币狙击</Badge>
      case 'batch-buy':
        return <Badge variant='secondary'>批量买入</Badge>
      case 'batch-sell':
        return <Badge variant='secondary'>批量卖出</Badge>
      case 'auto-maker':
        return <Badge variant='secondary'>自动做市</Badge>
      case 'random-trading':
        return <Badge variant='secondary'>随机交易</Badge>
      case 'address-gen':
        return <Badge variant='secondary'>新地址生成</Badge>
      case 'auto-transfer':
        return <Badge variant='secondary'>自动转账</Badge>
      case 'sol-transfer':
        return <Badge variant='secondary'>SOL转账</Badge>
      case 'token-transfer':
        return <Badge variant='secondary'>代币转账</Badge>
      case 'script-execution':
        return <Badge variant='secondary'>脚本执行</Badge>
      default:
        return <Badge variant='secondary'>未知类型</Badge>
    }
  }

  // Format timestamp to locale string
  const formatTime = (timestamp: number) => {
    return new Date(timestamp).toLocaleString('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit'
    })
  }

  // Render log entry with appropriate styling
  const renderLogEntry = (log: LogEntry) => {
    let logIcon
    let logClass = ''

    switch (log.level) {
      case 'debug':
        logIcon = <Loader2 className='h-4 w-4 text-gray-500' />
        logClass = 'text-gray-500'
        break
      case 'info':
        logIcon = <Info className='h-4 w-4 text-blue-500' />
        logClass = 'text-blue-600'
        break
      case 'warning':
        logIcon = <AlertTriangle className='h-4 w-4 text-amber-500' />
        logClass = 'text-amber-600'
        break
      case 'error':
        logIcon = <XCircle className='h-4 w-4 text-red-500' />
        logClass = 'text-red-600'
        break
      default:
        logIcon = <Info className='h-4 w-4' />
    }

    return (
      <div className='py-2 px-1 border-b border-border/40 hover:bg-accent/10'>
        <div className='flex items-start gap-2'>
          <div className='mt-1'>{logIcon}</div>
          <div className='flex-1'>
            <div className='flex justify-between items-start'>
              <div className={`font-medium ${logClass}`}>{log.level.toUpperCase()}</div>
              <div className='text-xs text-muted-foreground'>{formatTime(log.timestamp)}</div>
            </div>
            <div className='mt-1'>{log.message}</div>

            {log.context && (
              <Collapsible className='mt-1'>
                <CollapsibleTrigger asChild>
                  <Button variant='ghost' size='sm' className='px-2 py-0 h-6 text-xs'>
                    详情 <ChevronDown className='h-3 w-3 ml-1' />
                  </Button>
                </CollapsibleTrigger>
                <CollapsibleContent>
                  <pre className='text-xs bg-muted p-2 rounded-md mt-1'>
                    {JSON.stringify(log.context, null, 2)}
                  </pre>
                </CollapsibleContent>
              </Collapsible>
            )}

            {log.stack && (
              <Collapsible className='mt-1'>
                <CollapsibleTrigger asChild>
                  <Button variant='ghost' size='sm' className='px-2 py-0 h-6 text-xs'>
                    堆栈信息 <ChevronDown className='h-3 w-3 ml-1' />
                  </Button>
                </CollapsibleTrigger>
                <CollapsibleContent>
                  <pre className='text-xs bg-muted p-2 rounded-md mt-1 whitespace-pre-wrap'>
                    {log.stack}
                  </pre>
                </CollapsibleContent>
              </Collapsible>
            )}
          </div>
        </div>
      </div>
    )
  }

  // If loading, show loading state
  if (loading) {
    return (
      <div className='container py-6 px-4 flex flex-col items-center justify-center min-h-[50vh]'>
        <Loader2 className='h-8 w-8 animate-spin text-primary' />
        <p className='mt-4 text-muted-foreground'>加载任务详情...</p>
      </div>
    )
  }

  return (
    <div className='container py-6 px-4'>
      <div className='flex items-center justify-between mb-6'>
        <Button variant='outline' onClick={handleBack} className='flex items-center'>
          <ArrowLeft className='mr-2 h-4 w-4' /> 返回任务列表
        </Button>

        <div className='flex items-center gap-2'>
          {task?.status === 'IN_PROGRESS' || task?.status === 'RETRYING' ? (
            <Button variant='outline' onClick={pauseTask}>
              <Pause className='mr-2 h-4 w-4' /> 暂停
            </Button>
          ) : null}

          {task?.status === 'PAUSED' ? (
            <Button variant='outline' onClick={resumeTask}>
              <Play className='mr-2 h-4 w-4' /> 恢复
            </Button>
          ) : null}

          {task?.status === 'ERRORED' ? (
            <Button variant='outline' onClick={retryTask}>
              <RefreshCw className='mr-2 h-4 w-4' /> 重试
            </Button>
          ) : null}

          {task?.status !== 'SUCCESS' &&
            task?.status !== 'STOPPED' &&
            task?.status !== 'CANCELLED' ? (
            <Button variant='outline' className='text-red-500' onClick={stopTask}>
              <StopCircle className='mr-2 h-4 w-4' /> 停止
            </Button>
          ) : null}

          <AlertDialog>
            <AlertDialogTrigger asChild>
              <Button variant='ghost' size='icon'>
                <Trash className='h-5 w-5' />
              </Button>
            </AlertDialogTrigger>
            <AlertDialogContent>
              <AlertDialogHeader>
                <AlertDialogTitle>确定要删除此任务吗？</AlertDialogTitle>
                <AlertDialogDescription>
                  此操作无法撤销。这将永久删除此任务及其所有相关数据。
                </AlertDialogDescription>
              </AlertDialogHeader>
              <AlertDialogFooter>
                <AlertDialogCancel>取消</AlertDialogCancel>
                <AlertDialogAction onClick={deleteTask} className='bg-red-500 hover:bg-red-600'>
                  删除
                </AlertDialogAction>
              </AlertDialogFooter>
            </AlertDialogContent>
          </AlertDialog>
        </div>
      </div>

      <div className='grid grid-cols-1 gap-4'>
        {/* Task overview card */}
        <Card>
          <CardHeader className='pb-2'>
            <div className='flex justify-between items-start'>
              <div>
                <CardTitle className='text-2xl'>{task?.title}</CardTitle>
                <div className='flex items-center gap-2 mt-2'>
                  <div>{renderStatusBadgeWithDefault(task?.status)}</div>
                  <div className='text-sm text-muted-foreground'>#{task?.id}</div>
                  <div>{renderTypeBadgeWithDefault(task?.type)}</div>
                </div>
              </div>

              <div className='flex items-center gap-3'>
                <div className='flex items-center space-x-1'>
                  <Clock className='h-4 w-4 text-muted-foreground' />
                  <span className='text-sm text-muted-foreground'>
                    创建于 {formatTime(task?.created_time || 0)}
                  </span>
                </div>
              </div>
            </div>
          </CardHeader>
          <CardContent>
            {task?.progress !== undefined && (
              <div className='mt-2 mb-4'>
                <div className='flex justify-between items-center mb-1'>
                  <span className='text-sm font-medium'>执行进度</span>
                  <span className='text-sm font-medium'>{task?.progress}%</span>
                </div>
                <div className='w-full bg-slate-200 dark:bg-slate-700 h-2 rounded-full overflow-hidden'>
                  <div
                    className={`h-full rounded-full ${task?.status === 'ERRORED'
                      ? 'bg-red-500'
                      : task?.status === 'SUCCESS'
                        ? 'bg-green-500'
                        : 'bg-amber-500'
                      }`}
                    style={{ width: `${task?.progress}%` }}
                  ></div>
                </div>
              </div>
            )}

            <Tabs
              defaultValue='overview'
              className='mb-4'
              value={activeTab}
              onValueChange={setActiveTab}
            >
              <TabsList className='grid grid-cols-2'>
                <TabsTrigger value='overview'>概览</TabsTrigger>
                <TabsTrigger value='timeline'>时间线</TabsTrigger>
              </TabsList>
              <TabsContent value='overview' className='mt-4'>
                <div className='flex flex-wrap gap-6 mb-4'>
                  <div className='p-3 bg-muted/30 rounded-lg'>
                    <h3 className='text-xs font-medium text-muted-foreground mb-2'>基本信息</h3>
                    <div className='grid grid-cols-2 gap-x-4 gap-y-1 text-xs'>
                      <div className='text-muted-foreground'>任务类型:</div>
                      <div>{renderTypeBadgeWithDefault(task?.type)}</div>

                      <div className='text-muted-foreground'>优先级:</div>
                      <div>{task?.priority}/10</div>

                      <div className='text-muted-foreground'>状态:</div>
                      <div>{renderStatusBadgeWithDefault(task?.status)}</div>

                      {task?.target_token && (
                        <>
                          <div className='text-muted-foreground'>目标代币:</div>
                          <div className='truncate max-w-[100px]'>{task?.target_token}</div>
                        </>
                      )}

                      {task?.error_count !== undefined && (
                        <>
                          <div className='text-muted-foreground'>错误次数:</div>
                          <div>
                            {task?.error_count}/{task?.max_retries || '∞'}
                          </div>
                        </>
                      )}
                    </div>
                  </div>

                  <div className='p-3 bg-muted/30 rounded-lg'>
                    <h3 className='text-xs font-medium text-muted-foreground mb-2'>时间信息</h3>
                    <div className='grid grid-cols-2 gap-x-4 gap-y-1 text-xs'>
                      <div className='text-muted-foreground'>创建时间:</div>
                      <div>{formatTime(task?.created_time || 0)}</div>

                      <div className='text-muted-foreground'>更新时间:</div>
                      <div>{formatTime(task?.updated_time || 0)}</div>

                      {task?.estimated_completion_time && (
                        <>
                          <div className='text-muted-foreground'>预计完成:</div>
                          <div>{formatTime(task?.estimated_completion_time)}</div>
                        </>
                      )}
                    </div>
                  </div>

                  {task?.metadata && Object.keys(task?.metadata).length > 0 && (
                    <div className='p-3 bg-muted/30 rounded-lg'>
                      <h3 className='text-xs font-medium text-muted-foreground mb-2'>元数据</h3>
                      <div className='grid grid-cols-2 gap-x-4 gap-y-1 text-xs'>
                        {task?.metadata?.wallets && task?.metadata?.wallets.length > 0 && (
                          <>
                            <div className='text-muted-foreground'>使用钱包:</div>
                            <div className='flex flex-wrap gap-1'>
                              {task?.metadata?.wallets.slice(0, 2).map((wallet, index) => (
                                <Badge key={index} variant='outline' className='text-xs'>
                                  {wallet.slice(0, 6)}...{wallet.slice(-4)}
                                </Badge>
                              ))}
                              {task?.metadata?.wallets.length > 2 && (
                                <Badge variant='outline' className='text-xs'>
                                  +{task?.metadata?.wallets.length - 2}
                                </Badge>
                              )}
                            </div>
                          </>
                        )}

                        {task?.metadata?.amount !== undefined && (
                          <>
                            <div className='text-muted-foreground'>数量:</div>
                            <div>{task?.metadata?.amount} SOL</div>
                          </>
                        )}

                        {task?.metadata?.slippage !== undefined && (
                          <>
                            <div className='text-muted-foreground'>滑点:</div>
                            <div>{task?.metadata?.slippage}%</div>
                          </>
                        )}

                        {task?.metadata?.repeat_count !== undefined && (
                          <>
                            <div className='text-muted-foreground'>重复次数:</div>
                            <div>{task?.metadata?.repeat_count}次</div>
                          </>
                        )}

                        {task?.metadata?.interval !== undefined && (
                          <>
                            <div className='text-muted-foreground'>间隔时间:</div>
                            <div>{task?.metadata?.interval / 1000}秒</div>
                          </>
                        )}
                      </div>
                    </div>
                  )}

                  {task?.result && (
                    <div className='p-3 bg-muted/30 rounded-lg'>
                      <h3 className='text-xs font-medium text-muted-foreground mb-2'>执行结果</h3>
                      <div className='grid grid-cols-2 gap-x-4 gap-y-1 text-xs'>
                        {task?.result?.success_count !== undefined && (
                          <>
                            <div className='text-muted-foreground'>成功操作:</div>
                            <div className='font-medium'>{task?.result?.success_count}</div>
                          </>
                        )}

                        {task?.result?.failed_count !== undefined && (
                          <>
                            <div className='text-muted-foreground'>失败操作:</div>
                            <div className='font-medium'>{task?.result?.failed_count}</div>
                          </>
                        )}

                        {task?.result?.total_amount !== undefined && (
                          <>
                            <div className='text-muted-foreground'>总金额:</div>
                            <div className='font-medium'>{task?.result?.total_amount} SOL</div>
                          </>
                        )}

                        {task?.result?.tx_ids && task?.result?.tx_ids.length > 0 && (
                          <>
                            <div className='text-muted-foreground'>交易数量:</div>
                            <div className='font-medium'>{task?.result?.tx_ids.length}</div>
                          </>
                        )}
                      </div>
                    </div>
                  )}

                  {/* Transaction Details Panel */}
                  {task?.result?.tx_ids && task?.result?.tx_ids.length > 0 && (
                    <div className='p-3 bg-muted/30 rounded-lg'>
                      <h3 className='text-xs font-medium text-muted-foreground mb-3'>交易详情</h3>
                      <div className='space-y-2'>
                        {task.result?.tx_ids?.map((txId, index) => {
                          const network = detectNetworkFromRpc(task.metadata?.rpc_endpoint as string)
                          const solscanUrl = getSolscanUrl(txId, network)
                          const explorerUrl = getExplorerUrl(txId, network)
                          
                          return (
                            <div key={index} className='flex items-center justify-between p-2 bg-background rounded border'>
                              <div className='flex items-center gap-2'>
                                <Badge variant='outline' className='text-xs'>
                                  TX {index + 1}
                                </Badge>
                                <code className='text-xs bg-muted px-2 py-1 rounded'>
                                  {shortenTxId(txId)}
                                </code>
                                <Badge variant={network === 'devnet' ? 'secondary' : 'default'} className='text-xs'>
                                  {network === 'devnet' ? 'Devnet' : 'Mainnet'}
                                </Badge>
                              </div>
                              
                              <div className='flex items-center gap-2'>
                                <Button
                                  size='sm'
                                  variant='ghost'
                                  onClick={() => copyToClipboard(txId)}
                                  className='h-8 px-2'
                                >
                                  <Copy className='h-3 w-3' />
                                </Button>
                                
                                <Button
                                  size='sm'
                                  variant='ghost'
                                  onClick={() => window.open(solscanUrl, '_blank')}
                                  className='h-8 px-2'
                                >
                                  <ExternalLink className='h-3 w-3 mr-1' />
                                  Solscan
                                </Button>
                                
                                <Button
                                  size='sm'
                                  variant='ghost'
                                  onClick={() => window.open(explorerUrl, '_blank')}
                                  className='h-8 px-2'
                                >
                                  <ExternalLink className='h-3 w-3 mr-1' />
                                  Explorer
                                </Button>
                              </div>
                            </div>
                          )
                        })}
                      </div>
                      
                      {task.result?.tx_ids && task.result.tx_ids.length > 1 && (
                        <div className='mt-3 pt-2 border-t border-border'>
                          <div className='flex items-center justify-between text-xs text-muted-foreground'>
                            <span>批量操作包含 {task.result.tx_ids.length} 个交易</span>
                            <Button
                              size='sm'
                              variant='ghost'
                              onClick={() => {
                                const allTxIds = task.result?.tx_ids?.join('\n') || ''
                                copyToClipboard(allTxIds)
                              }}
                              className='h-6 px-2 text-xs'
                            >
                              复制全部
                            </Button>
                          </div>
                        </div>
                      )}
                    </div>
                  )}
                </div>

                {/* Input Parameters Section */}
                <div className='mt-6 space-y-4'>
                  <div className='border rounded-lg'>
                    <div className='bg-muted/50 px-4 py-3 border-b'>
                      <h3 className='font-medium flex items-center gap-2'>
                        <Info className='h-4 w-4' />
                        任务输入参数
                      </h3>
                    </div>
                    <div className='p-4'>
                      {task?.states && task.states.length > 0 && task.states[0]?.req ? (
                        <div className='space-y-3'>
                          <div className='bg-muted/30 rounded-lg p-3'>
                            <h4 className='text-sm font-medium text-muted-foreground mb-2'>请求参数详情</h4>
                            <pre className='text-xs bg-background p-3 rounded border overflow-x-auto'>
                              {JSON.stringify(task.states[0].req, null, 2)}
                            </pre>
                          </div>
                          
                          {/* Extracted key parameters for better readability */}
                          <div className='grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4'>
                            {(task.states[0].req as any)?.source_wallet_address && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-1'>源钱包地址</h5>
                                <code className='text-xs bg-background p-2 rounded border block'>
                                  {(task.states[0].req as any).source_wallet_address}
                                </code>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.target_address && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-1'>目标地址</h5>
                                <code className='text-xs bg-background p-2 rounded border block'>
                                  {(task.states[0].req as any).target_address}
                                </code>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.amount && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-1'>转账数量</h5>
                                <div className='text-sm font-medium'>{(task.states[0].req as any).amount} SOL</div>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.recipients && (task.states[0].req as any).recipients.length > 0 && (
                              <div className='bg-muted/30 rounded-lg p-3 md:col-span-2 lg:col-span-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-2'>收款人列表</h5>
                                <div className='space-y-2'>
                                  {(task.states[0].req as any).recipients.slice(0, 3).map((recipient: any, index: number) => (
                                    <div key={index} className='flex items-center justify-between bg-background p-2 rounded border'>
                                      <code className='text-xs'>{recipient.address}</code>
                                      <Badge variant='outline' className='text-xs'>{recipient.amount} SOL</Badge>
                                    </div>
                                  ))}
                                  {(task.states[0].req as any).recipients.length > 3 && (
                                    <div className='text-xs text-muted-foreground text-center py-1'>
                                      还有 {(task.states[0].req as any).recipients.length - 3} 个收款人...
                                    </div>
                                  )}
                                </div>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.transaction_methods && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-2'>交易方法</h5>
                                <div className='flex flex-wrap gap-1'>
                                  {(task.states[0].req as any).transaction_methods.map((method: string, index: number) => (
                                    <Badge key={index} variant='secondary' className='text-xs'>
                                      {method.toUpperCase()}
                                    </Badge>
                                  ))}
                                </div>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.jito_tip_lamports && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-1'>Jito 小费</h5>
                                <div className='text-sm font-medium'>{(task.states[0].req as any).jito_tip_lamports} lamports</div>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.priority_fee_config && (
                              <div className='bg-muted/30 rounded-lg p-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-1'>优先级手续费</h5>
                                <div className='text-xs space-y-1'>
                                  {(task.states[0].req as any).priority_fee_config.unit_limit && (
                                    <div>单位限制: {(task.states[0].req as any).priority_fee_config.unit_limit}</div>
                                  )}
                                  {(task.states[0].req as any).priority_fee_config.unit_price && (
                                    <div>单位价格: {(task.states[0].req as any).priority_fee_config.unit_price}</div>
                                  )}
                                </div>
                              </div>
                            )}
                            
                            {(task.states[0].req as any)?.bloxroute_config && (
                              <div className='bg-muted/30 rounded-lg p-3 md:col-span-2 lg:col-span-3'>
                                <h5 className='text-xs font-medium text-muted-foreground mb-2'>BloxRoute 配置</h5>
                                <div className='grid grid-cols-1 md:grid-cols-3 gap-3'>
                                  <div className='bg-background p-2 rounded border'>
                                    <div className='text-xs text-muted-foreground'>认证令牌</div>
                                    <div className='text-sm font-medium'>
                                      {(task.states[0].req as any).bloxroute_config.auth_token ? '***已配置***' : '未配置'}
                                    </div>
                                  </div>
                                  
                                  {(task.states[0].req as any).bloxroute_config.tip_lamports !== undefined && (
                                    <div className='bg-background p-2 rounded border'>
                                      <div className='text-xs text-muted-foreground'>小费</div>
                                      <div className='text-sm font-medium'>{(task.states[0].req as any).bloxroute_config.tip_lamports} lamports</div>
                                    </div>
                                  )}
                                  
                                  {(task.states[0].req as any).bloxroute_config.front_running !== undefined && (
                                    <div className='bg-background p-2 rounded border'>
                                      <div className='text-xs text-muted-foreground'>抢跑保护</div>
                                      <Badge variant={(task.states[0].req as any).bloxroute_config.front_running ? 'default' : 'secondary'} className='text-xs'>
                                        {(task.states[0].req as any).bloxroute_config.front_running ? '启用' : '禁用'}
                                      </Badge>
                                    </div>
                                  )}
                                </div>
                              </div>
                            )}
                          </div>
                        </div>
                      ) : (
                        <div className='text-center py-8 text-muted-foreground'>
                          <Info className='h-8 w-8 mx-auto mb-2 opacity-50' />
                          <p>暂无输入参数信息</p>
                        </div>
                      )}
                    </div>
                  </div>

                  {/* Output Results Section */}
                  <div className='border rounded-lg'>
                    <div className='bg-muted/50 px-4 py-3 border-b'>
                      <h3 className='font-medium flex items-center gap-2'>
                        <CheckCircle2 className='h-4 w-4' />
                        任务输出结果
                      </h3>
                    </div>
                    <div className='p-4'>
                      {task?.states && task.states.length > 0 && task.states.find(state => state.res) ? (
                        <div className='space-y-3'>
                          {/* Find the latest state with results */}
                          {(() => {
                            const resultState = task.states.slice().reverse().find(state => state.res)
                            if (!resultState?.res) return null
                            
                            return (
                              <div className='space-y-3'>
                                <div className='bg-muted/30 rounded-lg p-3'>
                                  <h4 className='text-sm font-medium text-muted-foreground mb-2'>响应数据详情</h4>
                                  <pre className='text-xs bg-background p-3 rounded border overflow-x-auto'>
                                    {JSON.stringify(resultState.res, null, 2)}
                                  </pre>
                                </div>
                                
                                {/* Extracted key results for better readability */}
                                <div className='grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4'>
                                  {resultState.res.success !== undefined && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>执行状态</h5>
                                      <Badge variant={resultState.res.success ? 'default' : 'destructive'} className='text-sm'>
                                        {resultState.res.success ? '成功' : '失败'}
                                      </Badge>
                                    </div>
                                  )}
                                  
                                  {resultState.res.txIds && resultState.res.txIds.length > 0 && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>交易数量</h5>
                                      <div className='text-sm font-medium'>{resultState.res.txIds.length} 个交易</div>
                                    </div>
                                  )}
                                  
                                  {resultState.res.source_address && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>源地址</h5>
                                      <code className='text-xs bg-background p-1 rounded'>
                                        {resultState.res.source_address.slice(0, 8)}...{resultState.res.source_address.slice(-8)}
                                      </code>
                                    </div>
                                  )}
                                  
                                  {resultState.res.target_address && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>目标地址</h5>
                                      <code className='text-xs bg-background p-1 rounded'>
                                        {resultState.res.target_address.slice(0, 8)}...{resultState.res.target_address.slice(-8)}
                                      </code>
                                    </div>
                                  )}
                                  
                                  {resultState.res.amount_sol && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>转账金额</h5>
                                      <div className='text-sm font-medium'>{resultState.res.amount_sol} SOL</div>
                                    </div>
                                  )}
                                  
                                  {resultState.res.total_amount_sol && (
                                    <div className='bg-muted/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-1'>总金额</h5>
                                      <div className='text-sm font-medium'>{resultState.res.total_amount_sol} SOL</div>
                                    </div>
                                  )}
                                  
                                  {resultState.res.recipients && resultState.res.recipients.length > 0 && (
                                    <div className='bg-muted/30 rounded-lg p-3 md:col-span-2 lg:col-span-3'>
                                      <h5 className='text-xs font-medium text-muted-foreground mb-2'>收款结果</h5>
                                      <div className='space-y-2'>
                                        {resultState.res.recipients.slice(0, 3).map((recipient: any, index: number) => (
                                          <div key={index} className='flex items-center justify-between bg-background p-2 rounded border'>
                                            <code className='text-xs'>{recipient.address.slice(0, 8)}...{recipient.address.slice(-8)}</code>
                                            <Badge variant='outline' className='text-xs'>{recipient.amount} SOL</Badge>
                                          </div>
                                        ))}
                                        {resultState.res.recipients.length > 3 && (
                                          <div className='text-xs text-muted-foreground text-center py-1'>
                                            还有 {resultState.res.recipients.length - 3} 个收款结果...
                                          </div>
                                        )}
                                      </div>
                                    </div>
                                  )}
                                  
                                  {/* Token Release Specific Results */}
                                  {task?.type === 'token-release' && resultState.res.mint_address && (
                                    <div className='bg-green-50 dark:bg-green-950/30 rounded-lg p-3 md:col-span-2 lg:col-span-3 border border-green-200 dark:border-green-800'>
                                      <h5 className='text-xs font-medium text-green-800 dark:text-green-300 mb-3 flex items-center gap-1'>
                                        <CheckCircle2 className='h-4 w-4' />
                                        新Token创建成功
                                      </h5>
                                      
                                      <div className='grid grid-cols-1 md:grid-cols-2 gap-3'>
                                        <div className='space-y-3'>
                                          <div>
                                            <div className='text-xs text-green-700 dark:text-green-400 mb-1'>合约地址 (CA)</div>
                                            <div className='flex items-center gap-2 bg-background p-2 rounded border'>
                                              <code className='text-sm font-mono flex-1'>{resultState.res?.mint_address}</code>
                                              <Button
                                                size='sm'
                                                variant='ghost'
                                                onClick={() => copyToClipboard(resultState.res?.mint_address || '')}
                                                className='h-6 w-6 p-0'
                                              >
                                                <Copy className='h-3 w-3' />
                                              </Button>
                                            </div>
                                          </div>
                                          
                                          {resultState.res?.success_count && (
                                            <div>
                                              <div className='text-xs text-green-700 dark:text-green-400 mb-1'>成功操作数</div>
                                              <div className='text-sm font-medium'>{resultState.res.success_count}</div>
                                            </div>
                                          )}
                                          
                                          {resultState.res?.sniper_results && (
                                            <div>
                                              <div className='text-xs text-green-700 dark:text-green-400 mb-1'>狙击钱包数</div>
                                              <div className='text-sm font-medium'>{resultState.res.sniper_results.length}</div>
                                            </div>
                                          )}
                                        </div>
                                        
                                        <div className='space-y-2'>
                                          <div className='text-xs text-green-700 dark:text-green-400 mb-2'>快速链接</div>
                                          <div className='space-y-2'>
                                            <Button
                                              size='sm'
                                              variant='outline'
                                              className='w-full justify-start'
                                              onClick={() => {
                                                const network = detectNetworkFromRpc(task.metadata?.rpc_endpoint as string)
                                                const solscanUrl = `https://solscan.io/token/${resultState.res?.mint_address}${network === 'devnet' ? '?cluster=devnet' : ''}`
                                                window.open(solscanUrl, '_blank')
                                              }}
                                            >
                                              <ExternalLink className='h-3 w-3 mr-2' />
                                              在 Solscan 查看Token
                                            </Button>
                                            
                                            <Button
                                              size='sm'
                                              variant='outline'
                                              className='w-full justify-start'
                                              onClick={() => {
                                                const network = detectNetworkFromRpc(task.metadata?.rpc_endpoint as string)
                                                const explorerUrl = `https://explorer.solana.com/address/${resultState.res?.mint_address}${network === 'devnet' ? '?cluster=devnet' : ''}`
                                                window.open(explorerUrl, '_blank')
                                              }}
                                            >
                                              <ExternalLink className='h-3 w-3 mr-2' />
                                              在 Explorer 查看
                                            </Button>
                                          </div>
                                        </div>
                                      </div>
                                      
                                      {resultState.res?.sniper_results && resultState.res.sniper_results.length > 0 && (
                                        <div className='mt-4 pt-3 border-t border-green-200 dark:border-green-800'>
                                          <div className='text-xs text-green-700 dark:text-green-400 mb-2'>狙击钱包购买结果</div>
                                          <div className='grid grid-cols-1 md:grid-cols-2 gap-2'>
                                            {resultState.res.sniper_results.slice(0, 4).map((sniper: any, index: number) => (
                                              <div key={index} className='flex items-center justify-between bg-background p-2 rounded border text-xs'>
                                                <span className='font-mono'>{sniper.wallet_address?.slice(0, 8)}...{sniper.wallet_address?.slice(-8)}</span>
                                                <Badge variant={sniper.success ? 'default' : 'destructive'} className='text-xs'>
                                                  {sniper.success ? '成功' : '失败'}
                                                </Badge>
                                              </div>
                                            ))}
                                            {resultState.res.sniper_results.length > 4 && (
                                              <div className='text-xs text-green-600 dark:text-green-400 text-center py-1 md:col-span-2'>
                                                还有 {resultState.res.sniper_results.length - 4} 个狙击结果...
                                              </div>
                                            )}
                                          </div>
                                        </div>
                                      )}
                                    </div>
                                  )}
                                  
                                  {resultState.res.error && (
                                    <div className='bg-red-50 dark:bg-red-950/30 rounded-lg p-3 md:col-span-2 lg:col-span-3'>
                                      <h5 className='text-xs font-medium text-red-600 dark:text-red-400 mb-1'>错误信息</h5>
                                      <div className='text-sm text-red-700 dark:text-red-300'>{resultState.res.error}</div>
                                    </div>
                                  )}
                                  
                                  {resultState.res.confirmation_failed && (
                                    <div className='bg-amber-50 dark:bg-amber-950/30 rounded-lg p-3'>
                                      <h5 className='text-xs font-medium text-amber-600 dark:text-amber-400 mb-1'>确认状态</h5>
                                      <Badge variant='secondary' className='text-xs'>确认失败</Badge>
                                    </div>
                                  )}
                                  
                                  {/* Check task logs for bundle information */}
                                  {(() => {
                                    const bundleInfo = task?.logs?.find(log => 
                                      log.context && log.context.bundleId
                                    )?.context
                                    
                                    if (bundleInfo?.bundleId) {
                                      return (
                                        <div className='bg-muted/30 rounded-lg p-3'>
                                          <h5 className='text-xs font-medium text-muted-foreground mb-1'>Bundle ID</h5>
                                          <code className='text-xs bg-background p-1 rounded'>
                                            {bundleInfo.bundleId.slice(0, 8)}...{bundleInfo.bundleId.slice(-8)}
                                          </code>
                                          <div className='mt-1'>
                                            <Button
                                              size='sm'
                                              variant='ghost'
                                              onClick={() => copyToClipboard(bundleInfo.bundleId)}
                                              className='h-6 px-2 text-xs'
                                            >
                                              <Copy className='h-3 w-3 mr-1' />
                                              复制
                                            </Button>
                                          </div>
                                        </div>
                                      )
                                    }
                                    return null
                                  })()}
                                  
                                  {/* Show transaction acceleration methods used */}
                                  {(() => {
                                    const accelerationLogs = task?.logs?.filter(log => 
                                      log.message && (
                                        log.message.includes('TransactionService配置详情') ||
                                        log.message.includes('交易发送成功') ||
                                        log.message.includes('使用方法')
                                      )
                                    )
                                    
                                    if (accelerationLogs && accelerationLogs.length > 0) {
                                      const configLog = accelerationLogs.find(log => 
                                        log.context && log.context.requestedMethods
                                      )
                                      
                                      if (configLog?.context?.requestedMethods) {
                                        return (
                                          <div className='bg-muted/30 rounded-lg p-3'>
                                            <h5 className='text-xs font-medium text-muted-foreground mb-2'>使用的加速方法</h5>
                                            <div className='flex flex-wrap gap-1'>
                                              {configLog.context.requestedMethods.map((method: string, index: number) => (
                                                <Badge key={index} variant='secondary' className='text-xs'>
                                                  {method.toUpperCase()}
                                                </Badge>
                                              ))}
                                            </div>
                                          </div>
                                        )
                                      }
                                    }
                                    return null
                                  })()}
                                </div>
                              </div>
                            )
                          })()}
                        </div>
                      ) : (
                        <div className='text-center py-8 text-muted-foreground'>
                          <AlertCircle className='h-8 w-8 mx-auto mb-2 opacity-50' />
                          <p>暂无输出结果信息</p>
                        </div>
                      )}
                    </div>
                  </div>
                </div>

                <div className='mt-6'>
                  <div className='border rounded-lg'>
                    <div className='bg-muted/50 px-4 py-3 border-b'>
                      <h3 className='font-medium flex items-center gap-2'>
                        <LayoutList className='h-4 w-4' />
                        执行日志
                      </h3>
                    </div>
                    <div className='p-0'>
                      {task && (
                        <TaskLogsView
                          logs={task.logs || []}
                          isRealtime={isRealtime}
                          maxHeight="calc(100vh - 350px)"
                        />
                      )}
                    </div>
                  </div>
                </div>
              </TabsContent>

              <TabsContent value='timeline' className='mt-4'>
                <div className='flex items-center mb-4'>
                  <LayoutList className='h-5 w-5 mr-2' />
                  <h3 className='font-medium'>状态时间线</h3>
                </div>

                {task && (
                  <div className='border rounded-md overflow-hidden'>
                    <Table>
                      <TableHeader>
                        <TableRow>
                          <TableHead>时间</TableHead>
                          <TableHead>状态</TableHead>
                          <TableHead>处理节点</TableHead>
                          <TableHead>详情</TableHead>
                        </TableRow>
                      </TableHeader>
                      <TableBody>
                        {task.states &&
                          task.states.map((state, index) => (
                            <TableRow key={index}>
                              <TableCell className='font-medium'>
                                {formatTime(state.timestamp)}
                              </TableCell>
                              <TableCell>{renderStatusBadgeWithDefault(state.status)}</TableCell>
                              <TableCell>{state.executor || '-'}</TableCell>
                              <TableCell>
                                {task?.logs &&
                                  task.logs.filter(log => log.task_state_id === state.id).length >
                                  0 ? (
                                  <Collapsible>
                                    <div className='flex items-center'>
                                      <span className='text-sm mr-2'>
                                        {
                                          task.logs.filter(log => log.task_state_id === state.id)
                                            .length
                                        }{' '}
                                        条日志
                                      </span>
                                      <CollapsibleTrigger asChild>
                                        <Button variant='ghost' size='sm' className='p-0 h-8 w-8'>
                                          <ChevronDown className='h-4 w-4' />
                                        </Button>
                                      </CollapsibleTrigger>
                                    </div>
                                    <CollapsibleContent>
                                      <div className='space-y-1 mt-2 pl-4 border-l'>
                                        {task.logs
                                          .filter(log => log.task_state_id === state.id)
                                          .map((log, logIndex) => (
                                            <div
                                              key={logIndex}
                                              className='text-sm flex items-start gap-2'
                                            >
                                              <span
                                                className={`min-w-[3rem] ${log.level === 'debug'
                                                  ? 'text-gray-500'
                                                  : log.level === 'info'
                                                    ? 'text-blue-500'
                                                    : log.level === 'warning'
                                                      ? 'text-amber-500'
                                                      : 'text-red-500'
                                                  }`}
                                              >
                                                {log.level.toUpperCase()}
                                              </span>
                                              <span className='flex-1'>{log.message}</span>
                                            </div>
                                          ))}
                                      </div>
                                    </CollapsibleContent>
                                  </Collapsible>
                                ) : (
                                  <span className='text-muted-foreground'>无日志记录</span>
                                )}
                              </TableCell>
                            </TableRow>
                          ))}
                      </TableBody>
                    </Table>
                  </div>
                )}
              </TabsContent>
            </Tabs>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
