'use client'

import { DebugPanel } from '@/components/debug/debug-panel'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { TokenInitCard, type TokenInitData } from './token-init-card'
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
import { Slider } from '@/components/ui/slider'
import { Switch } from '@/components/ui/switch'
import { Textarea } from '@/components/ui/textarea'
import { useSupabase } from '@/providers/supabase-provider'
import { getRpcEndpoint, type SolanaNetwork } from '@/lib/rpc-config'
import { getTaskEnvironment, shouldEnableJito } from '@/lib/network-validation'
import { 
  loadNetworkConfig, 
  getPriorityFeeConfig, 
  calculatePriorityFeeSol, 
  formatPriorityFee,
  type NetworkConfig 
} from '@/lib/acceleration-config'
import { useNetworkName } from '@/components/providers/network-provider'
import { 
  getHeliusPriorityFees, 
  isHeliusEndpoint,
  type PriorityFeeRecommendation 
} from '@/lib/services/helius-priority-fee'
import { AlertTriangle, Coins, Info, Rocket, RefreshCw, Settings } from 'lucide-react'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import { useEffect, useState } from 'react'
import { toast } from 'sonner'

// Check if we're in development mode
// TODO: Remove this before deploying to production
const isDevelopment = true

export function ReleaseView() {
  // Debug panel state
  const [isDebugPanelVisible, setIsDebugPanelVisible] = useState(isDevelopment)

  // Enable debug panel with keyboard shortcut in development
  useEffect(() => {
    if (!isDevelopment) return
    if (typeof window === 'undefined') return

    const handleKeyDown = (e: KeyboardEvent) => {
      // Ctrl+Shift+D to toggle debug panel
      if (e.ctrlKey && e.shiftKey && e.key === 'D') {
        setIsDebugPanelVisible(prev => !prev)
      }
    }

    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [])

  // Token状态
  const [selectedToken, setSelectedToken] = useState<TokenInitData | null>(null)
  const [usePreInitToken, setUsePreInitToken] = useState(false)
  
  // 表单状态 - 保留用于传统模式
  const [tokenName, setTokenName] = useState('')
  const [tokenSymbol, setTokenSymbol] = useState('')
  const [tokenDescription, setTokenDescription] = useState('')
  const [tokenLogo, setTokenLogo] = useState<File | null>(null)
  const [devBuyAmount, setDevBuyAmount] = useState('')
  const [sniperBuyAmount, setSniperBuyAmount] = useState('')
  const [devWalletId, setDevWalletId] = useState('')
  const [sniperWalletId, setSniperWalletId] = useState('')
  const [useJito, setUseJito] = useState(false)
  const [jitoFee, setJitoFee] = useState('0.0003')
  const [advancedOptions, setAdvancedOptions] = useState(true)
  const [isSubmitting, setIsSubmitting] = useState(false)
  
  // Use global network configuration
  const currentNetworkName = useNetworkName()
  const selectedNetwork = currentNetworkName.toLowerCase() === 'mainnet' ? 'mainnet' : 'devnet'

  // Priority fee configuration state
  const [priorityFeeConfig, setPriorityFeeConfig] = useState<NetworkConfig['priorityFee']>({ unitLimit: 300000, unitPrice: 50000 })
  const [priorityFeeRecommendations, setPriorityFeeRecommendations] = useState<PriorityFeeRecommendation | null>(null)
  const [isFetchingFees, setIsFetchingFees] = useState(false)

  // Wallet data state
  const [devWallets, setDevWallets] = useState<any[]>([])
  const [sniperWallets, setSniperWallets] = useState<any[]>([])
  const [walletGroups, setWalletGroups] = useState<any[]>([])
  const [selectedSniperGroup, setSelectedSniperGroup] = useState('')
  const [isLoading, setIsLoading] = useState(true)

  // Supabase client
  const { supabase } = useSupabase()

  // Router
  const router = useRouter()

  // Load priority fee configuration when network changes
  useEffect(() => {
    const config = loadNetworkConfig(selectedNetwork)
    setPriorityFeeConfig(config.priorityFee)
  }, [selectedNetwork])

  // Fetch priority fee recommendations when network changes
  useEffect(() => {
    const fetchPriorityFees = async () => {
      setIsFetchingFees(true)
      try {
        const config = loadNetworkConfig(selectedNetwork)
        const recommendations = await getHeliusPriorityFees(config.rpcEndpoint)
        setPriorityFeeRecommendations(recommendations)
      } catch (error) {
        console.error('Failed to fetch priority fee recommendations:', error)
      } finally {
        setIsFetchingFees(false)
      }
    }

    fetchPriorityFees()
  }, [selectedNetwork])

  // Fetch wallet data
  useEffect(() => {
    async function fetchWalletData() {
      setIsLoading(true)
      try {
        // Fetch wallet groups
        const { data: groupsData, error: groupsError } = await supabase
          .from('wallet_groups')
          .select('*')
          .order('name')

        if (groupsError) throw groupsError

        setWalletGroups(groupsData || [])

        // Fetch developer wallets
        const { data: devWalletsData, error: devWalletsError } = await supabase
          .from('wallets')
          .select('id, name, address, wallet_group_id, wallet_groups(name)')
          .order('name')

        if (devWalletsError) throw devWalletsError

        // Process wallet data to include balance (mocked for now)
        const processedDevWallets = (devWalletsData || []).map(wallet => ({
          ...wallet,
          balance: (Math.random() * 10).toFixed(2) // Mock balance for now, replace with real data later
        }))

        setDevWallets(processedDevWallets)

        // Set default wallet if available
        if (processedDevWallets.length > 0) {
          setDevWalletId(processedDevWallets[0].id)
        }

        // Initially set sniper wallets same as dev wallets, will be filtered when group is selected
        setSniperWallets(processedDevWallets)
        if (processedDevWallets.length > 0) {
          setSniperWalletId(processedDevWallets[0].id)
        }
      } catch (error) {
        console.error('Error fetching wallet data:', error)
        toast.error('加载钱包数据失败', {
          description: '请稍后重试或联系支持团队',
          duration: 3000
        })
      } finally {
        setIsLoading(false)
      }
    }

    fetchWalletData()
  }, [supabase])

  // Handle sniper group selection
  useEffect(() => {
    if (!selectedSniperGroup) {
      // When no group is selected, reset sniper wallets to empty
      setSniperWallets([])
      setSniperWalletId('')
      return
    }

    // Filter wallets by selected group
    const filteredWallets = devWallets.filter(
      wallet => wallet.wallet_group_id === selectedSniperGroup
    )

    setSniperWallets(filteredWallets)

    // Reset selection if current wallet isn't in the filtered list
    if (filteredWallets.length > 0) {
      if (!filteredWallets.some(w => w.id === sniperWalletId)) {
        setSniperWalletId(filteredWallets[0].id)
      }
    } else {
      setSniperWalletId('')
    }

    // Log the operation for debugging
    console.log(
      `Updated sniper wallets for group ${selectedSniperGroup}, found ${filteredWallets.length} wallets`
    )
  }, [selectedSniperGroup, devWallets, sniperWalletId])

  // Fill form with debug data
  const fillFormWithDebugData = async (data: any) => {
    setTokenName(data.tokenName || '')
    setTokenSymbol(data.tokenSymbol || '')
    setTokenDescription(data.tokenDescription || '')

    // Set developer wallet if specified, otherwise use the first available one
    if (data.devWalletId && devWallets.some(w => w.id === data.devWalletId)) {
      setDevWalletId(data.devWalletId)
    } else if (devWallets.length > 0) {
      setDevWalletId(devWallets[0].id)
    }

    // Set wallet group if specified in debug data
    if (data.sniperWalletGroupId && walletGroups.some(g => g.id === data.sniperWalletGroupId)) {
      setSelectedSniperGroup(data.sniperWalletGroupId)

      // Wait a small delay to ensure the filtered wallets are updated
      setTimeout(() => {
        // Find wallets in the selected group
        const filteredWallets = devWallets.filter(
          wallet => wallet.wallet_group_id === data.sniperWalletGroupId
        )

        if (filteredWallets.length > 0) {
          // If the specified sniperWalletId exists in the available wallets, use it
          if (data.sniperWalletId && filteredWallets.some(w => w.id === data.sniperWalletId)) {
            setSniperWalletId(data.sniperWalletId)
          } else {
            // Otherwise use the first wallet in the filtered list
            setSniperWalletId(filteredWallets[0].id)
          }
        }
      }, 100)
    } else if (walletGroups.length > 0) {
      // Fallback to first group if no specific group ID provided
      const defaultGroup = walletGroups[0].id
      setSelectedSniperGroup(defaultGroup)

      // Similar logic for selecting a wallet within the group
      setTimeout(() => {
        const filteredWallets = devWallets.filter(wallet => wallet.wallet_group_id === defaultGroup)
        if (filteredWallets.length > 0) {
          setSniperWalletId(filteredWallets[0].id)
        }
      }, 100)
    }

    setDevBuyAmount(data.devBuyAmount || '')
    setSniperBuyAmount(data.sniperBuyAmount || '')
    setUseJito(data.useJito !== undefined ? data.useJito : false)
    setJitoFee(data.jitoFee || '0.0003')
    // Network is now managed globally, no need to set local state

    // Create a mock token logo file
    try {
      const response = await fetch('/images/token.png')
      if (!response.ok) throw new Error('Failed to fetch sample image')

      const blob = await response.blob()
      const file = new File([blob], 'token.png', { type: 'image/png' })
      setTokenLogo(file)
    } catch (error) {
      console.error('Failed to load sample token image:', error)

      // Create a minimal blank image as fallback
      try {
        if (typeof document !== 'undefined') {
          // Create a small blank canvas
          const canvas = document.createElement('canvas')
          canvas.width = 200
          canvas.height = 200
          const ctx = canvas.getContext('2d')
          if (ctx) {
            // Fill with a light color
            ctx.fillStyle = '#4f46e5'
            ctx.fillRect(0, 0, canvas.width, canvas.height)

            // Add text
            ctx.fillStyle = 'white'
            ctx.font = 'bold 40px Arial'
            ctx.textAlign = 'center'
            ctx.textBaseline = 'middle'
            ctx.fillText('MMT', canvas.width / 2, canvas.height / 2)

            // Convert to blob and create file
            canvas.toBlob(blob => {
              if (blob) {
                const file = new File([blob], 'token.png', { type: 'image/png' })
                setTokenLogo(file)
              }
            }, 'image/png')
          }
        }
      } catch (fallbackError) {
        console.error('Failed to create fallback image:', fallbackError)
      }
    }

    toast.success('已填充测试数据', {
      description: '已自动填充发币表单测试数据',
      duration: 2000
    })
  }

  // Helper function to convert image file to base64
  const fileToBase64 = (file: File): Promise<string> => {
    return new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.readAsDataURL(file)
      reader.onload = () => resolve(reader.result as string)
      reader.onerror = error => reject(error)
    })
  }

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      setTokenLogo(e.target.files[0])
    }
  }

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setIsSubmitting(true)

    try {
      // Validate based on mode
      if (usePreInitToken && !selectedToken) {
        throw new Error('请选择一个预初始化的Token')
      }
      
      if (!usePreInitToken && (!tokenName || !tokenSymbol || !tokenDescription)) {
        throw new Error('请填写完整的Token信息')
      }

      // Find the selected wallets
      const selectedDevWallet = devWallets.find(w => w.id === devWalletId)
      const selectedSniperWallet = sniperWallets.find(w => w.id === sniperWalletId)

      if (!selectedDevWallet || !selectedSniperWallet) {
        throw new Error('请选择有效的钱包')
      }

      // Convert image to base64 if provided
      let iconBase64 = ''
      if (tokenLogo) {
        iconBase64 = await fileToBase64(tokenLogo)
      }

      // Prepare request payload that will go into the SUBMITTED state's req field
      const requestPayload: any = {
        priority_fee_config: {
          priorityFee: {
            unitLimit: priorityFeeConfig.unitLimit,
            unitPrice: priorityFeeConfig.unitPrice
          },
          jitoConfig: {
            tipLamports: parseFloat(jitoFee) * 1000000000, // Convert SOL to lamports
            useJito: useJito
          }
        },
        dev_wallet_address: selectedDevWallet.address,
        sniper_wallet_addresses: [selectedSniperWallet.address],
        amount: parseFloat(devBuyAmount) || 0,
        slippage: 0.01, // 1% default slippage
        dev_amount: parseFloat(devBuyAmount) || 0,
        sniper_amount: parseFloat(sniperBuyAmount) || 0,
        dev_sell_percentage: 0,
        sniper_sell_percentage: 0,
        environment: getTaskEnvironment(selectedNetwork)
      }

      // Add token data based on mode
      let tokenDisplayName: string
      
      if (usePreInitToken && selectedToken) {
        // Use pre-initialized token
        requestPayload.token_id = selectedToken.id
        tokenDisplayName = `${selectedToken.name} (${selectedToken.symbol})`
      } else {
        // Legacy mode: include token creation params
        requestPayload.create_token_params = {
          name: tokenName,
          symbol: tokenSymbol,
          description: tokenDescription,
          twitter: '',
          telegram: '',
          website: '',
          icon_base64: iconBase64
        }
        tokenDisplayName = `${tokenName} (${tokenSymbol})`
      }

      // Prepare task metadata
      const metadata = {
        description: `Token release: ${tokenDisplayName}`,
        script_name: 'token-release',
        rpc_endpoint: getRpcEndpoint(selectedNetwork)
      }

      // Initial logs for task creation
      const initialLogs = [
        {
          level: 'info',
          message: 'Token release task created via UI',
          timestamp: Date.now(),
          context: {
            source: 'release-view.tsx',
            created_by: 'web-ui'
          }
        }
      ]

      // Prepare initial state with request payload
      const initialState = {
        status: 'SUBMITTED',
        timestamp: Date.now(),
        req: requestPayload,
        logs: initialLogs
      }

      // Create task with the initial state containing the request payload
      const { data: taskId, error } = await supabase.rpc('create_task_with_states', {
        p_type: 'token-release',
        p_priority: 5,
        p_metadata: metadata,
        p_max_retries: 3,
        p_dependencies: [],
        p_initial_states: JSON.stringify([initialState])
      })

      if (error) {
        throw error
      }

      toast.success('代币设置已提交', {
        description: `您的代币发行请求已成功提交，任务ID: ${taskId}`,
        duration: 3000
      })

      // Redirect to task detail page
      router.push(`/task/${taskId}`)
    } catch (error) {
      console.error('Error submitting token release task:', error)
      toast.error('提交失败', {
        description: '创建代币发行任务时出错，请稍后重试',
        duration: 3000
      })
      // Reset submission state on error
      setIsSubmitting(false)
    }
  }

  const resetForm = () => {
    setTokenName('')
    setTokenSymbol('')
    setTokenDescription('')
    setTokenLogo(null)
    setDevBuyAmount('')
    setSniperBuyAmount('')

    // Only reset wallet IDs if there are available options
    if (devWallets.length > 0) {
      setDevWalletId(devWallets[0].id)
    }

    setSelectedSniperGroup('')
    setSniperWalletId('')

    setJitoFee('0.0003')
    
    // Reset priority fee configuration to network defaults
    const config = loadNetworkConfig(selectedNetwork)
    setPriorityFeeConfig(config.priorityFee)
  }

  // 计算预估值
  const calculateEstimates = () => {
    // 简单的模拟计算，实际应基于bonding curve等真实数据计算
    const devBuy = parseFloat(devBuyAmount) || 0
    const sniperBuy = parseFloat(sniperBuyAmount) || 0
    const totalBuy = devBuy + sniperBuy
    const tokenEstimate = totalBuy > 0 ? (totalBuy * 1000000).toFixed(2) : '--'
    const totalCost = totalBuy > 0 ? totalBuy.toFixed(2) : '--'

    return {
      tokenEstimate,
      totalCost
    }
  }

  const { tokenEstimate, totalCost } = calculateEstimates()

  return (
    <div className='container py-6 px-4 max-w-4xl mx-auto'>
      {/* Debug Panel - only shown in development environment */}
      {isDevelopment && (
        <DebugPanel
          isVisible={isDebugPanelVisible}
          onToggleVisibility={() => setIsDebugPanelVisible(prev => !prev)}
          onFillReleaseForm={fillFormWithDebugData}
          walletGroups={walletGroups}
        />
      )}

      <Card>
        <CardHeader className='border-b'>
          <div className='flex items-center gap-2'>
            <Coins className='h-5 w-5 text-primary' />
            <CardTitle>Pump开盘并买入</CardTitle>
          </div>
          <CardDescription>
            在Pump.fun开盘时，其他地址同时进行代币买入操作，有效简化交易流程并加速市场参与，快人一步，抢得先机，从而更早获得潜在的收益。
          </CardDescription>
        </CardHeader>

        <CardContent className='pt-6'>
          {/* Token Mode Selection */}
          <div className='mb-8'>
            <div className='flex items-center space-x-4 mb-4'>
              <Label className='text-lg font-semibold'>Token模式选择</Label>
            </div>
            <div className='grid grid-cols-1 md:grid-cols-2 gap-4'>
              <Card 
                className={`cursor-pointer transition-all ${!usePreInitToken ? 'border-primary bg-primary/5' : 'hover:bg-muted/50'}`}
                onClick={() => setUsePreInitToken(false)}
              >
                <CardContent className='pt-4'>
                  <div className='flex items-center space-x-2'>
                    <input 
                      type='radio' 
                      checked={!usePreInitToken} 
                      onChange={() => setUsePreInitToken(false)}
                      className='text-primary'
                    />
                    <div>
                      <h4 className='font-medium'>新建Token</h4>
                      <p className='text-sm text-muted-foreground'>创建全新的Token并立即发布</p>
                    </div>
                  </div>
                </CardContent>
              </Card>
              
              <Card 
                className={`cursor-pointer transition-all ${usePreInitToken ? 'border-primary bg-primary/5' : 'hover:bg-muted/50'}`}
                onClick={() => setUsePreInitToken(true)}
              >
                <CardContent className='pt-4'>
                  <div className='flex items-center space-x-2'>
                    <input 
                      type='radio' 
                      checked={usePreInitToken} 
                      onChange={() => setUsePreInitToken(true)}
                      className='text-primary'
                    />
                    <div>
                      <h4 className='font-medium'>使用预初始化Token</h4>
                      <p className='text-sm text-muted-foreground'>使用已创建的Token进行发布</p>
                    </div>
                  </div>
                </CardContent>
              </Card>
            </div>
          </div>

          {/* Token Initialization Card - Only show when using pre-init mode */}
          {usePreInitToken && (
            <div className='mb-8'>
              <TokenInitCard
                onTokenSelected={setSelectedToken}
                selectedTokenId={selectedToken?.id}
              />
            </div>
          )}

          <form onSubmit={handleSubmit} className='space-y-8'>
            <div className='space-y-6'>
              <h3 className='text-lg font-semibold'>
                {usePreInitToken ? '发布参数' : '代币信息'}
              </h3>

              {/* Network Display - Read Only */}
              <div>
                <Label htmlFor='network-display'>
                  当前网络环境 (Current Network)
                </Label>
                <div className='mt-1 px-3 py-2 border border-input bg-muted/50 rounded-md text-sm'>
                  {selectedNetwork === 'mainnet' ? 'Mainnet (主网)' : 'Devnet (开发网络)'}
                  <span className='text-muted-foreground ml-2'>• 在交易加速设置中修改</span>
                </div>
              </div>

              {/* Token Information - Only show in new token mode */}
              {!usePreInitToken && (
                <div className='grid grid-cols-1 md:grid-cols-2 gap-6'>
                  <div className='space-y-4'>
                    <div>
                      <Label htmlFor='token-name'>
                        代币名称 (Token Name) <span className='text-red-500'>*</span>
                      </Label>
                      <Input
                        id='token-name'
                        placeholder='请输入Token名称'
                        required
                        value={tokenName}
                        onChange={e => setTokenName(e.target.value)}
                      />
                    </div>
                    <div>
                      <Label htmlFor='token-symbol'>
                        代币符号 (Token Symbol) <span className='text-red-500'>*</span>
                      </Label>
                      <Input
                        id='token-symbol'
                        placeholder='请输入Token符号'
                        required
                        value={tokenSymbol}
                        onChange={e => setTokenSymbol(e.target.value)}
                      />
                    </div>
                    <div>
                      <Label htmlFor='token-description'>
                        代币描述 (Token Description) <span className='text-red-500'>*</span>
                      </Label>
                      <Textarea
                        id='token-description'
                        placeholder='请输入Token描述'
                        className='min-h-20'
                        required
                        value={tokenDescription}
                        onChange={e => setTokenDescription(e.target.value)}
                      />
                    </div>
                  </div>

                <div className='space-y-4'>
                  <div>
                    <Label htmlFor='token-logo'>
                      代币图标 (Token Logo) <span className='text-red-500'>*</span>
                    </Label>
                    <div
                      className='mt-1 border-2 border-dashed rounded-lg p-6 flex flex-col items-center justify-center text-center cursor-pointer hover:bg-muted/50'
                      onClick={() => document.getElementById('logo-upload')?.click()}
                    >
                      <input
                        id='logo-upload'
                        type='file'
                        accept='.webp,.png,.gif,.jpg,.jpeg'
                        className='hidden'
                        onChange={handleFileChange}
                      />
                      <div className='w-16 h-16 border border-dashed rounded-lg flex items-center justify-center mb-2'>
                        {tokenLogo ? (
                          <Image
                            src={URL.createObjectURL(tokenLogo)}
                            alt='Token logo preview'
                            className='w-14 h-14 object-contain'
                            width={56}
                            height={56}
                          />
                        ) : (
                          <span className='text-2xl'>+</span>
                        )}
                      </div>
                      <div className='text-sm text-muted-foreground'>
                        <p>{tokenLogo ? tokenLogo.name : '点击上传'}</p>
                        <p className='text-xs'>支持格式: WEBP / PNG / GIF / JPG和JPEG</p>
                        <p className='text-xs'>建议尺寸: 1000×1000像素</p>
                        <p className='text-xs mt-2'>
                          符合以上要求，可以在各个平台和应用中更好的展示
                        </p>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              )}
              
              {/* Selected Token Display - Only show in pre-init mode */}
              {usePreInitToken && selectedToken && (
                <div className='p-4 bg-muted/50 rounded-lg border'>
                  <h4 className='font-medium mb-2'>已选择Token</h4>
                  <div className='space-y-1'>
                    <p><strong>名称:</strong> {selectedToken.name}</p>
                    <p><strong>符号:</strong> {selectedToken.symbol}</p>
                    <p><strong>描述:</strong> {selectedToken.description}</p>
                    {selectedToken.mint_public_key && (
                      <p><strong>合约地址:</strong> <code className='text-sm bg-background px-1 py-0.5 rounded'>{selectedToken.mint_public_key}</code></p>
                    )}
                  </div>
                </div>
              )}
              
              {/* Warning when pre-init mode but no token selected */}
              {usePreInitToken && !selectedToken && (
                <Alert>
                  <AlertTriangle className='h-4 w-4' />
                  <AlertDescription>
                    请先选择一个预初始化的Token或创建新的Token
                  </AlertDescription>
                </Alert>
              )}
            </div>

            <Separator />

            {/* 开发者钱包设置 */}
            <div className='space-y-6'>
              <h3 className='text-lg font-semibold'>开发者钱包</h3>

              <div className='space-y-4'>
                <div>
                  <Label htmlFor='dev-wallet'>
                    开发者钱包 (Dev Wallet Address) <span className='text-red-500'>*</span>
                  </Label>
                  <Select
                    value={devWalletId}
                    onValueChange={setDevWalletId}
                    required
                    disabled={isLoading || devWallets.length === 0}
                  >
                    <SelectTrigger id='dev-wallet' className='mt-1'>
                      <SelectValue placeholder={isLoading ? '加载中...' : '选择开发者钱包'} />
                    </SelectTrigger>
                    <SelectContent>
                      {devWallets.map(wallet => (
                        <SelectItem key={wallet.id} value={wallet.id}>
                          {wallet.name} - {wallet.address.substring(0, 4)}...
                          {wallet.address.substring(wallet.address.length - 4)} ({wallet.balance}{' '}
                          SOL)
                        </SelectItem>
                      ))}
                      {devWallets.length === 0 && (
                        <SelectItem value='none' disabled>
                          没有可用的钱包
                        </SelectItem>
                      )}
                    </SelectContent>
                  </Select>
                </div>

                <div>
                  <Label htmlFor='dev-buy-amount'>
                    初始买入SOL数量 (Dev Buy Amount) <span className='text-red-500'>*</span>
                  </Label>
                  <Input
                    id='dev-buy-amount'
                    type='number'
                    placeholder='请输入要购买的SOL数量'
                    min='0'
                    step='0.001'
                    value={devBuyAmount}
                    onChange={e => setDevBuyAmount(e.target.value)}
                    required
                  />
                </div>
              </div>
            </div>

            <Separator />

            {/* 狙击钱包设置 */}
            <div className='space-y-6'>
              <h3 className='text-lg font-semibold'>狙击钱包</h3>

              <div className='space-y-4'>
                <div>
                  <Label htmlFor='sniper-wallet-group'>
                    钱包组 (Wallet Group) <span className='text-red-500'>*</span>
                  </Label>
                  <Select
                    value={selectedSniperGroup}
                    onValueChange={setSelectedSniperGroup}
                    disabled={isLoading || walletGroups.length === 0}
                  >
                    <SelectTrigger id='sniper-wallet-group' className='mt-1'>
                      <SelectValue placeholder={isLoading ? '加载中...' : '选择钱包组'} />
                    </SelectTrigger>
                    <SelectContent>
                      {walletGroups.map(group => (
                        <SelectItem key={group.id} value={group.id}>
                          {group.name}
                        </SelectItem>
                      ))}
                      {walletGroups.length === 0 && (
                        <SelectItem value='none' disabled>
                          没有可用的钱包组
                        </SelectItem>
                      )}
                    </SelectContent>
                  </Select>
                </div>

                <div>
                  <Label htmlFor='sniper-wallet'>
                    狙击钱包 (Sniper Wallet Addresses) <span className='text-red-500'>*</span>
                  </Label>
                  <Select
                    value={sniperWalletId}
                    onValueChange={setSniperWalletId}
                    required
                    disabled={isLoading || sniperWallets.length === 0 || !selectedSniperGroup}
                  >
                    <SelectTrigger id='sniper-wallet' className='mt-1'>
                      <SelectValue
                        placeholder={
                          isLoading
                            ? '加载中...'
                            : !selectedSniperGroup
                            ? '请先选择钱包组'
                            : '选择狙击钱包'
                        }
                      />
                    </SelectTrigger>
                    <SelectContent>
                      {sniperWallets.map(wallet => (
                        <SelectItem key={wallet.id} value={wallet.id}>
                          {wallet.name} - {wallet.address.substring(0, 4)}...
                          {wallet.address.substring(wallet.address.length - 4)} ({wallet.balance}{' '}
                          SOL)
                        </SelectItem>
                      ))}
                      {sniperWallets.length === 0 && selectedSniperGroup && (
                        <SelectItem value='none' disabled>
                          所选组中没有可用的钱包
                        </SelectItem>
                      )}
                    </SelectContent>
                  </Select>
                </div>

                <div>
                  <Label htmlFor='sniper-buy-amount'>
                    狙击买入SOL数量 (Sniper Buy Amount) <span className='text-red-500'>*</span>
                  </Label>
                  <Input
                    id='sniper-buy-amount'
                    type='number'
                    placeholder='请输入要购买的SOL数量'
                    min='0'
                    step='0.001'
                    value={sniperBuyAmount}
                    onChange={e => setSniperBuyAmount(e.target.value)}
                    required
                  />
                </div>

                <Alert variant='default' className='bg-amber-50'>
                  <AlertTriangle className='h-4 w-4' />
                  <AlertDescription>
                    一键换仓（卖出并捆绑买入）暂不支持，待后续迭代版本支持。
                  </AlertDescription>
                </Alert>
              </div>
            </div>

            <Separator />

            {/* 高级选项 */}
            <div className='space-y-6'>
              <div className='flex items-center justify-between'>
                <h3 className='text-lg font-semibold'>高级选项</h3>
                <Switch
                  id='enable-advanced'
                  checked={advancedOptions}
                  onCheckedChange={setAdvancedOptions}
                />
              </div>

              {advancedOptions && (
                <div className='space-y-6 pl-4 border-l-2'>
                  <div className='space-y-4'>
                    <div className='flex items-center justify-between'>
                      <div className='flex items-center gap-2'>
                        <Label htmlFor='enable-jito'>启用Jito捆绑交易 (Enable Jito Bundling)</Label>
                        <div
                          className='rounded-full bg-muted p-1 cursor-pointer'
                          title='通过Jito捆绑交易，可以提高交易速度和成功率'
                        >
                          <Info className='h-3 w-3' />
                        </div>
                      </div>
                      <Switch id='enable-jito' checked={useJito} onCheckedChange={setUseJito} />
                    </div>
                    
                    {useJito && selectedNetwork === 'devnet' && (
                      <Alert className="bg-amber-50">
                        <AlertTriangle className="h-4 w-4" />
                        <AlertDescription className="text-sm">
                          注意：Jito捆绑交易仅在主网(Mainnet)上有效。在开发网环境下，将使用标准RPC方式提交交易。
                        </AlertDescription>
                      </Alert>
                    )}

                    {useJito && (
                      <>
                        <div className='pl-6 space-y-3'>
                          <Label>Jito MEV小费 (Jito MEV Fee)</Label>
                          <div className='flex gap-2 mt-1'>
                            <Button
                              type='button'
                              variant={jitoFee === '0.00003' ? 'secondary' : 'outline'}
                              className='flex-1'
                              onClick={() => setJitoFee('0.00003')}
                            >
                              默认0.00003
                            </Button>
                            <Button
                              type='button'
                              variant={jitoFee === '0.0001' ? 'secondary' : 'outline'}
                              className='flex-1'
                              onClick={() => setJitoFee('0.0001')}
                            >
                              高速0.0001
                            </Button>
                            <Button
                              type='button'
                              variant={jitoFee === '0.0003' ? 'secondary' : 'outline'}
                              className='flex-1'
                              onClick={() => setJitoFee('0.0003')}
                            >
                              极速0.0003
                            </Button>
                            <Input
                              className='w-28'
                              value={jitoFee}
                              onChange={e => setJitoFee(e.target.value)}
                            />
                            <div className='flex items-center px-3 rounded-md bg-muted'>SOL</div>
                          </div>

                          <div>
                            <Label htmlFor='block-engine'>区块处理引擎 (Block Engine)</Label>
                            <Input
                              id='block-engine'
                              className='mt-1'
                              defaultValue='https://mainnet.block-engine.jito.wtf'
                            />
                          </div>

                          <Alert className='bg-amber-50 mt-2'>
                            <AlertTriangle className='h-4 w-4' />
                            <AlertDescription className='text-sm'>
                              此功能实现依赖于Jito的捆绑功能。由于网络环境、Jito节点、RPC节点和区块处理引擎的复杂影响，该功能可能面临较高的失败率。若操作失败，不会开盘成功也不会产生任何费用，请尝试更换RPC节点，区块处理引擎，增加Jito的小费(建议0.001SOL)，并考虑在链上活跃度较低的时段再次尝试。
                            </AlertDescription>
                          </Alert>
                        </div>
                      </>
                    )}
                  </div>

                  <Separator className='my-6' />

                  {/* Priority Fee Configuration */}
                  <div className='space-y-4'>
                    <div className='flex items-center gap-2'>
                      <Settings className='h-4 w-4' />
                      <Label className='text-base font-medium'>优先级费用配置 (Priority Fee)</Label>
                    </div>

                    <div className='grid grid-cols-1 md:grid-cols-2 gap-4'>
                      <div className='space-y-2'>
                        <Label htmlFor='unit-limit'>计算单元限制 (Unit Limit)</Label>
                        <Input
                          id='unit-limit'
                          type='number'
                          value={priorityFeeConfig.unitLimit}
                          onChange={(e) => setPriorityFeeConfig(prev => ({ 
                            ...prev, 
                            unitLimit: parseInt(e.target.value) || 0 
                          }))}
                          placeholder='1000000'
                        />
                        <p className='text-xs text-muted-foreground'>
                          交易可使用的最大计算单元数量
                        </p>
                      </div>

                      <div className='space-y-2'>
                        <Label htmlFor='unit-price'>单元价格 (Unit Price - micro-lamports)</Label>
                        <Input
                          id='unit-price'
                          type='number'
                          value={priorityFeeConfig.unitPrice}
                          onChange={(e) => setPriorityFeeConfig(prev => ({ 
                            ...prev, 
                            unitPrice: parseInt(e.target.value) || 0 
                          }))}
                          placeholder='1000000'
                        />
                        <p className='text-xs text-muted-foreground'>
                          每个计算单元的价格 (micro-lamports)
                        </p>
                      </div>
                    </div>

                    <div className='space-y-2'>
                      <div className='flex items-center justify-between'>
                        <Label>预设费用等级</Label>
                        <Button
                          type='button'
                          variant='outline'
                          size='sm'
                          onClick={async () => {
                            setIsFetchingFees(true)
                            try {
                              const config = loadNetworkConfig(selectedNetwork)
                              const recommendations = await getHeliusPriorityFees(config.rpcEndpoint)
                              setPriorityFeeRecommendations(recommendations)
                            } catch (error) {
                              console.error('Failed to fetch priority fee recommendations:', error)
                            } finally {
                              setIsFetchingFees(false)
                            }
                          }}
                          disabled={isFetchingFees}
                        >
                          <RefreshCw className={`h-3 w-3 mr-1 ${isFetchingFees ? 'animate-spin' : ''}`} />
                          刷新建议
                        </Button>
                      </div>
                      
                      {priorityFeeRecommendations && (
                        <div className='grid grid-cols-2 md:grid-cols-4 gap-2'>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.slow 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>慢速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(1000000, priorityFeeRecommendations.slow)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.standard 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>标准</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(1000000, priorityFeeRecommendations.standard)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.fast 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>快速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(1000000, priorityFeeRecommendations.fast)}
                              </div>
                            </div>
                          </Button>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ 
                              unitLimit: 1000000, 
                              unitPrice: priorityFeeRecommendations.turbo 
                            })}
                            className='text-xs'
                          >
                            <div className='text-center'>
                              <div>极速</div>
                              <div className='text-xs text-muted-foreground'>
                                {formatPriorityFee(1000000, priorityFeeRecommendations.turbo)}
                              </div>
                            </div>
                          </Button>
                        </div>
                      )}

                      {!priorityFeeRecommendations && (
                        <div className='grid grid-cols-1 md:grid-cols-3 gap-2'>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ unitLimit: 300000, unitPrice: 10000 })}
                          >
                            低费用
                          </Button>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ unitLimit: 300000, unitPrice: 50000 })}
                          >
                            标准费用
                          </Button>
                          <Button
                            type='button'
                            variant='outline'
                            onClick={() => setPriorityFeeConfig({ unitLimit: 300000, unitPrice: 100000 })}
                          >
                            高费用
                          </Button>
                        </div>
                      )}
                    </div>

                    <div className='p-3 bg-muted rounded-lg'>
                      <p className='text-sm font-medium'>预估优先级费用</p>
                      <p className='text-lg font-mono'>
                        {formatPriorityFee(priorityFeeConfig.unitLimit, priorityFeeConfig.unitPrice)}
                      </p>
                      <p className='text-xs text-muted-foreground mt-1'>
                        {priorityFeeConfig.unitPrice.toLocaleString()} micro-lamports/CU × {priorityFeeConfig.unitLimit.toLocaleString()} CU
                      </p>
                    </div>

                    <Alert className='bg-blue-50'>
                      <Info className='h-4 w-4' />
                      <AlertDescription className='text-sm'>
                        优先级费用会增加交易被验证者选中的概率，提高交易成功率和处理速度。
                      </AlertDescription>
                    </Alert>
                  </div>

                  <Alert className='bg-blue-50'>
                    <Info className='h-4 w-4' />
                    <AlertDescription className='text-sm'>
                      Pump.fun同时买入请保证买入钱包有足够的买入金额和GAS，避免买入失败，同时买入最多设置20个地址。
                    </AlertDescription>
                  </Alert>
                </div>
              )}
            </div>

            <Separator />

            {/* 预计收益展示 */}
            <div className='grid grid-cols-3 gap-4 p-4 bg-muted rounded-lg'>
              <div className='text-center'>
                <p className='text-sm text-muted-foreground'>预计收到</p>
                <p className='text-lg font-semibold'>{tokenEstimate} Token</p>
              </div>
              <div className='text-center'>
                <p className='text-sm text-muted-foreground'>预计成本</p>
                <p className='text-lg font-semibold'>{totalCost} SOL</p>
              </div>
              <div className='text-center'>
                <p className='text-sm text-muted-foreground'>账户余额</p>
                <p className='text-lg font-semibold'>
                  {devWalletId && devWallets.length > 0
                    ? `${devWallets.find(w => w.id === devWalletId)?.balance || '0'} SOL`
                    : '0 SOL'}
                </p>
              </div>
            </div>

            {/* 提交按钮 */}
            <div className='flex justify-center'>
              <Button type='submit' size='lg' className='w-full max-w-md' disabled={isSubmitting}>
                {isSubmitting ? (
                  <>处理中...</>
                ) : (
                  <>
                    <Rocket className='mr-2 h-4 w-4' />
                    发行代币 (Launch Token)
                  </>
                )}
              </Button>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  )
}
