import { AuthProvider } from '@/components/auth/auth-provider'
import { NetworkProvider } from '@/components/providers/network-provider'
import { QueryProvider } from '@/providers/query-provider'
import type { Metadata, Viewport } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'

const inter = Inter({ subsets: ['latin'] })

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  maximumScale: 1,
  userScalable: false,
  themeColor: [
    { media: '(prefers-color-scheme: light)', color: '#ffffff' },
    { media: '(prefers-color-scheme: dark)', color: '#09090b' }
  ]
}

export const metadata: Metadata = {
  title: {
    template: '%s | 星尘做市',
    default: '星尘做市'
  },
  description:
    'Dust delivers enterprise-level dynamic content personalization in real-time. Transform your digital marketing with AI-powered individualized experiences across all channels.',
  metadataBase: new URL('https://dust.ai'),
  alternates: {
    canonical: '/'
  },
  openGraph: {
    title: '星尘做市',
    description:
      'Dust delivers enterprise-level dynamic content personalization in real-time. Transform your digital marketing with AI-powered individualized experiences across all channels.',
    url: 'https://dust.ai',
    siteName: 'Dust',
    images: [
      {
        url: 'https://dust.ai/og-image.png',
        width: 1600,
        height: 840,
        alt: '星尘做市'
      }
    ],
    type: 'website'
  },
  icons: {
    icon: [
      { url: '/favicon.ico', sizes: '48x48' },
      { url: '/android-chrome-192x192.png', sizes: '192x192', type: 'image/png' },
      { url: '/android-chrome-512x512.png', sizes: '512x512', type: 'image/png' }
    ],
    apple: [{ url: '/apple-touch-icon.png', sizes: '180x180', type: 'image/png' }],
    other: [
      {
        rel: 'icon',
        url: '/favicon.ico',
        sizes: '48x48',
        type: 'image/x-icon'
      }
    ]
  },
  manifest: '/site.webmanifest'
}

export default function RootLayout({
  children
}: Readonly<{
  children: React.ReactNode
}>) {
  return (
    <html lang='en' suppressHydrationWarning>
      <head>
        <script
          type='application/ld+json'
          dangerouslySetInnerHTML={{
            __html: JSON.stringify({
              '@context': 'https://schema.org',
              '@type': 'SoftwareApplication',
              name: '星尘做市',
              url: 'https://dust.ai',
              logo: 'https://dust.ai/logo.svg',
              description: 'Dust is a market maker for solana',
              image: 'https://dust.ai/og-image.png',
              screenshot: 'https://dust.ai/og-image.png',
              operatingSystem: 'Web browser',
              offers: {
                '@type': 'Offer',
                price: '29',
                priceCurrency: 'USD',
                priceValidUntil: '2025-12-31'
              },
              aggregateRating: {
                '@type': 'AggregateRating',
                ratingValue: '4.8',
                ratingCount: '150'
              },
              author: {
                '@type': 'Organization',
                name: 'Dust',
                url: 'https://dust.ai'
              }
            })
          }}
        />
      </head>
      <body className={inter.className}>
        <AuthProvider>
          <NetworkProvider>
            <QueryProvider>
              {children}
            </QueryProvider>
          </NetworkProvider>
        </AuthProvider>
      </body>
    </html>
  )
}
