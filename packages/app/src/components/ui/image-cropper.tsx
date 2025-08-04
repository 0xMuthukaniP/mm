'use client'

import { Button } from '@/components/ui/button'
import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { Slider } from '@/components/ui/slider'
import { ZoomIn, ZoomOut } from 'lucide-react'
import Image from 'next/image'
import React, { useCallback, useEffect, useRef, useState } from 'react'

interface ImageCropperProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  image: string | null
  onCropComplete: (croppedImageUrl: string) => void
  aspectRatio?: number
  outputSize?: number
}

export function ImageCropper({
  open,
  onOpenChange,
  image,
  onCropComplete,
  aspectRatio = 1,
  outputSize = 128
}: ImageCropperProps) {
  const [scale, setScale] = useState(1)
  const [position, setPosition] = useState({ x: 0, y: 0 })
  const [isDragging, setIsDragging] = useState(false)
  const [dragStart, setDragStart] = useState({ x: 0, y: 0 })
  const imageRef = useRef<HTMLImageElement>(null)
  const containerRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (open && image && imageRef.current) {
      // Reset position and scale when opening
      setPosition({ x: 0, y: 0 })
      setScale(1)
    }
  }, [open, image])

  const handleMouseDown = useCallback(
    (e: React.MouseEvent) => {
      e.preventDefault()
      setIsDragging(true)
      setDragStart({
        x: e.clientX - position.x,
        y: e.clientY - position.y
      })
    },
    [position]
  )

  const handleMouseMove = useCallback(
    (e: React.MouseEvent) => {
      if (isDragging && containerRef.current && imageRef.current) {
        const containerRect = containerRef.current.getBoundingClientRect()
        const imageWidth = imageRef.current.naturalWidth * scale
        const imageHeight = imageRef.current.naturalHeight * scale

        // Calculate new position
        const newX = e.clientX - dragStart.x
        const newY = e.clientY - dragStart.y

        // Apply position constraints
        const minX = containerRect.width - imageWidth
        const minY = containerRect.height - imageHeight

        setPosition({
          x: Math.min(0, Math.max(newX, minX)),
          y: Math.min(0, Math.max(newY, minY))
        })
      }
    },
    [isDragging, dragStart, scale]
  )

  const handleMouseUp = useCallback(() => {
    setIsDragging(false)
  }, [])

  useEffect(() => {
    if (isDragging) {
      window.addEventListener('mousemove', handleMouseMove as any)
      window.addEventListener('mouseup', handleMouseUp)
      return () => {
        window.removeEventListener('mousemove', handleMouseMove as any)
        window.removeEventListener('mouseup', handleMouseUp)
      }
    }
  }, [isDragging, handleMouseMove, handleMouseUp])

  const getCroppedImage = useCallback(() => {
    if (!imageRef.current || !containerRef.current) return null

    const canvas = document.createElement('canvas')
    const ctx = canvas.getContext('2d')
    if (!ctx) return null

    // Set output size
    canvas.width = outputSize
    canvas.height = outputSize

    // Get container dimensions
    const containerRect = containerRef.current.getBoundingClientRect()

    // Calculate crop area
    const cropSize = Math.min(containerRect.width, containerRect.height)
    const sourceX = (containerRect.width - cropSize) / 2 - position.x
    const sourceY = (containerRect.height - cropSize) / 2 - position.y
    const sourceSize = cropSize / scale

    // Draw cropped image
    ctx.drawImage(
      imageRef.current,
      sourceX / scale,
      sourceY / scale,
      sourceSize,
      sourceSize,
      0,
      0,
      outputSize,
      outputSize
    )

    return canvas.toDataURL('image/jpeg', 0.9)
  }, [position, scale, outputSize])

  const handleComplete = useCallback(() => {
    const croppedImageUrl = getCroppedImage()
    if (croppedImageUrl) {
      onCropComplete(croppedImageUrl)
      onOpenChange(false)
    }
  }, [getCroppedImage, onCropComplete, onOpenChange])

  const handleScaleChange = useCallback((value: number[]) => {
    setScale(value[0])
  }, [])

  if (!image) return null

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className='sm:max-w-md'>
        <DialogHeader>
          <DialogTitle>Crop Image</DialogTitle>
        </DialogHeader>
        <div className='flex flex-col space-y-4'>
          <div
            ref={containerRef}
            className='relative w-full h-64 overflow-hidden border rounded-md'
            style={{
              aspectRatio: String(aspectRatio),
              cursor: isDragging ? 'grabbing' : 'grab'
            }}
            onMouseDown={handleMouseDown}
          >
            {/* Overlay grid to show crop area */}
            <div className='absolute inset-0 z-10 pointer-events-none flex items-center justify-center'>
              <div
                className='border-2 border-white rounded-sm shadow-sm'
                style={{
                  width: `${
                    Math.min(
                      containerRef.current?.offsetWidth || 0,
                      containerRef.current?.offsetHeight || 0
                    ) - 2
                  }px`,
                  height: `${
                    Math.min(
                      containerRef.current?.offsetWidth || 0,
                      containerRef.current?.offsetHeight || 0
                    ) - 2
                  }px`
                }}
              />
            </div>

            {/* Image to be cropped */}
            <Image
              ref={imageRef}
              src={image}
              alt='Crop preview'
              className='absolute pointer-events-none'
              style={{
                transform: `translate(${position.x}px, ${position.y}px) scale(${scale})`,
                transformOrigin: 'top left'
              }}
              unoptimized
              fill
            />
          </div>

          <div className='flex items-center space-x-2'>
            <ZoomOut className='w-4 h-4' />
            <Slider
              value={[scale]}
              min={0.5}
              max={3}
              step={0.01}
              onValueChange={handleScaleChange}
              className='flex-1'
            />
            <ZoomIn className='w-4 h-4' />
          </div>

          <div className='flex justify-between'>
            <Button variant='outline' onClick={() => onOpenChange(false)}>
              Cancel
            </Button>
            <Button onClick={handleComplete}>Apply</Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  )
}
