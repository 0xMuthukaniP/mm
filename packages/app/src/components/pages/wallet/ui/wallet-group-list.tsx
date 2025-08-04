import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import {
    DropdownMenu,
    DropdownMenuContent,
    DropdownMenuItem,
    DropdownMenuSeparator,
    DropdownMenuTrigger
} from '@/components/ui/dropdown-menu'
import { Wallet, WalletGroup } from '@/hooks/use-wallet-data'
import { Edit, MoreHorizontal, Plus, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { DeleteWalletGroupDialog } from './delete-wallet-group-dialog'
import { EditWalletGroupDialog } from './edit-wallet-group-dialog'
import { MoveWalletsDialog } from './move-wallets-dialog'

interface WalletGroupListProps {
    walletGroups: WalletGroup[]
    wallets: Record<string, Wallet[]>
    onCreateGroup: (name: string) => Promise<string | null>
    onUpdateGroup: (groupId: string, name: string) => Promise<boolean>
    onDeleteGroup: (groupId: string, targetGroupId: string) => Promise<boolean>
    onMoveWallets: (walletIds: string[], targetGroupId: string) => Promise<boolean>
}

export function WalletGroupList({
    walletGroups,
    wallets,
    onCreateGroup,
    onUpdateGroup,
    onDeleteGroup,
    onMoveWallets
}: WalletGroupListProps) {
    const [isCreating, setIsCreating] = useState(false)
    const [editingGroup, setEditingGroup] = useState<WalletGroup | null>(null)
    const [deletingGroup, setDeletingGroup] = useState<WalletGroup | null>(null)
    const [movingFromGroup, setMovingFromGroup] = useState<WalletGroup | null>(null)

    // Find default group (we'll assume it's the one with "Default" in the name or the first one)
    const defaultGroup = walletGroups.find(g => g.name.includes('默认') || g.name.includes('Default')) || walletGroups[0]

    const handleCreateGroup = async (name: string) => {
        const groupId = await onCreateGroup(name)
        setIsCreating(false)
        return groupId
    }

    const handleEditGroup = async (name: string) => {
        if (!editingGroup) return false
        const success = await onUpdateGroup(editingGroup.id, name)
        if (success) {
            setEditingGroup(null)
        }
        return success
    }

    const handleDeleteGroup = async (targetGroupId: string) => {
        if (!deletingGroup) return false
        const success = await onDeleteGroup(deletingGroup.id, targetGroupId)
        if (success) {
            setDeletingGroup(null)
        }
        return success
    }

    const handleMoveWallets = async (targetGroupId: string) => {
        if (!movingFromGroup) return false
        const walletIds = wallets[movingFromGroup.id]?.map(w => w.id) || []
        if (walletIds.length === 0) return false

        const success = await onMoveWallets(walletIds, targetGroupId)
        if (success) {
            setMovingFromGroup(null)
        }
        return success
    }

    // Calculate total SOL balance for a group
    const getGroupBalance = (groupId: string) => {
        const groupWallets = wallets[groupId] || []
        return groupWallets
            .reduce((sum, wallet) => sum + parseFloat(wallet.balance || '0'), 0)
            .toFixed(2)
    }

    return (
        <div className="space-y-6">
            <div className="flex justify-between items-center">
                <h3 className="text-lg font-medium">钱包分组</h3>
                <Button
                    size="sm"
                    onClick={() => setIsCreating(true)}
                    className="flex items-center gap-1"
                >
                    <Plus className="h-4 w-4" />
                    创建分组
                </Button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                {walletGroups.map((group) => {
                    const groupWallets = wallets[group.id] || []
                    const groupBalance = getGroupBalance(group.id)
                    const isDefault = group.id === defaultGroup?.id

                    return (
                        <Card key={group.id} className="overflow-hidden">
                            <CardHeader className="pb-2 flex flex-row justify-between items-start">
                                <div>
                                    <CardTitle className="text-lg">
                                        {group.name}
                                        {isDefault && <span className="ml-2 text-xs bg-muted text-muted-foreground px-2 py-0.5 rounded-full">默认</span>}
                                    </CardTitle>
                                    <CardDescription>
                                        {groupWallets.length} 个钱包 · {groupBalance} SOL
                                    </CardDescription>
                                </div>
                                <DropdownMenu>
                                    <DropdownMenuTrigger asChild>
                                        <Button variant="ghost" size="icon" className="h-8 w-8">
                                            <MoreHorizontal className="h-4 w-4" />
                                        </Button>
                                    </DropdownMenuTrigger>
                                    <DropdownMenuContent align="end">
                                        <DropdownMenuItem
                                            onClick={() => setEditingGroup(group)}
                                            className="cursor-pointer"
                                        >
                                            <Edit className="mr-2 h-4 w-4" />
                                            编辑分组
                                        </DropdownMenuItem>
                                        <DropdownMenuItem
                                            onClick={() => setMovingFromGroup(group)}
                                            className="cursor-pointer"
                                            disabled={groupWallets.length === 0 || walletGroups.length < 2}
                                        >
                                            移动所有钱包
                                        </DropdownMenuItem>
                                        {!isDefault && (
                                            <>
                                                <DropdownMenuSeparator />
                                                <DropdownMenuItem
                                                    onClick={() => setDeletingGroup(group)}
                                                    className="cursor-pointer text-destructive focus:text-destructive"
                                                >
                                                    <Trash2 className="mr-2 h-4 w-4" />
                                                    删除分组
                                                </DropdownMenuItem>
                                            </>
                                        )}
                                    </DropdownMenuContent>
                                </DropdownMenu>
                            </CardHeader>
                            <CardContent className="pb-4">
                                <div className="flex flex-col space-y-1">
                                    {groupWallets.slice(0, 3).map((wallet) => (
                                        <div key={wallet.id} className="text-sm flex justify-between">
                                            <span className="text-muted-foreground">
                                                {wallet.name || wallet.address.substring(0, 8)}
                                            </span>
                                            <span>{wallet.balance} SOL</span>
                                        </div>
                                    ))}
                                    {groupWallets.length > 3 && (
                                        <div className="text-sm text-muted-foreground pt-1">
                                            以及 {groupWallets.length - 3} 个其他钱包...
                                        </div>
                                    )}
                                </div>
                            </CardContent>
                        </Card>
                    )
                })}
            </div>

            {/* Create Group Dialog */}
            <EditWalletGroupDialog
                open={isCreating}
                onOpenChange={setIsCreating}
                title="创建钱包分组"
                description="创建一个新的钱包分组，方便管理不同类型的钱包"
                buttonText="创建"
                onSave={handleCreateGroup}
            />

            {/* Edit Group Dialog */}
            {editingGroup && (
                <EditWalletGroupDialog
                    open={!!editingGroup}
                    onOpenChange={(open) => !open && setEditingGroup(null)}
                    title="编辑钱包分组"
                    description="修改钱包分组的名称"
                    initialName={editingGroup.name}
                    buttonText="保存"
                    onSave={handleEditGroup}
                />
            )}

            {/* Delete Group Dialog */}
            {deletingGroup && (
                <DeleteWalletGroupDialog
                    open={!!deletingGroup}
                    onOpenChange={(open) => !open && setDeletingGroup(null)}
                    group={deletingGroup}
                    targetGroups={walletGroups.filter(g => g.id !== deletingGroup.id)}
                    walletCount={wallets[deletingGroup.id]?.length || 0}
                    onDelete={handleDeleteGroup}
                />
            )}

            {/* Move Wallets Dialog */}
            {movingFromGroup && (
                <MoveWalletsDialog
                    open={!!movingFromGroup}
                    onOpenChange={(open) => !open && setMovingFromGroup(null)}
                    sourceGroup={movingFromGroup}
                    targetGroups={walletGroups.filter(g => g.id !== movingFromGroup.id)}
                    walletCount={wallets[movingFromGroup.id]?.length || 0}
                    onMove={handleMoveWallets}
                />
            )}
        </div>
    )
} 