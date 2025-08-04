import { usePathname, useRouter } from 'next/navigation'
import { useCallback, useEffect } from 'react'

export const useScrollNavigation = () => {
    const router = useRouter()
    const pathname = usePathname()
    const isHomePage = pathname === '/'

    // Handle hash changes when coming from other pages
    useEffect(() => {
        if (!isHomePage) return
        const hash = window.location.hash
        if (hash) {
            const targetId = hash.replace('#', '')
            const element = document.getElementById(targetId)
            if (element) {
                // Small delay to ensure content is rendered
                setTimeout(() => {
                    element.scrollIntoView({ behavior: 'smooth' })
                    // Focus URL input if scrolling to product section
                    if (targetId === 'product') {
                        const urlInput = document.querySelector('input[type="url"]') as HTMLInputElement
                        if (urlInput) {
                            urlInput.focus()
                        }
                    }
                }, 100)
            }
        }
    }, [isHomePage])

    const scrollTo = useCallback((targetId: string) => {
        // Always update URL hash for consistency
        window.history.replaceState(null, '', `#${targetId}`)

        if (isHomePage) {
            const element = document.getElementById(targetId)
            if (element) {
                element.scrollIntoView({ behavior: 'smooth' })
                // Focus URL input if scrolling to product section
                if (targetId === 'product') {
                    setTimeout(() => {
                        const urlInput = document.querySelector('input[type="url"]') as HTMLInputElement
                        if (urlInput) {
                            urlInput.focus()
                        }
                    }, 100)
                }
            }
        } else {
            router.push(`/#${targetId}`)
        }
    }, [isHomePage, router])

    const scrollToTop = useCallback(() => {
        // Clear hash when scrolling to top
        window.history.replaceState(null, '', pathname)

        if (isHomePage) {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            })
        } else {
            router.push('/')
        }
    }, [isHomePage, router, pathname])

    return {
        scrollTo,
        scrollToTop,
        scrollToHome: () => scrollTo('product'),
        scrollToPricing: () => scrollTo('pricing'),
        scrollToFaq: () => scrollTo('faq'),
        scrollToFeatures: () => scrollTo('features'),
        isHomePage
    }
}