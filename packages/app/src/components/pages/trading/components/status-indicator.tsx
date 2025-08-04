import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'
import { TaskStatus } from '@stardust-labs/shared'
import { AlertCircle, CheckCircle, Clock, Pause, RefreshCw, RotateCcw, XCircle } from 'lucide-react'
import { TradingRow } from '../types'

interface StatusIndicatorProps {
    row: TradingRow
    onReset: (rowId: number) => void
    isRealtime?: boolean
}

export function StatusIndicator({ row, onReset, isRealtime }: StatusIndicatorProps) {
    const getTaskStatusIcon = (taskStatus: TaskStatus) => {
        switch (taskStatus) {
            case 'SUBMITTED':
            case 'QUEUED':
                return <Clock className="h-3 w-3 text-blue-500" />
            case 'IN_PROGRESS':
            case 'RETRYING':
                return <RefreshCw className="h-3 w-3 animate-spin text-amber-500" />
            case 'PAUSED':
                return <Pause className="h-3 w-3 text-indigo-500" />
            case 'SUCCESS':
            case 'PARTIALLY_COMPLETED':
                return <CheckCircle className="h-3 w-3 text-green-500" />
            case 'ERRORED':
                return <AlertCircle className="h-3 w-3 text-red-500" />
            case 'STOPPED':
            case 'CANCELLED':
                return <XCircle className="h-3 w-3 text-gray-500" />
            default:
                return <Clock className="h-3 w-3 text-gray-500" />
        }
    }

    const getTaskStatusText = (taskStatus: TaskStatus) => {
        switch (taskStatus) {
            case 'SUBMITTED':
                return '已提交'
            case 'QUEUED':
                return '排队中'
            case 'IN_PROGRESS':
                return '执行中'
            case 'PAUSED':
                return '已暂停'
            case 'SUCCESS':
                return '成功'
            case 'PARTIALLY_COMPLETED':
                return '部分完成'
            case 'ERRORED':
                return '错误'
            case 'RETRYING':
                return '重试中'
            case 'STOPPED':
                return '已停止'
            case 'CANCELLED':
                return '已取消'
            default:
                return '未知'
        }
    }

    const getTaskStatusColor = (taskStatus: TaskStatus) => {
        switch (taskStatus) {
            case 'SUBMITTED':
            case 'QUEUED':
                return 'text-blue-600'
            case 'IN_PROGRESS':
            case 'RETRYING':
                return 'text-amber-600'
            case 'PAUSED':
                return 'text-indigo-600'
            case 'SUCCESS':
            case 'PARTIALLY_COMPLETED':
                return 'text-green-600'
            case 'ERRORED':
                return 'text-red-600'
            case 'STOPPED':
            case 'CANCELLED':
                return 'text-gray-600'
            default:
                return 'text-gray-600'
        }
    }

    const getStatusIcon = () => {
        // If we have task status, use that
        if (row.taskStatus) {
            return getTaskStatusIcon(row.taskStatus)
        }

        // Fallback to row status
        switch (row.status) {
            case 'processing':
                return <Clock className="h-3 w-3 animate-pulse text-blue-500" />
            case 'success':
                return <CheckCircle className="h-3 w-3 text-green-500" />
            case 'error':
                return <XCircle className="h-3 w-3 text-red-500" />
            default:
                return null
        }
    }

    const getStatusText = () => {
        // If we have task status, use that
        if (row.taskStatus) {
            return getTaskStatusText(row.taskStatus)
        }

        // Fallback to row status
        switch (row.status) {
            case 'processing':
                return '处理中'
            case 'success':
                return '成功'
            case 'error':
                return '失败'
            default:
                return ''
        }
    }

    const getStatusColor = () => {
        // If we have task status, use that
        if (row.taskStatus) {
            return getTaskStatusColor(row.taskStatus)
        }

        // Fallback to row status
        switch (row.status) {
            case 'success':
                return 'text-green-600'
            case 'error':
                return 'text-red-600'
            case 'processing':
                return 'text-blue-600'
            default:
                return 'text-gray-600'
        }
    }

    const showResetButton = row.status === 'success' || row.status === 'error' ||
        (row.taskStatus && ['SUCCESS', 'ERRORED', 'STOPPED', 'CANCELLED'].includes(row.taskStatus))

    const hasStatus = row.status !== 'idle' || row.taskStatus

    return (
        <div className="flex items-center gap-1">
            {hasStatus && (
                <div className={cn(
                    "flex items-center gap-1",
                    isRealtime && "animate-pulse"
                )}>
                    {getStatusIcon()}
                    <span className={cn("text-xs", getStatusColor())}>
                        {getStatusText()}
                    </span>
                </div>
            )}

            {showResetButton && (
                <Button
                    size="sm"
                    variant="ghost"
                    className="h-6 w-6 p-0"
                    onClick={() => onReset(row.id)}
                    title="重置状态"
                >
                    <RotateCcw className="h-3 w-3" />
                </Button>
            )}
        </div>
    )
} 