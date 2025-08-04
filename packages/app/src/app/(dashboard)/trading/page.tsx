import { TradingView } from '@/components/pages/trading/trading-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '代币交易',
  description: '星尘做市系统的代币交易与做市功能'
}

export default function TradingPage() {
  return <TradingView />
}
