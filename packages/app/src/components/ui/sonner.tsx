import { useTheme } from 'next-themes'
import { Toaster as Sonner } from 'sonner'

type ToasterProps = React.ComponentProps<typeof Sonner>

const Toaster = ({ ...props }: ToasterProps) => {
  const { theme = 'system' } = useTheme()

  return (
    <Sonner
      theme={theme as ToasterProps['theme']}
      className='toaster group'
      toastOptions={{
        classNames: {
          toast:
            'group toast group-[.toaster]:bg-background group-[.toaster]:text-foreground group-[.toaster]:border-border group-[.toaster]:shadow-lg',
          description: 'group-[.toast]:text-muted-foreground',
          actionButton: 'group-[.toast]:bg-primary group-[.toast]:text-primary-foreground',
          cancelButton: 'group-[.toast]:bg-muted group-[.toast]:text-muted-foreground',
          // These classes style the icons to use primary color
          success: '[&>div>.sonner-toast-icon]:text-primary',
          error: '[&>div>.sonner-toast-icon]:text-primary',
          warning: '[&>div>.sonner-toast-icon]:text-primary',
          info: '[&>div>.sonner-toast-icon]:text-primary',
          loading: '[&>div>.sonner-toast-icon]:text-primary',
          // Ensure default icons also match
          default: '[&>div>.sonner-toast-icon]:text-primary'
        }
      }}
      {...props}
    />
  )
}

export { Toaster }
