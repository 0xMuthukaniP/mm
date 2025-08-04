'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import { Slider } from '@/components/ui/slider'
import { Textarea } from '@/components/ui/textarea'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue
} from '@/components/ui/select'
import { Badge } from '@/components/ui/badge'
import { useSupabase } from '@/providers/supabase-provider'
import { useWalletData } from '@/hooks/use-wallet-data'
import { useState, useCallback } from 'react'
import { toast } from 'sonner'
import { 
  TrendingUp, 
  Wallet, 
  Clock,
  DollarSign,
  BarChart3,
  Settings,
  AlertTriangle,
  Users,
  Timer,
  Target
} from 'lucide-react'

interface MarketMakerConfig {
  // Target token
  targetToken: string
  
  // Wallet selection
  selectedWallets: string[]
  useAllWallets: boolean
  
  // Trading parameters
  tradeFrequencyMs: number
  minTradeAmount: number
  maxTradeAmount: number
  
  // Strategy
  strategy: 'balanced' | 'buy_heavy' | 'sell_heavy' | 'random'
  buySellRatio: number
  
  // Risk management
  maxPositionPerWallet: number
  stopLossPercentage: number
  takeProfitPercentage: number
  slippage: number
  
  // Execution settings
  priorityFeeEnabled: boolean
  unitLimit: number
  unitPrice: number
  
  // Control parameters
  durationHours: number
  maxTotalVolume: number
  
  // Advanced settings
  randomizeAmounts: boolean
  coordinateTrades: boolean
  avoidSameBlock: boolean
}

