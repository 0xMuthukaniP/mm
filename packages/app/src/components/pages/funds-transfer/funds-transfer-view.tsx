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
import { Textarea } from '@/components/ui/textarea'
import { Checkbox } from '@/components/ui/checkbox'
import { Badge } from '@/components/ui/badge'
import { useSupabase } from '@/providers/supabase-provider'
import { useWalletData } from '@/hooks/use-wallet-data'
import { getRpcEndpoint, type SolanaNetwork } from '@/lib/rpc-config'
import { useNetworkName } from '@/components/providers/network-provider'
import { 
  ArrowRight, 
  Plus, 
  Send, 
  Trash2, 
  AlertTriangle, 
  Tag,
  Copy,
  Users,
  User,
  PlayCircle,
  CheckCircle2,
  Clock,
  AlertCircle
} from 'lucide-react'
import { useRouter } from 'next/navigation'
import { useState, useCallback, useEffect, useMemo } from 'react'
import { toast } from 'sonner'

type TransferType = 'SOL' | 'TOKEN'
type TransferCardType = 'point-to-point' | 'point-to-many' | 'many-to-point'

// Acceleration configuration interfaces
interface AccelerationConfig {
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

interface TransferTarget {
  id: number
  address: string
  amount: string
}

interface TransferSource {
  id: number
  walletId: string
  amount: string
}

interface TokenBalance {
  walletId: string
  tokenAddress: string
  balance: number
  loading: boolean
  error?: string
}

interface BaseTransferCard {
  id: string
  type: TransferCardType
  transferType: TransferType
  sourceWalletId: string
  tokenAddress?: string
  selected: boolean
  status: 'draft' | 'executing' | 'completed' | 'failed'
  taskId?: number
  error?: string
  tokenBalance?: TokenBalance
}

interface PointToPointCard extends BaseTransferCard {
  type: 'point-to-point'
  targetAddress: string
  amount: string
  useTagInput: boolean
  selectedTag?: string
  selectedTags?: string[]
}

interface PointToManyCard extends BaseTransferCard {
  type: 'point-to-many'
  targets: TransferTarget[]
  distributionMode: 'manual' | 'equal' | 'random' | 'tag'
  totalAmount?: string
  minAmount?: string
  maxAmount?: string
  selectedTargetTag?: string
  selectedTags?: string[]
}

interface ManyToPointCard extends BaseTransferCard {
  type: 'many-to-point'
  sources: TransferSource[]
  targetAddress: string
  distributionMode: 'equal' | 'random' | 'all'
  useTagInput: boolean
  selectedTag?: string
}

type TransferCard = PointToPointCard | PointToManyCard | ManyToPointCard

export function FundsTransferView() {
  const { supabase } = useSupabase()
  const { wallets, walletGroups, loading } = useWalletData()
  const router = useRouter()

  // Transfer cards state
  const [transferCards, setTransferCards] = useState<TransferCard[]>([])
  const [batchExecuting, setBatchExecuting] = useState(false)
  const [selectedAll, setSelectedAll] = useState(false)

  // Get unique tag list for filtering
  const allTags = useMemo(() => {
    const tagSet = new Set<string>()
    Object.values(wallets).flat().forEach(wallet => {
      if (wallet.tags && Array.isArray(wallet.tags)) {
        wallet.tags.forEach(tag => tagSet.add(tag))
      }
    })
    return Array.from(tagSet).sort()
  }, [wallets])
  
  // Use global network configuration
  const currentNetworkName = useNetworkName()
  const selectedNetwork = currentNetworkName.toLowerCase() === 'mainnet' ? 'mainnet' : 'devnet'

  // Get all wallets for selection
  const allWallets = Object.values(wallets).flat()

  // Function to get acceleration configuration for current network
  const getAccelerationConfig = useCallback((): AccelerationConfig | null => {
    try {
      const savedConfigs = localStorage.getItem('acceleration-configs')
      if (savedConfigs) {
        const parsedConfigs = JSON.parse(savedConfigs)
        return parsedConfigs[selectedNetwork] || null
      }
    } catch (error) {
      console.error('Failed to load acceleration config:', error)
    }
    return null
  }, [selectedNetwork])

  // Function to build transaction acceleration parameters
  const buildAccelerationParams = useCallback(() => {
    const config = getAccelerationConfig()
    if (!config) return {}

    const params: {
      transaction_methods?: string[]
      jito_tip_lamports?: number
      bloxroute_config?: {
        auth_token?: string
        tip_lamports?: number
        front_running?: boolean
      }
      priority_fee_config?: {
        unit_limit?: number
        unit_price?: number
      }
    } = {}

    // Determine available transaction methods based on network
    const transactionMethods: string[] = ['rpc'] // RPC is always available
    
    // Only add acceleration methods for mainnet
    if (selectedNetwork === 'mainnet') {
      if (config.jitoConfig.enabled) {
        transactionMethods.push('jito')
        params.jito_tip_lamports = config.jitoConfig.tipLamports
      }
      
      if (config.bloxrouteConfig.enabled && config.bloxrouteConfig.authToken) {
        transactionMethods.push('bloxroute')
        params.bloxroute_config = {
          auth_token: config.bloxrouteConfig.authToken,
          tip_lamports: config.bloxrouteConfig.tipLamports,
          front_running: config.bloxrouteConfig.frontRunning
        }
      }
    }

    params.transaction_methods = transactionMethods
    params.priority_fee_config = {
      unit_limit: config.priorityFee.unitLimit,
      unit_price: config.priorityFee.unitPrice
    }

    return params
  }, [selectedNetwork, getAccelerationConfig])

  // Generate unique ID for new cards
  const generateCardId = () => `card_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`

  // Add new point-to-point transfer card
  const addPointToPointCard = useCallback(() => {
    const newCard: PointToPointCard = {
      id: generateCardId(),
      type: 'point-to-point',
      transferType: 'SOL',
      sourceWalletId: '',
      targetAddress: '',
      amount: '',
      useTagInput: false,
      selected: false,
      status: 'draft'
    }
    setTransferCards(prev => [...prev, newCard])
  }, [])

  // Add new point-to-many transfer card
  const addPointToManyCard = useCallback(() => {
    const newCard: PointToManyCard = {
      id: generateCardId(),
      type: 'point-to-many',
      transferType: 'SOL',
      sourceWalletId: '',
      targets: [{ id: 1, address: '', amount: '' }],
      distributionMode: 'manual',
      selected: false,
      status: 'draft'
    }
    setTransferCards(prev => [...prev, newCard])
  }, [])

  // Add new many-to-point transfer card
  const addManyToPointCard = useCallback(() => {
    const newCard: ManyToPointCard = {
      id: generateCardId(),
      type: 'many-to-point',
      transferType: 'SOL',
      sourceWalletId: '', // 虽然有多个源钱包，但保留这个字段用于向后兼容
      sources: [{ id: 1, walletId: '', amount: '' }],
      targetAddress: '',
      distributionMode: 'equal',
      useTagInput: false,
      selected: false,
      status: 'draft'
    }
    setTransferCards(prev => [...prev, newCard])
  }, [])

  // Remove transfer card
  const removeCard = useCallback((cardId: string) => {
    setTransferCards(prev => prev.filter(card => card.id !== cardId))
  }, [])

  // Update card
  const updateCard = useCallback((cardId: string, updates: Partial<TransferCard>) => {
    setTransferCards(prev =>
      prev.map(card => {
        if (card.id !== cardId) return card
        
        // Preserve the discriminated union type
        if (card.type === 'point-to-point') {
          return { ...card, ...updates } as PointToPointCard
        } else if (card.type === 'point-to-many') {
          return { ...card, ...updates } as PointToManyCard
        } else {
          return { ...card, ...updates } as ManyToPointCard
        }
      })
    )
  }, [])

  // Toggle card selection
  const toggleCardSelection = useCallback((cardId: string) => {
    setTransferCards(prev =>
      prev.map(card => {
        if (card.id !== cardId) return card
        
        // Preserve the discriminated union type
        if (card.type === 'point-to-point') {
          return { ...card, selected: !card.selected } as PointToPointCard
        } else if (card.type === 'point-to-many') {
          return { ...card, selected: !card.selected } as PointToManyCard
        } else {
          return { ...card, selected: !card.selected } as ManyToPointCard
        }
      })
    )
  }, [])

  // Toggle select all
  const toggleSelectAll = useCallback(() => {
    const newSelectedAll = !selectedAll
    setSelectedAll(newSelectedAll)
    setTransferCards(prev =>
      prev.map(card => {
        // Preserve the discriminated union type
        if (card.type === 'point-to-point') {
          return { ...card, selected: newSelectedAll } as PointToPointCard
        } else {
          return { ...card, selected: newSelectedAll } as PointToManyCard
        }
      })
    )
  }, [selectedAll])

  // Get selected cards (both draft and failed can be executed)
  const selectedCards = transferCards.filter(card => card.selected && (card.status === 'draft' || card.status === 'failed'))

  // Handle tag selection for P2P transfer
  const handleTagSelect = useCallback((cardId: string, selectedGroupId: string) => {
    updateCard(cardId, {
      selectedTag: selectedGroupId,
      selectedTags: [], // Clear selected tags when group changes
      targetAddress: '' // Clear target address when group changes
    } as Partial<PointToPointCard>)
  }, [updateCard])

  const handleTagFilterChange = useCallback((cardId: string, tags: string[]) => {
    updateCard(cardId, {
      selectedTags: tags,
      targetAddress: '' // Clear target address when tags change
    } as Partial<PointToPointCard>)
  }, [updateCard])

  const handleWalletSelect = useCallback((cardId: string, walletAddress: string) => {
    updateCard(cardId, {
      targetAddress: walletAddress
    } as Partial<PointToPointCard>)
  }, [updateCard])

  // Handle tag selection for P2M transfer
  const handleP2MTagSelect = useCallback((cardId: string, selectedGroupId: string) => {
    updateCard(cardId, {
      selectedTargetTag: selectedGroupId,
      selectedTags: [], // Clear selected tags when group changes
      targets: [] // Clear targets, user will select specific wallets
    } as Partial<PointToManyCard>)
  }, [updateCard])

  const handleP2MTagFilterChange = useCallback((cardId: string, tags: string[]) => {
    updateCard(cardId, {
      selectedTags: tags,
      targets: [] // Clear targets when tags change
    } as Partial<PointToManyCard>)
  }, [updateCard])

  const handleP2MWalletToggle = useCallback((cardId: string, walletAddress: string, isSelected: boolean) => {
    const card = transferCards.find(c => c.id === cardId) as PointToManyCard
    if (!card) return

    const currentTargets = card.targets || []
    let newTargets: TransferTarget[]

    if (isSelected) {
      // Add wallet to targets
      const maxId = currentTargets.reduce((max, t) => Math.max(max, t.id), 0)
      newTargets = [...currentTargets, { id: maxId + 1, address: walletAddress, amount: '' }]
    } else {
      // Remove wallet from targets
      newTargets = currentTargets.filter(t => t.address !== walletAddress)
    }

    updateCard(cardId, { targets: newTargets } as Partial<PointToManyCard>)
  }, [transferCards, updateCard])

  // Add target to P2M card
  const addTarget = useCallback((cardId: string) => {
    const card = transferCards.find(c => c.id === cardId) as PointToManyCard
    if (!card || card.type !== 'point-to-many') return

    const newId = Math.max(...card.targets.map(t => t.id), 0) + 1
    updateCard(cardId, {
      targets: [...card.targets, { id: newId, address: '', amount: '' }]
    } as Partial<PointToManyCard>)
  }, [transferCards, updateCard])

  // Remove target from P2M card
  const removeTarget = useCallback((cardId: string, targetId: number) => {
    const card = transferCards.find(c => c.id === cardId) as PointToManyCard
    if (!card || card.type !== 'point-to-many' || card.targets.length <= 1) return

    updateCard(cardId, {
      targets: card.targets.filter(t => t.id !== targetId)
    } as Partial<PointToManyCard>)
  }, [transferCards, updateCard])

  // Update target in P2M card
  const updateTarget = useCallback((cardId: string, targetId: number, field: 'address' | 'amount', value: string) => {
    const card = transferCards.find(c => c.id === cardId) as PointToManyCard
    if (!card || card.type !== 'point-to-many') return

    updateCard(cardId, {
      targets: card.targets.map(t => (t.id === targetId ? { ...t, [field]: value } : t))
    } as Partial<PointToManyCard>)
  }, [transferCards, updateCard])

  // Execute single card
  const executeSingleCard = async (card: TransferCard) => {
    try {
      updateCard(card.id, { status: 'executing' })

      const sourceWallet = allWallets.find(w => w.id === card.sourceWalletId)
      if (!sourceWallet) {
        throw new Error('请选择源钱包')
      }

      if (card.transferType === 'TOKEN' && !card.tokenAddress?.trim()) {
        throw new Error('请输入代币地址')
      }

      if (card.type === 'point-to-point') {
        // Point-to-point transfer
        if (!card.targetAddress.trim()) {
          throw new Error('请输入目标钱包地址')
        }
        if (!card.amount || parseFloat(card.amount) <= 0) {
          throw new Error('请输入有效的转账金额')
        }

        const taskType = card.transferType === 'SOL' ? 'sol-transfer' : 'token-transfer'
        const accelerationParams = buildAccelerationParams()
        const taskPayload = {
          source_wallet_address: sourceWallet.address,
          target_address: card.targetAddress.trim(),
          amount: parseFloat(card.amount),
          token_address: card.transferType === 'TOKEN' ? card.tokenAddress : undefined,
          ...accelerationParams
        }

        const initialState = {
          status: 'SUBMITTED',
          timestamp: Date.now(),
          req: taskPayload,
          logs: [
            {
              level: 'info',
              message: `点对点${card.transferType}转账任务创建`,
              timestamp: Date.now(),
              context: {
                transfer_type: card.transferType,
                source_wallet: sourceWallet.address,
                target_address: card.targetAddress,
                amount: card.amount
              }
            }
          ]
        }

        const { data: taskId, error } = await supabase.rpc('create_task_with_states', {
          p_type: taskType,
          p_priority: 3,
          p_metadata: {
            description: `点对点${card.transferType}转账: ${card.amount} -> ${card.targetAddress}`,
            source_wallet_address: sourceWallet.address,
            target_address: card.targetAddress,
            amount: card.amount,
            transfer_type: card.transferType,
            rpc_endpoint: getRpcEndpoint(selectedNetwork)
          },
          p_max_retries: 3,
          p_dependencies: [],
          p_initial_states: [initialState]
        })

        if (error) throw error

        updateCard(card.id, { 
          status: 'completed', 
          taskId: taskId 
        })

        toast.success('转账任务已创建', {
          description: `任务ID: ${taskId}`,
          duration: 3000
        })

      } else if (card.type === 'point-to-many') {
        // Point-to-many transfer
        if (card.targets.length === 0) {
          throw new Error('请至少添加一个转账目标')
        }

        for (const target of card.targets) {
          if (!target.address.trim()) {
            throw new Error('请填写所有目标钱包地址')
          }
          if (!target.amount || parseFloat(target.amount) <= 0) {
            throw new Error('请填写所有目标转账金额')
          }
        }

        const accelerationParams = buildAccelerationParams()
        const transfers = card.targets.map(target => ({
          source_wallet_address: sourceWallet.address,
          target_address: target.address.trim(),
          amount: parseFloat(target.amount),
          token_address: card.transferType === 'TOKEN' ? card.tokenAddress : undefined,
          ...accelerationParams
        }))

        const taskPromises = transfers.map(async (transfer, index) => {
          const taskType = card.transferType === 'SOL' ? 'sol-transfer' : 'token-transfer'
          
          const initialState = {
            status: 'SUBMITTED',
            timestamp: Date.now(),
            req: transfer,
            logs: [
              {
                level: 'info',
                message: `点对多${card.transferType}转账任务创建 (${index + 1}/${transfers.length})`,
                timestamp: Date.now(),
                context: {
                  transfer_type: card.transferType,
                  source_wallet: sourceWallet.address,
                  target_address: transfer.target_address,
                  amount: transfer.amount,
                  batch_index: index + 1,
                  batch_total: transfers.length
                }
              }
            ]
          }

          return supabase.rpc('create_task_with_states', {
            p_type: taskType,
            p_priority: 3,
            p_metadata: {
              description: `点对多${card.transferType}转账 (${index + 1}/${transfers.length}): ${transfer.amount} -> ${transfer.target_address.slice(0, 8)}...`,
              source_wallet_address: sourceWallet.address,
              target_address: transfer.target_address,
              amount: transfer.amount,
              transfer_type: card.transferType,
              batch_info: {
                index: index + 1,
                total: transfers.length,
                is_batch: true
              },
              rpc_endpoint: getRpcEndpoint(selectedNetwork)
            },
            p_max_retries: 3,
            p_dependencies: [],
            p_initial_states: [initialState]
          })
        })

        const results = await Promise.all(taskPromises)
        
        const errors = results.filter(result => result.error)
        if (errors.length > 0) {
          throw new Error(`创建任务失败: ${errors.map(e => e.error?.message || '未知错误').join(', ')}`)
        }

        const taskIds = results.map(result => result.data)

        updateCard(card.id, { 
          status: 'completed',
          taskId: taskIds[0] // Store first task ID for reference
        })

        toast.success('转账任务已创建', {
          description: `已创建 ${taskIds.length} 个转账任务`,
          duration: 3000
        })

      } else if (card.type === 'many-to-point') {
        // Many-to-point transfer
        const manyToPointCard = card as ManyToPointCard
        
        if (manyToPointCard.sources.length === 0) {
          throw new Error('请至少添加一个源钱包')
        }

        if (!manyToPointCard.targetAddress.trim()) {
          throw new Error('请输入目标钱包地址')
        }

        // Validate all source wallets have amounts
        for (const source of manyToPointCard.sources) {
          if (!source.amount || parseFloat(source.amount) <= 0) {
            throw new Error('请填写所有源钱包转账金额')
          }
          
          const sourceWallet = allWallets.find(w => w.id === source.walletId)
          if (!sourceWallet) {
            throw new Error(`找不到源钱包: ${source.walletId}`)
          }
        }

        const accelerationParams = buildAccelerationParams()
        const transfers = manyToPointCard.sources.map(source => {
          const sourceWallet = allWallets.find(w => w.id === source.walletId)!
          return {
            source_wallet_address: sourceWallet.address,
            target_address: manyToPointCard.targetAddress.trim(),
            amount: parseFloat(source.amount),
            token_address: card.transferType === 'TOKEN' ? card.tokenAddress : undefined,
            ...accelerationParams
          }
        })

        const taskPromises = transfers.map(async (transfer, index) => {
          const taskType = card.transferType === 'SOL' ? 'sol-transfer' : 'token-transfer'
          
          const initialState = {
            status: 'SUBMITTED',
            timestamp: Date.now(),
            req: transfer,
            logs: [
              {
                level: 'info',
                message: `多对点${card.transferType}转账任务创建 (${index + 1}/${transfers.length})`,
                timestamp: Date.now(),
                context: {
                  transfer_type: card.transferType,
                  source_wallet: transfer.source_wallet_address,
                  target_address: transfer.target_address,
                  amount: transfer.amount,
                  batch_index: index + 1,
                  batch_total: transfers.length,
                  distribution_mode: manyToPointCard.distributionMode
                }
              }
            ]
          }

          return supabase.rpc('create_task_with_states', {
            p_type: taskType,
            p_priority: 3,
            p_metadata: {
              description: `多对点${card.transferType}转账 (${index + 1}/${transfers.length}): ${transfer.amount} ${card.transferType} -> ${transfer.target_address.slice(0, 8)}...`,
              source_wallet_address: transfer.source_wallet_address,
              target_address: transfer.target_address,
              amount: transfer.amount,
              transfer_type: card.transferType,
              batch_info: {
                index: index + 1,
                total: transfers.length,
                is_batch: true,
                batch_type: 'many-to-point',
                distribution_mode: manyToPointCard.distributionMode
              },
              rpc_endpoint: getRpcEndpoint(selectedNetwork)
            },
            p_max_retries: 3,
            p_dependencies: [],
            p_initial_states: [initialState]
          })
        })

        const results = await Promise.all(taskPromises)
        
        const errors = results.filter(result => result.error)
        if (errors.length > 0) {
          throw new Error(`创建任务失败: ${errors.map(e => e.error?.message || '未知错误').join(', ')}`)
        }

        const taskIds = results.map(result => result.data)

        updateCard(card.id, { 
          status: 'completed',
          taskId: taskIds[0] // Store first task ID for reference
        })

        toast.success('多对点转账任务已创建', {
          description: `已创建 ${taskIds.length} 个转账任务，从 ${manyToPointCard.sources.length} 个钱包转到目标地址`,
          duration: 3000
        })
      }

    } catch (error) {
      console.error('Execute transfer error:', error)
      updateCard(card.id, { 
        status: 'failed', 
        error: error instanceof Error ? error.message : '未知错误' 
      })
      toast.error('执行转账失败', {
        description: error instanceof Error ? error.message : '未知错误'
      })
    }
  }

  // Batch execute selected cards
  const batchExecute = async () => {
    if (selectedCards.length === 0) {
      toast.error('请至少选择一个转账卡片')
      return
    }

    setBatchExecuting(true)
    try {
      // Execute all selected cards in parallel
      await Promise.all(selectedCards.map(card => executeSingleCard(card)))
      
      toast.success('批量执行完成', {
        description: `已处理 ${selectedCards.length} 个转账卡片`
      })

      // Navigate to tasks page to see results
      router.push('/tasks')
    } catch (error) {
      console.error('Batch execute error:', error)
      toast.error('批量执行失败')
    } finally {
      setBatchExecuting(false)
    }
  }

  // Get status icon
  const getStatusIcon = (status: TransferCard['status']) => {
    switch (status) {
      case 'draft':
        return <Clock className='h-4 w-4 text-muted-foreground' />
      case 'executing':
        return <div className='animate-spin rounded-full h-4 w-4 border-2 border-primary border-t-transparent' />
      case 'completed':
        return <CheckCircle2 className='h-4 w-4 text-green-500' />
      case 'failed':
        return <AlertCircle className='h-4 w-4 text-red-500' />
    }
  }

  // Get status badge
  const getStatusBadge = (status: TransferCard['status']) => {
    switch (status) {
      case 'draft':
        return <Badge variant='outline'>草稿</Badge>
      case 'executing':
        return <Badge variant='default'>执行中</Badge>
      case 'completed':
        return <Badge variant='default' className='bg-green-100 text-green-800'>已完成</Badge>
      case 'failed':
        return <Badge variant='destructive'>失败</Badge>
    }
  }

  // Check if card is editable
  const isCardEditable = (status: TransferCard['status']) => {
    return status === 'draft' || status === 'failed'
  }

  // Reset card to draft status
  const resetCardToDraft = useCallback((cardId: string) => {
    updateCard(cardId, { status: 'draft', error: undefined, taskId: undefined })
  }, [updateCard])

  // Render Point-to-Point Card
  const renderPointToPointCard = (card: PointToPointCard) => (
    <Card key={card.id} className={`${card.selected ? 'ring-2 ring-primary' : ''}`}>
      <CardHeader className='pb-3'>
        <div className='flex items-center justify-between'>
          <div className='flex items-center gap-3'>
            <Checkbox
              checked={card.selected}
              onCheckedChange={() => toggleCardSelection(card.id)}
              disabled={!isCardEditable(card.status)}
            />
            <div className='flex items-center gap-2'>
              <User className='h-5 w-5 text-blue-500' />
              <CardTitle className='text-lg'>点对点转账</CardTitle>
            </div>
            {getStatusIcon(card.status)}
          </div>
          <div className='flex items-center gap-2'>
            {getStatusBadge(card.status)}
            <Button 
              size='sm' 
              variant='ghost' 
              onClick={() => removeCard(card.id)}
              disabled={card.status === 'executing'}
            >
              <Trash2 className='h-4 w-4' />
            </Button>
          </div>
        </div>
        <CardDescription>将资金从一个钱包转账到另一个钱包地址</CardDescription>
      </CardHeader>
      <CardContent className='space-y-4'>
        {/* Transfer Type */}
        <div className='grid grid-cols-2 gap-4'>
          <div className='space-y-2'>
            <Label>转账类型</Label>
            <Select
              value={card.transferType}
              onValueChange={(value: TransferType) =>
                updateCard(card.id, {
                  transferType: value,
                  tokenAddress: value === 'SOL' ? undefined : card.tokenAddress
                })
              }
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='SOL'>SOL</SelectItem>
                <SelectItem value='TOKEN'>代币 (TOKEN)</SelectItem>
              </SelectContent>
            </Select>
          </div>

          {/* Source Wallet */}
          <div className='space-y-2'>
            <Label>源钱包</Label>
            <Select
              value={card.sourceWalletId}
              onValueChange={value => updateCard(card.id, { sourceWalletId: value })}
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue placeholder='选择源钱包' />
              </SelectTrigger>
              <SelectContent>
                {allWallets.map(wallet => (
                  <SelectItem key={wallet.id} value={wallet.id}>
                    {wallet.name || `钱包-${wallet.address.slice(0, 8)}`}({wallet.balance || '0'} SOL)
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        </div>

        {/* Token Address for TOKEN transfers */}
        {card.transferType === 'TOKEN' && (
          <div className='space-y-2'>
            <Label>代币地址</Label>
            <Input
              placeholder='输入代币合约地址'
              value={card.tokenAddress || ''}
              onChange={e => updateCard(card.id, { tokenAddress: e.target.value })}
              disabled={!isCardEditable(card.status)}
            />
          </div>
        )}

        {/* Target Address */}
        <div className='space-y-2'>
          <div className='flex items-center justify-between'>
            <Label>目标钱包地址</Label>
            <div className='flex items-center gap-2'>
              <Tag className='h-4 w-4 text-muted-foreground' />
              <Switch
                checked={card.useTagInput}
                onCheckedChange={(checked) =>
                  updateCard(card.id, {
                    useTagInput: checked,
                    targetAddress: checked ? '' : card.targetAddress,
                    selectedTag: checked ? undefined : card.selectedTag
                  })
                }
                disabled={!isCardEditable(card.status)}
              />
              <Label className='text-sm text-muted-foreground'>使用标签</Label>
            </div>
          </div>

          {card.useTagInput ? (
            <div className='space-y-2'>
              <Select
                value={card.selectedTag || ''}
                onValueChange={value => handleTagSelect(card.id, value)}
                disabled={!isCardEditable(card.status)}
              >
                <SelectTrigger>
                  <SelectValue placeholder='选择钱包分组标签' />
                </SelectTrigger>
                <SelectContent>
                  {walletGroups.map(group => {
                    const groupWallets = wallets[group.id] || []
                    return (
                      <SelectItem key={group.id} value={group.id} disabled={groupWallets.length === 0}>
                        {group.name} ({groupWallets.length} 个钱包)
                      </SelectItem>
                    )
                  })}
                </SelectContent>
              </Select>
              {card.selectedTag && (
                <div className='mt-2 space-y-3'>
                  {allTags.length > 0 && (
                    <div className='space-y-2'>
                      <Label className='text-xs'>标签筛选</Label>
                      <div className='flex flex-wrap gap-2'>
                        {allTags.map(tag => {
                          const isSelected = card.selectedTags?.includes(tag) || false
                          const hasWalletsWithTag = card.selectedTag ? wallets[card.selectedTag]?.some(w => w.tags?.includes(tag)) : false
                          return (
                            <Badge
                              key={tag}
                              variant={isSelected ? 'default' : 'outline'}
                              className={`cursor-pointer ${!hasWalletsWithTag ? 'opacity-50' : ''}`}
                              onClick={() => {
                                if (!hasWalletsWithTag || !isCardEditable(card.status)) return
                                const newTags = isSelected
                                  ? card.selectedTags?.filter(t => t !== tag) || []
                                  : [...(card.selectedTags || []), tag]
                                handleTagFilterChange(card.id, newTags)
                              }}
                            >
                              {tag}
                            </Badge>
                          )
                        })}
                      </div>
                    </div>
                  )}
                  <div className='space-y-2'>
                    <Label className='text-xs'>选择钱包</Label>
                    <Select
                      value={card.targetAddress || ''}
                      onValueChange={(value) => handleWalletSelect(card.id, value)}
                      disabled={!isCardEditable(card.status)}
                    >
                      <SelectTrigger className='w-full'>
                        <SelectValue placeholder='选择目标钱包...'>
                          {card.targetAddress && (
                            <span className='text-sm'>
                              {wallets[card.selectedTag]?.find(w => w.address === card.targetAddress)?.name || '未命名钱包'} ({card.targetAddress.slice(0, 6)}...{card.targetAddress.slice(-4)})
                            </span>
                          )}
                        </SelectValue>
                      </SelectTrigger>
                      <SelectContent>
                        {(wallets[card.selectedTag] || [])
                          .filter(wallet => {
                            // Filter by selected tags if any
                            if (!card.selectedTags || card.selectedTags.length === 0) return true
                            return card.selectedTags.some(tag => wallet.tags?.includes(tag))
                          })
                          .map(wallet => (
                            <SelectItem key={wallet.address} value={wallet.address}>
                              <div className='flex flex-col gap-1'>
                                <div className='flex items-center justify-between'>
                                  <span>{wallet.name || '未命名钱包'}</span>
                                  <span className='text-xs text-muted-foreground ml-2'>
                                    {wallet.address.slice(0, 6)}...{wallet.address.slice(-4)}
                                  </span>
                                </div>
                                {wallet.tags && wallet.tags.length > 0 && (
                                  <div className='flex flex-wrap gap-1'>
                                    {wallet.tags.map(tag => (
                                      <Badge key={tag} variant='secondary' className='text-xs'>
                                        {tag}
                                      </Badge>
                                    ))}</div>
                                )}</div>
                            </SelectItem>
                          ))}
                      </SelectContent>
                    </Select>
                  </div>
                </div>
              )}
            </div>
          ) : (
            <Input
              placeholder='输入目标钱包地址'
              value={card.targetAddress}
              onChange={e => updateCard(card.id, { targetAddress: e.target.value })}
              disabled={!isCardEditable(card.status)}
            />
          )}
        </div>

        {/* Amount */}
        <div className='space-y-2'>
          <div className='flex items-center justify-between'>
            <Label>转账金额</Label>
            {card.transferType === 'SOL' && card.sourceWalletId && (
              <Button
                type='button'
                size='sm'
                variant='outline'
                onClick={() => {
                  const sourceWallet = allWallets.find(w => w.id === card.sourceWalletId)
                  if (sourceWallet && sourceWallet.balance) {
                    const maxTransferable = Math.max(0, parseFloat(sourceWallet.balance) - 0.001)
                    updateCard(card.id, { amount: maxTransferable.toFixed(6) })
                  }
                }}
                disabled={!isCardEditable(card.status)}
                className='text-xs'
              >
                最大金额
              </Button>
            )}
          </div>
          <Input
            type='number'
            placeholder={`输入${card.transferType}数量`}
            min='0'
            step='0.000001'
            value={card.amount}
            onChange={e => updateCard(card.id, { amount: e.target.value })}
            disabled={!isCardEditable(card.status)}
          />
        </div>

        {/* Execute Button */}
        {(card.status === 'draft' || card.status === 'failed') && (
          <Button 
            onClick={() => executeSingleCard(card)} 
            className='w-full'
          >
            {card.status === 'failed' ? '重新执行转账' : '执行转账'}
          </Button>
        )}

        {/* Reset Button for Failed Cards */}
        {card.status === 'failed' && (
          <Button 
            onClick={() => resetCardToDraft(card.id)} 
            variant='outline'
            className='w-full mt-2'
          >
            重置为草稿状态
          </Button>
        )}

        {/* Error Display */}
        {card.status === 'failed' && card.error && (
          <Alert variant='destructive'>
            <AlertTriangle className='h-4 w-4' />
            <AlertDescription>{card.error}</AlertDescription>
          </Alert>
        )}

        {/* Task Link */}
        {card.status === 'completed' && card.taskId && (
          <Button 
            variant='outline' 
            className='w-full' 
            onClick={() => router.push(`/task/${card.taskId}`)}
          >
            查看任务详情
          </Button>
        )}
      </CardContent>
    </Card>
  )

  // Render Point-to-Many Card
  const renderPointToManyCard = (card: PointToManyCard) => (
    <Card key={card.id} className={`${card.selected ? 'ring-2 ring-primary' : ''}`}>
      <CardHeader className='pb-3'>
        <div className='flex items-center justify-between'>
          <div className='flex items-center gap-3'>
            <Checkbox
              checked={card.selected}
              onCheckedChange={() => toggleCardSelection(card.id)}
              disabled={!isCardEditable(card.status)}
            />
            <div className='flex items-center gap-2'>
              <Users className='h-5 w-5 text-green-500' />
              <CardTitle className='text-lg'>点对多转账</CardTitle>
            </div>
            {getStatusIcon(card.status)}
          </div>
          <div className='flex items-center gap-2'>
            {getStatusBadge(card.status)}
            <Button 
              size='sm' 
              variant='ghost' 
              onClick={() => removeCard(card.id)}
              disabled={!isCardEditable(card.status)}
            >
              <Trash2 className='h-4 w-4' />
            </Button>
          </div>
        </div>
        <CardDescription>将资金从一个钱包转账到多个钱包地址</CardDescription>
      </CardHeader>
      <CardContent className='space-y-4'>
        {/* Transfer Type & Source Wallet */}
        <div className='grid grid-cols-2 gap-4'>
          <div className='space-y-2'>
            <Label>转账类型</Label>
            <Select
              value={card.transferType}
              onValueChange={(value: TransferType) =>
                updateCard(card.id, {
                  transferType: value,
                  tokenAddress: value === 'SOL' ? undefined : card.tokenAddress
                })
              }
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='SOL'>SOL</SelectItem>
                <SelectItem value='TOKEN'>代币 (TOKEN)</SelectItem>
              </SelectContent>
            </Select>
          </div>

          <div className='space-y-2'>
            <Label>源钱包</Label>
            <Select
              value={card.sourceWalletId}
              onValueChange={value => updateCard(card.id, { sourceWalletId: value })}
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue placeholder='选择源钱包' />
              </SelectTrigger>
              <SelectContent>
                {allWallets.map(wallet => (
                  <SelectItem key={wallet.id} value={wallet.id}>
                    {wallet.name || `钱包-${wallet.address.slice(0, 8)}`}({wallet.balance || '0'} SOL)
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        </div>

        {/* Token Address for TOKEN transfers */}
        {card.transferType === 'TOKEN' && (
          <div className='space-y-2'>
            <Label>代币地址</Label>
            <Input
              placeholder='输入代币合约地址'
              value={card.tokenAddress || ''}
              onChange={e => updateCard(card.id, { tokenAddress: e.target.value })}
              disabled={!isCardEditable(card.status)}
            />
          </div>
        )}

        {/* Distribution Mode */}
        <div className='space-y-2'>
          <Label>分配模式</Label>
          <Select
            value={card.distributionMode}
            onValueChange={(value: 'manual' | 'equal' | 'random' | 'tag') =>
              updateCard(card.id, { 
                distributionMode: value,
                selectedTargetTag: value === 'tag' ? card.selectedTargetTag : undefined,
                targets: value === 'tag' ? card.targets : [{ id: 1, address: '', amount: '' }]
              })
            }
            disabled={!isCardEditable(card.status)}
          >
            <SelectTrigger>
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value='manual'>手动分配</SelectItem>
              <SelectItem value='equal'>平均分配</SelectItem>
              <SelectItem value='random'>随机分配</SelectItem>
              <SelectItem value='tag'>标签选择</SelectItem>
            </SelectContent>
          </Select>
        </div>

        {/* Equal distribution controls */}
        {card.distributionMode === 'equal' && (
          <div className='space-y-3 p-3 bg-muted rounded-lg'>
            <div className='space-y-2'>
              <Label>总转账金额</Label>
              <Input
                type='number'
                placeholder={`输入总${card.transferType}数量`}
                min='0'
                step='0.000001'
                value={card.totalAmount || ''}
                onChange={e => updateCard(card.id, { totalAmount: e.target.value })}
                disabled={!isCardEditable(card.status)}
              />
              <div className='text-sm text-muted-foreground'>
                将自动平均分配给 {card.targets.length} 个目标钱包
              </div>
            </div>
            <div className='space-y-2'>
              <Label>自动计算分配</Label>
              <Button
                type='button'
                variant='outline'
                size='sm'
                onClick={() => {
                  if (card.totalAmount && card.targets.length > 0) {
                    const avgAmount = (parseFloat(card.totalAmount) / card.targets.length).toFixed(6)
                    updateCard(card.id, {
                      targets: card.targets.map(t => ({ ...t, amount: avgAmount }))
                    })
                    toast.success(`已自动分配每个钱包 ${avgAmount} ${card.transferType}`)
                  }
                }}
                disabled={!isCardEditable(card.status) || !card.totalAmount || card.targets.length === 0}
              >
                重新计算分配
              </Button>
            </div>
          </div>
        )}

        {/* Random distribution controls */}
        {card.distributionMode === 'random' && (
          <div className='space-y-3 p-3 bg-muted rounded-lg'>
            <div className='space-y-2'>
              <Label>总转账金额</Label>
              <Input
                type='number'
                placeholder={`输入总${card.transferType}数量`}
                min='0'
                step='0.000001'
                value={card.totalAmount || ''}
                onChange={e => updateCard(card.id, { totalAmount: e.target.value })}
                disabled={!isCardEditable(card.status)}
              />
            </div>
            <div className='grid grid-cols-2 gap-2'>
              <div className='space-y-2'>
                <Label>最小金额</Label>
                <Input
                  type='number'
                  placeholder={`最小${card.transferType}数量`}
                  min='0'
                  step='0.000001'
                  value={card.minAmount || ''}
                  onChange={e => updateCard(card.id, { minAmount: e.target.value })}
                  disabled={!isCardEditable(card.status)}
                />
              </div>
              <div className='space-y-2'>
                <Label>最大金额</Label>
                <Input
                  type='number'
                  placeholder={`最大${card.transferType}数量`}
                  min='0'
                  step='0.000001'
                  value={card.maxAmount || ''}
                  onChange={e => updateCard(card.id, { maxAmount: e.target.value })}
                  disabled={!isCardEditable(card.status)}
                />
              </div>
            </div>
            <div className='space-y-2'>
              <Label>随机分配生成</Label>
              <Button
                type='button'
                variant='outline'
                size='sm'
                onClick={() => {
                  if (card.totalAmount && card.minAmount && card.maxAmount && card.targets.length > 0) {
                    const total = parseFloat(card.totalAmount)
                    const min = parseFloat(card.minAmount)
                    const max = parseFloat(card.maxAmount)
                    
                    if (min >= max) {
                      toast.error('最小金额必须小于最大金额')
                      return
                    }
                    
                    // Generate random amounts that sum to total
                    const amounts: number[] = []
                    let remaining = total
                    
                    for (let i = 0; i < card.targets.length - 1; i++) {
                      const maxForThis = Math.min(max, remaining - min * (card.targets.length - i - 1))
                      const minForThis = Math.max(min, remaining - max * (card.targets.length - i - 1))
                      
                      if (minForThis > maxForThis) {
                        toast.error('无法在给定范围内分配指定总金额')
                        return
                      }
                      
                      const amount = Math.random() * (maxForThis - minForThis) + minForThis
                      amounts.push(amount)
                      remaining -= amount
                    }
                    amounts.push(remaining) // Last amount is whatever remains
                    
                    // Validate last amount is within range
                    if (remaining < min || remaining > max) {
                      toast.error('无法在给定范围内分配指定总金额，请调整参数')
                      return
                    }
                    
                    updateCard(card.id, {
                      targets: card.targets.map((t, i) => ({ 
                        ...t, 
                        amount: amounts[i].toFixed(6) 
                      }))
                    })
                    toast.success(`已随机分配给 ${card.targets.length} 个钱包`)
                  }
                }}
                disabled={!isCardEditable(card.status) || !card.totalAmount || !card.minAmount || !card.maxAmount || card.targets.length === 0}
              >
                生成随机分配
              </Button>
              <div className='text-sm text-muted-foreground'>
                将在指定范围内随机分配给 {card.targets.length} 个目标钱包
              </div>
            </div>
          </div>
        )}

        {/* Tag selection mode */}
        {card.distributionMode === 'tag' && (
          <div className='space-y-3 p-3 bg-muted rounded-lg'>
            <div className='space-y-2'>
              <Label>选择目标钱包分组</Label>
              <Select
                value={card.selectedTargetTag || ''}
                onValueChange={value => handleP2MTagSelect(card.id, value)}
                disabled={!isCardEditable(card.status)}
              >
                <SelectTrigger>
                  <SelectValue placeholder='选择钱包分组' />
                </SelectTrigger>
                <SelectContent>
                  {walletGroups.map(group => {
                    const groupWallets = wallets[group.id] || []
                    return (
                      <SelectItem key={group.id} value={group.id} disabled={groupWallets.length === 0}>
                        {group.name} ({groupWallets.length} 个钱包)
                      </SelectItem>
                    )
                  })}
                </SelectContent>
              </Select>
            </div>

            {card.selectedTargetTag && (
              <>
                {allTags.length > 0 && (
                  <div className='space-y-2'>
                    <Label>标签筛选</Label>
                    <div className='flex flex-wrap gap-2'>
                      {allTags.map(tag => {
                        const isSelected = card.selectedTags?.includes(tag) || false
                        const hasWalletsWithTag = card.selectedTargetTag ? wallets[card.selectedTargetTag]?.some(w => w.tags?.includes(tag)) : false
                        return (
                          <Badge
                            key={tag}
                            variant={isSelected ? 'default' : 'outline'}
                            className={`cursor-pointer ${!hasWalletsWithTag ? 'opacity-50' : ''}`}
                            onClick={() => {
                              if (!hasWalletsWithTag || !isCardEditable(card.status)) return
                              const newTags = isSelected
                                ? card.selectedTags?.filter(t => t !== tag) || []
                                : [...(card.selectedTags || []), tag]
                              handleP2MTagFilterChange(card.id, newTags)
                            }}
                          >
                            {tag}
                          </Badge>
                        )
                      })}
                    </div>
                  </div>
                )}

                <div className='space-y-2'>
                  <div className='flex items-center justify-between'>
                    <Label>选择目标钱包</Label>
                    <div className='text-sm text-muted-foreground'>
                      已选择 {card.targets.length} 个钱包
                    </div>
                  </div>
                  <div className='max-h-60 overflow-y-auto space-y-2 border rounded-lg p-3'>
                    {(wallets[card.selectedTargetTag] || [])
                      .filter(wallet => {
                        // Filter by selected tags if any
                        if (!card.selectedTags || card.selectedTags.length === 0) return true
                        return card.selectedTags.some(tag => wallet.tags?.includes(tag))
                      })
                      .map(wallet => {
                        const isSelected = card.targets.some(t => t.address === wallet.address)
                        return (
                          <div key={wallet.address} className='flex items-center space-x-2'>
                            <Checkbox
                              checked={isSelected}
                              onCheckedChange={(checked) => handleP2MWalletToggle(card.id, wallet.address, !!checked)}
                              disabled={!isCardEditable(card.status)}
                            />
                            <div className='flex-1'>
                              <div className='flex items-center justify-between'>
                                <span className='text-sm'>{wallet.name || '未命名钱包'}</span>
                                <span className='text-xs text-muted-foreground'>
                                  {wallet.address.slice(0, 6)}...{wallet.address.slice(-4)}
                                </span>
                              </div>
                              {wallet.tags && wallet.tags.length > 0 && (
                                <div className='flex flex-wrap gap-1 mt-1'>
                                  {wallet.tags.map(tag => (
                                    <Badge key={tag} variant='secondary' className='text-xs'>
                                      {tag}
                                    </Badge>
                                  ))}
                                </div>
                              )}
                            </div>
                          </div>
                        )
                      })}
                  </div>
                </div>

                {card.targets.length > 0 && (
                  <div className='space-y-2'>
                    <Label>统一转账金额</Label>
                    <Input
                      type='number'
                      placeholder={`输入每个钱包的${card.transferType}数量`}
                      min='0'
                      step='0.000001'
                      onChange={e => {
                        const amount = e.target.value
                        updateCard(card.id, {
                          targets: card.targets.map(t => ({ ...t, amount }))
                        })
                      }}
                      disabled={!isCardEditable(card.status)}
                    />
                  </div>
                )}
              </>
            )}
          </div>
        )}

        {/* Target Addresses */}
        {card.distributionMode !== 'tag' && (
          <div className='space-y-2'>
            <div className='flex items-center justify-between'>
              <div className='space-y-1'>
                <Label>目标钱包</Label>
                {(card.distributionMode === 'equal' || card.distributionMode === 'random') && (
                  <div className='text-xs text-muted-foreground'>
                    金额可以在自动分配后手动调整
                  </div>
                )}
              </div>
              <Button 
                size='sm' 
                variant='outline' 
                onClick={() => addTarget(card.id)}
                disabled={!isCardEditable(card.status)}
              >
                <Plus className='h-3 w-3 mr-1' />
                添加
              </Button>
            </div>

            <div className='space-y-2 max-h-40 overflow-y-auto'>
              {card.targets.map(target => (
                <div key={target.id} className='space-y-2'>
                  <div className='flex gap-2'>
                    <Select
                      value={target.address || ''}
                      onValueChange={(value) => updateTarget(card.id, target.id, 'address', value)}
                      disabled={!isCardEditable(card.status)}
                    >
                      <SelectTrigger className='flex-1'>
                        <SelectValue placeholder='选择目标钱包...'>
                          {target.address && (
                            <span className='text-sm'>
                              {Object.values(wallets).flat().find(w => w.address === target.address)?.name || '未命名钱包'} ({target.address.slice(0, 6)}...{target.address.slice(-4)})
                            </span>
                          )}
                        </SelectValue>
                      </SelectTrigger>
                      <SelectContent className='w-[400px]'>
                        <div className='p-3 space-y-3 border-b'>
                          <Input
                            placeholder='搜索钱包名称或地址...'
                            onChange={(e) => {
                              const searchTerm = e.target.value.toLowerCase()
                              const allWallets = e.currentTarget.closest('[role="dialog"]')?.querySelectorAll('[data-wallet-item]')
                              allWallets?.forEach(item => {
                                const text = item.getAttribute('data-search-text')?.toLowerCase() || ''
                                ;(item as HTMLElement).style.display = text.includes(searchTerm) ? '' : 'none'
                              })
                            }}
                            onClick={(e) => e.stopPropagation()}
                          />
                          {allTags.length > 0 && (
                            <div className='space-y-2'>
                              <div className='text-xs font-medium'>按标签筛选</div>
                              <div className='flex flex-wrap gap-1'>
                                {allTags.map(tag => (
                                  <Badge
                                    key={tag}
                                    variant='outline'
                                    className='text-xs cursor-pointer hover:bg-accent'
                                    onClick={(e) => {
                                      e.stopPropagation()
                                      const allWallets = e.currentTarget.closest('[role="dialog"]')?.querySelectorAll('[data-wallet-item]')
                                      allWallets?.forEach(item => {
                                        const walletTags = item.getAttribute('data-wallet-tags')?.split(',') || []
                                        const hasTag = walletTags.includes(tag)
                                        const currentDisplay = (item as HTMLElement).style.display
                                        if (currentDisplay !== 'none') {
                                          ;(item as HTMLElement).style.display = hasTag ? '' : 'none'
                                        }
                                      })
                                    }}
                                  >
                                    {tag}
                                  </Badge>
                                ))}
                              </div>
                            </div>
                          )}
                        </div>
                        <div className='max-h-[300px] overflow-y-auto'>
                          {walletGroups.map(group => {
                            const groupWallets = wallets[group.id] || []
                            if (groupWallets.length === 0) return null
                            return (
                              <div key={group.id}>
                                <div className='px-3 py-1.5 text-xs font-semibold text-muted-foreground sticky top-0 bg-background'>
                                  {group.name}
                                </div>
                                {groupWallets.map(wallet => (
                                  <SelectItem 
                                    key={wallet.address} 
                                    value={wallet.address} 
                                    className='pl-6'
                                    data-wallet-item
                                    data-search-text={`${wallet.name} ${wallet.address} ${wallet.tags?.join(' ')}`}
                                    data-wallet-tags={wallet.tags?.join(',')}
                                  >
                                    <div className='flex flex-col gap-1'>
                                      <div className='flex items-center justify-between'>
                                        <span>{wallet.name || '未命名钱包'}</span>
                                        <span className='text-xs text-muted-foreground ml-2'>
                                          {wallet.address.slice(0, 6)}...{wallet.address.slice(-4)}
                                        </span>
                                      </div>
                                      {wallet.tags && wallet.tags.length > 0 && (
                                        <div className='flex flex-wrap gap-1'>
                                          {wallet.tags.map(tag => (
                                            <Badge key={tag} variant='secondary' className='text-xs'>
                                              {tag}
                                            </Badge>
                                          ))}
                                        </div>
                                      )}
                                    </div>
                                  </SelectItem>
                                ))}
                              </div>
                            )
                          })}
                        </div>
                      </SelectContent>
                    </Select>
                    <Input
                      type='number'
                      placeholder='金额'
                      min='0'
                      step='0.000001'
                      value={target.amount}
                      onChange={e => updateTarget(card.id, target.id, 'amount', e.target.value)}
                      className='w-24'
                      disabled={!isCardEditable(card.status)}
                    />
                    {card.targets.length > 1 && (
                      <Button 
                        size='sm' 
                        variant='outline' 
                        onClick={() => removeTarget(card.id, target.id)}
                        disabled={!isCardEditable(card.status)}
                      >
                        <Trash2 className='h-3 w-3' />
                      </Button>
                    )}
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Execute Button */}
        {(card.status === 'draft' || card.status === 'failed') && (
          <Button 
            onClick={() => executeSingleCard(card)} 
            className='w-full'
          >
            {card.status === 'failed' ? '重新执行转账' : '执行转账'}
          </Button>
        )}

        {/* Reset Button for Failed Cards */}
        {card.status === 'failed' && (
          <Button 
            onClick={() => resetCardToDraft(card.id)} 
            variant='outline'
            className='w-full mt-2'
          >
            重置为草稿状态
          </Button>
        )}

        {/* Error Display */}
        {card.status === 'failed' && card.error && (
          <Alert variant='destructive'>
            <AlertTriangle className='h-4 w-4' />
            <AlertDescription>{card.error}</AlertDescription>
          </Alert>
        )}

        {/* Task Link */}
        {card.status === 'completed' && card.taskId && (
          <Button 
            variant='outline' 
            className='w-full' 
            onClick={() => router.push(`/task/${card.taskId}`)}
          >
            查看任务详情
          </Button>
        )}
      </CardContent>
    </Card>
  )

  // Render Many-to-Point Card
  const renderManyToPointCard = (card: ManyToPointCard) => (
    <Card key={card.id} className={`${card.selected ? 'ring-2 ring-primary' : ''}`}>
      <CardHeader className='pb-3'>
        <div className='flex items-center justify-between'>
          <div className='flex items-center gap-3'>
            <Checkbox
              checked={card.selected}
              onCheckedChange={() => toggleCardSelection(card.id)}
              disabled={!isCardEditable(card.status)}
            />
            <div className='flex items-center gap-2'>
              <ArrowRight className='h-5 w-5 text-purple-500' />
              <CardTitle className='text-lg'>多对点转账</CardTitle>
            </div>
            {getStatusIcon(card.status)}
          </div>
          <div className='flex items-center gap-2'>
            {getStatusBadge(card.status)}
            <Button 
              size='sm' 
              variant='ghost' 
              onClick={() => removeCard(card.id)}
              disabled={card.status === 'executing'}
            >
              <Trash2 className='h-4 w-4' />
            </Button>
          </div>
        </div>
        <CardDescription>将多个钱包的资金汇集到一个目标地址</CardDescription>
      </CardHeader>
      <CardContent className='space-y-4'>
        {/* Transfer Type */}
        <div className='grid grid-cols-2 gap-4'>
          <div className='space-y-2'>
            <Label>转账类型</Label>
            <Select
              value={card.transferType}
              onValueChange={(value: TransferType) =>
                updateCard(card.id, {
                  transferType: value,
                  tokenAddress: value === 'SOL' ? undefined : card.tokenAddress
                })
              }
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='SOL'>SOL</SelectItem>
                <SelectItem value='TOKEN'>代币 (TOKEN)</SelectItem>
              </SelectContent>
            </Select>
          </div>

          {/* Distribution Mode */}
          <div className='space-y-2'>
            <Label>分配模式</Label>
            <Select
              value={card.distributionMode}
              onValueChange={(value: 'equal' | 'random' | 'all') =>
                updateCard(card.id, { distributionMode: value })
              }
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value='equal'>平均分配</SelectItem>
                <SelectItem value='random'>随机金额</SelectItem>
                <SelectItem value='all'>全部转出</SelectItem>
              </SelectContent>
            </Select>
          </div>
        </div>

        {/* Token Address for TOKEN transfers */}
        {card.transferType === 'TOKEN' && (
          <div className='space-y-2'>
            <Label>代币地址</Label>
            <Input
              placeholder='输入代币合约地址'
              value={card.tokenAddress || ''}
              onChange={e => updateCard(card.id, { tokenAddress: e.target.value })}
              disabled={!isCardEditable(card.status)}
            />
          </div>
        )}

        {/* Target Address */}
        <div className='space-y-2'>
          <div className='flex items-center justify-between'>
            <Label>目标钱包地址</Label>
            <div className='flex items-center gap-2'>
              <Tag className='h-4 w-4 text-muted-foreground' />
              <Switch
                checked={card.useTagInput}
                onCheckedChange={(checked) =>
                  updateCard(card.id, { useTagInput: checked, targetAddress: '' })
                }
                disabled={!isCardEditable(card.status)}
              />
              <span className='text-sm text-muted-foreground'>使用标签</span>
            </div>
          </div>
          {card.useTagInput ? (
            <Select
              value={card.selectedTag || ''}
              onValueChange={value => updateCard(card.id, { selectedTag: value })}
              disabled={!isCardEditable(card.status)}
            >
              <SelectTrigger>
                <SelectValue placeholder='选择标签' />
              </SelectTrigger>
              <SelectContent>
                {walletGroups.map(group => (
                  <SelectItem key={group.id} value={group.id}>
                    {group.name} ({wallets[group.id]?.length || 0}个钱包)
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          ) : (
            <Input
              placeholder='输入目标钱包地址'
              value={card.targetAddress}
              onChange={e => updateCard(card.id, { targetAddress: e.target.value })}
              disabled={!isCardEditable(card.status)}
            />
          )}
        </div>

        {/* Source Wallets Management */}
        <div className='space-y-3'>
          <div className='flex items-center justify-between'>
            <Label>源钱包列表 ({card.sources.length}个)</Label>
            <Button
              size='sm'
              variant='outline'
              onClick={() => {
                const newSource: TransferSource = {
                  id: Math.max(0, ...card.sources.map(s => s.id)) + 1,
                  walletId: '',
                  amount: ''
                }
                updateCard(card.id, {
                  sources: [...card.sources, newSource]
                })
              }}
              disabled={!isCardEditable(card.status)}
            >
              <Plus className='h-3 w-3 mr-1' />
              添加源钱包
            </Button>
          </div>
          
          <div className='space-y-2 max-h-64 overflow-y-auto'>
            {card.sources.map((source, index) => (
              <div key={source.id} className='flex gap-2 items-end'>
                <div className='flex-1'>
                  <Select
                    value={source.walletId}
                    onValueChange={value => {
                      const updatedSources = card.sources.map(s =>
                        s.id === source.id ? { ...s, walletId: value } : s
                      )
                      updateCard(card.id, { sources: updatedSources })
                    }}
                    disabled={!isCardEditable(card.status)}
                  >
                    <SelectTrigger>
                      <SelectValue placeholder='选择源钱包' />
                    </SelectTrigger>
                    <SelectContent>
                      {allWallets.map(wallet => (
                        <SelectItem key={wallet.id} value={wallet.id}>
                          {wallet.name || `钱包-${wallet.address.slice(0, 8)}`}({wallet.balance || '0'} SOL)
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>
                <div className='w-32'>
                  <Input
                    placeholder='金额'
                    value={source.amount}
                    onChange={e => {
                      const updatedSources = card.sources.map(s =>
                        s.id === source.id ? { ...s, amount: e.target.value } : s
                      )
                      updateCard(card.id, { sources: updatedSources })
                    }}
                    disabled={!isCardEditable(card.status) || card.distributionMode === 'all'}
                  />
                </div>
                {card.sources.length > 1 && (
                  <Button 
                    size='sm' 
                    variant='outline' 
                    onClick={() => {
                      const updatedSources = card.sources.filter(s => s.id !== source.id)
                      updateCard(card.id, { sources: updatedSources })
                    }}
                    disabled={!isCardEditable(card.status)}
                  >
                    <Trash2 className='h-3 w-3' />
                  </Button>
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Distribution Mode Instructions */}
        {card.distributionMode !== 'all' && (
          <Alert>
            <AlertTriangle className='h-4 w-4' />
            <AlertDescription>
              {card.distributionMode === 'equal' 
                ? '平均分配: 每个源钱包转出相同金额'
                : '随机金额: 每个源钱包转出随机金额（在设定范围内）'
              }
            </AlertDescription>
          </Alert>
        )}

        {/* Execute Button */}
        {(card.status === 'draft' || card.status === 'failed') && (
          <Button 
            onClick={() => executeSingleCard(card)} 
            className='w-full'
          >
            {card.status === 'failed' ? '重新执行转账' : '执行转账'}
          </Button>
        )}

        {/* Reset Button for Failed Cards */}
        {card.status === 'failed' && (
          <Button 
            onClick={() => resetCardToDraft(card.id)} 
            variant='outline'
            className='w-full mt-2'
          >
            重置为草稿状态
          </Button>
        )}

        {/* Error Display */}
        {card.status === 'failed' && card.error && (
          <Alert variant='destructive'>
            <AlertTriangle className='h-4 w-4' />
            <AlertDescription>{card.error}</AlertDescription>
          </Alert>
        )}

        {/* Task Link */}
        {card.status === 'completed' && card.taskId && (
          <Button 
            variant='outline' 
            className='w-full' 
            onClick={() => router.push(`/task/${card.taskId}`)}
          >
            查看任务详情
          </Button>
        )}
      </CardContent>
    </Card>
  )

  if (loading) {
    return (
      <div className='container py-6 px-4 max-w-6xl mx-auto'>
        <div className='h-full flex items-center justify-center'>
          <div className='text-center'>
            <div className='animate-spin rounded-full h-8 w-8 border-b-2 border-primary mx-auto mb-2'></div>
            <p className='text-sm text-muted-foreground'>加载钱包数据中...</p>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className='container py-6 px-4 max-w-6xl mx-auto'>
      <div className='mb-6'>
        <h1 className='text-2xl font-bold'>资金转账管理</h1>
        <p className='text-muted-foreground'>创建和管理多个转账任务，支持点对点和点对多转账</p>
      </div>

      {/* Network Display - Read Only */}
      <div className='mb-6'>
        <Label htmlFor='network-display' className='text-sm font-medium'>
          当前网络环境 (Current Network)
        </Label>
        <div className='mt-1 px-3 py-2 border border-input bg-muted/50 rounded-md text-sm w-64'>
          {selectedNetwork === 'mainnet' ? 'Mainnet (主网)' : 'Devnet (开发网络)'}
          <span className='text-muted-foreground ml-2'>• 在交易加速设置中修改</span>
        </div>
      </div>

      {/* Action Bar */}
      <div className='mb-6 flex flex-wrap items-center justify-between gap-4'>
        <div className='flex items-center gap-3'>
          <Button onClick={addPointToPointCard} variant='outline'>
            <User className='h-4 w-4 mr-2' />
            添加点对点转账
          </Button>
          <Button onClick={addPointToManyCard} variant='outline'>
            <Users className='h-4 w-4 mr-2' />
            添加点对多转账
          </Button>
          <Button onClick={addManyToPointCard} variant='outline'>
            <ArrowRight className='h-4 w-4 mr-2' />
            添加多对点转账
          </Button>
        </div>

        {transferCards.length > 0 && (
          <div className='flex items-center gap-3'>
            <div className='flex items-center gap-2'>
              <Checkbox
                checked={selectedAll}
                onCheckedChange={toggleSelectAll}
                id='select-all'
              />
              <Label htmlFor='select-all' className='text-sm'>
                全选 ({selectedCards.length}/{transferCards.filter(c => c.status === 'draft' || c.status === 'failed').length})
              </Label>
            </div>
            <Button 
              onClick={batchExecute}
              disabled={selectedCards.length === 0 || batchExecuting}
              className='bg-green-600 hover:bg-green-700'
            >
              <PlayCircle className='h-4 w-4 mr-2' />
              {batchExecuting ? '批量执行中...' : `批量执行 (${selectedCards.length})`}
            </Button>
          </div>
        )}
      </div>

      {/* Transfer Cards */}
      {transferCards.length === 0 ? (
        <Card>
          <CardContent className='py-12 text-center'>
            <div className='mx-auto w-24 h-24 rounded-full bg-muted flex items-center justify-center mb-4'>
              <Send className='h-12 w-12 text-muted-foreground' />
            </div>
            <h3 className='text-lg font-semibold mb-2'>还没有转账卡片</h3>
            <p className='text-muted-foreground mb-4'>
              点击上方按钮创建您的第一个转账任务
            </p>
            <div className='flex items-center justify-center gap-3'>
              <Button onClick={addPointToPointCard} variant='outline'>
                <User className='h-4 w-4 mr-2' />
                点对点转账
              </Button>
              <Button onClick={addPointToManyCard} variant='outline'>
                <Users className='h-4 w-4 mr-2' />
                点对多转账
              </Button>
              <Button onClick={addManyToPointCard} variant='outline'>
                <ArrowRight className='h-4 w-4 mr-2' />
                多对点转账
              </Button>
            </div>
          </CardContent>
        </Card>
      ) : (
        <div className='grid grid-cols-1 xl:grid-cols-2 gap-6'>
          {transferCards.map(card => {
            if (card.type === 'point-to-point') {
              return renderPointToPointCard(card as PointToPointCard)
            } else if (card.type === 'point-to-many') {
              return renderPointToManyCard(card as PointToManyCard)
            } else {
              return renderManyToPointCard(card as ManyToPointCard)
            }
          })}
        </div>
      )}

      {/* Summary */}
      {transferCards.length > 0 && (
        <div className='mt-6'>
          <Card>
            <CardContent className='py-4'>
              <div className='grid grid-cols-2 md:grid-cols-4 gap-4 text-center'>
                <div>
                  <div className='text-2xl font-bold text-blue-600'>
                    {transferCards.filter(c => c.status === 'draft').length}
                  </div>
                  <div className='text-sm text-muted-foreground'>草稿</div>
                </div>
                <div>
                  <div className='text-2xl font-bold text-yellow-600'>
                    {transferCards.filter(c => c.status === 'executing').length}
                  </div>
                  <div className='text-sm text-muted-foreground'>执行中</div>
                </div>
                <div>
                  <div className='text-2xl font-bold text-green-600'>
                    {transferCards.filter(c => c.status === 'completed').length}
                  </div>
                  <div className='text-sm text-muted-foreground'>已完成</div>
                </div>
                <div>
                  <div className='text-2xl font-bold text-red-600'>
                    {transferCards.filter(c => c.status === 'failed').length}
                  </div>
                  <div className='text-sm text-muted-foreground'>失败</div>
                </div>
              </div>
            </CardContent>
          </Card>
        </div>
      )}
    </div>
  )
}
