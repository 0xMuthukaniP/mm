import { Button } from '@/components/ui/button'
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
    DialogTrigger
} from '@/components/ui/dialog'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { WalletGroup } from '@/hooks/use-wallet-data'
import { Import } from 'lucide-react'
import * as React from 'react'
import { useState } from 'react'

interface ImportWalletDialogProps {
    walletGroups: WalletGroup[]
    onImportWallet: (name: string, privateKey: string, groupId: string, tags?: string[]) => Promise<string | null>
    onCreateWalletGroup: (name: string) => Promise<string | null>
}

export function ImportWalletDialog({
    walletGroups,
    onImportWallet,
    onCreateWalletGroup
}: ImportWalletDialogProps) {
    const [open, setOpen] = useState(false)
    const [walletName, setWalletName] = useState('')
    const [privateKey, setPrivateKey] = useState('')
    const [selectedGroupId, setSelectedGroupId] = useState('')
    const [newGroupName, setNewGroupName] = useState('')
    const [showNewGroupInput, setShowNewGroupInput] = useState(false)
    const [importing, setImporting] = useState(false)

    // Reset form when dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        setOpen(open)
        if (!open) {
            // Reset form
            setWalletName('')
            setPrivateKey('')
            setSelectedGroupId('')
            setNewGroupName('')
            setShowNewGroupInput(false)
            setImporting(false)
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
        setImporting(true)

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

            // Import wallet
            await onImportWallet(walletName, privateKey, groupId)

            // Close dialog on success
            setOpen(false)
        } catch (error) {
            console.error('Error importing wallet:', error)
        } finally {
            setImporting(false)
        }
    }

    const isValid = () => {
        // Basic validation
        if (!privateKey.trim()) return false
        if ((showNewGroupInput && !newGroupName.trim()) || (!showNewGroupInput && !selectedGroupId)) return false
        return true
    }

    return (
        <Dialog open={open} onOpenChange={handleOpenChange}>
            <DialogTrigger asChild>
                <Button size='sm' className='flex items-center gap-1'>
                    <Import className='h-4 w-4' />
                    导入钱包
                </Button>
            </DialogTrigger>
            <DialogContent className='sm:max-w-[425px]'>
                <form onSubmit={handleSubmit}>
                    <DialogHeader>
                        <DialogTitle>导入钱包</DialogTitle>
                        <DialogDescription>
                            从私钥导入已有钱包，私钥将被安全加密保存。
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
                        </div>
                        <div className='grid gap-2'>
                            <Label htmlFor='private-key'>私钥</Label>
                            <Input
                                id='private-key'
                                type='password'
                                placeholder='输入钱包私钥'
                                value={privateKey}
                                onChange={(e) => setPrivateKey(e.target.value)}
                                required
                            />
                            <p className='text-sm text-muted-foreground'>
                                私钥将被安全加密存储，不会以明文形式保存。
                            </p>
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
                            disabled={importing || !isValid()}
                        >
                            {importing ? '导入中...' : '导入钱包'}
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
} 