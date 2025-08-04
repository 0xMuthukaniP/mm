'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { signIn } from '@/lib/auth'
import { Eye, EyeOff, Lock, Mail } from 'lucide-react'
import { useRouter } from 'next/navigation'
import { useState } from 'react'
import { toast } from 'sonner'

export default function SignInForm({ returnTo = '/dashboard' }: { returnTo?: string }) {
  const router = useRouter()
  // Decode the returnTo URL parameter if it's encoded
  const decodedReturnTo = returnTo ? decodeURIComponent(returnTo) : '/dashboard'

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setError(null)
    setIsLoading(true)

    try {
      const { data, error } = await signIn(email, password)

      if (error) {
        throw error
      }

      if (data?.user) {
        toast.success('登录成功', {
          description: '欢迎回来！'
        })
        window.location.href = decodedReturnTo || '/dashboard'
      }
    } catch (err: any) {
      setError(err?.message || '登录失败，请检查邮箱和密码')
      toast.error('登录失败', {
        description: err?.message || '请检查邮箱和密码'
      })
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className='flex min-h-screen items-center justify-center bg-muted/40 px-4'>
      <Card className='w-[90%] sm:w-[450px] md:w-[500px] h-auto'>
        <CardHeader className='space-y-2 text-center'>
          <CardTitle className='text-2xl font-bold'>欢迎回来</CardTitle>
          <CardDescription className='text-base'>请输入您的邮箱和密码登录</CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit} className='space-y-6'>
            {error && (
              <div className='rounded bg-destructive/15 p-3 text-sm text-destructive'>{error}</div>
            )}

            <div className='space-y-3'>
              <Label htmlFor='email'>邮箱</Label>
              <div className='relative'>
                <Mail className='absolute left-3 top-2.5 h-5 w-5 text-muted-foreground' />
                <Input
                  id='email'
                  type='email'
                  placeholder='your@email.com'
                  className='pl-10'
                  value={email}
                  onChange={e => setEmail(e.target.value)}
                  required
                />
              </div>
            </div>

            <div className='space-y-3'>
              <div className='flex items-center justify-between'>
                <Label htmlFor='password'>密码</Label>
              </div>
              <div className='relative'>
                <Lock className='absolute left-3 top-2.5 h-5 w-5 text-muted-foreground' />
                <Input
                  id='password'
                  type={showPassword ? 'text' : 'password'}
                  placeholder='••••••••'
                  className='pl-10'
                  value={password}
                  onChange={e => setPassword(e.target.value)}
                  required
                />
                <button
                  type='button'
                  className='absolute right-3 top-2.5 text-muted-foreground hover:text-foreground'
                  onClick={() => setShowPassword(!showPassword)}
                >
                  {showPassword ? <EyeOff className='h-5 w-5' /> : <Eye className='h-5 w-5' />}
                </button>
              </div>
            </div>

            <Button type='submit' className='w-full h-12 text-base' disabled={isLoading}>
              {isLoading ? '登录中...' : '登录'}
            </Button>

            <div className='text-center text-sm pt-2'>
              还没有账户?{' '}
              <a href='/signup' className='text-primary hover:underline'>
                注册账户
              </a>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  )
}
