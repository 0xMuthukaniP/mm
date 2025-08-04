import { ReactNode } from 'react'

export default function AuthLayout({ children }: { children: ReactNode }) {
  return (
    <main className='min-h-screen bg-muted/40 flex items-center justify-center p-4'>
      {children}
    </main>
  )
}
