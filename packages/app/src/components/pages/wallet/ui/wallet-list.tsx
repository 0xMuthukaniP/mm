import { Button } from '@/components/ui/button'
import { Checkbox } from '@/components/ui/checkbox'
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow
} from '@/components/ui/table'
import { Wallet, WalletGroup } from '@/hooks/use-wallet-data'
import { Copy, Tags, Download } from 'lucide-react'
import { useCallback, useEffect, useState } from 'react'
import { toast } from 'sonner'
import { useNetworkName } from '@/components/providers/network-provider'
import { Badge } from '@/components/ui/badge'
import { DeleteWalletDialog } from './delete-wallet-dialog'
import { MoveSelectedWalletsDialog } from './move-selected-wallets-dialog'
import { ExportWalletDialog } from './export-wallet-dialog'

interface WalletListProps {
    wallets: Wallet[]
    selectedWallets: string[]
    walletGroups: WalletGroup[]
    onSelectWallet: (walletId: string, checked: boolean) => void
    onSelectAll: (checked: boolean) => void
    onDelete: (walletId: string) => void
    onMoveWallets?: (walletIds: string[], targetGroupId: string) => Promise<boolean>
    isBalanceRefreshing?: boolean
}

export function WalletList({
    wallets,
    selectedWallets,
    walletGroups,
    onSelectWallet,
    onSelectAll,
    onDelete,
    onMoveWallets,
    isBalanceRefreshing = false
}: WalletListProps) {
    const [allSelected, setAllSelected] = useState(false)
    const [isMoveDialogOpen, setIsMoveDialogOpen] = useState(false)
    const [isExportDialogOpen, setIsExportDialogOpen] = useState(false)
    const currentNetworkName = useNetworkName()
    
    const getNetworkBadgeVariant = (networkName: string) => {
        switch (networkName.toLowerCase()) {
            case 'mainnet':
                return 'default'
            case 'devnet':
                return 'secondary'
            default:
                return 'outline'
        }
    }
    

    // Update allSelected state when selectedWallets changes
    useEffect(() => {
        setAllSelected(
            wallets.length > 0 && selectedWallets.length === wallets.length
        )
    }, [selectedWallets, wallets])

    const handleSelectAll = useCallback(
        (checked: boolean) => {
            setAllSelected(checked)
            onSelectAll(checked)
        },
        [onSelectAll]
    )

    const copyAddress = useCallback(async (address: string) => {
        try {
            await navigator.clipboard.writeText(address)
            toast.success('地址已复制', {
                description: address
            })
        } catch (error) {
            console.error('Failed to copy address:', error)
            toast.error('复制失败')
        }
    }, [])

    const formatAddress = (address: string) => {
        if (!address) return ''
        return `${address.substring(0, 4)}...${address.substring(address.length - 4)}`
    }

    const handleDeleteWallet = (walletId: string) => {
        return async () => {
            await onDelete(walletId)
        }
    }

    const handleMoveSelectedWallets = async (targetGroupId: string) => {
        if (!onMoveWallets) return false
        return await onMoveWallets(selectedWallets, targetGroupId)
    }

    return (
        <div className="space-y-4">
            {selectedWallets.length > 0 && (
                <div className="flex justify-between items-center">
                    <div className="text-sm text-muted-foreground">
                        已选择 {selectedWallets.length} 个钱包
                    </div>
                    <div className="flex gap-2">
                        <Button
                            size="sm"
                            variant="outline"
                            className="flex items-center gap-1"
                            onClick={() => setIsExportDialogOpen(true)}
                        >
                            <Download className="h-4 w-4" />
                            导出
                        </Button>
                        <Button
                            size="sm"
                            variant="outline"
                            className="flex items-center gap-1"
                            onClick={() => setIsMoveDialogOpen(true)}
                            disabled={!onMoveWallets || walletGroups.length < 2}
                        >
                            <Tags className="h-4 w-4" />
                            移动到分组
                        </Button>
                    </div>
                </div>
            )}

            <div className="rounded-md border">
                <Table>
                    <TableHeader>
                        <TableRow>
                            <TableHead className="w-[40px]">
                                <Checkbox
                                    checked={allSelected}
                                    onCheckedChange={handleSelectAll}
                                    aria-label="全选"
                                />
                            </TableHead>
                            <TableHead className="w-[120px]">ID</TableHead>
                            <TableHead className="w-[180px]">名称</TableHead>
                            <TableHead>地址</TableHead>
                            <TableHead className="w-[160px] text-right">
                                <div className="flex items-center justify-end gap-2">
                                    <span>SOL 余额</span>
                                    <Badge 
                                        variant={getNetworkBadgeVariant(currentNetworkName)}
                                        className="text-xs px-1.5 py-0.5 h-5"
                                    >
                                        {currentNetworkName}
                                    </Badge>
                                </div>
                            </TableHead>
                            <TableHead className="w-[60px] text-right">操作</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {wallets.length === 0 ? (
                            <TableRow>
                                <TableCell colSpan={6} className="text-center py-6 text-muted-foreground">
                                    暂无钱包数据
                                </TableCell>
                            </TableRow>
                        ) : (
                            wallets.map((wallet) => (
                                <TableRow key={wallet.id}>
                                    <TableCell>
                                        <Checkbox
                                            checked={selectedWallets.includes(wallet.id)}
                                            onCheckedChange={(checked) =>
                                                onSelectWallet(wallet.id, !!checked)
                                            }
                                            aria-label={`选择钱包 ${wallet.name || wallet.address}`}
                                        />
                                    </TableCell>
                                    <TableCell className="font-medium">
                                        {wallet.id.substring(0, 8)}
                                    </TableCell>
                                    <TableCell>{wallet.name || '未命名钱包'}</TableCell>
                                    <TableCell className="flex items-center gap-2">
                                        {formatAddress(wallet.address)}
                                        <Button
                                            size="icon"
                                            variant="ghost"
                                            className="h-6 w-6"
                                            onClick={() => copyAddress(wallet.address)}
                                        >
                                            <Copy className="h-3.5 w-3.5" />
                                        </Button>
                                    </TableCell>
                                    <TableCell className="text-right">
                                        <div className="flex items-center justify-end gap-2">
                                            <span className={isBalanceRefreshing ? 'opacity-50' : ''}>
                                                {wallet.balance || '0.00'} SOL
                                            </span>
                                            {isBalanceRefreshing && (
                                                <div className="animate-pulse w-2 h-2 bg-blue-500 rounded-full"></div>
                                            )}
                                        </div>
                                    </TableCell>
                                    <TableCell className="text-right">
                                        <div className="flex justify-end">
                                            <DeleteWalletDialog
                                                walletName={wallet.name || undefined}
                                                walletAddress={wallet.address}
                                                onConfirm={handleDeleteWallet(wallet.id)}
                                            />
                                        </div>
                                    </TableCell>
                                </TableRow>
                            ))
                        )}
                    </TableBody>
                </Table>
            </div>

            {/* Move Selected Wallets Dialog */}
            {onMoveWallets && (
                <MoveSelectedWalletsDialog
                    open={isMoveDialogOpen}
                    onOpenChange={setIsMoveDialogOpen}
                    walletCount={selectedWallets.length}
                    walletGroups={walletGroups}
                    onMove={handleMoveSelectedWallets}
                />
            )}

            {/* Export Wallets Dialog */}
            <ExportWalletDialog
                open={isExportDialogOpen}
                onOpenChange={setIsExportDialogOpen}
                selectedWallets={wallets.filter(w => selectedWallets.includes(w.id))}
                allWallets={wallets}
                walletGroups={walletGroups}
            />
        </div>
    )
} 