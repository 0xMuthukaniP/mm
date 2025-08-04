import { Button } from '@/components/ui/button'
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Plus } from 'lucide-react'
import * as React from 'react'
import { useState } from 'react'
import { toast } from 'sonner'

export interface CustomToken {
    name: string
    symbol: string
    address: string
}

interface AddCustomTokenDialogProps {
    open: boolean
    onOpenChange: (open: boolean) => void
    onAddToken: (token: CustomToken) => void
    existingTokens: CustomToken[]
}

export function AddCustomTokenDialog({
    open,
    onOpenChange,
    onAddToken,
    existingTokens
}: AddCustomTokenDialogProps) {
    const [tokenName, setTokenName] = useState('')
    const [tokenSymbol, setTokenSymbol] = useState('')
    const [tokenAddress, setTokenAddress] = useState('')
    const [adding, setAdding] = useState(false)

    // Reset form when dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        onOpenChange(open)
        if (!open) {
            // Reset form
            setTokenName('')
            setTokenSymbol('')
            setTokenAddress('')
            setAdding(false)
        }
    }

    const validateTokenAddress = (address: string): boolean => {
        // Basic Solana address validation (base58, 32-44 characters)
        const base58Regex = /^[1-9A-HJ-NP-Za-km-z]{32,44}$/
        return base58Regex.test(address)
    }

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()

        // Validation
        if (!tokenName.trim() || !tokenSymbol.trim() || !tokenAddress.trim()) {
            toast.error('请填写所有字段')
            return
        }

        if (!validateTokenAddress(tokenAddress.trim())) {
            toast.error('无效的代币地址格式')
            return
        }

        // Check if token already exists
        const addressExists = existingTokens.some(
            t => t.address.toLowerCase() === tokenAddress.trim().toLowerCase()
        )
        if (addressExists) {
            toast.error('该代币地址已存在')
            return
        }

        setAdding(true)

        try {
            const newToken: CustomToken = {
                name: tokenName.trim(),
                symbol: tokenSymbol.trim().toUpperCase(),
                address: tokenAddress.trim()
            }

            onAddToken(newToken)
            
            toast.success('自定义代币添加成功', {
                description: `${newToken.symbol} (${newToken.name})`
            })
            
            handleOpenChange(false)
        } catch (error) {
            toast.error('添加代币失败', {
                description: error instanceof Error ? error.message : '未知错误'
            })
        } finally {
            setAdding(false)
        }
    }

    return (
        <Dialog open={open} onOpenChange={handleOpenChange}>
            <DialogContent className="sm:max-w-[425px]">
                <form onSubmit={handleSubmit}>
                    <DialogHeader>
                        <DialogTitle className="flex items-center gap-2">
                            <Plus className="h-5 w-5" />
                            添加自定义代币
                        </DialogTitle>
                        <DialogDescription>
                            添加常用的代币以便快速查询余额
                        </DialogDescription>
                    </DialogHeader>
                    
                    <div className="grid gap-4 py-4">
                        <div className="grid gap-2">
                            <Label htmlFor="token-name">
                                代币名称
                            </Label>
                            <Input
                                id="token-name"
                                placeholder="例如: Solana"
                                value={tokenName}
                                onChange={(e) => setTokenName(e.target.value)}
                                disabled={adding}
                            />
                        </div>
                        
                        <div className="grid gap-2">
                            <Label htmlFor="token-symbol">
                                代币符号
                            </Label>
                            <Input
                                id="token-symbol"
                                placeholder="例如: SOL"
                                value={tokenSymbol}
                                onChange={(e) => setTokenSymbol(e.target.value)}
                                disabled={adding}
                            />
                        </div>
                        
                        <div className="grid gap-2">
                            <Label htmlFor="token-address">
                                代币地址
                            </Label>
                            <Input
                                id="token-address"
                                placeholder="Solana 代币合约地址"
                                value={tokenAddress}
                                onChange={(e) => setTokenAddress(e.target.value)}
                                disabled={adding}
                            />
                            <p className="text-xs text-muted-foreground">
                                请输入有效的 Solana 代币地址（32-44 个字符）
                            </p>
                        </div>
                    </div>
                    
                    <DialogFooter>
                        <Button
                            type="button"
                            variant="outline"
                            onClick={() => handleOpenChange(false)}
                            disabled={adding}
                        >
                            取消
                        </Button>
                        <Button type="submit" disabled={adding}>
                            {adding ? '添加中...' : '添加代币'}
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
}