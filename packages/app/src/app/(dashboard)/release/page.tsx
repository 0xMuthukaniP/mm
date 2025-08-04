import { ReleaseView } from '@/components/pages/release/release-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '代币发行',
  description: '星尘做市系统的代币创建与发行功能'
}

export default function ReleasePage() {
  return <ReleaseView />
}
