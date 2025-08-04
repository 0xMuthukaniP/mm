import { AppSidebar } from '@/components/dashboard/app-sidebar'
import { SiteHeader } from '@/components/dashboard/site-header'
import { SidebarInset, SidebarProvider } from '@/components/ui/sidebar'
import { requireAuth } from '@/lib/auth-server'
import { SupabaseProvider } from '@/providers/supabase-provider'
import { RootLayout } from '@/shared'
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: '星尘做市系统',
  description: 'Solana生态专业做市系统'
}

export default async function DashboardLayout({ children }: { children: React.ReactNode }) {
  // Secure the dashboard - redirect to signin if not authenticated
  await requireAuth()

  return (
    <SupabaseProvider>
      <RootLayout>
        <SidebarProvider>
          <AppSidebar variant='inset' />
          <SidebarInset>
            <SiteHeader />
            <div className='flex flex-1 flex-col'>
              <div className='@container/main flex flex-1 flex-col gap-2'>
                <div className='flex flex-col gap-4 py-4 md:gap-6 md:py-6'>{children}</div>
              </div>
            </div>
          </SidebarInset>
        </SidebarProvider>
      </RootLayout>
    </SupabaseProvider>
  )
}
