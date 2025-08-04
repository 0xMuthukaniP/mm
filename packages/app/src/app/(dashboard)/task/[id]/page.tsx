import { TaskDetailView } from '@/components/pages/task/task-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '任务详情',
  description: '星尘做市系统任务详情页面'
}

export default function TaskDetailPage() {
  return <TaskDetailView />
}
