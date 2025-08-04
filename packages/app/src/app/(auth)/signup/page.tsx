import { requireGuest } from '@/lib/auth-server'
import { Metadata } from 'next'
import SignUpForm from './signup-form'

export const metadata: Metadata = {
  title: '注册',
  description: '创建星尘做市系统账户'
}

export default async function SignUpPage(props: { searchParams: Promise<{ returnTo?: string }> }) {
  const searchParams = await props.searchParams
  // Server-side check if user is already authenticated
  await requireGuest()

  return <SignUpForm returnTo={searchParams.returnTo} />
}
