'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { signUp } from '@/lib/auth'
import { Eye, EyeOff, Lock, Mail } from 'lucide-react'
import { useRouter } from 'next/navigation'
import { useState } from 'react'
import { toast } from 'sonner'

export default function SignUpForm({ returnTo = '/dashboard' }: { returnTo?: string }) {
  const router = useRouter()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setError(null)

    if (password !== confirmPassword) {
      setError('密码不匹配')
      return
    }

    setIsLoading(true)

    try {
      const { data, error } = await signUp(email, password)

      if (error) {
        throw error
      }

      if (data) {
        setSuccess(true)
        toast.success('注册成功', {
          description: '账户创建成功'
        })
        window.location.href = '/dashboard'
      }
    } catch (err: any) {
      setError(err?.message || '注册失败，请稍后重试')
      toast.error('注册失败', {
        description: err?.message
      })
    } finally {
      setIsLoading(false)
    }
  }

  if (success) {
    return null
  }

  return (
    <div className='flex min-h-screen items-center justify-center bg-muted/40 px-4'>
      <Card className='w-[90%] sm:w-[450px] md:w-[500px] h-auto'>
        <CardHeader className='space-y-2 text-center'>
          <CardTitle className='text-2xl font-bold'>创建账户</CardTitle>
          <CardDescription className='text-base'>输入您的信息以创建账户</CardDescription>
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
              <Label htmlFor='password'>密码</Label>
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
                  minLength={8}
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

            <div className='space-y-3'>
              <Label htmlFor='confirmPassword'>确认密码</Label>
              <div className='relative'>
                <Lock className='absolute left-3 top-2.5 h-5 w-5 text-muted-foreground' />
                <Input
                  id='confirmPassword'
                  type={showPassword ? 'text' : 'password'}
                  placeholder='••••••••'
                  className='pl-10'
                  value={confirmPassword}
                  onChange={e => setConfirmPassword(e.target.value)}
                  required
                />
              </div>
            </div>

            <Button type='submit' className='w-full h-12 text-base' disabled={isLoading}>
              {isLoading ? '注册中...' : '注册'}
            </Button>

            <div className='text-center text-sm pt-2'>
              已有账户?{' '}
              <a href='/signin' className='text-primary hover:underline'>
                登录
              </a>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  )
}
