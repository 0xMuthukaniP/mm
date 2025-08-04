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
  Target, 
  TrendingUp, 
  Package, 
  AlertCircle,
  Zap,
  Timer,
  DollarSign,
  Percent,
  Wallet
} from 'lucide-react'

interface SniperConfig {
  // Target configuration
  targetToken?: string
  monitorNewTokens: boolean
  
  // Buy parameters
  walletAddress: string
  buyAmount: number
  slippage: number
  
  // Auto-sell parameters
  autoSellEnabled: boolean
  sellPercentage: number
  sellDelayMs: number
  minProfitPercentage: number
  useBundle: boolean
  
  // Priority fee configuration
  priorityFeeEnabled: boolean
  unitLimit: number
  unitPrice: number
  
  // Jito configuration
  jitoEnabled: boolean
  tipLamports: number
  blockEngine: string
}

export function SniperConfig() {
  const { supabase } = useSupabase()
  const { wallets, loading: walletsLoading } = useWalletData()
  const [loading, setLoading] = useState(false)
  
  const [config, setConfig] = useState<SniperConfig>({
    targetToken: '',
    monitorNewTokens: false,
    walletAddress: '',
    buyAmount: 0.1,
    slippage: 1000, // 10% in basis points
    autoSellEnabled: false,
    sellPercentage: 50,
    sellDelayMs: 5000,
    minProfitPercentage: 20,
    useBundle: true,
    priorityFeeEnabled: true,
    unitLimit: 100000,
    unitPrice: 1000,
    jitoEnabled: true,
    tipLamports: 100000,
    blockEngine: 'frankfurt.mainnet.block-engine.jito.wtf'
  })

  // Get all wallets for selection
  const allWallets = Object.values(wallets).flat()

  const handleExecuteSnipe = useCallback(async () => {
    try {
      setLoading(true)

      // Validation
      if (!config.walletAddress) {
        throw new Error('请选择执行钱包')
      }

      if (!config.targetToken && !config.monitorNewTokens) {
        throw new Error('请输入目标代币地址或启用新代币监控')
      }

      if (config.buyAmount <= 0) {
        throw new Error('请输入有效的买入金额')
      }

      // Create task metadata
      const taskMetadata = {
        target_token: config.targetToken || undefined,
        monitor_new_tokens: config.monitorNewTokens,
        buy_amount: config.buyAmount,
        slippage: config.slippage,
        wallet_address: config.walletAddress,
        auto_sell: config.autoSellEnabled ? {
          enabled: true,
          sell_percentage: config.sellPercentage,
          sell_delay_ms: config.sellDelayMs,
          min_profit_percentage: config.minProfitPercentage,
          use_bundle: config.useBundle
        } : undefined,
        priority_fee: config.priorityFeeEnabled ? {
          unit_limit: config.unitLimit,
          unit_price: config.unitPrice
        } : undefined,
        jito_config: config.jitoEnabled ? {
          enabled: true,
          tip_lamports: config.tipLamports,
          block_engine: config.blockEngine
        } : undefined
      }

      // Create task
      const { data: taskId, error } = await supabase.rpc('create_task_with_states', {
        p_type: 'token-snipe',
        p_priority: 2,
        p_metadata: {
          description: config.targetToken 
            ? `狙击代币: ${config.targetToken.slice(0, 8)}...` 
            : '监控新代币发布',
          ...taskMetadata
        },
        p_max_retries: 3,
        p_dependencies: [],
        p_initial_states: [{
          status: 'SUBMITTED',
          timestamp: Date.now(),
          req: taskMetadata,
          logs: [{
            level: 'info',
            message: '狙击任务已创建',
            timestamp: Date.now(),
            context: {
              wallet: config.walletAddress,
              buyAmount: config.buyAmount,
              autoSell: config.autoSellEnabled
            }
          }]
        }]
      })

      if (error) throw error

      toast.success('狙击任务已创建', {
        description: `任务ID: ${taskId}`,
        action: {
          label: '查看任务',
          onClick: () => window.open(`/task/${taskId}`, '_blank')
        }
      })

      // Reset form
      setConfig(prev => ({
        ...prev,
        targetToken: '',
        monitorNewTokens: false
      }))

    } catch (error) {
      console.error('Execute snipe error:', error)
      toast.error('创建狙击任务失败', {
        description: error instanceof Error ? error.message : '未知错误'
      })
    } finally {
      setLoading(false)
    }
  }, [config, supabase])

  return (
    <div className='space-y-6'>
      {/* Target Configuration */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Target className='w-5 h-5' />
            目标配置
          </CardTitle>
          <CardDescription>
            配置要狙击的代币或启用新代币监控
          </CardDescription>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='space-y-2'>
            <Label>目标代币地址</Label>
            <Input
              placeholder='输入代币合约地址'
              value={config.targetToken}
              onChange={(e) => setConfig(prev => ({ ...prev, targetToken: e.target.value }))}
              disabled={config.monitorNewTokens}
            />
          </div>

          <div className='flex items-center space-x-2'>
            <Switch
              id='monitor-new'
              checked={config.monitorNewTokens}
              onCheckedChange={(checked) => setConfig(prev => ({ 
                ...prev, 
                monitorNewTokens: checked,
                targetToken: checked ? '' : prev.targetToken
              }))}
            />
            <Label htmlFor='monitor-new' className='cursor-pointer'>
              监控新代币发布
            </Label>
          </div>
        </CardContent>
      </Card>

      {/* Wallet and Amount Configuration */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Wallet className='w-5 h-5' />
            钱包与金额配置
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='space-y-2'>
            <Label>执行钱包</Label>
            <Select
              value={config.walletAddress}
              onValueChange={(value) => setConfig(prev => ({ ...prev, walletAddress: value }))}
            >
              <SelectTrigger>
                <SelectValue placeholder='选择执行钱包' />
              </SelectTrigger>
              <SelectContent>
                {allWallets.map(wallet => (
                  <SelectItem key={wallet.id} value={wallet.address}>
                    {wallet.name || `钱包-${wallet.address.slice(0, 8)}`} ({wallet.balance || '0'} SOL)
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>

          <div className='space-y-2'>
            <Label>买入金额 (SOL)</Label>
            <Input
              type='number'
              min='0.001'
              step='0.001'
              value={config.buyAmount}
              onChange={(e) => setConfig(prev => ({ ...prev, buyAmount: parseFloat(e.target.value) || 0 }))}
            />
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
        </CardContent>
      </Card>

      {/* Auto-sell Configuration */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <TrendingUp className='w-5 h-5' />
            自动卖出配置
          </CardTitle>
          <CardDescription>
            配置买入后的自动卖出策略
          </CardDescription>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='flex items-center space-x-2'>
            <Switch
              id='auto-sell'
              checked={config.autoSellEnabled}
              onCheckedChange={(checked) => setConfig(prev => ({ ...prev, autoSellEnabled: checked }))}
            />
            <Label htmlFor='auto-sell' className='cursor-pointer'>
              启用自动卖出
            </Label>
          </div>

          {config.autoSellEnabled && (
            <>
              <div className='space-y-2'>
                <Label>卖出比例 ({config.sellPercentage}%)</Label>
                <Slider
                  value={[config.sellPercentage]}
                  onValueChange={([value]) => setConfig(prev => ({ ...prev, sellPercentage: value }))}
                  min={10}
                  max={100}
                  step={10}
                  className='w-full'
                />
              </div>

              <div className='space-y-2'>
                <Label>最小利润率 ({config.minProfitPercentage}%)</Label>
                <Slider
                  value={[config.minProfitPercentage]}
                  onValueChange={([value]) => setConfig(prev => ({ ...prev, minProfitPercentage: value }))}
                  min={0}
                  max={100}
                  step={5}
                  className='w-full'
                />
              </div>

              <div className='flex items-center space-x-2'>
                <Switch
                  id='use-bundle'
                  checked={config.useBundle}
                  onCheckedChange={(checked) => setConfig(prev => ({ ...prev, useBundle: checked }))}
                />
                <Label htmlFor='use-bundle' className='cursor-pointer'>
                  使用捆绑交易 (买卖同块)
                </Label>
              </div>

              {!config.useBundle && (
                <div className='space-y-2'>
                  <Label>卖出延迟 (毫秒)</Label>
                  <Input
                    type='number'
                    min='0'
                    step='1000'
                    value={config.sellDelayMs}
                    onChange={(e) => setConfig(prev => ({ ...prev, sellDelayMs: parseInt(e.target.value) || 0 }))}
                  />
                </div>
              )}
            </>
          )}
        </CardContent>
      </Card>

      {/* Acceleration Configuration */}
      <Card>
        <CardHeader>
          <CardTitle className='flex items-center gap-2'>
            <Zap className='w-5 h-5' />
            交易加速配置
          </CardTitle>
        </CardHeader>
        <CardContent className='space-y-4'>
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

          <div className='flex items-center space-x-2'>
            <Switch
              id='jito'
              checked={config.jitoEnabled}
              onCheckedChange={(checked) => setConfig(prev => ({ ...prev, jitoEnabled: checked }))}
            />
            <Label htmlFor='jito' className='cursor-pointer'>
              启用 Jito MEV 保护
            </Label>
          </div>

          {config.jitoEnabled && (
            <>
              <div className='space-y-2'>
                <Label>Jito 小费 (lamports)</Label>
                <Input
                  type='number'
                  value={config.tipLamports}
                  onChange={(e) => setConfig(prev => ({ ...prev, tipLamports: parseInt(e.target.value) || 0 }))}
                />
              </div>
              <div className='space-y-2'>
                <Label>区块引擎</Label>
                <Select
                  value={config.blockEngine}
                  onValueChange={(value) => setConfig(prev => ({ ...prev, blockEngine: value }))}
                >
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value='frankfurt.mainnet.block-engine.jito.wtf'>Frankfurt (推荐)</SelectItem>
                    <SelectItem value='amsterdam.mainnet.block-engine.jito.wtf'>Amsterdam</SelectItem>
                    <SelectItem value='ny.mainnet.block-engine.jito.wtf'>New York</SelectItem>
                    <SelectItem value='tokyo.mainnet.block-engine.jito.wtf'>Tokyo</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </>
          )}
        </CardContent>
      </Card>

      {/* Execute Button */}
      <div className='flex justify-end'>
        <Button
          size='lg'
          onClick={handleExecuteSnipe}
          disabled={loading || walletsLoading || !config.walletAddress}
          className='min-w-[200px]'
        >
          {loading ? (
            <div className='flex items-center gap-2'>
              <div className='animate-spin rounded-full h-4 w-4 border-2 border-background border-t-transparent' />
              创建任务中...
            </div>
          ) : (
            <div className='flex items-center gap-2'>
              <Target className='w-4 h-4' />
              执行狙击任务
            </div>
          )}
        </Button>
      </div>
    </div>
  )
}