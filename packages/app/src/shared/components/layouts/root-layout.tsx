'use client'
import { Toaster } from '@/components/ui/sonner'
import { ThemeProvider } from 'next-themes'
import { useEffect } from 'react'

interface WebsiteLayoutProps {
  children: React.ReactNode
  className?: string
}

export function RootLayout({ children, className }: WebsiteLayoutProps) {
  useEffect(() => {
    const savedFont = localStorage.getItem('font-preference') || 'system'
    document.documentElement.setAttribute('data-font', savedFont)
  }, [])

  return (
    <ThemeProvider attribute='class' defaultTheme='system' enableSystem>
      <div className='flex min-h-screen flex-col'>
        {children}
        <Toaster position='top-center' />
      </div>
    </ThemeProvider>
  )
}
