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
import { Textarea } from '@/components/ui/textarea'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { Progress } from '@/components/ui/progress'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { WalletGroup } from '@/hooks/use-wallet-data'
import { Upload, FileText, List, CheckCircle, XCircle, AlertCircle, Download } from 'lucide-react'
import * as React from 'react'
import { useState, useCallback } from 'react'
import * as XLSX from 'xlsx'

interface BatchImportWalletDialogProps {
    walletGroups: WalletGroup[]
    onImportWallet: (name: string, privateKey: string, groupId: string, tags?: string[]) => Promise<string | null>
    onBatchImportWallets: (wallets: { name: string; privateKey: string; tags?: string[] }[], groupId: string) => Promise<{ success: number; failed: number; errors: any[] }>
    onCreateWalletGroup: (name: string) => Promise<string | null>
}

interface ImportItem {
    id: string
    name: string
    privateKey: string
    tags: string[]
    status: 'pending' | 'importing' | 'success' | 'error'
    error?: string
    address?: string
}

export function BatchImportWalletDialog({
    walletGroups,
    onImportWallet,
    onBatchImportWallets,
    onCreateWalletGroup
}: BatchImportWalletDialogProps) {
    const [open, setOpen] = useState(false)
    const [selectedGroupId, setSelectedGroupId] = useState('')
    const [newGroupName, setNewGroupName] = useState('')
    const [showNewGroupInput, setShowNewGroupInput] = useState(false)
    const [importing, setImporting] = useState(false)
    const [activeTab, setActiveTab] = useState('text')
    
    // Text import state
    const [textInput, setTextInput] = useState('')
    const [namePrefix, setNamePrefix] = useState('Wallet')
    
    // File import state
    const [selectedFile, setSelectedFile] = useState<File | null>(null)
    
    // Import items and progress
    const [importItems, setImportItems] = useState<ImportItem[]>([])
    const [importProgress, setImportProgress] = useState(0)
    const [importResults, setImportResults] = useState<{ success: number; failed: number }>({ success: 0, failed: 0 })

    // Reset form when dialog opens/closes
    const handleOpenChange = (open: boolean) => {
        setOpen(open)
        if (!open) {
            // Reset form
            setSelectedGroupId('')
            setNewGroupName('')
            setShowNewGroupInput(false)
            setImporting(false)
            setTextInput('')
            setNamePrefix('Wallet')
            setSelectedFile(null)
            setImportItems([])
            setImportProgress(0)
            setImportResults({ success: 0, failed: 0 })
            setActiveTab('text')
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

    // Validate if a string looks like a Solana private key
    const isValidPrivateKey = (key: string): boolean => {
        // Solana private keys can be base58 encoded (around 88 chars) or hex (64 chars)
        // Basic validation: check length and characters
        const base58Regex = /^[1-9A-HJ-NP-Za-km-z]{80,90}$/
        const hexRegex = /^[0-9a-fA-F]{64}$/
        const arrayRegex = /^\[.*\]$/
        
        return base58Regex.test(key) || hexRegex.test(key) || arrayRegex.test(key)
    }

    // Parse private keys from text input
    const parsePrivateKeys = (input: string): string[] => {
        return input
            .split('\n')
            .map(line => line.trim())
            .filter(line => line.length > 0 && isValidPrivateKey(line))
    }

    // Parse file (CSV or XLSX)
    const parseFile = async (file: File): Promise<{ name: string; privateKey: string; tags: string[] }[]> => {
        return new Promise((resolve, reject) => {
            const reader = new FileReader()
            
            reader.onload = (e) => {
                try {
                    const data = e.target?.result
                    let items: { name: string; privateKey: string; tags: string[] }[] = []
                    
                    if (file.name.endsWith('.xlsx') || file.name.endsWith('.xls')) {
                        // Parse XLSX file
                        const workbook = XLSX.read(data, { type: 'array' })
                        const sheetName = workbook.SheetNames[0]
                        const worksheet = workbook.Sheets[sheetName]
                        const jsonData = XLSX.utils.sheet_to_json(worksheet, { header: 1 }) as any[][]
                        
                        // Skip header row and process data
                        for (let i = 1; i < jsonData.length; i++) {
                            const row = jsonData[i]
                            if (!row || row.length === 0) continue
                            
                            const name = row[0] ? String(row[0]).trim() : `${namePrefix} ${i}`
                            const privateKey = row[1] ? String(row[1]).trim() : ''
                            const group = row[2] ? String(row[2]).trim() : ''
                            const tagsStr = row[3] ? String(row[3]).trim() : ''
                            
                            if (privateKey && isValidPrivateKey(privateKey)) {
                                const tags = tagsStr ? tagsStr.split(',').map(tag => tag.trim()).filter(tag => tag) : []
                                items.push({ name, privateKey, tags })
                            }
                        }
                    } else {
                        // Parse CSV file
                        const content = typeof data === 'string' ? data : new TextDecoder().decode(data as ArrayBuffer)
                        const lines = content.split('\n').filter(line => line.trim())
                        
                        lines.forEach((line, index) => {
                            const trimmedLine = line.trim()
                            if (!trimmedLine || index === 0) return // Skip header if it looks like one
                            
                            if (trimmedLine.includes(',')) {
                                const parts = trimmedLine.split(',').map(p => p.trim().replace(/"/g, ''))
                                
                                if (parts.length >= 4) {
                                    // Full format: name, privateKey, group, tags
                                    const name = parts[0] || `${namePrefix} ${index + 1}`
                                    const privateKey = parts[1]
                                    const group = parts[2] || ''
                                    const tagsStr = parts[3] || ''
                                    
                                    if (privateKey && isValidPrivateKey(privateKey)) {
                                        const tags = tagsStr ? tagsStr.split(';').map(tag => tag.trim()).filter(tag => tag) : []
                                        items.push({ name, privateKey, tags })
                                    }
                                } else if (parts.length >= 2) {
                                    // Minimal format: name, privateKey
                                    const name = parts[0] || `${namePrefix} ${index + 1}`
                                    const privateKey = parts[1]
                                    
                                    if (privateKey && isValidPrivateKey(privateKey)) {
                                        items.push({ name, privateKey, tags: [] })
                                    }
                                } else if (parts.length === 1) {
                                    // Just private key
                                    const privateKey = parts[0]
                                    if (privateKey && isValidPrivateKey(privateKey)) {
                                        items.push({ 
                                            name: `${namePrefix} ${index + 1}`, 
                                            privateKey, 
                                            tags: [] 
                                        })
                                    }
                                }
                            } else {
                                // Single private key per line
                                if (isValidPrivateKey(trimmedLine)) {
                                    items.push({ 
                                        name: `${namePrefix} ${index + 1}`, 
                                        privateKey: trimmedLine, 
                                        tags: [] 
                                    })
                                }
                            }
                        })
                    }
                    
                    resolve(items)
                } catch (error) {
                    reject(error)
                }
            }
            
            reader.onerror = () => reject(new Error('Failed to read file'))
            
            if (file.name.endsWith('.xlsx') || file.name.endsWith('.xls')) {
                reader.readAsArrayBuffer(file)
            } else {
                reader.readAsText(file)
            }
        })
    }

    // Prepare import items
    const prepareImportItems = useCallback(async () => {
        try {
            let items: { name: string; privateKey: string; tags: string[] }[] = []
            
            if (activeTab === 'text') {
                const privateKeys = parsePrivateKeys(textInput)
                items = privateKeys.map((privateKey, index) => ({
                    name: `${namePrefix} ${index + 1}`,
                    privateKey,
                    tags: []
                }))
            } else if (activeTab === 'file' && selectedFile) {
                items = await parseFile(selectedFile)
            }
            
            const importItems: ImportItem[] = items.map((item, index) => ({
                id: `import-${index}`,
                name: item.name,
                privateKey: item.privateKey,
                tags: item.tags,
                status: 'pending'
            }))
            
            setImportItems(importItems)
            return importItems
        } catch (error) {
            console.error('Error preparing import items:', error)
            return []
        }
    }, [activeTab, textInput, namePrefix, selectedFile])

    // Download template file
    const downloadTemplate = (format: 'csv' | 'xlsx') => {
        const headers = ['钱包名称', '私钥', '分组', 'tag标签']
        const sampleData = [
            ['示例钱包1', '5K...示例私钥...', '主要钱包', '标签1,标签2'],
            ['示例钱包2', '5K...示例私钥...', '次要钱包', '标签3']
        ]
        
        if (format === 'csv') {
            const csvContent = [headers, ...sampleData]
                .map(row => row.map(cell => `"${cell}"`).join(','))
                .join('\n')
            
            const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8' })
            const url = URL.createObjectURL(blob)
            const link = document.createElement('a')
            link.href = url
            link.download = 'wallet_import_template.csv'
            link.click()
            URL.revokeObjectURL(url)
        } else {
            const ws = XLSX.utils.aoa_to_sheet([headers, ...sampleData])
            const wb = XLSX.utils.book_new()
            XLSX.utils.book_append_sheet(wb, ws, 'Wallets')
            XLSX.writeFile(wb, 'wallet_import_template.xlsx')
        }
    }

    // Handle batch import
    const handleBatchImport = async () => {
        if (importItems.length === 0) {
            await prepareImportItems()
        }
        
        const itemsToImport = importItems.length > 0 ? importItems : await prepareImportItems()
        
        if (itemsToImport.length === 0) {
            return
        }
        
        setImporting(true)
        setImportProgress(0)
        setImportResults({ success: 0, failed: 0 })
        
        try {
            let groupId = selectedGroupId
            
            // Create new group if needed
            if (showNewGroupInput && newGroupName) {
                const newGroupId = await onCreateWalletGroup(newGroupName)
                if (newGroupId) {
                    groupId = newGroupId
                } else {
                    throw new Error('Failed to create new wallet group')
                }
            }
            
            // Use batch import for better performance
            const walletsToImport = itemsToImport.map(item => ({
                name: item.name,
                privateKey: item.privateKey,
                tags: item.tags
            }))
            
            // Set all items to importing status
            setImportItems(prev => prev.map(item => ({ ...item, status: 'importing' as const })))
            
            try {
                const result = await onBatchImportWallets(walletsToImport, groupId)
                
                // Update items based on results
                setImportItems(prev => prev.map((item, index) => {
                    const hasError = result.errors.find(err => err.wallet?.privateKey === item.privateKey)
                    if (hasError) {
                        return { ...item, status: 'error' as const, error: hasError.error }
                    } else {
                        return { ...item, status: 'success' as const }
                    }
                }))
                
                setImportProgress(100)
                setImportResults({ success: result.success, failed: result.failed })
            } catch (error: any) {
                // If batch import fails, fall back to individual imports
                let successCount = 0
                let failedCount = 0
                
                for (let i = 0; i < itemsToImport.length; i++) {
                    const item = itemsToImport[i]
                    
                    // Update item status to importing
                    setImportItems(prev => prev.map(prevItem => 
                        prevItem.id === item.id 
                            ? { ...prevItem, status: 'importing' }
                            : prevItem
                    ))
                    
                    try {
                        const walletId = await onImportWallet(item.name, item.privateKey, groupId, item.tags)
                        if (walletId) {
                            successCount++
                            setImportItems(prev => prev.map(prevItem => 
                                prevItem.id === item.id 
                                    ? { ...prevItem, status: 'success', address: walletId }
                                    : prevItem
                            ))
                        } else {
                            throw new Error('Failed to import wallet')
                        }
                    } catch (error: any) {
                        failedCount++
                        setImportItems(prev => prev.map(prevItem => 
                            prevItem.id === item.id 
                                ? { ...prevItem, status: 'error', error: error.message }
                                : prevItem
                        ))
                    }
                    
                    // Update progress
                    const progress = ((i + 1) / itemsToImport.length) * 100
                    setImportProgress(progress)
                    setImportResults({ success: successCount, failed: failedCount })
                    
                    // Small delay to prevent overwhelming the API
                    await new Promise(resolve => setTimeout(resolve, 100))
                }
            }
            
        } catch (error: any) {
            console.error('Batch import error:', error)
        } finally {
            setImporting(false)
        }
    }

    const isValid = () => {
        // Check if group is selected
        if ((showNewGroupInput && !newGroupName.trim()) || (!showNewGroupInput && !selectedGroupId)) {
            return false
        }
        
        // Check if there's input data
        if (activeTab === 'text') {
            return textInput.trim().length > 0
        } else if (activeTab === 'file') {
            return selectedFile !== null
        }
        
        return false
    }

    const getStatusIcon = (status: ImportItem['status']) => {
        switch (status) {
            case 'success':
                return <CheckCircle className="h-4 w-4 text-green-500" />
            case 'error':
                return <XCircle className="h-4 w-4 text-red-500" />
            case 'importing':
                return <AlertCircle className="h-4 w-4 text-blue-500 animate-spin" />
            default:
                return <div className="h-4 w-4 rounded-full bg-gray-300" />
        }
    }

    const getStatusBadge = (status: ImportItem['status']) => {
        switch (status) {
            case 'success':
                return <Badge variant="secondary" className="bg-green-100 text-green-800">成功</Badge>
            case 'error':
                return <Badge variant="destructive">失败</Badge>
            case 'importing':
                return <Badge variant="secondary" className="bg-blue-100 text-blue-800">导入中</Badge>
            default:
                return <Badge variant="outline">等待</Badge>
        }
    }

    return (
        <Dialog open={open} onOpenChange={handleOpenChange}>
            <DialogTrigger asChild>
                <Button size='sm' className='flex items-center gap-1' variant="outline">
                    <Upload className='h-4 w-4' />
                    批量导入
                </Button>
            </DialogTrigger>
            <DialogContent className='sm:max-w-[600px] max-h-[80vh] overflow-y-auto'>
                <DialogHeader>
                    <DialogTitle>批量导入钱包</DialogTitle>
                    <DialogDescription>
                        支持通过文本或文件批量导入多个钱包，私钥将被安全加密保存。
                    </DialogDescription>
                </DialogHeader>

                <div className='grid gap-4 py-4'>
                    {/* Wallet Group Selection */}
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

                    {/* Import Method Tabs */}
                    <Tabs value={activeTab} onValueChange={setActiveTab}>
                        <TabsList className="grid w-full grid-cols-2">
                            <TabsTrigger value="text" className="flex items-center gap-2">
                                <FileText className="h-4 w-4" />
                                文本输入
                            </TabsTrigger>
                            <TabsTrigger value="file" className="flex items-center gap-2">
                                <Upload className="h-4 w-4" />
                                文件上传
                            </TabsTrigger>
                        </TabsList>

                        <TabsContent value="text" className="space-y-4">
                            <div className='grid gap-2'>
                                <Label htmlFor='name-prefix'>钱包名称前缀</Label>
                                <Input
                                    id='name-prefix'
                                    placeholder='钱包名称前缀 (例如: Wallet)'
                                    value={namePrefix}
                                    onChange={(e) => setNamePrefix(e.target.value)}
                                />
                            </div>
                            <div className='grid gap-2'>
                                <Label htmlFor='private-keys'>私钥列表</Label>
                                <Textarea
                                    id='private-keys'
                                    placeholder='每行输入一个私钥&#10;例如:&#10;5J1F7GHaDxBsqt9VDq...&#10;KwYN87LT3VGAqVw4c...'
                                    value={textInput}
                                    onChange={(e) => setTextInput(e.target.value)}
                                    rows={8}
                                    className="font-mono text-sm"
                                />
                                <p className='text-sm text-muted-foreground'>
                                    每行输入一个私钥，系统会自动为每个钱包生成名称。<br/>
                                    支持 Base58、十六进制或数组格式的私钥。
                                </p>
                                {textInput && (
                                    <div className="text-sm">
                                        <span className="text-muted-foreground">检测到有效私钥: </span>
                                        <span className="font-medium text-green-600">{parsePrivateKeys(textInput).length}</span>
                                        {textInput.split('\n').filter(line => line.trim()).length !== parsePrivateKeys(textInput).length && (
                                            <span className="text-red-500 ml-2">
                                                ({textInput.split('\n').filter(line => line.trim()).length - parsePrivateKeys(textInput).length} 个无效)
                                            </span>
                                        )}
                                    </div>
                                )}
                            </div>
                        </TabsContent>

                        <TabsContent value="file" className="space-y-4">
                            <div className='grid gap-2'>
                                <Label htmlFor='name-prefix-file'>钱包名称前缀 (用于纯私钥文件)</Label>
                                <Input
                                    id='name-prefix-file'
                                    placeholder='钱包名称前缀 (例如: Wallet)'
                                    value={namePrefix}
                                    onChange={(e) => setNamePrefix(e.target.value)}
                                />
                            </div>
                            <div className='grid gap-2'>
                                <Label htmlFor='wallet-file'>选择文件</Label>
                                <Input
                                    id='wallet-file'
                                    type='file'
                                    accept='.csv,.xlsx,.xls,.txt'
                                    onChange={(e) => setSelectedFile(e.target.files?.[0] || null)}
                                />
                                <div className="flex flex-col gap-2">
                                    <p className='text-sm text-muted-foreground'>
                                        支持 CSV/XLSX 格式文件或纯文本文件
                                    </p>
                                    <div className="flex gap-2">
                                        <Button
                                            type="button"
                                            variant="outline"
                                            size="sm"
                                            onClick={() => downloadTemplate('csv')}
                                            className="flex items-center gap-1"
                                        >
                                            <Download className="h-3 w-3" />
                                            下载CSV模板
                                        </Button>
                                        <Button
                                            type="button"
                                            variant="outline"
                                            size="sm"
                                            onClick={() => downloadTemplate('xlsx')}
                                            className="flex items-center gap-1"
                                        >
                                            <Download className="h-3 w-3" />
                                            下载XLSX模板
                                        </Button>
                                    </div>
                                </div>
                            </div>
                        </TabsContent>
                    </Tabs>

                    {/* Import Progress */}
                    {importing && (
                        <Card>
                            <CardHeader>
                                <CardTitle className="text-sm">导入进度</CardTitle>
                            </CardHeader>
                            <CardContent>
                                <div className="space-y-2">
                                    <Progress value={importProgress} className="w-full" />
                                    <div className="flex justify-between text-sm text-muted-foreground">
                                        <span>进度: {Math.round(importProgress)}%</span>
                                        <span>成功: {importResults.success} | 失败: {importResults.failed}</span>
                                    </div>
                                </div>
                            </CardContent>
                        </Card>
                    )}

                    {/* Import Results */}
                    {importItems.length > 0 && (
                        <Card>
                            <CardHeader>
                                <CardTitle className="text-sm flex items-center gap-2">
                                    <List className="h-4 w-4" />
                                    导入列表 ({importItems.length} 个钱包)
                                </CardTitle>
                            </CardHeader>
                            <CardContent>
                                <div className="space-y-2 max-h-60 overflow-y-auto">
                                    {importItems.map((item, index) => (
                                        <div key={item.id} className="flex items-center justify-between p-3 border rounded">
                                            <div className="flex items-center gap-3 flex-1">
                                                {getStatusIcon(item.status)}
                                                <div className="flex-1">
                                                    <div className="flex items-center gap-2">
                                                        <span className="text-sm font-medium">{item.name}</span>
                                                        {item.tags && item.tags.length > 0 && (
                                                            <div className="flex gap-1">
                                                                {item.tags.slice(0, 3).map((tag, tagIndex) => (
                                                                    <Badge key={tagIndex} variant="outline" className="text-xs px-1 py-0">
                                                                        {tag}
                                                                    </Badge>
                                                                ))}
                                                                {item.tags.length > 3 && (
                                                                    <Badge variant="outline" className="text-xs px-1 py-0">
                                                                        +{item.tags.length - 3}
                                                                    </Badge>
                                                                )}
                                                            </div>
                                                        )}
                                                    </div>
                                                    <div className="text-xs text-muted-foreground mt-1">
                                                        {item.privateKey.substring(0, 8)}...{item.privateKey.substring(item.privateKey.length - 8)}
                                                    </div>
                                                </div>
                                            </div>
                                            <div className="flex items-center gap-2">
                                                {getStatusBadge(item.status)}
                                                {item.error && (
                                                    <span className="text-xs text-red-500" title={item.error}>
                                                        {item.error.substring(0, 20)}...
                                                    </span>
                                                )}
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </CardContent>
                        </Card>
                    )}
                </div>

                <DialogFooter>
                    <Button
                        onClick={handleBatchImport}
                        disabled={importing || !isValid()}
                    >
                        {importing ? '导入中...' : '开始批量导入'}
                    </Button>
                </DialogFooter>
            </DialogContent>
        </Dialog>
    )
}