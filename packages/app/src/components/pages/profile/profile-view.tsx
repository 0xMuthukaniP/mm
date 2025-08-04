'use client'

import { SignOutButton } from '@/components/auth/sign-out-button'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle
} from '@/components/ui/card'
import { ImageCropper } from '@/components/ui/image-cropper'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Popover, PopoverContent, PopoverTrigger } from '@/components/ui/popover'
import { Separator } from '@/components/ui/separator'
import { createClient, updatePassword } from '@/lib/auth'
import { User } from '@supabase/supabase-js'
import { Camera, Clock, Loader2, Lock, Mail, ShieldCheck, User as UserIcon } from 'lucide-react'
import { useState } from 'react'
import { toast } from 'sonner'

interface ProfileViewProps {
  user: User | null
}

export default function ProfileView({ user }: ProfileViewProps) {
  const [isEditing, setIsEditing] = useState(false)
  const [displayName, setDisplayName] = useState(user?.user_metadata?.name || '')
  const [avatarUrl, setAvatarUrl] = useState(user?.user_metadata?.avatar_url || '')
  const [isLoading, setIsLoading] = useState(false)
  const [tempImageUrl, setTempImageUrl] = useState<string | null>(null)
  const [isCropperOpen, setIsCropperOpen] = useState(false)

  // Password change state
  const [oldPassword, setOldPassword] = useState('')
  const [newPassword, setNewPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [isChangingPassword, setIsChangingPassword] = useState(false)
  const [passwordPopoverOpen, setPasswordPopoverOpen] = useState(false)

  // Format the date when the user created their account
  const createdAt = user?.created_at
    ? new Date(user.created_at).toLocaleString('zh-CN', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      })
    : '未知'

  // Format the date when the user last signed in
  const lastSignIn = user?.last_sign_in_at
    ? new Date(user.last_sign_in_at).toLocaleString('zh-CN', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      })
    : '未知'

  // Convert file to base64
  const fileToBase64 = (file: File): Promise<string> => {
    return new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.readAsDataURL(file)
      reader.onload = () => resolve(reader.result as string)
      reader.onerror = error => reject(error)
    })
  }

  // Handle initial avatar selection
  const handleAvatarSelect = async (e: React.ChangeEvent<HTMLInputElement>) => {
    if (!e.target.files || !e.target.files[0]) return

    const file = e.target.files[0]
    // Check file size (limit to 5MB)
    if (file.size > 5 * 1024 * 1024) {
      toast.error('头像文件太大，请选择 5MB 以下的图片')
      return
    }

    try {
      // Convert to base64 for preview
      const base64Image = await fileToBase64(file)
      setTempImageUrl(base64Image)
      setIsCropperOpen(true)
    } catch (error) {
      console.error('Error reading image:', error)
      toast.error('读取图片失败，请重试')
    }
  }

  // Handle cropped image
  const handleCroppedImage = async (croppedImageUrl: string) => {
    if (!user) return

    try {
      setIsLoading(true)
      const supabase = createClient()

      // Update user metadata with base64 image
      const { error: updateError } = await supabase.auth.updateUser({
        data: { avatar_url: croppedImageUrl }
      })

      if (updateError) throw updateError

      setAvatarUrl(croppedImageUrl)
      setTempImageUrl(null)
      toast.success('头像已更新')
    } catch (error) {
      console.error('Error updating avatar:', error)
      toast.error('更新头像失败，请重试')
    } finally {
      setIsLoading(false)
    }
  }

  // Save profile changes
  const handleSaveProfile = async () => {
    if (!user) return

    try {
      setIsLoading(true)
      const supabase = createClient()

      const { error } = await supabase.auth.updateUser({
        data: { name: displayName }
      })

      if (error) throw error

      setIsEditing(false)
      toast.success('个人资料已更新')
    } catch (error) {
      console.error('Error updating profile:', error)
      toast.error('更新资料失败，请重试')
    } finally {
      setIsLoading(false)
    }
  }

  // Handle password change
  const handlePasswordChange = async () => {
    if (newPassword !== confirmPassword) {
      toast.error('两次输入的密码不一致')
      return
    }

    if (newPassword.length < 6) {
      toast.error('密码长度必须至少为 6 个字符')
      return
    }

    try {
      setIsChangingPassword(true)

      // First verify old password by trying to reauthenticate
      const supabase = createClient()
      const { error: signInError } = await supabase.auth.signInWithPassword({
        email: user?.email || '',
        password: oldPassword
      })

      if (signInError) {
        toast.error('当前密码不正确')
        return
      }

      // Update password
      const { error } = await updatePassword(newPassword)

      if (error) throw error

      // Clear form
      setOldPassword('')
      setNewPassword('')
      setConfirmPassword('')
      setPasswordPopoverOpen(false)

      toast.success('密码已更新')
    } catch (error) {
      console.error('Error changing password:', error)
      toast.error('更新密码失败，请重试')
    } finally {
      setIsChangingPassword(false)
    }
  }

  if (!user) {
    return (
      <div className='container py-8 px-4 max-w-4xl mx-auto'>
        <Card>
          <CardHeader className='text-center'>
            <CardTitle>未登录</CardTitle>
            <CardDescription>请先登录以查看您的个人资料</CardDescription>
          </CardHeader>
          <CardFooter className='flex justify-center'>
            <Button asChild>
              <a href='/signin'>前往登录</a>
            </Button>
          </CardFooter>
        </Card>
      </div>
    )
  }

  return (
    <div className='container py-8 px-4 max-w-4xl mx-auto'>
      <div className='flex justify-between items-center mb-6'>
        <h1 className='text-3xl font-bold tracking-tight'>个人资料</h1>
        <SignOutButton />
      </div>

      <Separator className='mb-8' />

      <div className='grid grid-cols-1 gap-6 md:grid-cols-2'>
        {/* User Information Card */}
        <Card>
          <CardHeader>
            <CardTitle>账户信息</CardTitle>
            <CardDescription>查看和管理您的账户详情</CardDescription>
          </CardHeader>
          <CardContent className='space-y-4'>
            <div className='flex items-center space-x-4'>
              <div className='relative group'>
                <Avatar className='h-16 w-16 cursor-pointer'>
                  {avatarUrl ? (
                    <AvatarImage src={avatarUrl} alt={displayName || user.email} />
                  ) : (
                    <AvatarFallback>
                      <UserIcon className='h-8 w-8 text-primary' />
                    </AvatarFallback>
                  )}
                </Avatar>
                <label
                  htmlFor='avatar-upload'
                  className='absolute inset-0 flex items-center justify-center bg-black/40 rounded-full opacity-0 group-hover:opacity-100 cursor-pointer transition-opacity'
                >
                  {isLoading ? (
                    <Loader2 className='h-5 w-5 text-white animate-spin' />
                  ) : (
                    <Camera className='h-5 w-5 text-white' />
                  )}
                </label>
                <input
                  id='avatar-upload'
                  type='file'
                  className='hidden'
                  accept='image/*'
                  onChange={handleAvatarSelect}
                  disabled={isLoading}
                />
              </div>
              <div>
                <div className='font-medium'>{displayName || user.email}</div>
                <div className='text-sm text-muted-foreground'>{user.role || '用户'}</div>
              </div>
            </div>

            {/* Image Cropper Dialog */}
            <ImageCropper
              open={isCropperOpen}
              onOpenChange={setIsCropperOpen}
              image={tempImageUrl}
              onCropComplete={handleCroppedImage}
              outputSize={128}
              aspectRatio={1}
            />

            <div className='space-y-2'>
              <Label htmlFor='display-name'>显示名称</Label>
              {isEditing ? (
                <Input
                  id='display-name'
                  value={displayName}
                  onChange={e => setDisplayName(e.target.value)}
                  disabled={isLoading}
                />
              ) : (
                <div className='flex items-center space-x-2 h-10 px-3 py-2 border rounded-md text-sm'>
                  <UserIcon className='h-4 w-4 text-muted-foreground' />
                  <span>{displayName || '未设置'}</span>
                </div>
              )}
            </div>

            <div className='space-y-2'>
              <Label htmlFor='email'>邮箱</Label>
              <div className='flex items-center justify-between h-10 px-3 py-2 border rounded-md text-sm'>
                <div className='flex items-center space-x-2'>
                  <Mail className='h-4 w-4 text-muted-foreground' />
                  <span>{user.email}</span>
                </div>
                {user.email_confirmed_at && (
                  <div className='flex items-center space-x-1 text-green-500'>
                    <ShieldCheck className='h-4 w-4' />
                    <span>已验证</span>
                  </div>
                )}
              </div>
            </div>
          </CardContent>
          <CardFooter className='flex justify-end space-x-2'>
            {isEditing ? (
              <>
                <Button variant='outline' onClick={() => setIsEditing(false)} disabled={isLoading}>
                  取消
                </Button>
                <Button onClick={handleSaveProfile} disabled={isLoading}>
                  {isLoading && <Loader2 className='mr-2 h-4 w-4 animate-spin' />}
                  保存
                </Button>
              </>
            ) : (
              <Button onClick={() => setIsEditing(true)}>编辑资料</Button>
            )}
          </CardFooter>
        </Card>

        {/* Account Activity Card */}
        <Card>
          <CardHeader>
            <CardTitle>账户活动</CardTitle>
            <CardDescription>查看您的账户活动记录</CardDescription>
          </CardHeader>
          <CardContent className='space-y-4'>
            <div className='space-y-2'>
              <Label>账户创建时间</Label>
              <div className='flex items-center space-x-2 h-10 px-3 py-2 border rounded-md text-sm'>
                <Clock className='h-4 w-4 text-muted-foreground' />
                <span>{createdAt}</span>
              </div>
            </div>

            <div className='space-y-2'>
              <Label>上次登录时间</Label>
              <div className='flex items-center space-x-2 h-10 px-3 py-2 border rounded-md text-sm'>
                <Clock className='h-4 w-4 text-muted-foreground' />
                <span>{lastSignIn}</span>
              </div>
            </div>

            <div className='space-y-2'>
              <Label>账户状态</Label>
              <div className='flex items-center space-x-2 h-10 px-3 py-2 border rounded-md text-sm'>
                <ShieldCheck className='h-4 w-4 text-muted-foreground' />
                <span>{user.email_confirmed_at ? '已验证' : '未验证'}</span>
              </div>
            </div>
          </CardContent>
          <CardFooter>
            <Popover open={passwordPopoverOpen} onOpenChange={setPasswordPopoverOpen}>
              <PopoverTrigger asChild>
                <Button variant='outline' className='w-full'>
                  <Lock className='mr-2 h-4 w-4' />
                  修改密码
                </Button>
              </PopoverTrigger>
              <PopoverContent className='w-80 p-4'>
                <div className='space-y-4'>
                  <div className='text-center'>
                    <h3 className='font-medium'>修改密码</h3>
                    <p className='text-sm text-muted-foreground'>请输入您的当前密码和新密码</p>
                  </div>

                  <div className='space-y-2'>
                    <Label htmlFor='old-password'>当前密码</Label>
                    <Input
                      id='old-password'
                      type='password'
                      value={oldPassword}
                      onChange={e => setOldPassword(e.target.value)}
                      placeholder='输入当前密码'
                      disabled={isChangingPassword}
                    />
                  </div>

                  <div className='space-y-2'>
                    <Label htmlFor='new-password'>新密码</Label>
                    <Input
                      id='new-password'
                      type='password'
                      value={newPassword}
                      onChange={e => setNewPassword(e.target.value)}
                      placeholder='输入新密码'
                      disabled={isChangingPassword}
                    />
                  </div>

                  <div className='space-y-2'>
                    <Label htmlFor='confirm-password'>确认新密码</Label>
                    <Input
                      id='confirm-password'
                      type='password'
                      value={confirmPassword}
                      onChange={e => setConfirmPassword(e.target.value)}
                      placeholder='再次输入新密码'
                      disabled={isChangingPassword}
                    />
                  </div>

                  <div className='flex justify-end space-x-2'>
                    <Button
                      variant='outline'
                      onClick={() => setPasswordPopoverOpen(false)}
                      disabled={isChangingPassword}
                    >
                      取消
                    </Button>
                    <Button
                      onClick={handlePasswordChange}
                      disabled={
                        !oldPassword || !newPassword || !confirmPassword || isChangingPassword
                      }
                    >
                      {isChangingPassword && <Loader2 className='mr-2 h-4 w-4 animate-spin' />}
                      确认修改
                    </Button>
                  </div>
                </div>
              </PopoverContent>
            </Popover>
          </CardFooter>
        </Card>
      </div>

      {/* Logout Section */}
      <Card className='mt-6'>
        <CardHeader>
          <CardTitle>账户安全</CardTitle>
          <CardDescription>管理您的账户安全选项</CardDescription>
        </CardHeader>
        <CardContent className='space-y-4'>
          <div className='flex items-center justify-between'>
            <div>
              <h3 className='font-medium'>退出登录</h3>
              <p className='text-sm text-muted-foreground'>退出您的账户以保护您的信息安全</p>
            </div>
            <SignOutButton variant='destructive' />
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
