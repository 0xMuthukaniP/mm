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
import { useEffect, useState } from 'react'

interface EditWalletGroupDialogProps {
    open: boolean
    onOpenChange: (open: boolean) => void
    title: string
    description: string
    initialName?: string
    buttonText: string
    onSave: (name: string) => Promise<string | null | boolean>
}

export function EditWalletGroupDialog({
    open,
    onOpenChange,
    title,
    description,
    initialName = '',
    buttonText,
    onSave
}: EditWalletGroupDialogProps) {
    const [name, setName] = useState(initialName)
    const [isSubmitting, setIsSubmitting] = useState(false)
    const [error, setError] = useState<string | null>(null)

    // Reset form when dialog opens/closes or initialName changes
    useEffect(() => {
        if (open) {
            setName(initialName)
            setError(null)
        }
    }, [open, initialName])

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setError(null)

        if (!name.trim()) {
            setError('分组名称不能为空')
            return
        }

        setIsSubmitting(true)
        try {
            const result = await onSave(name.trim())
            if (!result) {
                setError('保存失败，请重试')
            }
        } catch (err: any) {
            setError(err.message || '保存失败，请重试')
        } finally {
            setIsSubmitting(false)
        }
    }

    return (
        <Dialog open={open} onOpenChange={onOpenChange}>
            <DialogContent className="sm:max-w-[425px]">
                <form onSubmit={handleSubmit}>
                    <DialogHeader>
                        <DialogTitle>{title}</DialogTitle>
                        <DialogDescription>
                            {description}
                        </DialogDescription>
                    </DialogHeader>
                    <div className="grid gap-4 py-4">
                        <div className="grid gap-2">
                            <Label htmlFor="group-name">分组名称</Label>
                            <Input
                                id="group-name"
                                placeholder="输入分组名称"
                                value={name}
                                onChange={(e) => setName(e.target.value)}
                                autoFocus
                            />
                            {error && (
                                <p className="text-sm text-destructive">{error}</p>
                            )}
                        </div>
                    </div>
                    <DialogFooter>
                        <Button
                            type="submit"
                            disabled={isSubmitting || !name.trim()}
                        >
                            {isSubmitting ? '处理中...' : buttonText}
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
} 