export function MarketMakerConfig() {
  const { supabase } = useSupabase()
  const { wallets, loading: walletsLoading } = useWalletData()
  const [loading, setLoading] = useState(false)
  
  const [config, setConfig] = useState<MarketMakerConfig>({
    targetToken: '',
    selectedWallets: [],
    useAllWallets: false,
    tradeFrequencyMs: 30000, // 30 seconds
    minTradeAmount: 0.01,
    maxTradeAmount: 0.1,
    strategy: 'balanced',
    buySellRatio: 0.5,
    maxPositionPerWallet: 10,
    stopLossPercentage: 20,
    takeProfitPercentage: 50,
    slippage: 1000, // 10%
    priorityFeeEnabled: true,
    unitLimit: 100000,
    unitPrice: 1000,
    durationHours: 1,
    maxTotalVolume: 100,
    randomizeAmounts: true,
    coordinateTrades: false,
    avoidSameBlock: true
  })

  // Get all wallets for selection
  const allWallets = Object.values(wallets).flat()

  const handleWalletToggle = useCallback((walletId: string) => {
    setConfig(prev => ({
      ...prev,
      selectedWallets: prev.selectedWallets.includes(walletId)
        ? prev.selectedWallets.filter(id => id !== walletId)
        : [...prev.selectedWallets, walletId]
    }))
  }, [])

  const handleSelectAllWallets = useCallback((selectAll: boolean) => {
    setConfig(prev => ({
      ...prev,
      useAllWallets: selectAll,
      selectedWallets: selectAll ? allWallets.map(w => w.id) : []
    }))
  }, [allWallets])

  const handleStartMarketMaker = useCallback(async () => {
    try {
      setLoading(true)

      // Validation
      if (!config.targetToken) {
        throw new Error('请输入目标代币地址')
      }

      const walletAddresses = config.useAllWallets 
        ? allWallets.map(w => w.address)
        : allWallets.filter(w => config.selectedWallets.includes(w.id)).map(w => w.address)

      if (walletAddresses.length < 10) {
        throw new Error('至少需要选择10个钱包')
      }

      if (walletAddresses.length > 300) {
        throw new Error('最多支持300个钱包')
      }

      if (config.durationHours <= 0 && config.maxTotalVolume <= 0) {
        throw new Error('请设置运行时长或最大交易量')
      }

      // Create task metadata
      const taskMetadata = {
        target_token: config.targetToken,
        wallet_addresses: walletAddresses,
        trade_frequency_ms: config.tradeFrequencyMs,
        min_trade_amount: config.minTradeAmount,
        max_trade_amount: config.maxTradeAmount,
        strategy: config.strategy,
        buy_sell_ratio: config.buySellRatio / 100,
        max_position_per_wallet: config.maxPositionPerWallet,
        stop_loss_percentage: config.stopLossPercentage,
        take_profit_percentage: config.takeProfitPercentage,
        slippage: config.slippage,
        priority_fee: config.priorityFeeEnabled ? {
          unit_limit: config.unitLimit,
          unit_price: config.unitPrice
        } : undefined,
        duration_hours: config.durationHours,
        max_total_volume: config.maxTotalVolume,
        randomize_amounts: config.randomizeAmounts,
        coordinate_trades: config.coordinateTrades,
        avoid_same_block: config.avoidSameBlock
      }

      // Create task
      const { data: taskId, error } = await supabase.rpc('create_task_with_states', {
        p_type: 'auto-market-maker',
        p_priority: 2,
        p_metadata: {
          description: `自动做市: ${config.targetToken.slice(0, 8)}... (${walletAddresses.length}个钱包)`,
          ...taskMetadata
        },
        p_max_retries: 1, // Market making should not retry automatically
        p_dependencies: [],
        p_initial_states: [{
          status: 'SUBMITTED',
          timestamp: Date.now(),
          req: taskMetadata,
          logs: [{
            level: 'info',
            message: '自动做市任务已创建',
            timestamp: Date.now(),
            context: {
              targetToken: config.targetToken,
              walletCount: walletAddresses.length,
              strategy: config.strategy,
              duration: config.durationHours
            }
          }]
        }]
      })

      if (error) throw error

      toast.success('自动做市任务已创建', {
        description: `任务ID: ${taskId} - 使用${walletAddresses.length}个钱包`,
        action: {
          label: '查看任务',
          onClick: () => window.open(`/task/${taskId}`, '_blank')
        }
      })

      // Reset form
      setConfig(prev => ({
        ...prev,
        targetToken: '',
        selectedWallets: [],
        useAllWallets: false
      }))

    } catch (error) {
      console.error('Start market maker error:', error)
      toast.error('创建自动做市任务失败', {
        description: error instanceof Error ? error.message : '未知错误'
      })
    } finally {
      setLoading(false)
    }
  }, [config, supabase, allWallets])

  const estimatedTrades = config.durationHours > 0 
    ? Math.floor((config.durationHours * 60 * 60 * 1000) / config.tradeFrequencyMs) * config.selectedWallets.length * 0.1
    : 0

  return (
    <div className='space-y-6'>
      {/* Target Token */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Target className='w-5 h-5' />
            目标代币配置
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='space-y-2'>
            <Label>代币合约地址</Label>
            <Input
              placeholder='输入要做市的代币地址'
              value={config.targetToken}
              onChange={(e) => setConfig(prev => ({ ...prev, targetToken: e.target.value }))}
            />
          </div>
        </CardContent>
      </Card>

      {/* Wallet Selection */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Users className='w-5 h-5' />
            钱包选择
          </CardTitle>
          <CardDescription>
            选择用于做市的钱包 (推荐100-300个钱包)
          </CardDescription>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='flex items-center space-x-2'>
            <Switch
              id='select-all'
              checked={config.useAllWallets}
              onCheckedChange={handleSelectAllWallets}
            />
            <Label htmlFor='select-all' className='cursor-pointer'>
              使用所有钱包 ({allWallets.length}个)
            </Label>
          </div>

          {!config.useAllWallets && (
            <div className='max-h-48 overflow-y-auto border rounded-lg p-4 space-y-2'>
              {allWallets.map(wallet => (
                <div key={wallet.id} className='flex items-center space-x-2'>
                  <input
                    type='checkbox'
                    id={wallet.id}
                    checked={config.selectedWallets.includes(wallet.id)}
                    onChange={() => handleWalletToggle(wallet.id)}
                    className='rounded'
                  />
                  <Label htmlFor={wallet.id} className='cursor-pointer flex-1 text-sm'>
                    {wallet.name || `钱包-${wallet.address.slice(0, 8)}`} 
                    <span className='text-muted-foreground ml-2'>
                      ({wallet.balance || '0'} SOL)
                    </span>
                  </Label>
                </div>
              ))}
            </div>
          )}

          <div className='text-sm text-muted-foreground'>
            已选择: {config.useAllWallets ? allWallets.length : config.selectedWallets.length} 个钱包
          </div>
        </CardContent>
      </Card>

      {/* Trading Parameters */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <BarChart3 className='w-5 h-5' />
            交易参数
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='grid grid-cols-2 gap-4'>
            <div className='space-y-2'>
              <Label>最小交易金额 (SOL)</Label>
              <Input
                type='number'
                min='0.001'
                step='0.001'
                value={config.minTradeAmount}
                onChange={(e) => setConfig(prev => ({ ...prev, minTradeAmount: parseFloat(e.target.value) || 0 }))}
              />
            </div>
            <div className='space-y-2'>
              <Label>最大交易金额 (SOL)</Label>
              <Input
                type='number'
                min='0.001'
                step='0.001'
                value={config.maxTradeAmount}
                onChange={(e) => setConfig(prev => ({ ...prev, maxTradeAmount: parseFloat(e.target.value) || 0 }))}
              />
            </div>
          </div>

          <div className='space-y-2'>
            <Label>交易频率 ({(config.tradeFrequencyMs / 1000).toFixed(0)}秒)</Label>
            <Slider
              value={[config.tradeFrequencyMs]}
              onValueChange={([value]) => setConfig(prev => ({ ...prev, tradeFrequencyMs: value }))}
              min={10000}
              max={300000}
              step={5000}
              className='w-full'
            />
          </div>

          <div className='space-y-2'>
            <Label>做市策略</Label>
            <Select
              value={config.strategy}
              onValueChange={(value: 'balanced' | 'buy_heavy' | 'sell_heavy' | 'random') =>
                setConfig(prev => ({ ...prev, strategy: value }))
              }
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='balanced'>均衡策略</SelectItem>
                <SelectItem value='buy_heavy'>买入偏重</SelectItem>
                <SelectItem value='sell_heavy'>卖出偏重</SelectItem>
                <SelectItem value='random'>随机策略</SelectItem>
              </SelectContent>
            </Select>
          </div>

          {config.strategy === 'balanced' && (
            <div className='space-y-2'>
              <Label>买卖比例 (买入: {config.buySellRatio}%, 卖出: {100 - config.buySellRatio}%)</Label>
              <Slider
                value={[config.buySellRatio]}
                onValueChange={([value]) => setConfig(prev => ({ ...prev, buySellRatio: value }))}
                min={10}
                max={90}
                step={5}
                className='w-full'
              />
            </div>
          )}
        </CardContent>
      </Card>

      {/* Risk Management */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <AlertTriangle className='w-5 h-5' />
            风险管理
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='grid grid-cols-2 gap-4'>
            <div className='space-y-2'>
              <Label>止损百分比 ({config.stopLossPercentage}%)</Label>
              <Slider
                value={[config.stopLossPercentage]}
                onValueChange={([value]) => setConfig(prev => ({ ...prev, stopLossPercentage: value }))}
                min={5}
                max={50}
                step={5}
                className='w-full'
              />
            </div>
            <div className='space-y-2'>
              <Label>止盈百分比 ({config.takeProfitPercentage}%)</Label>
              <Slider
                value={[config.takeProfitPercentage]}
                onValueChange={([value]) => setConfig(prev => ({ ...prev, takeProfitPercentage: value }))}
                min={10}
                max={200}
                step={10}
                className='w-full'
              />
            </div>
          </div>

          <div className='space-y-2'>
            <Label>滑点容差 ({(config.slippage / 100).toFixed(1)}%)</Label>
            <Slider
              value={[config.slippage]}
              onValueChange={([value]) => setConfig(prev => ({ ...prev, slippage: value }))}
              min={100}
              max={5000}
              step={100}
              className='w-full'
            />
          </div>

          <div className='space-y-2'>
            <Label>单钱包最大持仓 (SOL)</Label>
            <Input
              type='number'
              min='1'
              value={config.maxPositionPerWallet}
              onChange={(e) => setConfig(prev => ({ ...prev, maxPositionPerWallet: parseFloat(e.target.value) || 0 }))}
            />
          </div>
        </CardContent>
      </Card>

      {/* Duration and Volume Controls */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Timer className='w-5 h-5' />
            运行控制
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='grid grid-cols-2 gap-4'>
            <div className='space-y-2'>
              <Label>运行时长 (小时)</Label>
              <Input
                type='number'
                min='0'
                step='0.5'
                value={config.durationHours}
                onChange={(e) => setConfig(prev => ({ ...prev, durationHours: parseFloat(e.target.value) || 0 }))}
              />
              <div className='text-xs text-muted-foreground'>
                0表示无限制运行
              </div>
            </div>
            <div className='space-y-2'>
              <Label>最大交易量 (SOL)</Label>
              <Input
                type='number'
                min='1'
                value={config.maxTotalVolume}
                onChange={(e) => setConfig(prev => ({ ...prev, maxTotalVolume: parseFloat(e.target.value) || 0 }))}
              />
            </div>
          </div>

          {estimatedTrades > 0 && (
            <div className='p-3 bg-muted rounded-lg'>
              <div className='text-sm font-medium'>预估交易次数</div>
              <div className='text-2xl font-bold text-primary'>{estimatedTrades.toLocaleString()}</div>
              <div className='text-xs text-muted-foreground'>
                基于当前配置的粗略估算
              </div>
            </div>
          )}
        </CardContent>
      </Card>

      {/* Advanced Settings */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Settings className='w-5 h-5' />
            高级设置
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='space-y-3'>
            <div className='flex items-center space-x-2'>
              <Switch
                id='randomize'
                checked={config.randomizeAmounts}
                onCheckedChange={(checked) => setConfig(prev => ({ ...prev, randomizeAmounts: checked }))}
              />
              <Label htmlFor='randomize' className='cursor-pointer'>
                随机化交易金额
              </Label>
            </div>

            <div className='flex items-center space-x-2'>
              <Switch
                id='coordinate'
                checked={config.coordinateTrades}
                onCheckedChange={(checked) => setConfig(prev => ({ ...prev, coordinateTrades: checked }))}
              />
              <Label htmlFor='coordinate' className='cursor-pointer'>
                协调钱包交易
              </Label>
            </div>

            <div className='flex items-center space-x-2'>
              <Switch
                id='avoid-block'
                checked={config.avoidSameBlock}
                onCheckedChange={(checked) => setConfig(prev => ({ ...prev, avoidSameBlock: checked }))}
              />
              <Label htmlFor='avoid-block' className='cursor-pointer'>
                避免同块交易
              </Label>
            </div>
          </div>

          <div className='flex items-center space-x-2'>
            <Switch
              id='priority-fee'
              checked={config.priorityFeeEnabled}
              onCheckedChange={(checked) => setConfig(prev => ({ ...prev, priorityFeeEnabled: checked }))}
            />
            <Label htmlFor='priority-fee' className='cursor-pointer'>
              启用优先费用
            </Label>
          </div>

          {config.priorityFeeEnabled && (
            <div className='grid grid-cols-2 gap-4'>
              <div className='space-y-2'>
                <Label>计算单元限制</Label>
                <Input
                  type='number'
                  value={config.unitLimit}
                  onChange={(e) => setConfig(prev => ({ ...prev, unitLimit: parseInt(e.target.value) || 0 }))}
                />
              </div>
              <div className='space-y-2'>
                <Label>单元价格</Label>
                <Input
                  type='number'
                  value={config.unitPrice}
                  onChange={(e) => setConfig(prev => ({ ...prev, unitPrice: parseInt(e.target.value) || 0 }))}
                />
              </div>
            </div>
          )}
        </CardContent>
      </Card>

      {/* Execute Button */}
      <div className='flex justify-end'>
        <Button
          size='lg'
          onClick={handleStartMarketMaker}
          disabled={loading || walletsLoading || !config.targetToken || (config.useAllWallets ? allWallets.length : config.selectedWallets.length) < 10}
          className='min-w-[200px]'
        >
          {loading ? (
            <div className='flex items-center gap-2'>
              <div className='animate-spin rounded-full h-4 w-4 border-2 border-background border-t-transparent' />
              创建任务中...
            </div>
          ) : (
            <div className='flex items-center gap-2'>
              <TrendingUp className='w-4 h-4' />
              启动自动做市
            </div>
          )}
        </Button>
      </div>
    </div>
  )
}