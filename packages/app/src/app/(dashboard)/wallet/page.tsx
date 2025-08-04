import { WalletView } from '@/components/pages/wallet/wallet-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '钱包管理',
  description: '星尘做市系统的钱包分组、标签和资产管理'
}

export default function WalletPage() {
  return <WalletView />
}
