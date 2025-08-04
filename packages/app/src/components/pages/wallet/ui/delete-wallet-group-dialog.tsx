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
import { Label } from '@/components/ui/label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { WalletGroup } from '@/hooks/use-wallet-data'
import { useState } from 'react'

interface DeleteWalletGroupDialogProps {
    open: boolean
    onOpenChange: (open: boolean) => void
    group: WalletGroup
    targetGroups: WalletGroup[]
    walletCount: number
    onDelete: (targetGroupId: string) => Promise<boolean>
}

export function DeleteWalletGroupDialog({
    open,
    onOpenChange,
    group,
    targetGroups,
    walletCount,
    onDelete
}: DeleteWalletGroupDialogProps) {
    const [targetGroupId, setTargetGroupId] = useState<string>('')
    const [isDeleting, setIsDeleting] = useState(false)
    const [error, setError] = useState<string | null>(null)

    // Reset state when the dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        if (!open) {
            setTargetGroupId('')
            setError(null)
        }
        onOpenChange(open)
    }

    const handleDelete = async (e: React.MouseEvent) => {
        e.preventDefault()

        if (!targetGroupId && walletCount > 0) {
            setError('请选择一个目标分组')
            return
        }

        setError(null)
        setIsDeleting(true)

        try {
            const success = await onDelete(targetGroupId)
            if (success) {
                handleOpenChange(false)
            } else {
                setError('删除失败，请重试')
            }
        } catch (err: any) {
            setError(err.message || '删除失败，请重试')
        } finally {
            setIsDeleting(false)
        }
    }

    return (
        <AlertDialog open={open} onOpenChange={handleOpenChange}>
            <AlertDialogContent>
                <AlertDialogHeader>
                    <AlertDialogTitle>确认删除分组</AlertDialogTitle>
                    <AlertDialogDescription>
                        您确定要删除分组 <span className="font-medium">{group.name}</span> 吗？此操作不可撤销。
                        {walletCount > 0 && (
                            <div className="mt-2">
                                该分组包含 <span className="font-medium">{walletCount}</span> 个钱包，
                                删除分组后，这些钱包将被移动到所选的目标分组。
                            </div>
                        )}
                    </AlertDialogDescription>
                </AlertDialogHeader>

                {walletCount > 0 && (
                    <div className="py-4">
                        <div className="space-y-2">
                            <Label htmlFor="target-group">选择目标分组</Label>
                            <Select
                                value={targetGroupId}
                                onValueChange={setTargetGroupId}
                            >
                                <SelectTrigger id="target-group">
                                    <SelectValue placeholder="选择目标分组" />
                                </SelectTrigger>
                                <SelectContent>
                                    {targetGroups.map((g) => (
                                        <SelectItem key={g.id} value={g.id}>
                                            {g.name}
                                        </SelectItem>
                                    ))}
                                </SelectContent>
                            </Select>
                            {error && (
                                <p className="text-sm text-destructive mt-1">{error}</p>
                            )}
                        </div>
                    </div>
                )}

                <AlertDialogFooter>
                    <AlertDialogCancel disabled={isDeleting}>取消</AlertDialogCancel>
                    <AlertDialogAction
                        onClick={handleDelete}
                        disabled={isDeleting || (walletCount > 0 && !targetGroupId)}
                        className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
                    >
                        {isDeleting ? '删除中...' : '确认删除'}
                    </AlertDialogAction>
                </AlertDialogFooter>
            </AlertDialogContent>
        </AlertDialog>
    )
} 