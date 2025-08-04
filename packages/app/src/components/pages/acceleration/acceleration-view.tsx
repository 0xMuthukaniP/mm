'use client'

import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue
} from '@/components/ui/select'
import { Separator } from '@/components/ui/separator'
import { Switch } from '@/components/ui/switch'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { RpcEndpointManager } from '@/components/rpc-endpoint-manager'
import { useNetworkStore } from '@/lib/stores/network-store'
import type { RpcEndpoint } from '@stardust-labs/shared'
import { getRpcEndpoint, type SolanaNetwork } from '@/lib/rpc-config'
import { 
  getHeliusPriorityFees, 
  microLamportsToSol, 
  formatPriorityFee,
  isHeliusEndpoint,
  type PriorityFeeRecommendation 
} from '@/lib/services/helius-priority-fee'
import { AlertTriangle, CloudCog, Info, Settings, Zap, RefreshCw, Wifi, WifiOff, CheckCircle, AlertCircle } from 'lucide-react'
import { useEffect, useState } from 'react'
import { toast } from 'sonner'
import { createClient } from '@/lib/supabase/client'
import { type NetworkSettings, type NetworkType, createNetworkConfigService } from '@stardust-labs/shared'
import { useNetwork } from '@/components/providers/network-provider'

interface NetworkConfig {
  rpcEndpoint: string
  priorityFee: {
    unitLimit: number
    unitPrice: number
  }
  jitoConfig: {
    enabled: boolean
    tipLamports: number
    blockEngine: string
  }
  bloxrouteConfig: {
    enabled: boolean
    authToken: string
    endpoint: string
    tipLamports: number
    frontRunning: boolean
  }
}

const DEFAULT_CONFIGS: Record<SolanaNetwork, NetworkConfig> = {
  mainnet: {
    rpcEndpoint: 'https://api.mainnet-beta.solana.com',
    priorityFee: {
      unitLimit: 1000000,
      unitPrice: 1000000
    },
    jitoConfig: {
      enabled: true,
      tipLamports: 10000,
      blockEngine: 'https://mainnet.block-engine.jito.wtf'
    },
    bloxrouteConfig: {
      enabled: false,
      authToken: '',
      endpoint: 'https://solana-mainnet.bloxroute.com',
      tipLamports: 10000,
      frontRunning: true
    }
  },
  devnet: {
    rpcEndpoint: 'https://api.devnet.solana.com',
    priorityFee: {
      unitLimit: 300000,
      unitPrice: 50000
    },
    jitoConfig: {
      enabled: false,
      tipLamports: 10000,
      blockEngine: 'https://devnet.block-engine.jito.wtf'
    },
    bloxrouteConfig: {
      enabled: false,
      authToken: '',
      endpoint: '',
      tipLamports: 10000,
      frontRunning: false
    }
  }
}

