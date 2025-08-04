import { FundsTransferView } from '@/components/pages/funds-transfer/funds-transfer-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '资金分配和转账 | 星尘做市系统',
  description: '星尘做市系统资金分配和转账功能'
}

export default function FundsTransferPage() {
  return <FundsTransferView />
}
