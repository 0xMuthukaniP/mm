'use client'

import { useState, useEffect } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Form, FormControl, FormDescription, FormField, FormItem, FormLabel, FormMessage } from '@/components/ui/form'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'
import { Switch } from '@/components/ui/switch'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Badge } from '@/components/ui/badge'
import { Loader2, Wifi, WifiOff, CheckCircle, AlertCircle } from 'lucide-react'
import { toast } from 'sonner'
import { createClient } from '@/lib/supabase/client'
import { type NetworkSettings, type NetworkType, createNetworkConfigService } from '@stardust-labs/shared'

// Form validation schema
const networkSettingsSchema = z.object({
  active_network: z.enum(['mainnet', 'devnet', 'custom']),
  mainnet_rpc_url: z.string().url().optional().or(z.literal('')),
  devnet_rpc_url: z.string().url().optional().or(z.literal('')),
  custom_rpc_url: z.string().url().optional().or(z.literal('')),
  custom_network_name: z.string().optional(),
  enable_jito_acceleration: z.boolean(),
  enable_bloxroute_acceleration: z.boolean(),
  priority_fee_unit_price: z.number().min(1000).max(100000000), // micro-lamports
  priority_fee_unit_limit: z.number().min(100000).max(2000000) // compute units
})

type NetworkSettingsForm = z.infer<typeof networkSettingsSchema>

interface ConnectionTestResult {
  network: NetworkType
  success: boolean
  latency?: number
  error?: string
}

