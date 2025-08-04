export function initFontPreference(): void {
  if (typeof window !== 'undefined') {
    // Only run on client-side
    const savedFont = localStorage.getItem('font-preference') || 'system'
    document.documentElement.setAttribute('data-font', savedFont)

    // Preload the font if it's the Source Han Serif font
    if (savedFont === 'sourcehan') {
      const fontLink = document.createElement('link')
      fontLink.href = '/fonts/SourceHanSerifSC.woff2'
      fontLink.rel = 'preload'
      fontLink.as = 'font'
      fontLink.type = 'font/woff2'
      fontLink.crossOrigin = 'anonymous'
      document.head.appendChild(fontLink)
    }
  }
}

/**
 * Hook to manage font preferences
 */
import { useEffect, useState } from 'react'

export function useFontPreference() {
  const [fontFamily, setFontFamily] = useState('system')

  useEffect(() => {
    // Load font preference from localStorage on component mount
    const savedFont = localStorage.getItem('font-preference') || 'system'
    setFontFamily(savedFont)
    document.documentElement.setAttribute('data-font', savedFont)
  }, [])

  const setFont = (font: 'system' | 'sourcehan') => {
    setFontFamily(font)
    document.documentElement.setAttribute('data-font', font)
    localStorage.setItem('font-preference', font)
  }

  return { fontFamily, setFont }
}
