'use client'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Minus, Wrench } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'

type Position = {
  x: number
  y: number
}

type Size = {
  width: number
  height: number
}

type DebugPanelProps = {
  onFillReleaseForm?: (data: any) => Promise<void> | void
  isVisible?: boolean
  onToggleVisibility?: () => void
  walletGroups?: any[] // Add to receive wallet groups
}

const CORNER_THRESHOLD = 40 // px from edge to trigger corner snapping
const EDGE_PADDING = 20 // px padding from window edge
const MIN_SIZE = { width: 250, height: 200 }
const MAGNETIC_THRESHOLD = 80 // px distance to consider magnetic snapping

export function DebugPanel({
  onFillReleaseForm,
  isVisible = true,
  onToggleVisibility,
  walletGroups = []
}: DebugPanelProps) {
  const [position, setPosition] = useState<Position>({
    x: window.innerWidth - 240 - EDGE_PADDING,
    y: EDGE_PADDING
  })
  const [size, setSize] = useState<Size>({ width: 210, height: 300 })
  const [isDragging, setIsDragging] = useState(false)
  const [dragOffset, setDragOffset] = useState<Position>({ x: 0, y: 0 })
  const [isCollapsed, setIsCollapsed] = useState(false)
  // Track if the user has moved significantly during drag
  const [hasMoved, setHasMoved] = useState(false)
  // Track if we're allowed to use magnetic effect (can be disabled during dragging)
  const [allowMagnetic, setAllowMagnetic] = useState(true)

  const initialDragPos = useRef<Position | null>(null)
  const finalDragPos = useRef<Position | null>(null)
  const panelRef = useRef<HTMLDivElement>(null)

  const collapsedSize = { width: 40, height: 40 }
  const expandedSize = { width: 210, height: 105 } // Approximate height with content

  // Find default group in the same way as wallet-group-list.tsx
  const defaultGroup = walletGroups.find(
    g => g?.name?.includes('默认') || g?.name?.toLowerCase().includes('default')
  )

  // Test data for release form
  const testReleaseFormData = {
    tokenName: 'Market Maker Test',
    tokenSymbol: 'MMT',
    tokenDescription: 'This is a test token for market making operations on Solana',
    devWalletId: null,
    sniperWalletId: null,
    // Use the default group ID if available, otherwise use the first group or null
    sniperWalletGroupId: defaultGroup?.id || (walletGroups.length > 0 ? walletGroups[0].id : null),
    devBuyAmount: '0.001',
    sniperBuyAmount: '0.001',
    useJito: false,
    jitoFee: '0.0003'
  }

  // Keep panel in viewport whenever its state changes
  useEffect(() => {
    keepInViewport()
  }, [isCollapsed])

  // Keep panel in viewport
  const keepInViewport = () => {
    if (!panelRef.current) return

    const panelWidth = isCollapsed ? collapsedSize.width : expandedSize.width
    const panelHeight = isCollapsed ? collapsedSize.height : expandedSize.height

    let newX = position.x
    let newY = position.y

    // Right edge check
    if (newX + panelWidth > window.innerWidth - EDGE_PADDING) {
      newX = window.innerWidth - panelWidth - EDGE_PADDING
    }

    // Bottom edge check
    if (newY + panelHeight > window.innerHeight - EDGE_PADDING) {
      newY = window.innerHeight - panelHeight - EDGE_PADDING
    }

    // Left edge check
    if (newX < EDGE_PADDING) {
      newX = EDGE_PADDING
    }

    // Top edge check
    if (newY < EDGE_PADDING) {
      newY = EDGE_PADDING
    }

    if (newX !== position.x || newY !== position.y) {
      setPosition({ x: newX, y: newY })
    }
  }

  const startDragging = (e: React.MouseEvent) => {
    e.preventDefault() // Prevent text selection during drag

    if (!panelRef.current) return

    // Record initial position to calculate movement distance
    initialDragPos.current = { x: e.clientX, y: e.clientY }
    finalDragPos.current = null
    setHasMoved(false)

    // Disable magnetic effect at the start of dragging
    setAllowMagnetic(false)

    setIsDragging(true)
    const rect = panelRef.current.getBoundingClientRect()
    setDragOffset({
      x: e.clientX - rect.left,
      y: e.clientY - rect.top
    })
  }

  const stopDragging = () => {
    setIsDragging(false)

    // Check if we should apply magnetic snapping on mouse release
    if (finalDragPos.current && hasMoved) {
      // Determine if we should snap to a corner based on final position
      const isCloseToCorner = calculateDistanceToNearestCorner() < MAGNETIC_THRESHOLD

      if (isCloseToCorner) {
        snapToNearestCorner()
      }
    } else if (!hasMoved && isCollapsed) {
      // User clicked but didn't drag much - the click handler will handle expansion
    }

    // Re-enable magnetic effect after drag
    // We'll set a short timeout to avoid immediate snapping
    setTimeout(() => {
      setAllowMagnetic(true)
    }, 100)

    initialDragPos.current = null
    finalDragPos.current = null
  }

  const handleDrag = (e: MouseEvent) => {
    if (!isDragging || !initialDragPos.current) return

    // Always update final position to track where drag ended
    finalDragPos.current = { x: e.clientX, y: e.clientY }

    // Detect if user has moved significantly
    const moveDistance = Math.hypot(
      e.clientX - initialDragPos.current.x,
      e.clientY - initialDragPos.current.y
    )

    // Set hasMoved flag if movement is significant (more than 5px)
    if (moveDistance > 5) {
      setHasMoved(true)
    }

    let newX = e.clientX - dragOffset.x
    let newY = e.clientY - dragOffset.y

    // Prevent dragging outside viewport (with edge padding)
    const panelWidth = isCollapsed ? collapsedSize.width : expandedSize.width
    const panelHeight = isCollapsed ? collapsedSize.height : expandedSize.height

    newX = Math.max(EDGE_PADDING, Math.min(window.innerWidth - panelWidth - EDGE_PADDING, newX))
    newY = Math.max(EDGE_PADDING, Math.min(window.innerHeight - panelHeight - EDGE_PADDING, newY))

    setPosition({ x: newX, y: newY })
  }

  const calculateDistanceToNearestCorner = (): number => {
    if (!panelRef.current) return Infinity

    const panelWidth = isCollapsed ? collapsedSize.width : expandedSize.width
    const panelHeight = isCollapsed ? collapsedSize.height : expandedSize.height

    const distanceToTopLeft = Math.hypot(position.x - EDGE_PADDING, position.y - EDGE_PADDING)
    const distanceToTopRight = Math.hypot(
      window.innerWidth - position.x - panelWidth - EDGE_PADDING,
      position.y - EDGE_PADDING
    )
    const distanceToBottomLeft = Math.hypot(
      position.x - EDGE_PADDING,
      window.innerHeight - position.y - panelHeight - EDGE_PADDING
    )
    const distanceToBottomRight = Math.hypot(
      window.innerWidth - position.x - panelWidth - EDGE_PADDING,
      window.innerHeight - position.y - panelHeight - EDGE_PADDING
    )

    // Return the minimum distance
    return Math.min(
      distanceToTopLeft,
      distanceToTopRight,
      distanceToBottomLeft,
      distanceToBottomRight
    )
  }

  const snapToNearestCorner = () => {
    if (!panelRef.current || !allowMagnetic) return

    const panelWidth = isCollapsed ? collapsedSize.width : expandedSize.width
    const panelHeight = isCollapsed ? collapsedSize.height : expandedSize.height

    const distanceToTopLeft = Math.hypot(position.x - EDGE_PADDING, position.y - EDGE_PADDING)
    const distanceToTopRight = Math.hypot(
      window.innerWidth - position.x - panelWidth - EDGE_PADDING,
      position.y - EDGE_PADDING
    )
    const distanceToBottomLeft = Math.hypot(
      position.x - EDGE_PADDING,
      window.innerHeight - position.y - panelHeight - EDGE_PADDING
    )
    const distanceToBottomRight = Math.hypot(
      window.innerWidth - position.x - panelWidth - EDGE_PADDING,
      window.innerHeight - position.y - panelHeight - EDGE_PADDING
    )

    // Find the nearest corner
    const minDistance = Math.min(
      distanceToTopLeft,
      distanceToTopRight,
      distanceToBottomLeft,
      distanceToBottomRight
    )

    // Only snap if we're close to a corner
    if (minDistance < MAGNETIC_THRESHOLD) {
      if (minDistance === distanceToTopLeft) {
        setPosition({ x: EDGE_PADDING, y: EDGE_PADDING })
      } else if (minDistance === distanceToTopRight) {
        setPosition({ x: window.innerWidth - panelWidth - EDGE_PADDING, y: EDGE_PADDING })
      } else if (minDistance === distanceToBottomLeft) {
        setPosition({ x: EDGE_PADDING, y: window.innerHeight - panelHeight - EDGE_PADDING })
      } else {
        setPosition({
          x: window.innerWidth - panelWidth - EDGE_PADDING,
          y: window.innerHeight - panelHeight - EDGE_PADDING
        })
      }
    }
  }

  // Handle window resize to stay in viewport
  const handleResize = () => {
    keepInViewport()
  }

  // Handle collapsing separately from dragging
  const handleCollapsedClick = (e: React.MouseEvent) => {
    if (!hasMoved) {
      setIsCollapsed(false)
    }
  }

  // Handle toggle collapse state
  const toggleCollapse = (e: React.MouseEvent) => {
    e.stopPropagation()
    setIsCollapsed(!isCollapsed)
  }

  // Add global event listeners only once
  useEffect(() => {
    const mouseUpHandler = () => {
      if (isDragging) {
        stopDragging()
      }
    }

    const mouseMoveHandler = (e: MouseEvent) => {
      if (isDragging) {
        handleDrag(e)
      }
    }

    // Add event listeners to global window
    window.addEventListener('mouseup', mouseUpHandler)
    window.addEventListener('mousemove', mouseMoveHandler)

    // Remove event listeners on cleanup
    return () => {
      window.removeEventListener('mouseup', mouseUpHandler)
      window.removeEventListener('mousemove', mouseMoveHandler)
    }
  }, [isDragging, dragOffset, hasMoved, allowMagnetic, isCollapsed])

  useEffect(() => {
    window.addEventListener('resize', handleResize)
    return () => window.removeEventListener('resize', handleResize)
  }, [position, isCollapsed])

  // Initial check to keep in viewport
  useEffect(() => {
    keepInViewport()
  }, [])

  // Don't render if not visible
  if (!isVisible) return null

  return (
    <Card
      ref={panelRef}
      className={`fixed z-50 shadow-lg ${isCollapsed ? 'w-10 h-10' : ''}`}
      style={{
        left: `${position.x}px`,
        top: `${position.y}px`,
        width: isCollapsed ? collapsedSize.width : size.width,
        height: isCollapsed ? collapsedSize.height : 'auto',
        cursor: isDragging ? 'grabbing' : 'grab',
        opacity: 0.95,
        transition: isDragging ? 'none' : 'all 0.2s ease'
      }}
    >
      {isCollapsed ? (
        <div
          className='h-10 w-10 bg-primary rounded-md flex items-center justify-center text-white cursor-pointer shadow-md'
          onClick={handleCollapsedClick}
          onMouseDown={startDragging}
        >
          <Wrench className='h-5 w-5' />
        </div>
      ) : (
        <>
          <CardHeader
            className='py-2 px-3 flex flex-row items-center justify-between select-none'
            onMouseDown={startDragging}
          >
            <CardTitle className='text-sm font-medium text-primary'>调试面板</CardTitle>
            <Button
              variant='ghost'
              size='icon'
              className='h-6 w-6'
              onClick={toggleCollapse}
              title='最小化'
            >
              <Minus className='h-3 w-3' />
            </Button>
          </CardHeader>
          <CardContent className='py-2 px-3 space-y-2' onMouseDown={e => e.stopPropagation()}>
            <Button
              size='sm'
              variant='default'
              className='w-full text-xs font-medium'
              onClick={async () => {
                if (onFillReleaseForm) {
                  await onFillReleaseForm(testReleaseFormData)
                }
              }}
            >
              一键填充发币表单
            </Button>
          </CardContent>
        </>
      )}
    </Card>
  )
}