export function NetworkSettings() {
  const [isLoading, setIsLoading] = useState(true)
  const [isSaving, setIsSaving] = useState(false)
  const [testingConnections, setTestingConnections] = useState<Set<NetworkType>>(new Set())
  const [connectionResults, setConnectionResults] = useState<Map<NetworkType, ConnectionTestResult>>(new Map())
  const [currentSettings, setCurrentSettings] = useState<NetworkSettings | null>(null)

  const supabase = createClient()
  const networkService = createNetworkConfigService(supabase as any)

  const form = useForm<NetworkSettingsForm>({
    resolver: zodResolver(networkSettingsSchema),
    defaultValues: {
      active_network: 'devnet',
      mainnet_rpc_url: '',
      devnet_rpc_url: '',
      custom_rpc_url: '',
      custom_network_name: '',
      enable_jito_acceleration: true,
      enable_bloxroute_acceleration: true,
      priority_fee_unit_price: 50000, // 50,000 micro-lamports
      priority_fee_unit_limit: 300000 // 300,000 compute units
    }
  })

  const watchedNetwork = form.watch('active_network')

  // Load current settings
  useEffect(() => {
    loadCurrentSettings()
  }, [])

  const loadCurrentSettings = async () => {
    try {
      setIsLoading(true)
      const settings = await networkService.getEffectiveNetworkSettings()
      
      if (settings) {
        setCurrentSettings(settings)
        form.reset({
          active_network: settings.active_network,
          mainnet_rpc_url: settings.mainnet_rpc_url || '',
          devnet_rpc_url: settings.devnet_rpc_url || '',
          custom_rpc_url: settings.custom_rpc_url || '',
          custom_network_name: settings.custom_network_name || '',
          enable_jito_acceleration: settings.enable_jito_acceleration,
          enable_bloxroute_acceleration: settings.enable_bloxroute_acceleration,
          priority_fee_unit_price: settings.priority_fee_unit_price || 50000,
          priority_fee_unit_limit: settings.priority_fee_unit_limit || 300000
        })
      }
    } catch (error) {
      console.error('Failed to load network settings:', error)
      toast.error('加载网络设置失败')
    } finally {
      setIsLoading(false)
    }
  }

  const testConnection = async (network: NetworkType, rpcUrl: string) => {
    if (!rpcUrl) {
      toast.error(`请先输入 ${getNetworkDisplayName(network)} RPC URL`)
      return
    }

    setTestingConnections(prev => new Set(prev).add(network))

    try {
      const startTime = Date.now()
      
      // Test connection by making a simple RPC call
      const response = await fetch(rpcUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          jsonrpc: '2.0',
          id: 1,
          method: 'getHealth'
        })
      })

      const latency = Date.now() - startTime
      
      if (response.ok) {
        const result = await response.json()
        if (result.result === 'ok' || result.result === undefined) {
          setConnectionResults(prev => new Map(prev).set(network, {
            network,
            success: true,
            latency
          }))
          toast.success(`${getNetworkDisplayName(network)} 连接测试成功 (${latency}ms)`)
        } else {
          throw new Error('RPC 节点返回错误状态')
        }
      } else {
        throw new Error(`HTTP ${response.status}: ${response.statusText}`)
      }
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : '连接失败'
      setConnectionResults(prev => new Map(prev).set(network, {
        network,
        success: false,
        error: errorMessage
      }))
      toast.error(`${getNetworkDisplayName(network)} 连接测试失败: ${errorMessage}`)
    } finally {
      setTestingConnections(prev => {
        const newSet = new Set(prev)
        newSet.delete(network)
        return newSet
      })
    }
  }

  const onSubmit = async (data: NetworkSettingsForm) => {
    try {
      setIsSaving(true)
      
      // Get current user
      const { data: { user } } = await supabase.auth.getUser()
      if (!user) {
        toast.error('请先登录')
        return
      }

      // Update network settings
      const success = await networkService.updateUserNetworkSettings(user.id, {
        active_network: data.active_network,
        mainnet_rpc_url: data.mainnet_rpc_url || undefined,
        devnet_rpc_url: data.devnet_rpc_url || undefined,
        custom_rpc_url: data.custom_rpc_url || undefined,
        custom_network_name: data.custom_network_name || undefined,
        enable_jito_acceleration: data.enable_jito_acceleration,
        enable_bloxroute_acceleration: data.enable_bloxroute_acceleration,
        priority_fee_unit_price: data.priority_fee_unit_price,
        priority_fee_unit_limit: data.priority_fee_unit_limit
      } as Partial<NetworkSettings>)

      if (success) {
        toast.success('网络设置已保存')
        await loadCurrentSettings() // Reload to get updated settings
      } else {
        toast.error('保存网络设置失败')
      }
    } catch (error) {
      console.error('Failed to save network settings:', error)
      toast.error('保存网络设置失败')
    } finally {
      setIsSaving(false)
    }
  }

  const getNetworkDisplayName = (network: NetworkType): string => {
    switch (network) {
      case 'mainnet': return 'Mainnet'
      case 'devnet': return 'Devnet'
      case 'custom': return '自定义网络'
      default: return network
    }
  }

  const getConnectionStatusIcon = (network: NetworkType) => {
    const result = connectionResults.get(network)
    const isTesting = testingConnections.has(network)

    if (isTesting) {
      return <Loader2 className="h-4 w-4 animate-spin text-blue-500" />
    } else if (result) {
      return result.success ? 
        <CheckCircle className="h-4 w-4 text-green-500" /> : 
        <AlertCircle className="h-4 w-4 text-red-500" />
    }
    return <WifiOff className="h-4 w-4 text-gray-400" />
  }

  if (isLoading) {
    return (
      <Card>
        <CardContent className="flex items-center justify-center h-32">
          <Loader2 className="h-6 w-6 animate-spin" />
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>网络环境设置</CardTitle>
          <CardDescription>
            配置全局网络环境，设置后将在所有功能中统一使用
            {currentSettings?.is_from_global && (
              <Badge variant="secondary" className="ml-2">使用全局设置</Badge>
            )}
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Form {...form}>
            <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
              {/* Active Network Selection */}
              <FormField
                control={form.control}
                name="active_network"
                render={({ field }) => (
                  <FormItem>
                    <FormLabel>当前网络</FormLabel>
                    <Select onValueChange={field.onChange} defaultValue={field.value}>
                      <FormControl>
                        <SelectTrigger>
                          <SelectValue placeholder="选择网络环境" />
                        </SelectTrigger>
                      </FormControl>
                      <SelectContent>
                        <SelectItem value="devnet">Devnet (开发网络)</SelectItem>
                        <SelectItem value="mainnet">Mainnet (主网)</SelectItem>
                        <SelectItem value="custom">自定义网络</SelectItem>
                      </SelectContent>
                    </Select>
                    <FormDescription>
                      当前激活的网络环境，影响所有交易和余额查询
                    </FormDescription>
                    <FormMessage />
                  </FormItem>
                )}
              />

              {/* RPC Endpoint Configuration */}
              <div className="space-y-4">
                <h4 className="text-sm font-medium">RPC 节点配置</h4>
                
                {/* Mainnet RPC */}
                <FormField
                  control={form.control}
                  name="mainnet_rpc_url"
                  render={({ field }) => (
                    <FormItem>
                      <FormLabel className="flex items-center justify-between">
                        <span>Mainnet RPC URL</span>
                        <div className="flex items-center gap-2">
                          {getConnectionStatusIcon('mainnet')}
                          <Button
                            type="button"
                            variant="outline"
                            size="sm"
                            onClick={() => testConnection('mainnet', field.value || '')}
                            disabled={testingConnections.has('mainnet') || !field.value}
                          >
                            {testingConnections.has('mainnet') ? '测试中...' : '测试连接'}
                          </Button>
                        </div>
                      </FormLabel>
                      <FormControl>
                        <Input
                          placeholder="https://api.mainnet-beta.solana.com"
                          {...field}
                        />
                      </FormControl>
                      <FormMessage />
                    </FormItem>
                  )}
                />

                {/* Devnet RPC */}
                <FormField
                  control={form.control}
                  name="devnet_rpc_url"
                  render={({ field }) => (
                    <FormItem>
                      <FormLabel className="flex items-center justify-between">
                        <span>Devnet RPC URL</span>
                        <div className="flex items-center gap-2">
                          {getConnectionStatusIcon('devnet')}
                          <Button
                            type="button"
                            variant="outline"
                            size="sm"
                            onClick={() => testConnection('devnet', field.value || '')}
                            disabled={testingConnections.has('devnet') || !field.value}
                          >
                            {testingConnections.has('devnet') ? '测试中...' : '测试连接'}
                          </Button>
                        </div>
                      </FormLabel>
                      <FormControl>
                        <Input
                          placeholder="https://api.devnet.solana.com"
                          {...field}
                        />
                      </FormControl>
                      <FormMessage />
                    </FormItem>
                  )}
                />

                {/* Custom Network Configuration */}
                {watchedNetwork === 'custom' && (
                  <>
                    <FormField
                      control={form.control}
                      name="custom_network_name"
                      render={({ field }) => (
                        <FormItem>
                          <FormLabel>自定义网络名称</FormLabel>
                          <FormControl>
                            <Input
                              placeholder="例如: Local Validator"
                              {...field}
                            />
                          </FormControl>
                          <FormMessage />
                        </FormItem>
                      )}
                    />
                    
                    <FormField
                      control={form.control}
                      name="custom_rpc_url"
                      render={({ field }) => (
                        <FormItem>
                          <FormLabel className="flex items-center justify-between">
                            <span>自定义 RPC URL</span>
                            <div className="flex items-center gap-2">
                              {getConnectionStatusIcon('custom')}
                              <Button
                                type="button"
                                variant="outline"
                                size="sm"
                                onClick={() => testConnection('custom', field.value || '')}
                                disabled={testingConnections.has('custom') || !field.value}
                              >
                                {testingConnections.has('custom') ? '测试中...' : '测试连接'}
                              </Button>
                            </div>
                          </FormLabel>
                          <FormControl>
                            <Input
                              placeholder="http://localhost:8899"
                              {...field}
                            />
                          </FormControl>
                          <FormMessage />
                        </FormItem>
                      )}
                    />
                  </>
                )}
              </div>

              {/* Transaction Settings */}
              <div className="space-y-4">
                <h4 className="text-sm font-medium">交易加速设置</h4>
                
                <FormField
                  control={form.control}
                  name="enable_jito_acceleration"
                  render={({ field }) => (
                    <FormItem className="flex flex-row items-center justify-between rounded-lg border p-4">
                      <div className="space-y-0.5">
                        <FormLabel className="text-base">启用 Jito 加速</FormLabel>
                        <FormDescription>
                          使用 Jito 优化交易处理速度 (仅主网可用)
                        </FormDescription>
                      </div>
                      <FormControl>
                        <Switch
                          checked={field.value}
                          onCheckedChange={field.onChange}
                          disabled={watchedNetwork !== 'mainnet'}
                        />
                      </FormControl>
                    </FormItem>
                  )}
                />

                <FormField
                  control={form.control}
                  name="enable_bloxroute_acceleration"
                  render={({ field }) => (
                    <FormItem className="flex flex-row items-center justify-between rounded-lg border p-4">
                      <div className="space-y-0.5">
                        <FormLabel className="text-base">启用 BloxRoute 加速</FormLabel>
                        <FormDescription>
                          使用 BloxRoute 网络加速交易传播
                        </FormDescription>
                      </div>
                      <FormControl>
                        <Switch
                          checked={field.value}
                          onCheckedChange={field.onChange}
                        />
                      </FormControl>
                    </FormItem>
                  )}
                />

                <div className="grid grid-cols-2 gap-4">
                  <FormField
                    control={form.control}
                    name="priority_fee_unit_limit"
                    render={({ field }) => (
                      <FormItem>
                        <FormLabel>计算单元限制 (Unit Limit)</FormLabel>
                        <FormControl>
                          <Input
                            type="number"
                            min="100000"
                            max="2000000"
                            {...field}
                            onChange={(e) => field.onChange(parseInt(e.target.value))}
                          />
                        </FormControl>
                        <FormDescription>
                          交易可使用的最大计算单元数量
                        </FormDescription>
                        <FormMessage />
                      </FormItem>
                    )}
                  />

                  <FormField
                    control={form.control}
                    name="priority_fee_unit_price"
                    render={({ field }) => (
                      <FormItem>
                        <FormLabel>单元价格 (Unit Price)</FormLabel>
                        <FormControl>
                          <Input
                            type="number"
                            min="1000"
                            max="100000000"
                            {...field}
                            onChange={(e) => field.onChange(parseInt(e.target.value))}
                          />
                        </FormControl>
                        <FormDescription>
                          每个计算单元的价格 (micro-lamports)
                        </FormDescription>
                        <FormMessage />
                      </FormItem>
                    )}
                  />
                </div>

                {/* Priority Fee Cost Display */}
                <div className="p-3 bg-muted rounded-lg">
                  <p className="text-sm font-medium">预估优先级费用</p>
                  <p className="text-lg font-mono">
                    {((form.watch('priority_fee_unit_limit') * form.watch('priority_fee_unit_price')) / 1000000000).toFixed(6)} SOL
                  </p>
                  <p className="text-xs text-muted-foreground mt-1">
                    {form.watch('priority_fee_unit_price').toLocaleString()} micro-lamports/CU × {form.watch('priority_fee_unit_limit').toLocaleString()} CU
                  </p>
                </div>
              </div>

              {/* Current Network Status */}
              <Alert>
                <Wifi className="h-4 w-4" />
                <AlertDescription>
                  当前激活网络: <strong>{getNetworkDisplayName(watchedNetwork)}</strong>
                  {watchedNetwork === 'mainnet' && !form.watch('enable_jito_acceleration') && (
                    <span className="text-yellow-600 ml-2">
                      (建议启用 Jito 以获得更好的交易体验)
                    </span>
                  )}
                </AlertDescription>
              </Alert>

              {/* Submit Button */}
              <div className="flex justify-end">
                <Button type="submit" disabled={isSaving}>
                  {isSaving && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
                  保存设置
                </Button>
              </div>
            </form>
          </Form>
        </CardContent>
      </Card>
    </div>
  )
}