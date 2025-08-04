import { Button } from '@/components/ui/button'
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
    DialogTrigger,
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { WalletGroup } from '@/hooks/use-wallet-data'
import { Plus } from 'lucide-react'
import * as React from 'react'
import { useState } from 'react'

interface CreateWalletDialogProps {
    walletGroups: WalletGroup[]
    onCreateWallet: (name: string, groupId: string, count: number) => Promise<void>
    onCreateWalletGroup: (name: string) => Promise<string | null>
}

export function CreateWalletDialog({
    walletGroups,
    onCreateWallet,
    onCreateWalletGroup
}: CreateWalletDialogProps) {
    const [open, setOpen] = useState(false)
    const [walletName, setWalletName] = useState('')
    const [walletCount, setWalletCount] = useState(1)
    const [selectedGroupId, setSelectedGroupId] = useState('')
    const [newGroupName, setNewGroupName] = useState('')
    const [showNewGroupInput, setShowNewGroupInput] = useState(false)
    const [creating, setCreating] = useState(false)

    // Reset form when dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        setOpen(open)
        if (!open) {
            // Reset form
            setWalletName('')
            setWalletCount(1)
            setSelectedGroupId('')
            setNewGroupName('')
            setShowNewGroupInput(false)
            setCreating(false)
        }
    }

    const handleGroupChange = (value: string) => {
        if (value === 'new') {
            setShowNewGroupInput(true)
            setSelectedGroupId('')
        } else {
            setShowNewGroupInput(false)
            setSelectedGroupId(value)
        }
    }

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setCreating(true)

        try {
            let groupId = selectedGroupId

            // If creating a new group
            if (showNewGroupInput && newGroupName) {
                const newGroupId = await onCreateWalletGroup(newGroupName)
                if (newGroupId) {
                    groupId = newGroupId
                } else {
                    throw new Error('Failed to create new wallet group')
                }
            }

            // Create wallets
            await onCreateWallet(walletName, groupId, walletCount)

            // Close dialog on success
            setOpen(false)
        } catch (error) {
            console.error('Error creating wallets:', error)
        } finally {
            setCreating(false)
        }
    }

    const isValid = () => {
        // Basic validation
        if ((showNewGroupInput && !newGroupName.trim()) || (!showNewGroupInput && !selectedGroupId)) return false
        if (walletCount < 1) return false
        return true
    }

    return (
        <Dialog open={open} onOpenChange={handleOpenChange}>
            <DialogTrigger asChild>
                <Button size='sm' className='flex items-center gap-1'>
                    <Plus className='h-4 w-4' />
                    创建钱包
                </Button>
            </DialogTrigger>
            <DialogContent className='sm:max-w-[425px]'>
                <form onSubmit={handleSubmit}>
                    <DialogHeader>
                        <DialogTitle>创建新钱包</DialogTitle>
                        <DialogDescription>
                            创建一个或多个新钱包，私钥将被安全加密保存。
                        </DialogDescription>
                    </DialogHeader>
                    <div className='grid gap-4 py-4'>
                        <div className='grid gap-2'>
                            <Label htmlFor='wallet-name'>钱包名称 (选填)</Label>
                            <Input
                                id='wallet-name'
                                placeholder='输入钱包名称以便识别'
                                value={walletName}
                                onChange={(e) => setWalletName(e.target.value)}
                            />
                            <p className='text-sm text-muted-foreground'>
                                如果创建多个钱包，名称将自动添加数字后缀。
                            </p>
                        </div>
                        <div className='grid gap-2'>
                            <Label htmlFor='wallet-count'>钱包数量</Label>
                            <Input
                                id='wallet-count'
                                type='number'
                                min={1}
                                max={100}
                                value={walletCount}
                                onChange={(e) => setWalletCount(parseInt(e.target.value) || 1)}
                            />
                        </div>
                        <div className='grid gap-2'>
                            <Label>钱包分组</Label>
                            <Select onValueChange={handleGroupChange}>
                                <SelectTrigger>
                                    <SelectValue placeholder='选择钱包分组' />
                                </SelectTrigger>
                                <SelectContent>
                                    {walletGroups.map((group) => (
                                        <SelectItem key={group.id} value={group.id}>
                                            {group.name}
                                        </SelectItem>
                                    ))}
                                    <SelectItem value='new'>+ 创建新分组</SelectItem>
                                </SelectContent>
                            </Select>
                        </div>
                        {showNewGroupInput && (
                            <div className='grid gap-2'>
                                <Label htmlFor='new-group'>新分组名称</Label>
                                <Input
                                    id='new-group'
                                    placeholder='输入新分组名称'
                                    value={newGroupName}
                                    onChange={(e) => setNewGroupName(e.target.value)}
                                    required
                                />
                            </div>
                        )}
                    </div>
                    <DialogFooter>
                        <Button
                            type='submit'
                            disabled={creating || !isValid()}
                        >
                            {creating ? '创建中...' : '创建钱包'}
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
} 