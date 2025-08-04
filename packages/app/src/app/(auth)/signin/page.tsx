import { requireGuest } from '@/lib/auth-server'
import { Metadata } from 'next'
import SignInForm from './signin-form'

export const metadata: Metadata = {
  title: '登录',
  description: '登录星尘做市系统账户'
}

export default async function SignInPage({
  searchParams
}: {
  searchParams: Promise<{ returnTo?: string }>
}) {
  // Server-side check if user is already authenticated
  await requireGuest()

  // Await the searchParams before using it
  const { returnTo } = await searchParams

  return <SignInForm returnTo={returnTo} />
}
