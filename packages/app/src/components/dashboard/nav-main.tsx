'use client'
import { SidebarMenu, SidebarMenuButton, SidebarMenuItem } from '@/components/ui/sidebar'
import { cn } from '@/lib/utils'
import Link from 'next/link'
import { usePathname } from 'next/navigation'

export function NavMain({ items }: { items: any[] }) {
  const pathname = usePathname()

  return (
    <SidebarMenu>
      {items.map(item => {
        const isActive =
          pathname === item.url || (item.url !== '/' && pathname.startsWith(item.url))

        return (
          <SidebarMenuItem key={item.title}>
            <SidebarMenuButton
              asChild
              className={cn(
                'flex items-center gap-2',
                isActive &&
                  'bg-primary text-primary-foreground hover:bg-primary hover:text-primary-foreground'
              )}
            >
              <Link href={item.url}>
                {item.icon && <item.icon className='h-4 w-4' />}
                <span>{item.title}</span>
              </Link>
            </SidebarMenuButton>
          </SidebarMenuItem>
        )
      })}
    </SidebarMenu>
  )
}
