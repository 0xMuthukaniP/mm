import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Wallet, WalletGroup } from '@/hooks/use-wallet-data'
import { Plus } from 'lucide-react'
import * as React from 'react'
import { EditWalletGroupDialog } from './edit-wallet-group-dialog'
import { WalletGroupList } from './wallet-group-list'

interface WalletGroupViewProps {
    walletGroups: WalletGroup[]
    wallets: Record<string, Wallet[]>
    onCreateGroup: (name: string) => Promise<string | null>
    onUpdateGroup: (groupId: string, name: string) => Promise<boolean>
    onDeleteGroup: (groupId: string, targetGroupId: string) => Promise<boolean>
    onMoveWallets: (walletIds: string[], targetGroupId: string) => Promise<boolean>
}

export function WalletGroupView({
    walletGroups,
    wallets,
    onCreateGroup,
    onUpdateGroup,
    onDeleteGroup,
    onMoveWallets
}: WalletGroupViewProps) {
    const [isCreatingGroup, setIsCreatingGroup] = React.useState(false)

    const handleCreateGroup = async (name: string) => {
        const result = await onCreateGroup(name)
        if (result) {
            setIsCreatingGroup(false)
        }
        return result
    }

    return (
        <Card>
            <CardHeader>
                <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
                    <div>
                        <CardTitle>钱包分组管理</CardTitle>
                        <CardDescription>管理钱包分组和标签，方便批量操作</CardDescription>
                    </div>
                    <Button
                        size="sm"
                        onClick={() => setIsCreatingGroup(true)}
                        className="flex items-center gap-1"
                    >
                        <Plus className="h-4 w-4" />
                        创建分组
                    </Button>
                </div>
            </CardHeader>
            <CardContent>
                <WalletGroupList
                    walletGroups={walletGroups}
                    wallets={wallets}
                    onCreateGroup={onCreateGroup}
                    onUpdateGroup={onUpdateGroup}
                    onDeleteGroup={onDeleteGroup}
                    onMoveWallets={onMoveWallets}
                />

                {/* Create Group Dialog */}
                <EditWalletGroupDialog
                    open={isCreatingGroup}
                    onOpenChange={setIsCreatingGroup}
                    title="创建钱包分组"
                    description="创建一个新的钱包分组，方便管理不同类型的钱包"
                    buttonText="创建"
                    onSave={handleCreateGroup}
                />
            </CardContent>
        </Card>
    )
} 