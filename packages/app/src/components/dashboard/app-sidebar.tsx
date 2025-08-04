'use client'
import IconLogo from '@/app/icon.svg'
import { useAuth } from '@/components/auth/auth-provider'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarSeparator
} from '@/components/ui/sidebar'
import { navigationRoutes } from '@/lib/constants/navigation'
import { User } from 'lucide-react'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import * as React from 'react'
import { NavBottom } from './nav-bottom'
import { NavMain } from './nav-main'

export function AppSidebar({ ...props }: React.ComponentProps<typeof Sidebar>) {
  const { user } = useAuth()
  const router = useRouter()
  const displayName = user?.user_metadata?.name || user?.email || '请登录'
  const avatarUrl = user?.user_metadata?.avatar_url

  // User authentication handler
  const handleUserClick = () => {
    if (!user) {
      router.push('/signin')
    } else {
      router.push('/profile')
    }
  }

  return (
    <Sidebar collapsible='offcanvas' className='h-screen' {...props}>
      <div className='flex flex-col h-full'>
        <SidebarHeader className='pointer-events-none user-select-none'>
          <SidebarMenu>
            <SidebarMenuItem>
              <SidebarMenuButton asChild className='data-[slot=sidebar-menu-button]:!p-1.5'>
                <a href='/'>
                  <Image src={IconLogo.src} alt='logo' width={24} height={24} className='rounded' />
                  <span className='text-base font-semibold'>星尘做市</span>
                </a>
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarHeader>
        <SidebarContent>
          {/* Overview Section */}
          <SidebarGroup>
            <SidebarGroupLabel>概览</SidebarGroupLabel>
            <NavMain items={navigationRoutes.navOverview} />
          </SidebarGroup>
          <SidebarSeparator className='my-2' />
          {/* Main Functions Section */}
          <SidebarGroup>
            <SidebarGroupLabel>功能</SidebarGroupLabel>
            <NavMain items={navigationRoutes.navMain} />
          </SidebarGroup>
        </SidebarContent>
        {/* Settings Section */}
        <NavBottom items={navigationRoutes.navBottom} />

        {/* User Profile Section */}
        <SidebarFooter>
          <SidebarMenu>
            <SidebarMenuItem>
              <SidebarMenuButton onClick={handleUserClick} className='flex items-center gap-2'>
                <div className='flex items-center'>
                  <Avatar className='h-8 w-8'>
                    {avatarUrl ? (
                      <AvatarImage src={avatarUrl} alt={displayName} />
                    ) : (
                      <AvatarFallback>
                        <User className='h-4 w-4 text-primary' />
                      </AvatarFallback>
                    )}
                  </Avatar>
                  <span className='ml-2 truncate max-w-[150px]'>{displayName}</span>
                </div>
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarFooter>
      </div>
    </Sidebar>
  )
}
