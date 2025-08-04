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
import { Button } from '@/components/ui/button'
import { Trash2 } from 'lucide-react'
import { useState } from 'react'

interface DeleteWalletDialogProps {
    walletName?: string
    walletAddress: string
    onConfirm: () => Promise<void>
}

export function DeleteWalletDialog({
    walletName,
    walletAddress,
    onConfirm
}: DeleteWalletDialogProps) {
    const [open, setOpen] = useState(false)
    const [isDeleting, setIsDeleting] = useState(false)

    const displayName = walletName || walletAddress.substring(0, 8) + '...' + walletAddress.substring(walletAddress.length - 4)

    const handleDelete = async () => {
        setIsDeleting(true)
        try {
            await onConfirm()
            setOpen(false)
        } catch (error) {
            console.error('Error deleting wallet:', error)
        } finally {
            setIsDeleting(false)
        }
    }

    return (
        <AlertDialog open={open} onOpenChange={setOpen}>
            <Button
                size="icon"
                variant="ghost"
                className="h-7 w-7 text-destructive"
                title="删除钱包"
                onClick={() => setOpen(true)}
            >
                <Trash2 className="h-4 w-4" />
            </Button>
            <AlertDialogContent>
                <AlertDialogHeader>
                    <AlertDialogTitle>确认删除钱包</AlertDialogTitle>
                    <AlertDialogDescription>
                        您正在删除钱包 <span className="font-medium">{displayName}</span>。此操作不可恢复，钱包及相关加密密钥将被永久删除。
                    </AlertDialogDescription>
                </AlertDialogHeader>
                <AlertDialogFooter>
                    <AlertDialogCancel disabled={isDeleting}>取消</AlertDialogCancel>
                    <AlertDialogAction
                        onClick={(e) => {
                            e.preventDefault()
                            handleDelete()
                        }}
                        disabled={isDeleting}
                        className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
                    >
                        {isDeleting ? '删除中...' : '确认删除'}
                    </AlertDialogAction>
                </AlertDialogFooter>
            </AlertDialogContent>
        </AlertDialog>
    )
} 