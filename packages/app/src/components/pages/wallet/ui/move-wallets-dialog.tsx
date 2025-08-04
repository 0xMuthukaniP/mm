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

interface MoveWalletsDialogProps {
    open: boolean
    onOpenChange: (open: boolean) => void
    sourceGroup: WalletGroup
    targetGroups: WalletGroup[]
    walletCount: number
    onMove: (targetGroupId: string) => Promise<boolean>
}

export function MoveWalletsDialog({
    open,
    onOpenChange,
    sourceGroup,
    targetGroups,
    walletCount,
    onMove
}: MoveWalletsDialogProps) {
    const [targetGroupId, setTargetGroupId] = useState<string>('')
    const [isMoving, setIsMoving] = useState(false)
    const [error, setError] = useState<string | null>(null)

    // Reset state when the dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        if (!open) {
            setTargetGroupId('')
            setError(null)
        }
        onOpenChange(open)
    }

    const handleMove = async (e: React.MouseEvent) => {
        e.preventDefault()

        if (!targetGroupId) {
            setError('请选择一个目标分组')
            return
        }

        setError(null)
        setIsMoving(true)

        try {
            const success = await onMove(targetGroupId)
            if (success) {
                handleOpenChange(false)
            } else {
                setError('移动失败，请重试')
            }
        } catch (err: any) {
            setError(err.message || '移动失败，请重试')
        } finally {
            setIsMoving(false)
        }
    }

    return (
        <AlertDialog open={open} onOpenChange={handleOpenChange}>
            <AlertDialogContent>
                <AlertDialogHeader>
                    <AlertDialogTitle>移动钱包</AlertDialogTitle>
                    <AlertDialogDescription>
                        将分组 <span className="font-medium">{sourceGroup.name}</span> 中的所有
                        <span className="font-medium"> {walletCount} </span>个钱包移动到另一个分组。
                    </AlertDialogDescription>
                </AlertDialogHeader>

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

                <AlertDialogFooter>
                    <AlertDialogCancel disabled={isMoving}>取消</AlertDialogCancel>
                    <AlertDialogAction
                        onClick={handleMove}
                        disabled={isMoving || !targetGroupId}
                    >
                        {isMoving ? '移动中...' : '确认移动'}
                    </AlertDialogAction>
                </AlertDialogFooter>
            </AlertDialogContent>
        </AlertDialog>
    )
} 