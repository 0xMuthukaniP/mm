'use client'

import { useAuth } from '@/components/auth/auth-provider'
import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Checkbox } from '@/components/ui/checkbox'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger
} from '@/components/ui/dropdown-menu'
import { Input } from '@/components/ui/input'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue
} from '@/components/ui/select'
import { Separator } from '@/components/ui/separator'
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow
} from '@/components/ui/table'
import { createClient } from '@/utils/supabase/client'
import { Task, TaskStatus, TaskType } from '@stardust-labs/shared'

// Extend Task type to include database fields
interface TaskWithDates extends Task {
  created_at?: string
  updated_at?: string
}
import {
  AlertCircle,
  CheckCircle2,
  Clock,
  Copy,
  ExternalLink,
  Filter,
  Loader2,
  MoreHorizontal,
  Pause,
  RefreshCw,
  Search,
  StopCircle
} from 'lucide-react'
import { useRouter, useSearchParams } from 'next/navigation'
import { useEffect, useState } from 'react'
import { toast } from 'sonner'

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

export function TasksView() {
  const router = useRouter()
  const searchParams = useSearchParams()
  const { session } = useAuth()
  console.log('session', session)
  const supabase = createClient()

  // Filtering and sorting states
  const [search, setSearch] = useState<string>('')
  const [statusFilter, setStatusFilter] = useState<string>('all')
  const [typeFilter, setTypeFilter] = useState<string>('all')
  const [sortBy, setSortBy] = useState<string>('created_at')
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc')
  const [selectedTasks, setSelectedTasks] = useState<number[]>([])

  // Tasks state
  const [tasks, setTasks] = useState<TaskWithDates[]>([])
  const [filteredTasks, setFilteredTasks] = useState<TaskWithDates[]>([])
  const [isLoading, setIsLoading] = useState<boolean>(true)
  const [isRealtime, setIsRealtime] = useState<boolean>(false)

  // Fetch tasks from Supabase
  const fetchTasks = async () => {
    setIsLoading(true)
    try {
      // Fetch all tasks ordered by priority and creation time
      const { data, error } = await supabase
        .from('tasks')
        .select('*')
        .order('priority', { ascending: false })
        .order('created_at', { ascending: false })

      if (error) {
        throw error
      }

      // Process data and add title if not present
      const processedTasks = data.map(task => {
        return {
          ...task,
          title: task.metadata?.description || `Task #${task.id}`
        } as TaskWithDates
      })

      setTasks(processedTasks)
    } catch (error) {
      console.error('Error fetching tasks:', error)
      toast.error('Failed to load tasks', {
        description: 'Please try again later or check your connection',
        duration: 3000
      })
    } finally {
      setIsLoading(false)
    }
  }

  // Show realtime indicator for updates
  const showRealtimeIndicator = () => {
    setIsRealtime(true)
    setTimeout(() => {
      setIsRealtime(false)
    }, 1000) // Show indicator for 1 second
  }

  useEffect(() => {
    fetchTasks()
  }, [])

  // Set up real-time subscriptions for task updates
  useEffect(() => {
    if (!session?.user?.id) return

    console.log('Setting up realtime subscription for tasks list')

    // Create real-time channel for tasks
    const channel = supabase
      .channel('tasks-list-realtime')
      .on(
        'postgres_changes',
        {
          event: '*', // Listen to all events (INSERT, UPDATE, DELETE)
          schema: 'public',
          table: 'tasks'
        },
        (payload) => {
          console.log('Task update received:', payload.eventType, payload.new)
          showRealtimeIndicator()
          
          // Refresh tasks list after a brief delay to ensure consistency
          setTimeout(() => {
            fetchTasks()
          }, 50)
        }
      )
      .subscribe((status) => {
        console.log('Tasks list subscription status:', status)
      })

    // Cleanup subscription on unmount
    return () => {
      console.log('Cleaning up tasks list subscription')
      channel.unsubscribe()
    }
  }, [session?.user?.id, supabase])

  // Apply filters and sorting
  useEffect(() => {
    let filtered = [...tasks]

    // Apply search filter
    if (search) {
      const searchLower = search.toLowerCase()
      filtered = filtered.filter(
        task =>
          (task.title || '').toLowerCase().includes(searchLower) ||
          (task.metadata.description || '').toLowerCase().includes(searchLower) ||
          (task.target_token || '').toLowerCase().includes(searchLower)
      )
    }

    // Apply status filter
    if (statusFilter !== 'all') {
      filtered = filtered.filter(task => task.status === statusFilter)
    }

    // Apply type filter
    if (typeFilter !== 'all') {
      filtered = filtered.filter(task => task.type === typeFilter)
    }

    // Apply sorting
    filtered.sort((a, b) => {
      let valueA: any
      let valueB: any

      switch (sortBy) {
        case 'created_at':
          valueA = new Date(a.created_at || 0).getTime()
          valueB = new Date(b.created_at || 0).getTime()
          break
        case 'updated_at':
          valueA = new Date(a.updated_at || 0).getTime()
          valueB = new Date(b.updated_at || 0).getTime()
          break
        case 'priority':
          valueA = a.priority
          valueB = b.priority
          break
        case 'title':
          valueA = a.title || ''
          valueB = b.title || ''
          break
        default:
          valueA = a.created_time
          valueB = b.created_time
      }

      if (sortOrder === 'asc') {
        return typeof valueA === 'string' ? valueA.localeCompare(valueB) : valueA - valueB
      } else {
        return typeof valueA === 'string' ? valueB.localeCompare(valueA) : valueB - valueA
      }
    })

    setFilteredTasks(filtered)
  }, [tasks, search, statusFilter, typeFilter, sortBy, sortOrder])

  // Reset filters
  const resetFilters = () => {
    setSearch('')
    setStatusFilter('all')
    setTypeFilter('all')
    setSortBy('created_time')
    setSortOrder('desc')
  }

  // Handle task selection
  const toggleTaskSelection = (taskId: number) => {
    setSelectedTasks(prev =>
      prev.includes(taskId) ? prev.filter(id => id !== taskId) : [...prev, taskId]
    )
  }

  // Handle task navigation
  const navigateToTask = (taskId: number) => {
    router.push(`/task/${taskId}`)
  }

  // Handle task actions
  const pauseTask = async (taskId: number) => {
    try {
      // Call Supabase RPC to pause the task
      const { error } = await supabase.rpc('pause_task', { p_task_id: taskId })

      if (error) throw error

      toast.info(`已暂停任务 #${taskId}`, {
        description: '您可以随时恢复此任务',
        duration: 3000
      })

      // Refresh tasks after action
      fetchTasks()
    } catch (error) {
      console.error('Error pausing task:', error)
      toast.error('Failed to pause task', {
        description: 'Please try again later',
        duration: 3000
      })
    }
  }

  const resumeTask = async (taskId: number) => {
    try {
      // Call Supabase RPC to resume the task
      const { error } = await supabase.rpc('resume_task', { p_task_id: taskId })

      if (error) throw error

      toast.success(`已恢复任务 #${taskId}`, {
        description: '任务将继续执行',
        duration: 3000
      })

      // Refresh tasks after action
      fetchTasks()
    } catch (error) {
      console.error('Error resuming task:', error)
      toast.error('Failed to resume task', {
        description: 'Please try again later',
        duration: 3000
      })
    }
  }

  const stopTask = async (taskId: number) => {
    try {
      // Call Supabase RPC to cancel the task
      const { error } = await supabase.rpc('cancel_task', { p_task_id: taskId })

      if (error) throw error

      toast.warning(`已停止任务 #${taskId}`, {
        description: '任务已被终止，无法恢复',
        duration: 3000
      })

      // Refresh tasks after action
      fetchTasks()
    } catch (error) {
      console.error('Error stopping task:', error)
      toast.error('Failed to stop task', {
        description: 'Please try again later',
        duration: 3000
      })
    }
  }

  const retryTask = async (taskId: number) => {
    try {
      // Call Supabase RPC to retry the task
      const { error } = await supabase.rpc('retry_task', { p_task_id: taskId })

      if (error) throw error

      toast.info(`正在重试任务 #${taskId}`, {
        description: '系统将尝试重新执行该任务',
        duration: 3000
      })

      // Refresh tasks after action
      fetchTasks()
    } catch (error) {
      console.error('Error retrying task:', error)
      toast.error('Failed to retry task', {
        description: 'Please try again later',
        duration: 3000
      })
    }
  }

  // Create a new task
  const navigateToCreateTask = () => {
    router.push('/task/create')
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
  const formatTime = (timestamp: number | string | undefined) => {
    if (!timestamp) return '-'
    
    // Handle timestamp string from database
    const date = new Date(timestamp)
    if (isNaN(date.getTime())) return '-'
    
    return date.toLocaleString('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit'
    })
  }

  return (
    <div className='container py-6 px-4'>
      <div className='flex justify-between items-center mb-6'>
        <div className='flex items-center gap-3'>
          <h1 className='text-2xl font-bold'>任务管理</h1>
          {isRealtime && (
            <div className='flex items-center gap-1 text-green-600 text-sm'>
              <div className='w-2 h-2 bg-green-500 rounded-full animate-pulse'></div>
              <span>实时更新</span>
            </div>
          )}
        </div>
        <Button onClick={navigateToCreateTask}>创建任务</Button>
      </div>

      <Card className='mb-6'>
        <CardHeader className='pb-3'>
          <CardTitle className='text-lg'>筛选与排序</CardTitle>
        </CardHeader>
        <CardContent>
          <div className='flex flex-col space-y-4 md:flex-row md:space-y-0 md:space-x-4'>
            <div className='flex-1'>
              <div className='relative'>
                <Search className='absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground' />
                <Input
                  placeholder='搜索任务名称、描述或代币'
                  className='pl-8'
                  value={search}
                  onChange={e => setSearch(e.target.value)}
                />
              </div>
            </div>

            <div className='flex items-center space-x-4'>
              <Select value={statusFilter} onValueChange={setStatusFilter}>
                <SelectTrigger className='w-36'>
                  <span className='flex items-center'>
                    <Filter className='mr-2 h-4 w-4' />
                    <SelectValue placeholder='筛选状态' />
                  </span>
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value='all'>所有状态</SelectItem>
                  <SelectItem value='SUBMITTED'>已提交</SelectItem>
                  <SelectItem value='QUEUED'>排队中</SelectItem>
                  <SelectItem value='IN_PROGRESS'>处理中</SelectItem>
                  <SelectItem value='PARTIALLY_COMPLETED'>部分完成</SelectItem>
                  <SelectItem value='PAUSED'>已暂停</SelectItem>
                  <SelectItem value='ERRORED'>错误</SelectItem>
                  <SelectItem value='RETRYING'>重试中</SelectItem>
                  <SelectItem value='SUCCESS'>成功</SelectItem>
                  <SelectItem value='STOPPED'>已停止</SelectItem>
                  <SelectItem value='CANCELLED'>已取消</SelectItem>
                </SelectContent>
              </Select>

              <Select value={typeFilter} onValueChange={setTypeFilter}>
                <SelectTrigger className='w-36'>
                  <span className='flex items-center'>
                    <Filter className='mr-2 h-4 w-4' />
                    <SelectValue placeholder='筛选类型' />
                  </span>
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value='all'>所有类型</SelectItem>
                  <SelectItem value='token-release'>代币发行</SelectItem>
                  <SelectItem value='token-snipe'>代币狙击</SelectItem>
                  <SelectItem value='batch-buy'>批量买入</SelectItem>
                  <SelectItem value='batch-sell'>批量卖出</SelectItem>
                  <SelectItem value='auto-maker'>自动做市</SelectItem>
                  <SelectItem value='random-trading'>随机交易</SelectItem>
                  <SelectItem value='address-gen'>新地址生成</SelectItem>
                  <SelectItem value='auto-transfer'>自动转账</SelectItem>
                  <SelectItem value='sol-transfer'>SOL转账</SelectItem>
                  <SelectItem value='token-transfer'>代币转账</SelectItem>
                  <SelectItem value='script-execution'>脚本执行</SelectItem>
                </SelectContent>
              </Select>

              <Button variant='outline' onClick={resetFilters}>
                重置
              </Button>
            </div>
          </div>

          <Separator className='my-4' />

          <div className='flex items-center justify-between'>
            <div className='flex items-center space-x-2'>
              <span className='text-sm text-muted-foreground'>排序：</span>
              <Select value={sortBy} onValueChange={setSortBy}>
                <SelectTrigger className='w-36'>
                  <SelectValue placeholder='排序依据' />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value='created_at'>创建时间</SelectItem>
                  <SelectItem value='updated_at'>更新时间</SelectItem>
                  <SelectItem value='priority'>优先级</SelectItem>
                  <SelectItem value='title'>任务名称</SelectItem>
                </SelectContent>
              </Select>

              <Button
                variant='ghost'
                size='sm'
                onClick={() => setSortOrder(prev => (prev === 'asc' ? 'desc' : 'asc'))}
              >
                {sortOrder === 'asc' ? '升序 ↑' : '降序 ↓'}
              </Button>
            </div>

            <div className='text-sm text-muted-foreground'>共 {filteredTasks.length} 个任务</div>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardContent className='p-0'>
          {isLoading ? (
            <div className='flex justify-center items-center p-12'>
              <Loader2 className='h-8 w-8 animate-spin text-primary' />
              <span className='ml-2 text-lg'>加载中...</span>
            </div>
          ) : (
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead className='w-12'>
                    <Checkbox
                      checked={
                        selectedTasks.length === filteredTasks.length && filteredTasks.length > 0
                      }
                      onCheckedChange={checked => {
                        if (checked) {
                          setSelectedTasks(filteredTasks.map(task => task.id))
                        } else {
                          setSelectedTasks([])
                        }
                      }}
                    />
                  </TableHead>
                  <TableHead>任务</TableHead>
                  <TableHead>状态</TableHead>
                  <TableHead>类型</TableHead>
                  <TableHead>交易链接</TableHead>
                  <TableHead>目标代币</TableHead>
                  <TableHead>创建时间</TableHead>
                  <TableHead className='text-right'>操作</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filteredTasks.length === 0 ? (
                  <TableRow>
                    <TableCell colSpan={7} className='text-center py-8 text-muted-foreground'>
                      未找到符合条件的任务
                    </TableCell>
                  </TableRow>
                ) : (
                  filteredTasks.map(task => (
                    <TableRow key={task.id} className='cursor-pointer hover:bg-accent/20'>
                      <TableCell className='w-12' onClick={e => e.stopPropagation()}>
                        <Checkbox
                          checked={selectedTasks.includes(task.id)}
                          onCheckedChange={() => toggleTaskSelection(task.id)}
                        />
                      </TableCell>
                      <TableCell className='font-medium' onClick={() => navigateToTask(task.id)}>
                        <div className='flex flex-col'>
                          <div className='font-semibold text-foreground truncate max-w-[200px]'>
                            {(task.title || `Task #${task.id}`).length > 30 
                              ? `${(task.title || `Task #${task.id}`).substring(0, 27)}...`
                              : (task.title || `Task #${task.id}`)
                            }
                          </div>
                          <div className='text-sm text-muted-foreground'>
                            #{task.id} · 优先级: {task.priority}
                          </div>
                        </div>
                      </TableCell>
                      <TableCell onClick={() => navigateToTask(task.id)}>
                        <div className='flex flex-col gap-1'>
                          {renderStatusBadge(task.status)}
                          {task.progress !== undefined && (
                            <div className='w-full bg-slate-200 dark:bg-slate-700 h-1.5 rounded-full overflow-hidden'>
                              <div
                                className={`h-full rounded-full ${task.status === 'ERRORED'
                                  ? 'bg-red-500'
                                  : task.status === 'SUCCESS'
                                    ? 'bg-green-500'
                                    : 'bg-amber-500'
                                  }`}
                                style={{ width: `${task.progress}%` }}
                              ></div>
                            </div>
                          )}
                        </div>
                      </TableCell>
                      <TableCell onClick={() => navigateToTask(task.id)}>
                        {renderTypeBadge(task.type)}
                      </TableCell>
                      <TableCell onClick={e => e.stopPropagation()}>
                        {task?.result?.tx_ids && task?.result?.tx_ids.length > 0 ? (
                          <div className='flex flex-col gap-1'>
                            {task.result.tx_ids.slice(0, 2).map((txId, index) => {
                              const network = detectNetworkFromRpc(task.metadata?.rpc_endpoint as string)
                              const solscanUrl = getSolscanUrl(txId, network)
                              const explorerUrl = getExplorerUrl(txId, network)
                              
                              return (
                                <div key={index} className='flex items-center gap-1'>
                                  <code className='text-xs bg-muted px-1 py-0.5 rounded text-[10px]'>
                                    {shortenTxId(txId)}
                                  </code>
                                  <div className='flex gap-1'>
                                    <Button
                                      size='sm'
                                      variant='ghost'
                                      onClick={() => copyToClipboard(txId)}
                                      className='h-6 w-6 p-0'
                                    >
                                      <Copy className='h-3 w-3' />
                                    </Button>
                                    <Button
                                      size='sm'
                                      variant='ghost'
                                      onClick={() => window.open(solscanUrl, '_blank')}
                                      className='h-6 w-6 p-0'
                                    >
                                      <ExternalLink className='h-3 w-3' />
                                    </Button>
                                  </div>
                                </div>
                              )
                            })}
                            {task.result.tx_ids.length > 2 && (
                              <div className='text-xs text-muted-foreground'>
                                +{task.result.tx_ids.length - 2} 更多
                              </div>
                            )}
                          </div>
                        ) : (
                          <span className='text-xs text-muted-foreground'>-</span>
                        )}
                      </TableCell>
                      <TableCell onClick={() => navigateToTask(task.id)}>
                        {task.type === 'token-release' && task.result?.mint_address ? (
                          <div className='flex flex-col gap-1'>
                            <div className='flex items-center gap-1'>
                              <Badge variant='outline' className='text-xs bg-green-50 dark:bg-green-950/30 text-green-700 dark:text-green-400'>
                                新Token
                              </Badge>
                            </div>
                            <code className='text-xs bg-muted px-1 py-0.5 rounded font-mono'>
                              {task.result?.mint_address?.slice(0, 8)}...{task.result?.mint_address?.slice(-8)}
                            </code>
                            <div className='flex gap-1'>
                              <Button
                                size='sm'
                                variant='ghost'
                                onClick={(e) => {
                                  e.stopPropagation()
                                  copyToClipboard(task.result?.mint_address || '')
                                }}
                                className='h-5 w-5 p-0'
                              >
                                <Copy className='h-3 w-3' />
                              </Button>
                              <Button
                                size='sm'
                                variant='ghost'
                                onClick={(e) => {
                                  e.stopPropagation()
                                  const network = detectNetworkFromRpc(task.metadata?.rpc_endpoint as string)
                                  const solscanUrl = `https://solscan.io/token/${task.result?.mint_address}${network === 'devnet' ? '?cluster=devnet' : ''}`
                                  window.open(solscanUrl, '_blank')
                                }}
                                className='h-5 w-5 p-0'
                              >
                                <ExternalLink className='h-3 w-3' />
                              </Button>
                            </div>
                          </div>
                        ) : (
                          task.target_token || '-'
                        )}
                      </TableCell>
                      <TableCell onClick={() => navigateToTask(task.id)}>
                        {formatTime(task.created_at)}
                      </TableCell>
                      <TableCell className='text-right' onClick={e => e.stopPropagation()}>
                        <DropdownMenu>
                          <DropdownMenuTrigger asChild>
                            <Button variant='ghost' size='icon'>
                              <MoreHorizontal className='h-4 w-4' />
                            </Button>
                          </DropdownMenuTrigger>
                          <DropdownMenuContent align='end'>
                            <DropdownMenuItem onClick={() => navigateToTask(task.id)}>
                              查看详情
                            </DropdownMenuItem>

                            {task.status === 'IN_PROGRESS' || task.status === 'RETRYING' ? (
                              <DropdownMenuItem onClick={() => pauseTask(task.id)}>
                                暂停任务
                              </DropdownMenuItem>
                            ) : null}

                            {task.status === 'PAUSED' ? (
                              <DropdownMenuItem onClick={() => resumeTask(task.id)}>
                                恢复任务
                              </DropdownMenuItem>
                            ) : null}

                            {task.status === 'ERRORED' ? (
                              <DropdownMenuItem onClick={() => retryTask(task.id)}>
                                重试任务
                              </DropdownMenuItem>
                            ) : null}

                            {task.status !== 'SUCCESS' &&
                              task.status !== 'STOPPED' &&
                              task.status !== 'CANCELLED' ? (
                              <DropdownMenuItem
                                className='text-red-500'
                                onClick={() => stopTask(task.id)}
                              >
                                停止任务
                              </DropdownMenuItem>
                            ) : null}
                          </DropdownMenuContent>
                        </DropdownMenu>
                      </TableCell>
                    </TableRow>
                  ))
                )}
              </TableBody>
            </Table>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
