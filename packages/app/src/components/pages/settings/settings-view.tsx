'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Label } from '@/components/ui/label'
import { Switch } from '@/components/ui/switch'
import { AlertTriangle, BellRing, CloudCog, Key, Lock, Moon, Sun, Type, Wifi } from 'lucide-react'
import { useTheme } from 'next-themes'
import * as React from 'react'
import { toast } from 'sonner'

export function SettingsView() {
  const { theme, setTheme } = useTheme()
  const [isDarkMode, setIsDarkMode] = React.useState(theme === 'dark')
  const [apiKeyVisible, setApiKeyVisible] = React.useState(false)
  const [fontFamily, setFontFamily] = React.useState('system')

  const apiKey = 'sk_sol_dust_xxx...xx'

  React.useEffect(() => {
    setIsDarkMode(theme === 'dark')

    // Load font preference from localStorage on component mount
    const savedFont = localStorage.getItem('font-preference') || 'system'
    setFontFamily(savedFont)
    document.documentElement.setAttribute('data-font', savedFont)
  }, [theme])

  const handleThemeChange = (checked: boolean) => {
    setIsDarkMode(checked)
    setTheme(checked ? 'dark' : 'light')

    toast.success('主题已更改', {
      description: `已切换到${checked ? '深色' : '浅色'}模式`,
      duration: 2000
    })
  }

  const handleFontChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
    const newFont = e.target.value
    setFontFamily(newFont)
    document.documentElement.setAttribute('data-font', newFont)
    localStorage.setItem('font-preference', newFont)

    toast.success('字体已更改', {
      description: newFont === 'sourcehan' ? '已切换到思源宋体' : '已切换到系统字体',
      duration: 2000
    })
  }

  return (
    <div className='container px-6 space-y-6'>
      <div className='grid grid-cols-1 md:grid-cols-2 gap-6'>
        {/* Appearance Settings */}
        <Card>
          <CardHeader>
            <CardTitle>外观</CardTitle>
            <CardDescription>自定义应用程序界面的外观</CardDescription>
          </CardHeader>
          <CardContent className='space-y-4'>
            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-4'>
                {isDarkMode ? <Moon className='h-5 w-5' /> : <Sun className='h-5 w-5' />}
                <div>
                  <Label htmlFor='dark-mode'>深色模式</Label>
                  <p className='text-sm text-muted-foreground'>
                    {isDarkMode ? '启用深色主题' : '启用浅色主题'}
                  </p>
                </div>
              </div>
              <Switch id='dark-mode' checked={isDarkMode} onCheckedChange={handleThemeChange} />
            </div>
            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-4'>
                <Type className='h-5 w-5' />
                <div>
                  <Label htmlFor='system-font'>系统字体</Label>
                </div>
              </div>
              <select
                id='system-font'
                className='px-3 py-1.5 rounded border border-input bg-background'
                value={fontFamily}
                onChange={handleFontChange}
              >
                <option value='system'>跟随系统</option>
                <option value='sourcehan'>思源宋体</option>
              </select>
            </div>
          </CardContent>
        </Card>

        {/* Notification Settings */}
        <Card>
          <CardHeader>
            <CardTitle>通知设置</CardTitle>
            <CardDescription>管理系统通知和提醒</CardDescription>
          </CardHeader>
          <CardContent className='space-y-4'>
            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-4'>
                <BellRing className='h-5 w-5' />
                <div>
                  <Label htmlFor='trade-notifications'>交易通知</Label>
                  <p className='text-sm text-muted-foreground'>接收交易完成提醒</p>
                </div>
              </div>
              <Switch id='trade-notifications' defaultChecked={true} />
            </div>

            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-4'>
                <AlertTriangle className='h-5 w-5' />
                <div>
                  <Label htmlFor='error-alerts'>错误警报</Label>
                  <p className='text-sm text-muted-foreground'>当交易失败时接收警报</p>
                </div>
              </div>
              <Switch id='error-alerts' defaultChecked={true} />
            </div>
          </CardContent>
        </Card>

        {/* Security Settings */}
        <Card>
          <CardHeader>
            <CardTitle>安全设置</CardTitle>
            <CardDescription>管理密码和安全选项</CardDescription>
          </CardHeader>
          <CardContent className='space-y-4'>
            <div className='flex items-center justify-between'>
              <div className='flex items-center space-x-4'>
                <Lock className='h-5 w-5' />
                <div>
                  <Label>自动锁定</Label>
                  <p className='text-sm text-muted-foreground'>闲置时自动锁定系统</p>
                </div>
              </div>
              <select
                className='px-3 py-1.5 rounded border border-input bg-background'
                defaultValue='15'
              >
                <option value='5'>5 分钟</option>
                <option value='15'>15 分钟</option>
                <option value='30'>30 分钟</option>
                <option value='60'>1 小时</option>
                <option value='never'>从不</option>
              </select>
            </div>

            <Button variant='outline' className='w-full'>
              更改密码
            </Button>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
