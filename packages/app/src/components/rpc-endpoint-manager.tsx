'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { createRpcEndpointService, type RpcEndpoint, type NetworkType } from '@stardust-labs/shared'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { RadioGroup, RadioGroupItem } from '@/components/ui/radio-group'
import { Badge } from '@/components/ui/badge'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '@/components/ui/alert-dialog'
import { Plus, Trash2, RefreshCw, CheckCircle, AlertCircle, WifiOff, Edit } from 'lucide-react'
import { toast } from 'sonner'
import { useNetworkStore } from '@/lib/stores/network-store'

interface RpcEndpointManagerProps {
  userId: string
  network: NetworkType
  onActiveEndpointChange?: (endpoint: RpcEndpoint | null) => void
}

export function RpcEndpointManager({ userId, network, onActiveEndpointChange }: RpcEndpointManagerProps) {
  const [endpoints, setEndpoints] = useState<RpcEndpoint[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [testingEndpoints, setTestingEndpoints] = useState<Set<string>>(new Set())
  const [isAddDialogOpen, setIsAddDialogOpen] = useState(false)
  const [deleteEndpointId, setDeleteEndpointId] = useState<string | null>(null)
  const [editingEndpoint, setEditingEndpoint] = useState<RpcEndpoint | null>(null)

  // Form state for add/edit dialog
  const [formData, setFormData] = useState({
    name: '',
    url: '',
    setAsActive: false
  })

  const supabase = createClient()
  const rpcService = createRpcEndpointService(supabase as any)

  // Load endpoints when network changes
  useEffect(() => {
    loadEndpoints()
  }, [network, userId])

  const loadEndpoints = async () => {
    try {
      setIsLoading(true)
      const data = await rpcService.getUserRpcEndpointsByNetwork(userId, network)
      setEndpoints(data)
      
      // Notify parent of active endpoint
      const activeEndpoint = data.find(ep => ep.is_active)
      onActiveEndpointChange?.(activeEndpoint || null)
    } catch (error) {
      console.error('Failed to load RPC endpoints:', error)
      toast.error('加载RPC节点失败')
    } finally {
      setIsLoading(false)
    }
  }

  const handleAddEndpoint = async () => {
    if (!formData.name || !formData.url) {
      toast.error('请填写所有必填字段')
      return
    }

    try {
      const newEndpoint = await rpcService.addRpcEndpoint(userId, {
        network_type: network,
        name: formData.name,
        url: formData.url,
        is_active: formData.setAsActive
      })

      if (newEndpoint) {
        toast.success('RPC节点添加成功')
        setIsAddDialogOpen(false)
        setFormData({ name: '', url: '', setAsActive: false })
        await loadEndpoints()
      } else {
        toast.error('添加RPC节点失败')
      }
    } catch (error) {
      console.error('Failed to add RPC endpoint:', error)
      toast.error('添加RPC节点失败')
    }
  }

  const handleEditEndpoint = async () => {
    if (!editingEndpoint || !formData.name || !formData.url) {
      toast.error('请填写所有必填字段')
      return
    }

    try {
      const success = await rpcService.updateRpcEndpoint(editingEndpoint.id, {
        name: formData.name,
        url: formData.url,
        is_active: formData.setAsActive
      })

      if (success) {
        toast.success('RPC节点更新成功')
        setEditingEndpoint(null)
        setFormData({ name: '', url: '', setAsActive: false })
        await loadEndpoints()
      } else {
        toast.error('更新RPC节点失败')
      }
    } catch (error) {
      console.error('Failed to update RPC endpoint:', error)
      toast.error('更新RPC节点失败')
    }
  }

  const handleDeleteEndpoint = async (id: string) => {
    try {
      const success = await rpcService.deleteRpcEndpoint(id)
      if (success) {
        toast.success('RPC节点删除成功')
        await loadEndpoints()
      } else {
        toast.error('删除RPC节点失败')
      }
    } catch (error) {
      console.error('Failed to delete RPC endpoint:', error)
      toast.error('删除RPC节点失败')
    }
    setDeleteEndpointId(null)
  }

  const handleSetActive = async (endpointId: string) => {
    try {
      const success = await rpcService.setActiveRpcEndpoint(userId, network, endpointId)
      if (success) {
        toast.success('已切换激活的RPC节点')
        await loadEndpoints()
      } else {
        toast.error('切换RPC节点失败')
      }
    } catch (error) {
      console.error('Failed to set active RPC endpoint:', error)
      toast.error('切换RPC节点失败')
    }
  }

  const handleTestConnection = async (endpoint: RpcEndpoint) => {
    setTestingEndpoints(prev => new Set(prev).add(endpoint.id))

    try {
      const result = await rpcService.testRpcConnection(endpoint.url)
      
      // Update health status
      await rpcService.updateHealthStatus(endpoint.id, result)

      if (result.success) {
        toast.success(`连接测试成功 (${result.latency}ms)`)
      } else {
        toast.error(`连接测试失败: ${result.error}`)
      }

      // Reload to show updated health status
      await loadEndpoints()
    } catch (error) {
      console.error('Failed to test connection:', error)
      toast.error('连接测试失败')
    } finally {
      setTestingEndpoints(prev => {
        const newSet = new Set(prev)
        newSet.delete(endpoint.id)
        return newSet
      })
    }
  }

  const getHealthIcon = (endpoint: RpcEndpoint) => {
    const isTesting = testingEndpoints.has(endpoint.id)

    if (isTesting) {
      return <RefreshCw className="h-4 w-4 animate-spin text-blue-500" />
    }

    switch (endpoint.health_status) {
      case 'healthy':
        return <CheckCircle className="h-4 w-4 text-green-500" />
      case 'unhealthy':
        return <AlertCircle className="h-4 w-4 text-red-500" />
      default:
        return <WifiOff className="h-4 w-4 text-gray-400" />
    }
  }

  const getNetworkDisplayName = (network: NetworkType) => {
    switch (network) {
      case 'mainnet':
        return 'Mainnet'
      case 'devnet':
        return 'Devnet'
      case 'custom':
        return '自定义网络'
      default:
        return network
    }
  }

  if (isLoading) {
    return (
      <Card>
        <CardContent className="flex items-center justify-center h-32">
          <RefreshCw className="h-6 w-6 animate-spin" />
        </CardContent>
      </Card>
    )
  }

  return (
    <Card>
      <CardHeader>
        <div className="flex items-center justify-between">
          <div>
            <CardTitle className="text-lg">RPC节点配置</CardTitle>
            <CardDescription>
              管理 {getNetworkDisplayName(network)} 网络的RPC节点
            </CardDescription>
          </div>
          <Dialog open={isAddDialogOpen} onOpenChange={setIsAddDialogOpen}>
            <DialogTrigger asChild>
              <Button size="sm" onClick={() => {
                setFormData({ name: '', url: '', setAsActive: false })
                setEditingEndpoint(null)
              }}>
                <Plus className="h-4 w-4 mr-1" />
                添加RPC节点
              </Button>
            </DialogTrigger>
            <DialogContent>
              <DialogHeader>
                <DialogTitle>添加新的RPC节点</DialogTitle>
                <DialogDescription>
                  为 {getNetworkDisplayName(network)} 网络添加新的RPC节点
                </DialogDescription>
              </DialogHeader>
              <div className="space-y-4 py-4">
                <div className="space-y-2">
                  <Label htmlFor="name">节点名称</Label>
                  <Input
                    id="name"
                    placeholder="例如: Helius, Alchemy"
                    value={formData.name}
                    onChange={(e) => setFormData(prev => ({ ...prev, name: e.target.value }))}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="url">RPC URL</Label>
                  <Input
                    id="url"
                    placeholder={
                      network === 'mainnet'
                        ? 'https://api.mainnet-beta.solana.com'
                        : 'https://api.devnet.solana.com'
                    }
                    value={formData.url}
                    onChange={(e) => setFormData(prev => ({ ...prev, url: e.target.value }))}
                  />
                </div>
                <div className="flex items-center space-x-2">
                  <input
                    type="checkbox"
                    id="setAsActive"
                    checked={formData.setAsActive}
                    onChange={(e) => setFormData(prev => ({ ...prev, setAsActive: e.target.checked }))}
                    className="rounded border-gray-300"
                  />
                  <Label htmlFor="setAsActive">设为激活节点</Label>
                </div>
              </div>
              <DialogFooter>
                <Button variant="outline" onClick={() => setIsAddDialogOpen(false)}>
                  取消
                </Button>
                <Button onClick={handleAddEndpoint}>
                  添加
                </Button>
              </DialogFooter>
            </DialogContent>
          </Dialog>
        </div>
      </CardHeader>
      <CardContent>
        {endpoints.length === 0 ? (
          <div className="text-center py-8 text-muted-foreground">
            <WifiOff className="h-12 w-12 mx-auto mb-3 opacity-50" />
            <p>尚未配置RPC节点</p>
            <p className="text-sm mt-1">点击上方"添加RPC节点"按钮开始配置</p>
          </div>
        ) : (
          <RadioGroup
            value={endpoints.find(ep => ep.is_active)?.id || ''}
            onValueChange={handleSetActive}
            className="space-y-2"
          >
            {endpoints.map((endpoint) => (
              <div
                key={endpoint.id}
                className="flex items-center justify-between p-3 rounded-lg border hover:bg-accent/50 transition-colors"
              >
                <div className="flex items-center gap-3 flex-1">
                  <RadioGroupItem value={endpoint.id} />
                  <div className="flex-1">
                    <div className="flex items-center gap-2">
                      <span className="font-medium">{endpoint.name}</span>
                      {endpoint.is_active && (
                        <Badge variant="secondary" className="text-xs">激活</Badge>
                      )}
                      {getHealthIcon(endpoint)}
                    </div>
                    <div className="text-sm text-muted-foreground break-all">
                      {endpoint.url}
                    </div>
                    {endpoint.average_latency && (
                      <div className="text-xs text-muted-foreground mt-1">
                        延迟: {endpoint.average_latency}ms
                      </div>
                    )}
                  </div>
                </div>
                <div className="flex items-center gap-1 ml-2">
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => handleTestConnection(endpoint)}
                    disabled={testingEndpoints.has(endpoint.id)}
                  >
                    {testingEndpoints.has(endpoint.id) ? '测试中...' : '测试'}
                  </Button>
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => {
                      setEditingEndpoint(endpoint)
                      setFormData({
                        name: endpoint.name,
                        url: endpoint.url,
                        setAsActive: endpoint.is_active
                      })
                    }}
                  >
                    <Edit className="h-4 w-4" />
                  </Button>
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => setDeleteEndpointId(endpoint.id)}
                    disabled={endpoint.is_active && endpoints.length === 1}
                  >
                    <Trash2 className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            ))}
          </RadioGroup>
        )}
      </CardContent>

      {/* Edit Dialog */}
      <Dialog open={!!editingEndpoint} onOpenChange={(open) => !open && setEditingEndpoint(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>编辑RPC节点</DialogTitle>
            <DialogDescription>
              修改 {getNetworkDisplayName(network)} 网络的RPC节点配置
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-4 py-4">
            <div className="space-y-2">
              <Label htmlFor="edit-name">节点名称</Label>
              <Input
                id="edit-name"
                value={formData.name}
                onChange={(e) => setFormData(prev => ({ ...prev, name: e.target.value }))}
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="edit-url">RPC URL</Label>
              <Input
                id="edit-url"
                value={formData.url}
                onChange={(e) => setFormData(prev => ({ ...prev, url: e.target.value }))}
              />
            </div>
            <div className="flex items-center space-x-2">
              <input
                type="checkbox"
                id="edit-setAsActive"
                checked={formData.setAsActive}
                onChange={(e) => setFormData(prev => ({ ...prev, setAsActive: e.target.checked }))}
                className="rounded border-gray-300"
              />
              <Label htmlFor="edit-setAsActive">设为激活节点</Label>
            </div>
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setEditingEndpoint(null)}>
              取消
            </Button>
            <Button onClick={handleEditEndpoint}>
              保存
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Delete Confirmation Dialog */}
      <AlertDialog open={!!deleteEndpointId} onOpenChange={(open) => !open && setDeleteEndpointId(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>确认删除</AlertDialogTitle>
            <AlertDialogDescription>
              确定要删除这个RPC节点吗？此操作无法撤销。
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>取消</AlertDialogCancel>
            <AlertDialogAction onClick={() => deleteEndpointId && handleDeleteEndpoint(deleteEndpointId)}>
              删除
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </Card>
  )
}