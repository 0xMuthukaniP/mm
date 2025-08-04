'use client'

import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Textarea } from '@/components/ui/textarea'
import { useSupabase } from '@/providers/supabase-provider'
import { AlertTriangle, Check, Coins, Copy, RefreshCw, Trash2, Upload } from 'lucide-react'
import Image from 'next/image'
import { useCallback, useEffect, useState } from 'react'
import { toast } from 'sonner'

export interface TokenInitData {
  id?: string
  name: string
  symbol: string
  description: string
  image_base64?: string
  twitter?: string
  telegram?: string
  website?: string
  mint_public_key?: string
  metadata_uri?: string
  status?: 'initialized' | 'deployed' | 'archived'
  created_time?: number
}

interface TokenInitCardProps {
  onTokenCreated?: (token: TokenInitData) => void
  onTokenSelected?: (token: TokenInitData) => void
  selectedTokenId?: string
}

export function TokenInitCard({ onTokenCreated, onTokenSelected, selectedTokenId }: TokenInitCardProps) {
  // Form state
  const [tokenName, setTokenName] = useState('')
  const [tokenSymbol, setTokenSymbol] = useState('')
  const [tokenDescription, setTokenDescription] = useState('')
  const [tokenLogo, setTokenLogo] = useState<File | null>(null)
  const [twitter, setTwitter] = useState('')
  const [telegram, setTelegram] = useState('')
  const [website, setWebsite] = useState('')
  
  // UI state
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [isUploading, setIsUploading] = useState(false)
  const [showAdvanced, setShowAdvanced] = useState(false)
  const [previewImage, setPreviewImage] = useState<string>('')
  
  // Tokens list state
  const [savedTokens, setSavedTokens] = useState<TokenInitData[]>([])
  const [isLoadingTokens, setIsLoadingTokens] = useState(true)
  const [selectedToken, setSelectedToken] = useState<TokenInitData | null>(null)

  const { supabase } = useSupabase()

  // Load saved tokens
  const loadTokens = useCallback(async () => {
    setIsLoadingTokens(true)
    try {
      const response = await fetch('/api/tokens', {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
      })

      if (!response.ok) {
        throw new Error('Failed to load tokens')
      }

      const result = await response.json()
      if (result.success) {
        setSavedTokens(result.data || [])
      }
    } catch (error) {
      console.error('Error loading tokens:', error)
      toast.error('加载Token失败', {
        description: '无法加载已保存的Token，请刷新页面重试'
      })
    } finally {
      setIsLoadingTokens(false)
    }
  }, [])

  // Load tokens on mount and set up real-time subscription
  useEffect(() => {
    loadTokens()

    // Set up real-time subscription to tokens table
    const subscription = supabase
      .channel('tokens-changes')
      .on('postgres_changes', 
        { 
          event: '*', 
          schema: 'public', 
          table: 'tokens' 
        }, 
        (payload) => {
          console.log('Tokens table changed:', payload)
          
          // Show notification for token deletion (successful deployment)
          if (payload.eventType === 'DELETE' && payload.old) {
            const deletedToken = payload.old as TokenInitData
            toast.success('Token 部署成功', {
              description: `Token "${deletedToken.name}" (${deletedToken.symbol}) 已成功部署并从列表中移除`
            })
          }
          
          // Reload tokens when any change occurs (insert, update, delete)
          loadTokens()
        }
      )
      .subscribe()

    // Cleanup subscription on unmount
    return () => {
      subscription.unsubscribe()
    }
  }, [loadTokens, supabase])

  // Set selected token based on prop
  useEffect(() => {
    if (selectedTokenId && savedTokens.length > 0) {
      const token = savedTokens.find(t => t.id === selectedTokenId)
      if (token) {
        setSelectedToken(token)
        onTokenSelected?.(token)
      }
    }
  }, [selectedTokenId, savedTokens, onTokenSelected])

  // File to base64 conversion
  const fileToBase64 = (file: File): Promise<string> => {
    return new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.readAsDataURL(file)
      reader.onload = () => resolve(reader.result as string)
      reader.onerror = error => reject(error)
    })
  }

  // Handle file selection
  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      const file = e.target.files[0]
      
      // Validate file type
      if (!file.type.startsWith('image/')) {
        toast.error('文件格式错误', {
          description: '请选择图片文件 (PNG, JPG, GIF等)'
        })
        return
      }

      // Validate file size (max 5MB)
      if (file.size > 5 * 1024 * 1024) {
        toast.error('文件过大', {
          description: '图片文件大小不能超过5MB'
        })
        return
      }

      setTokenLogo(file)
      
      // Create preview
      const reader = new FileReader()
      reader.onload = (e) => {
        setPreviewImage(e.target?.result as string)
      }
      reader.readAsDataURL(file)
    }
  }

  // Reset form
  const resetForm = () => {
    setTokenName('')
    setTokenSymbol('')
    setTokenDescription('')
    setTokenLogo(null)
    setTwitter('')
    setTelegram('')
    setWebsite('')
    setPreviewImage('')
    setSelectedToken(null)
    
    // Clear file input
    const fileInput = document.getElementById('token-logo') as HTMLInputElement
    if (fileInput) {
      fileInput.value = ''
    }
  }

  // Auto-fill test data
  const fillTestData = async () => {
    setTokenName('Market Maker Test Token')
    setTokenSymbol('MMT')
    setTokenDescription('A test token created by the Market Maker Bot platform for testing purposes.')
    setTwitter('https://twitter.com/marketmaker')
    setTelegram('https://t.me/marketmaker')
    setWebsite('https://marketmaker.bot')

    // Load a test image
    try {
      const response = await fetch('/images/token.png')
      if (response.ok) {
        const blob = await response.blob()
        const file = new File([blob], 'token.png', { type: 'image/png' })
        setTokenLogo(file)
        setPreviewImage(URL.createObjectURL(blob))
      }
    } catch (error) {
      console.error('Failed to load test image:', error)
    }

    toast.success('已填充测试数据')
  }

  // Handle token creation
  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setIsSubmitting(true)

    try {
      // Validate required fields
      if (!tokenName || !tokenSymbol) {
        throw new Error('请填写Token名称和符号')
      }

      // Convert image to base64 if provided
      let imageBase64 = ''
      if (tokenLogo) {
        imageBase64 = await fileToBase64(tokenLogo)
      }

      // Create token
      const response = await fetch('/api/tokens', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          action: 'create',
          name: tokenName,
          symbol: tokenSymbol,
          description: tokenDescription,
          image_base64: imageBase64,
          twitter,
          telegram,
          website
        })
      })

      if (!response.ok) {
        const errorData = await response.json()
        throw new Error(errorData.error || 'Token创建失败')
      }

      const result = await response.json()
      if (result.success) {
        toast.success('Token初始化成功', {
          description: `Token "${tokenName}" 已成功创建并生成合约地址`
        })

        // Reload tokens list
        await loadTokens()
        
        // Reset form
        resetForm()
        
        // Notify parent component
        onTokenCreated?.(result.data)
      }
    } catch (error: any) {
      console.error('Error creating token:', error)
      toast.error('Token创建失败', {
        description: error.message || '创建Token时出错，请稍后重试'
      })
    } finally {
      setIsSubmitting(false)
    }
  }

  // Handle token selection
  const handleTokenSelect = (token: TokenInitData) => {
    setSelectedToken(token)
    onTokenSelected?.(token)
    toast.success('Token已选择', {
      description: `已选择 ${token.name} (${token.symbol})`
    })
  }

  // Handle token deletion
  const handleDeleteToken = async (tokenId: string, tokenName: string) => {
    if (!confirm(`确定要删除Token "${tokenName}" 吗？此操作不可恢复。`)) {
      return
    }

    try {
      const response = await fetch('/api/tokens', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          action: 'delete',
          id: tokenId
        })
      })

      if (!response.ok) {
        const errorData = await response.json()
        throw new Error(errorData.error || 'Token删除失败')
      }

      toast.success('Token已删除')
      await loadTokens()
      
      // Clear selection if deleted token was selected
      if (selectedToken?.id === tokenId) {
        setSelectedToken(null)
      }
    } catch (error: any) {
      console.error('Error deleting token:', error)
      toast.error('删除失败', {
        description: error.message || '删除Token时出错'
      })
    }
  }

  // Copy mint address to clipboard
  const copyMintAddress = (address: string) => {
    navigator.clipboard.writeText(address).then(() => {
      toast.success('合约地址已复制')
    }).catch(() => {
      toast.error('复制失败')
    })
  }

  return (
    <div className="space-y-6">
      {/* Token Creation Form */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Coins className="h-5 w-5" />
            Token 初始化
          </CardTitle>
          <CardDescription>
            创建Token元数据并生成合约地址，为后续发布做准备
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit} className="space-y-4">
            {/* Basic Information */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="token-name">Token名称 *</Label>
                <Input
                  id="token-name"
                  value={tokenName}
                  onChange={(e) => setTokenName(e.target.value)}
                  placeholder="例如: Market Maker Token"
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="token-symbol">Token符号 *</Label>
                <Input
                  id="token-symbol"
                  value={tokenSymbol}
                  onChange={(e) => setTokenSymbol(e.target.value.toUpperCase())}
                  placeholder="例如: MMT"
                  maxLength={10}
                  required
                />
              </div>
            </div>

            <div className="space-y-2">
              <Label htmlFor="token-description">Token描述</Label>
              <Textarea
                id="token-description"
                value={tokenDescription}
                onChange={(e) => setTokenDescription(e.target.value)}
                placeholder="描述您的Token用途和特点..."
                rows={3}
              />
            </div>

            {/* Logo Upload */}
            <div className="space-y-2">
              <Label htmlFor="token-logo">Token图标</Label>
              <div className="flex items-center gap-4">
                <Input
                  id="token-logo"
                  type="file"
                  accept="image/*"
                  onChange={handleFileChange}
                  className="flex-1"
                />
                {previewImage && (
                  <div className="relative h-12 w-12 rounded-lg overflow-hidden bg-muted">
                    <Image
                      src={previewImage}
                      alt="Token preview"
                      fill
                      className="object-cover"
                    />
                  </div>
                )}
              </div>
            </div>

            {/* Advanced Options */}
            <div className="space-y-4">
              <Button
                type="button"
                variant="ghost"
                onClick={() => setShowAdvanced(!showAdvanced)}
                className="h-auto p-0 font-normal"
              >
                {showAdvanced ? '隐藏' : '显示'}高级选项
              </Button>

              {showAdvanced && (
                <div className="space-y-4 pl-4 border-l-2 border-muted">
                  <div className="space-y-2">
                    <Label htmlFor="twitter">Twitter链接</Label>
                    <Input
                      id="twitter"
                      value={twitter}
                      onChange={(e) => setTwitter(e.target.value)}
                      placeholder="https://twitter.com/yourtoken"
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="telegram">Telegram链接</Label>
                    <Input
                      id="telegram"
                      value={telegram}
                      onChange={(e) => setTelegram(e.target.value)}
                      placeholder="https://t.me/yourtoken"
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="website">网站链接</Label>
                    <Input
                      id="website"
                      value={website}
                      onChange={(e) => setWebsite(e.target.value)}
                      placeholder="https://yourtoken.com"
                    />
                  </div>
                </div>
              )}
            </div>

            {/* Form Actions */}
            <div className="flex gap-2 pt-4">
              <Button
                type="submit"
                disabled={isSubmitting || !tokenName || !tokenSymbol}
                className="flex-1"
              >
                {isSubmitting ? (
                  <>
                    <RefreshCw className="mr-2 h-4 w-4 animate-spin" />
                    创建中...
                  </>
                ) : (
                  <>
                    <Upload className="mr-2 h-4 w-4" />
                    创建Token
                  </>
                )}
              </Button>
              <Button type="button" variant="outline" onClick={resetForm}>
                重置
              </Button>
              <Button type="button" variant="outline" onClick={fillTestData}>
                测试数据
              </Button>
            </div>
          </form>
        </CardContent>
      </Card>

      {/* Saved Tokens List */}
      <Card>
        <CardHeader>
          <div className="flex items-center justify-between">
            <div>
              <CardTitle>已创建的Token</CardTitle>
              <CardDescription>
                选择一个已初始化的Token用于发布任务
              </CardDescription>
            </div>
            <Button variant="outline" size="sm" onClick={loadTokens} disabled={isLoadingTokens}>
              <RefreshCw className={`h-4 w-4 mr-2 ${isLoadingTokens ? 'animate-spin' : ''}`} />
              刷新
            </Button>
          </div>
        </CardHeader>
        <CardContent>
          {isLoadingTokens ? (
            <div className="text-center py-8 text-muted-foreground">
              <RefreshCw className="h-6 w-6 animate-spin mx-auto mb-2" />
              加载中...
            </div>
          ) : savedTokens.length === 0 ? (
            <div className="text-center py-8 text-muted-foreground">
              <Coins className="h-8 w-8 mx-auto mb-2 opacity-50" />
              暂无已创建的Token
              <p className="text-sm mt-1">创建第一个Token来开始使用</p>
            </div>
          ) : (
            <div className="space-y-3">
              {savedTokens.map((token) => (
                <div
                  key={token.id}
                  className={`p-4 rounded-lg border transition-colors cursor-pointer ${
                    selectedToken?.id === token.id
                      ? 'border-primary bg-primary/5'
                      : 'border-border hover:bg-muted/50'
                  }`}
                  onClick={() => handleTokenSelect(token)}
                >
                  <div className="flex items-center justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-2">
                        <h4 className="font-medium">{token.name}</h4>
                        <span className="text-sm text-muted-foreground">({token.symbol})</span>
                        {selectedToken?.id === token.id && (
                          <Check className="h-4 w-4 text-primary" />
                        )}
                      </div>
                      {token.description && (
                        <p className="text-sm text-muted-foreground mt-1 line-clamp-2">
                          {token.description}
                        </p>
                      )}
                      {token.mint_public_key && (
                        <div className="flex items-center gap-2 mt-2">
                          <span className="text-xs text-muted-foreground">合约地址:</span>
                          <code className="text-xs bg-muted px-1 py-0.5 rounded font-mono">
                            {token.mint_public_key.slice(0, 8)}...{token.mint_public_key.slice(-8)}
                          </code>
                          <Button
                            size="sm"
                            variant="ghost"
                            onClick={(e) => {
                              e.stopPropagation()
                              copyMintAddress(token.mint_public_key!)
                            }}
                            className="h-6 w-6 p-0"
                          >
                            <Copy className="h-3 w-3" />
                          </Button>
                        </div>
                      )}
                    </div>
                    <div className="flex items-center gap-2">
                      <Button
                        size="sm"
                        variant="ghost"
                        onClick={(e) => {
                          e.stopPropagation()
                          handleDeleteToken(token.id!, token.name)
                        }}
                        className="h-8 w-8 p-0 text-destructive hover:text-destructive"
                      >
                        <Trash2 className="h-4 w-4" />
                      </Button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </CardContent>
      </Card>

      {/* Selected Token Info */}
      {selectedToken && (
        <Alert>
          <Check className="h-4 w-4" />
          <AlertDescription>
            已选择Token: <strong>{selectedToken.name} ({selectedToken.symbol})</strong>
            {selectedToken.mint_public_key && (
              <span className="block mt-1 text-sm">
                合约地址: <code className="bg-muted px-1 py-0.5 rounded">{selectedToken.mint_public_key}</code>
              </span>
            )}
          </AlertDescription>
        </Alert>
      )}
    </div>
  )
}