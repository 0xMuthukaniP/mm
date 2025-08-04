import Link from 'next/link'

export default function NotFoundPage() {
  return (
    <div className='flex min-h-screen flex-col items-center justify-center'>
      <div className='space-y-4 text-center'>
        <h1 className='text-4xl font-bold'>404</h1>
        <h2 className='text-xl'>Page Not Found</h2>
        <p className='text-muted-foreground'>
          The page you are looking for doesn't exist or has been moved.
        </p>
        <div className='pt-4'>
          <Link
            href='/'
            className='rounded-md bg-primary px-4 py-2 text-primary-foreground hover:bg-primary/90'
          >
            Go Home
          </Link>
        </div>
      </div>
    </div>
  )
}
