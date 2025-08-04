'use client'
import {
  SidebarFooter,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem
} from '@/components/ui/sidebar'
import { cn } from '@/lib/utils'
import Link from 'next/link'
import { usePathname } from 'next/navigation'

export function NavBottom({ items }: { items: any[] }) {
  const pathname = usePathname()

  return (
    <SidebarFooter>
      <SidebarMenu>
        {items.map(item => {
          return (
            <SidebarMenuItem key={item.title}>
              <SidebarMenuButton asChild className={cn('flex items-center gap-2')}>
                <Link href={item.url}>
                  {item.icon && <item.icon className='h-4 w-4' />}
                  <span>{item.title}</span>
                </Link>
              </SidebarMenuButton>
            </SidebarMenuItem>
          )
        })}
      </SidebarMenu>
    </SidebarFooter>
  )
}
