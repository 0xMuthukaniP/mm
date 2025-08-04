import { Badge } from '@/components/ui/badge'
import { Button } from '@/components/ui/button'
import { ScrollArea } from '@/components/ui/scroll-area'
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue,
} from '@/components/ui/select'
import { TaskLog } from '@stardust-labs/shared'
import { Download, Terminal, WrapText } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'

interface TaskLogsViewProps {
    logs: TaskLog[]
    isRealtime: boolean
    maxHeight?: string
}

export function TaskLogsView({ logs, isRealtime, maxHeight = '400px' }: TaskLogsViewProps) {
    const [logLevelFilter, setLogLevelFilter] = useState<string>('all')
    const [textWrap, setTextWrap] = useState<boolean>(true)
    const logsEndRef = useRef<HTMLDivElement>(null)

    // Filter logs based on selected log level
    const getFilteredLogs = () => {
        if (!logs) return []
        if (logLevelFilter === 'all') return logs
        return logs.filter(log => log.level === logLevelFilter)
    }

    // Scroll to bottom when logs change
    useEffect(() => {
        if (logs?.length) {
            logsEndRef.current?.scrollIntoView({ behavior: 'smooth' })
        }
    }, [logs?.length])

    // Handle text wrap toggle
    const toggleTextWrap = () => {
        setTextWrap(!textWrap)
    }

    // Handle log export
    const handleExportLogs = () => {
        if (!logs || logs.length === 0) return

        // Format logs for export
        const exportContent = logs.map(log => {
            const timestamp = new Date(log.timestamp).toLocaleString('zh-CN')
            return `[${timestamp}] [${log.level.toUpperCase()}] ${log.message}${log.context ? `\nContext: ${JSON.stringify(log.context, null, 2)}` : ''
                }${log.stack ? `\nStack: ${log.stack}` : ''}`
        }).join('\n\n')

        // Create and download file
        const blob = new Blob([exportContent], { type: 'text/plain' })
        const url = URL.createObjectURL(blob)
        const a = document.createElement('a')
        a.href = url
        a.download = `task-logs-${new Date().toISOString()}.txt`
        document.body.appendChild(a)
        a.click()
        document.body.removeChild(a)
        URL.revokeObjectURL(url)
    }

    return (
        <div className="mt-6">
            <div className="flex items-center justify-between mb-4">
                <div className="flex items-center">
                    <Terminal className="h-5 w-5 mr-2" />
                    <h3 className="font-medium">执行日志</h3>
                    {isRealtime && (
                        <Badge variant="outline" className="ml-2 bg-green-500/10 text-green-500 border-green-500/20">
                            <span className="mr-1 h-2 w-2 rounded-full bg-green-500 animate-pulse inline-block"></span>
                            实时更新中
                        </Badge>
                    )}
                </div>
                <div className="flex items-center gap-2">
                    <Select
                        value={logLevelFilter}
                        onValueChange={setLogLevelFilter}
                    >
                        <SelectTrigger className="h-8 text-xs w-32">
                            <SelectValue placeholder="日志级别" />
                        </SelectTrigger>
                        <SelectContent>
                            <SelectItem value="all">所有级别</SelectItem>
                            <SelectItem value="debug">Debug</SelectItem>
                            <SelectItem value="info">Info</SelectItem>
                            <SelectItem value="warning">Warning</SelectItem>
                            <SelectItem value="error">Error</SelectItem>
                        </SelectContent>
                    </Select>

                    <Button
                        variant={textWrap ? "default" : "outline"}
                        size="sm"
                        className="text-sm px-2"
                        onClick={toggleTextWrap}
                        title={textWrap ? "禁用文本换行" : "启用文本换行"}
                    >
                        <WrapText className="h-4 w-4 mr-1" />
                        <span className="hidden sm:inline">换行</span>
                    </Button>

                    <Button
                        variant="outline"
                        size="sm"
                        className="text-sm"
                        onClick={handleExportLogs}
                    >
                        <Download className="h-3.5 w-3.5 mr-1" /> 导出日志
                    </Button>
                </div>
            </div>

            {logs && (
                <div className="rounded-md border overflow-hidden">
                    <div className="flex items-center justify-between p-2 border-b bg-muted">
                        <div className="text-xs text-muted-foreground">
                            共 {getFilteredLogs().length} / {logs ? logs.length : 0} 条日志
                        </div>
                    </div>

                    <div className="bg-zinc-900 text-gray-100 font-mono text-sm">
                        <ScrollArea style={{ height: maxHeight }}>
                            <div className={textWrap ? "p-3 whitespace-pre-wrap" : "p-3 whitespace-pre overflow-x-auto"}>
                                {getFilteredLogs().map((log, index) => {
                                    const timestamp = new Date(log.timestamp).toLocaleTimeString('zh-CN')
                                    let logColor = ''
                                    let levelTag = ''

                                    switch (log.level) {
                                        case 'debug':
                                            logColor = 'text-gray-400'
                                            levelTag = '[Debug]'
                                            break
                                        case 'info':
                                            logColor = 'text-white'
                                            levelTag = '[Info]'
                                            break
                                        case 'warning':
                                            logColor = 'text-yellow-300'
                                            levelTag = '[Warning]'
                                            break
                                        case 'error':
                                            logColor = 'text-red-400'
                                            levelTag = '[Error]'
                                            break
                                    }

                                    return (
                                        <div key={log.id || index} className={`mb-1 ${logColor}`}>
                                            <span className="text-gray-500">{timestamp}</span>{' '}
                                            <span className="font-bold">{levelTag}</span> {log.message}
                                            {log.context && (
                                                <div className="pl-5 mt-1 text-xs text-gray-400">
                                                    {JSON.stringify(log.context, null, 2)}
                                                </div>
                                            )}
                                            {log.stack && (
                                                <div className="pl-5 mt-1 text-xs text-red-300">
                                                    {log.stack}
                                                </div>
                                            )}
                                        </div>
                                    )
                                })}
                                <div ref={logsEndRef} />
                            </div>
                        </ScrollArea>
                    </div>
                </div>
            )}
        </div>
    )
} 