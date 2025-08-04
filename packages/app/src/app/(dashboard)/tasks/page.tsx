import { TasksView } from '@/components/pages/tasks/tasks-view'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '任务列表',
  description: '星尘做市系统的任务管理功能'
}

export default function TasksPage() {
  return <TasksView />
}
