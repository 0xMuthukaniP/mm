import { DashboardView } from '@/components/pages/dashboard/dashboard-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '仪表盘 | 星尘做市系统',
  description: '星尘做市系统仪表盘概览'
}

export default function DashboardPage() {
  return <DashboardView />
}
