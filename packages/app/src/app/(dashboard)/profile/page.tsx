import ProfileView from '@/components/pages/profile/profile-view'
import { createServerClient } from '@/lib/auth-server'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '用户资料',
  description: '管理您的个人资料和账户设置'
}

export default async function ProfilePage() {
  // Get the current user from the server
  const supabase = await createServerClient()
  const {
    data: { user }
  } = await supabase.auth.getUser()

  return <ProfileView user={user} />
}