export function AccelerationView() {
  const { currentNetwork } = useNetworkStore()
  const selectedNetwork = currentNetwork === 'custom' ? 'devnet' : currentNetwork as SolanaNetwork // Fallback custom to devnet
  const [config, setConfig] = useState<NetworkConfig>(DEFAULT_CONFIGS[selectedNetwork])
  const [isLoading, setIsLoading] = useState(false)
  const [priorityFeeRecommendations, setPriorityFeeRecommendations] = useState<PriorityFeeRecommendation | null>(null)
  const [isFetchingFees, setIsFetchingFees] = useState(false)
  const [currentUser, setCurrentUser] = useState<{ id: string } | null>(null)
  const [activeRpcEndpoint, setActiveRpcEndpoint] = useState<RpcEndpoint | null>(null)

  // Network provider for reinitializing after changes
  const { reinitialize } = useNetwork()

  // Network settings state
  const [isSavingNetworkSettings, setIsSavingNetworkSettings] = useState(false)
  const [currentNetworkSettings, setCurrentNetworkSettings] = useState<NetworkSettings | null>(null)

  const supabase = createClient()
  const networkService = createNetworkConfigService(supabase as any)

  // Get current user on mount
  useEffect(() => {
    const fetchUser = async () => {
      const { data: { user } } = await supabase.auth.getUser()
      if (user) {
        setCurrentUser({ id: user.id })
      }
    }
    fetchUser()
  }, [])

  // Load configuration from localStorage on component mount and network change
  useEffect(() => {
    const savedConfigs = localStorage.getItem('acceleration-configs')
    if (savedConfigs) {
      try {
        const parsedConfigs = JSON.parse(savedConfigs)
        if (parsedConfigs[selectedNetwork]) {
          setConfig(parsedConfigs[selectedNetwork])
        }
      } catch (error) {
        console.error('Failed to load saved configs:', error)
      }
    }
  }, [selectedNetwork])

  // Update config when network changes
  useEffect(() => {
    const savedConfigs = localStorage.getItem('acceleration-configs')
    if (savedConfigs) {
      try {
        const parsedConfigs = JSON.parse(savedConfigs)
        if (parsedConfigs[selectedNetwork]) {
          setConfig(parsedConfigs[selectedNetwork])
          return
        }
      } catch (error) {
        console.error('Failed to load saved configs:', error)
      }
    }
    // Use default config if no saved config exists
    setConfig(DEFAULT_CONFIGS[selectedNetwork])
  }, [selectedNetwork])

  const updateConfig = (updates: Partial<NetworkConfig>) => {
    setConfig(prev => ({ ...prev, ...updates }))
  }

  const updatePriorityFee = (updates: Partial<NetworkConfig['priorityFee']>) => {
    setConfig(prev => ({
      ...prev,
      priorityFee: { ...prev.priorityFee, ...updates }
    }))
  }

  const updateJitoConfig = (updates: Partial<NetworkConfig['jitoConfig']>) => {
    setConfig(prev => ({
      ...prev,
      jitoConfig: { ...prev.jitoConfig, ...updates }
    }))
  }

  const updateBloxrouteConfig = (updates: Partial<NetworkConfig['bloxrouteConfig']>) => {
    setConfig(prev => ({
      ...prev,
      bloxrouteConfig: { ...prev.bloxrouteConfig, ...updates }
    }))
  }

  const handleSave = () => {
    setIsLoading(true)
    try {
      // Load existing configs
      const existingConfigs = localStorage.getItem('acceleration-configs')
      const configs = existingConfigs ? JSON.parse(existingConfigs) : {}
      
      // Update current network config
      configs[selectedNetwork] = config
      
      // Save to localStorage
      localStorage.setItem('acceleration-configs', JSON.stringify(configs))
      
      toast.success('配置已保存', {
        description: `${selectedNetwork === 'mainnet' ? '主网' : '开发网'}的交易加速配置已成功保存`,
        duration: 3000
      })
    } catch (error) {
      console.error('Failed to save config:', error)
      toast.error('保存失败', {
        description: '无法保存配置，请重试',
        duration: 3000
      })
    } finally {
      setIsLoading(false)
    }
  }

  const handleReset = () => {
    setConfig(DEFAULT_CONFIGS[selectedNetwork])
    toast.info('配置已重置', {
      description: '已恢复到默认配置',
      duration: 2000
    })
  }

  const handleTestConnection = async () => {
    setIsLoading(true)
    try {
      const response = await fetch(config.rpcEndpoint, {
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
      
      if (response.ok) {
        toast.success('连接测试成功', {
          description: 'RPC节点连接正常',
          duration: 3000
        })
      } else {
        throw new Error('连接失败')
      }
    } catch (error) {
      toast.error('连接测试失败', {
        description: '无法连接到RPC节点，请检查端点配置',
        duration: 3000
      })
    } finally {
      setIsLoading(false)
    }
  }

  const fetchPriorityFeeRecommendations = async () => {
    setIsFetchingFees(true)
    try {
      const recommendations = await getHeliusPriorityFees(config.rpcEndpoint)
      setPriorityFeeRecommendations(recommendations)
      
      if (isHeliusEndpoint(config.rpcEndpoint)) {
        toast.success('获取费用建议成功', {
          description: '已从Helius API获取最新的优先级费用建议',
          duration: 3000
        })
      } else {
        toast.info('使用默认费用建议', {
          description: '当前RPC不支持动态费用查询，使用默认建议值',
          duration: 3000
        })
      }
    } catch (error) {
      console.error('Failed to fetch priority fee recommendations:', error)
      toast.error('获取费用建议失败', {
        description: '无法获取优先级费用建议，请稍后重试',
        duration: 3000
      })
    } finally {
      setIsFetchingFees(false)
    }
  }

  // Fetch priority fee recommendations when RPC endpoint changes
  useEffect(() => {
    if (config.rpcEndpoint) {
      fetchPriorityFeeRecommendations()
    }
  }, [config.rpcEndpoint])

  // Load current network settings
  useEffect(() => {
    loadCurrentNetworkSettings()
  }, [])

  const loadCurrentNetworkSettings = async () => {
    try {
      setIsLoading(true)
      const settings = await networkService.getEffectiveNetworkSettings()
      
      if (settings) {
        setCurrentNetworkSettings(settings)
        
        // Update acceleration config to match network settings
        const networkConfig = {
          ...config,
          rpcEndpoint: getCurrentRpcUrl(settings),
          priorityFee: {
            unitLimit: settings.priority_fee_unit_limit || 300000,
            unitPrice: settings.priority_fee_unit_price || 50000
          }
        }
        setConfig(networkConfig)
      }
    } catch (error) {
      console.error('Failed to load network settings:', error)
      toast.error('加载网络设置失败')
    } finally {
      setIsLoading(false)
    }
  }

  const getCurrentRpcUrl = (settings: NetworkSettings): string => {
    // RPC URLs are now managed in the rpc_endpoints table
    // This function is deprecated but kept for backward compatibility
    switch (settings.active_network) {
      case 'mainnet':
        return 'https://api.mainnet-beta.solana.com'
      case 'devnet':
        return 'https://api.devnet.solana.com'
      case 'custom':
        return 'http://localhost:8899'
      default:
        return 'https://api.devnet.solana.com'
    }
  }


  const handleSaveNetworkSettings = async () => {
    try {
      setIsSavingNetworkSettings(true)
      
      // Get current user
      const { data: { user } } = await supabase.auth.getUser()
      if (!user) {
        toast.error('请先登录')
        return
      }

      // Prepare network settings update
      const settingsUpdate: Partial<NetworkSettings> = {
        active_network: currentNetwork,
        priority_fee_unit_price: config.priorityFee.unitPrice,
        priority_fee_unit_limit: config.priorityFee.unitLimit,
        enable_jito_acceleration: config.jitoConfig.enabled,
        enable_bloxroute_acceleration: config.bloxrouteConfig.enabled
      }

      // Update network settings
      const success = await networkService.updateUserNetworkSettings(user.id, settingsUpdate)

      if (success) {
        // Also save acceleration config to localStorage
        handleSave()
        toast.success('网络环境和交易加速设置已保存')
        await loadCurrentNetworkSettings() // Reload to get updated settings
        
        // Reinitialize network provider to pick up the changes
        await reinitialize()
        console.log('Network provider reinitialized after settings change')
      } else {
        toast.error('保存网络设置失败')
      }
    } catch (error) {
      console.error('Failed to save network settings:', error)
      toast.error('保存网络设置失败')
    } finally {
      setIsSavingNetworkSettings(false)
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


  return (
    <div className='container py-6 px-4 max-w-4xl mx-auto'>
      <Card>
        <CardHeader className='border-b'>
          <div className='flex items-center gap-2'>
            <Wifi className='h-5 w-5 text-primary' />
            <CardTitle>网络环境和交易加速</CardTitle>
          </div>
          <CardDescription>
            配置全局网络环境，设置后将在所有功能中统一使用。管理RPC节点、优先级费用、Jito加速和Bloxroute加速参数
          </CardDescription>
        </CardHeader>

        <CardContent className='pt-6'>
          <div className='space-y-6'>
            {/* Current Network Display */}
            <Alert>
              <Wifi className='h-4 w-4' />
              <AlertDescription>
                当前网络: <strong>{getNetworkDisplayName(currentNetwork)}</strong>
                {selectedNetwork === 'devnet' && (
                  <span className='text-muted-foreground ml-2'>
                    (开发网络仅支持RPC交易，Jito和Bloxroute加速不可用)
                  </span>
                )}
              </AlertDescription>
            </Alert>

            <Tabs defaultValue='rpc' className='w-full'>
              <TabsList className='grid w-full grid-cols-4'>
                <TabsTrigger value='rpc'>RPC配置</TabsTrigger>
                <TabsTrigger value='priority'>优先级费用</TabsTrigger>
                <TabsTrigger value='jito' disabled={selectedNetwork === 'devnet'}>
                  Jito加速
                </TabsTrigger>
                <TabsTrigger value='bloxroute' disabled={selectedNetwork === 'devnet'}>
                  Bloxroute加速
                </TabsTrigger>
              </TabsList>


              {/* RPC Configuration */}
              <TabsContent value='rpc' className='space-y-4'>
                {currentUser && (
                  <RpcEndpointManager
                    userId={currentUser.id}
                    network={currentNetwork}
                    onActiveEndpointChange={(endpoint) => {
                      setActiveRpcEndpoint(endpoint)
                      if (endpoint) {
                        updateConfig({ rpcEndpoint: endpoint.url })
                      }
                    }}
                  />
                )}
              </TabsContent>

              {/* Priority Fee Configuration */}
              <TabsContent value='priority' className='space-y-4'>
                <Card>
                  <CardHeader>
                    <CardTitle className='flex items-center gap-2'>
                      <Settings className='h-4 w-4' />
                      优先级费用配置
                    </CardTitle>
                    <CardDescription>
                      设置交易的优先级费用，提高交易被处理的优先级
                    </CardDescription>
                  </CardHeader>
                  <CardContent className='space-y-4'>
                    <div className='grid grid-cols-1 md:grid-cols-2 gap-4'>
                      <div className='space-y-2'>
                        <Label htmlFor='unit-limit'>计算单元限制</Label>
                        <Input
                          id='unit-limit'
                          type='number'
                          value={config.priorityFee.unitLimit}
                          onChange={(e) => updatePriorityFee({ unitLimit: parseInt(e.target.value) || 0 })}
                        />
                        <p className='text-xs text-muted-foreground'>
                          设置交易可以使用的最大计算单元数量
                        </p>
                      </div>

                      <div className='space-y-2'>
                        <Label htmlFor='unit-price'>单元价格 (micro-lamports)</Label>
                        <Input
                          id='unit-price'
                          type='number'
                          value={config.priorityFee.unitPrice}
                          onChange={(e) => updatePriorityFee({ unitPrice: parseInt(e.target.value) || 0 })}
                        />
                        <p className='text-xs text-muted-foreground'>
                          每个计算单元的价格，以micro-lamports为单位
                        </p>
                      </div>
                    </div>

                    <div className='space-y-2'>
                      <div className='flex items-center justify-between'>
                        <Label>预设费用等级</Label>
                        <Button
                          variant='outline'
                          size='sm'
                          onClick={fetchPriorityFeeRecommendations}
                          disabled={isFetchingFees}
                        >
                          <RefreshCw className={`h-3 w-3 mr-1 ${isFetchingFees ? 'animate-spin' : ''}`} />
                          刷新建议
                        </Button>
                      </div>
                      
                      {priorityFeeRecommendations && (
                        <div className='grid grid-cols-1 md:grid-cols-4 gap-2'>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.slow 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>慢速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(priorityFeeRecommendations.slow)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.standard 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>标准</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(priorityFeeRecommendations.standard)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.fast 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>快速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(priorityFeeRecommendations.fast)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.turbo 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>极速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(priorityFeeRecommendations.turbo)}
                              </div>
                            </div>
                          </Button>
                        </div>
                      )}
                      
                      {!priorityFeeRecommendations && (
                        <div className='grid grid-cols-1 md:grid-cols-3 gap-2'>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ unitLimit: 300000, unitPrice: 10000 })}
                          >
                            低费用
                          </Button>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ unitLimit: 300000, unitPrice: 50000 })}
                          >
                            标准费用
                          </Button>
                          <Button
                            variant='outline'
                            onClick={() => updatePriorityFee({ unitLimit: 300000, unitPrice: 100000 })}
                          >
                            高费用
                          </Button>
                        </div>
                      )}
                    </div>

                    <div className='space-y-3'>
                      <div className='p-3 bg-muted rounded-lg'>
                        <p className='text-sm font-medium'>预估费用</p>
                        <p className='text-lg font-mono'>
                          {((config.priorityFee.unitLimit * config.priorityFee.unitPrice) / 1000000000).toFixed(6)} SOL
                        </p>
                        <p className='text-xs text-muted-foreground mt-1'>
                          {config.priorityFee.unitPrice.toLocaleString()} micro-lamports/CU × {config.priorityFee.unitLimit.toLocaleString()} CU
                        </p>
                      </div>

                      {isHeliusEndpoint(config.rpcEndpoint) && (
                        <Alert className='bg-blue-50'>
                          <Info className='h-4 w-4' />
                          <AlertDescription>
                            使用Helius RPC可获取实时网络费用建议，帮助您选择最优的优先级费用设置。
                          </AlertDescription>
                        </Alert>
                      )}

                      {!isHeliusEndpoint(config.rpcEndpoint) && priorityFeeRecommendations && (
                        <Alert className='bg-amber-50'>
                          <AlertTriangle className='h-4 w-4' />
                          <AlertDescription>
                            当前RPC不支持动态费用查询。建议切换到Helius RPC以获取实时费用建议。
                          </AlertDescription>
                        </Alert>
                      )}
                    </div>
                  </CardContent>
                </Card>
              </TabsContent>

              {/* Jito Configuration */}
              <TabsContent value='jito' className='space-y-4'>
                <Card>
                  <CardHeader>
                    <CardTitle className='flex items-center gap-2'>
                      <Zap className='h-4 w-4' />
                      Jito MEV加速配置
                    </CardTitle>
                    <CardDescription>
                      配置Jito网络的MEV加速参数，仅在主网可用
                    </CardDescription>
                  </CardHeader>
                  <CardContent className='space-y-4'>
                    <div className='flex items-center justify-between'>
                      <div>
                        <Label htmlFor='jito-enable'>启用Jito加速</Label>
                        <p className='text-sm text-muted-foreground'>
                          使用Jito网络进行交易加速
                        </p>
                      </div>
                      <Switch
                        id='jito-enable'
                        checked={config.jitoConfig.enabled}
                        onCheckedChange={(enabled) => updateJitoConfig({ enabled })}
                        disabled={selectedNetwork === 'devnet'}
                      />
                    </div>

                    {config.jitoConfig.enabled && (
                      <>
                        <div className='space-y-2'>
                          <Label htmlFor='jito-tip'>Jito小费 (lamports)</Label>
                          <Input
                            id='jito-tip'
                            type='number'
                            value={config.jitoConfig.tipLamports}
                            onChange={(e) => updateJitoConfig({ tipLamports: parseInt(e.target.value) || 0 })}
                          />
                          <p className='text-xs text-muted-foreground'>
                            支付给Jito验证者的小费，单位为lamports (1 SOL = 10^9 lamports)
                          </p>
                        </div>

                        <div className='grid grid-cols-1 md:grid-cols-3 gap-2'>
                          <Button
                            variant={config.jitoConfig.tipLamports === 10000 ? 'secondary' : 'outline'}
                            onClick={() => updateJitoConfig({ tipLamports: 10000 })}
                          >
                            低速 0.00001 SOL
                          </Button>
                          <Button
                            variant={config.jitoConfig.tipLamports === 100000 ? 'secondary' : 'outline'}
                            onClick={() => updateJitoConfig({ tipLamports: 100000 })}
                          >
                            标准 0.0001 SOL
                          </Button>
                          <Button
                            variant={config.jitoConfig.tipLamports === 1000000 ? 'secondary' : 'outline'}
                            onClick={() => updateJitoConfig({ tipLamports: 1000000 })}
                          >
                            高速 0.001 SOL
                          </Button>
                        </div>

                        <div className='space-y-2'>
                          <Label htmlFor='block-engine'>区块引擎端点</Label>
                          <Input
                            id='block-engine'
                            value={config.jitoConfig.blockEngine}
                            onChange={(e) => updateJitoConfig({ blockEngine: e.target.value })}
                            placeholder='https://mainnet.block-engine.jito.wtf'
                          />
                          <p className='text-xs text-muted-foreground'>
                            Jito区块引擎的端点地址
                          </p>
                        </div>

                        <Alert className='bg-amber-50'>
                          <AlertTriangle className='h-4 w-4' />
                          <AlertDescription>
                            Jito加速依赖于网络状况，在拥堵时期可能会有较高的失败率。建议在链上活动较少时使用。
                          </AlertDescription>
                        </Alert>
                      </>
                    )}
                  </CardContent>
                </Card>
              </TabsContent>

              {/* Bloxroute Configuration */}
              <TabsContent value='bloxroute' className='space-y-4'>
                <Card>
                  <CardHeader>
                    <CardTitle className='flex items-center gap-2'>
                      <Zap className='h-4 w-4' />
                      Bloxroute加速配置
                    </CardTitle>
                    <CardDescription>
                      配置Bloxroute网络的交易加速参数，仅在主网可用
                    </CardDescription>
                  </CardHeader>
                  <CardContent className='space-y-4'>
                    <div className='flex items-center justify-between'>
                      <div>
                        <Label htmlFor='bloxroute-enable'>启用Bloxroute加速</Label>
                        <p className='text-sm text-muted-foreground'>
                          使用Bloxroute网络进行交易加速
                        </p>
                      </div>
                      <Switch
                        id='bloxroute-enable'
                        checked={config.bloxrouteConfig.enabled}
                        onCheckedChange={(enabled) => updateBloxrouteConfig({ enabled })}
                        disabled={selectedNetwork === 'devnet'}
                      />
                    </div>

                    {config.bloxrouteConfig.enabled && (
                      <>
                        <div className='space-y-2'>
                          <Label htmlFor='bloxroute-token'>API授权令牌</Label>
                          <Input
                            id='bloxroute-token'
                            type='password'
                            value={config.bloxrouteConfig.authToken}
                            onChange={(e) => updateBloxrouteConfig({ authToken: e.target.value })}
                            placeholder='输入Bloxroute API Token'
                          />
                          <p className='text-xs text-muted-foreground'>
                            从Bloxroute控制台获取的API授权令牌
                          </p>
                        </div>

                        <div className='space-y-2'>
                          <Label htmlFor='bloxroute-endpoint'>服务端点</Label>
                          <Input
                            id='bloxroute-endpoint'
                            value={config.bloxrouteConfig.endpoint}
                            onChange={(e) => updateBloxrouteConfig({ endpoint: e.target.value })}
                            placeholder='https://solana-mainnet.bloxroute.com'
                          />
                        </div>

                        <div className='space-y-2'>
                          <Label htmlFor='bloxroute-tip'>小费 (lamports)</Label>
                          <Input
                            id='bloxroute-tip'
                            type='number'
                            value={config.bloxrouteConfig.tipLamports}
                            onChange={(e) => updateBloxrouteConfig({ tipLamports: parseInt(e.target.value) || 0 })}
                          />
                        </div>

                        <div className='flex items-center justify-between'>
                          <div>
                            <Label htmlFor='front-running'>启用抢跑保护</Label>
                            <p className='text-sm text-muted-foreground'>
                              防止交易被抢跑
                            </p>
                          </div>
                          <Switch
                            id='front-running'
                            checked={config.bloxrouteConfig.frontRunning}
                            onCheckedChange={(frontRunning) => updateBloxrouteConfig({ frontRunning })}
                          />
                        </div>

                        <Alert className='bg-blue-50'>
                          <Info className='h-4 w-4' />
                          <AlertDescription>
                            Bloxroute是付费服务，需要有效的API令牌。请访问Bloxroute官网注册并获取授权。
                          </AlertDescription>
                        </Alert>
                      </>
                    )}
                  </CardContent>
                </Card>
              </TabsContent>
            </Tabs>

            <Separator />

            {/* Action Buttons */}
            <div className='flex justify-between'>
              <Button variant='outline' onClick={handleReset}>
                重置为默认
              </Button>
              <div className='flex gap-2'>
                <Button 
                  variant='outline' 
                  onClick={handleTestConnection}
                  disabled={isLoading}
                >
                  测试连接
                </Button>
                <Button onClick={handleSaveNetworkSettings} disabled={isLoading || isSavingNetworkSettings}>
                  {(isLoading || isSavingNetworkSettings) ? '保存中...' : '保存网络环境和加速设置'}
                </Button>
              </div>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}