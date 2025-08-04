import { Button } from '@/components/ui/button'
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
} from '@/components/ui/dialog'
import { Label } from '@/components/ui/label'
import { RadioGroup, RadioGroupItem } from '@/components/ui/radio-group'
import { Wallet, WalletGroup } from '@/hooks/use-wallet-data'
import { Download, FileText, FileSpreadsheet } from 'lucide-react'
import * as React from 'react'
import { useState } from 'react'
import { toast } from 'sonner'
import * as XLSX from 'xlsx'

interface ExportWalletDialogProps {
    open: boolean
    onOpenChange: (open: boolean) => void
    selectedWallets: Wallet[]
    allWallets: Wallet[]
    walletGroups: WalletGroup[]
}

type ExportFormat = 'csv' | 'xlsx'
type ExportScope = 'selected' | 'all'

export function ExportWalletDialog({
    open,
    onOpenChange,
    selectedWallets,
    allWallets,
    walletGroups
}: ExportWalletDialogProps) {
    const [exportFormat, setExportFormat] = useState<ExportFormat>('csv')
    const [exportScope, setExportScope] = useState<ExportScope>('selected')
    const [exporting, setExporting] = useState(false)

    // Get group name by ID
    const getGroupName = (groupId: string) => {
        const group = walletGroups.find(g => g.id === groupId)
        return group?.name || '未分组'
    }

    const handleExport = async () => {
        setExporting(true)
        
        try {
            // Determine which wallets to export
            const walletsToExport = exportScope === 'selected' ? selectedWallets : allWallets
            
            if (walletsToExport.length === 0) {
                toast.error('没有可导出的钱包')
                return
            }
            
            // Prepare data
            const headers = ['钱包名称', '地址', '分组']
            
            const data = walletsToExport.map(wallet => {
                return [
                    wallet.name || '未命名钱包',
                    wallet.address,
                    getGroupName(wallet.wallet_group_id)
                ]
            })
            
            // Export based on format
            if (exportFormat === 'csv') {
                const csvContent = [headers, ...data]
                    .map(row => row.map(cell => `"${cell}"`).join(','))
                    .join('\n')
                
                const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8' })
                const url = URL.createObjectURL(blob)
                const link = document.createElement('a')
                link.href = url
                link.download = `wallets_export_${new Date().toISOString().split('T')[0]}.csv`
                link.click()
                URL.revokeObjectURL(url)
            } else {
                const ws = XLSX.utils.aoa_to_sheet([headers, ...data])
                const wb = XLSX.utils.book_new()
                XLSX.utils.book_append_sheet(wb, ws, 'Wallets')
                XLSX.writeFile(wb, `wallets_export_${new Date().toISOString().split('T')[0]}.xlsx`)
            }
            
            toast.success(`成功导出 ${walletsToExport.length} 个钱包`)
            onOpenChange(false)
        } catch (error: any) {
            console.error('Export failed:', error)
            toast.error('导出失败', {
                description: error.message
            })
        } finally {
            setExporting(false)
        }
    }

    return (
        <Dialog open={open} onOpenChange={onOpenChange}>
            <DialogContent className="sm:max-w-[425px]">
                <DialogHeader>
                    <DialogTitle className="flex items-center gap-2">
                        <Download className="h-5 w-5" />
                        导出钱包
                    </DialogTitle>
                    <DialogDescription>
                        选择导出选项并下载钱包数据
                    </DialogDescription>
                </DialogHeader>

                <div className="space-y-4 py-4">
                    {/* Export Scope */}
                    <div className="space-y-2">
                        <Label>导出范围</Label>
                        <RadioGroup value={exportScope} onValueChange={(value) => setExportScope(value as ExportScope)}>
                            <div className="flex items-center space-x-2">
                                <RadioGroupItem value="selected" id="selected" disabled={selectedWallets.length === 0} />
                                <label htmlFor="selected" className="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">
                                    仅导出选中的钱包 ({selectedWallets.length} 个)
                                </label>
                            </div>
                            <div className="flex items-center space-x-2">
                                <RadioGroupItem value="all" id="all" />
                                <label htmlFor="all" className="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">
                                    导出所有钱包 ({allWallets.length} 个)
                                </label>
                            </div>
                        </RadioGroup>
                    </div>

                    {/* Export Format */}
                    <div className="space-y-2">
                        <Label>导出格式</Label>
                        <RadioGroup value={exportFormat} onValueChange={(value) => setExportFormat(value as ExportFormat)}>
                            <div className="flex items-center space-x-2">
                                <RadioGroupItem value="csv" id="csv" />
                                <label htmlFor="csv" className="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70 flex items-center gap-1">
                                    <FileText className="h-4 w-4" />
                                    CSV 格式
                                </label>
                            </div>
                            <div className="flex items-center space-x-2">
                                <RadioGroupItem value="xlsx" id="xlsx" />
                                <label htmlFor="xlsx" className="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70 flex items-center gap-1">
                                    <FileSpreadsheet className="h-4 w-4" />
                                    Excel 格式 (XLSX)
                                </label>
                            </div>
                        </RadioGroup>
                    </div>
                </div>

                <DialogFooter>
                    <Button
                        variant="outline"
                        onClick={() => onOpenChange(false)}
                        disabled={exporting}
                    >
                        取消
                    </Button>
                    <Button 
                        onClick={handleExport}
                        disabled={exporting || (exportScope === 'selected' && selectedWallets.length === 0)}
                        className="flex items-center gap-2"
                    >
                        <Download className="h-4 w-4" />
                        {exporting ? '导出中...' : '导出'}
                    </Button>
                </DialogFooter>
            </DialogContent>
        </Dialog>
    )
}