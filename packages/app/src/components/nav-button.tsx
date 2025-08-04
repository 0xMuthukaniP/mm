'use client'

import { useAuth } from '@/components/auth/auth-provider'
import { SignOutButton } from '@/components/auth/sign-out-button'
import {
  SidebarContent,
  SidebarGroup,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarSeparator
} from '@/components/ui/sidebar'
import { cn } from '@/lib/utils'
import { User } from 'lucide-react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import * as React from 'react'

interface NavBottomProps {
  items: {
    title: string
    url: string
    icon: React.ComponentType<{ className?: string }>
  }[]
}

export function NavBottom({ items, ...props }: NavBottomProps) {
  const pathname = usePathname()
  const { user } = useAuth()

  return (
    <div className='mt-auto'>
      <SidebarSeparator className='my-2' />
      <SidebarContent className='pb-8'>
        <SidebarGroup>
          <SidebarMenu>
            {/* Nav items */}
            {items.map(item => {
              const Icon = item.icon
              return (
                <SidebarMenuItem key={item.url}>
                  <SidebarMenuButton
                    asChild
                    className={cn(
                      'flex items-center gap-2 w-full',
                      pathname === item.url && 'bg-accent text-accent-foreground'
                    )}
                  >
                    <Link href={item.url}>
                      <Icon className='h-4 w-4' />
                      <span>{item.title}</span>
                    </Link>
                  </SidebarMenuButton>
                </SidebarMenuItem>
              )
            })}

            {/* User info */}
            <SidebarSeparator className='my-2' />
            <SidebarMenuItem>
              <div className='flex items-center justify-between w-full px-3 py-2'>
                <div className='flex items-center gap-2'>
                  <User className='h-5 w-5 text-muted-foreground' />
                  <div className='text-sm truncate max-w-[140px]'>{user?.email || '未登录'}</div>
                </div>
                <SignOutButton size='sm' variant='ghost' />
              </div>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarGroup>
      </SidebarContent>
    </div>
  )
}
