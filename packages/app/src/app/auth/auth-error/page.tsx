import Link from 'next/link'

export default function AuthErrorPage() {
  return (
    <div className='flex flex-col items-center justify-center min-h-screen p-4 text-center'>
      <h1 className='text-3xl font-bold mb-4'>Authentication Error</h1>
      <p className='text-lg mb-6'>
        There was a problem with your authentication request. The link may have expired or is
        invalid.
      </p>
      <div className='space-y-4'>
        <Link
          href='/signin'
          className='block px-6 py-2 bg-primary text-white rounded-md hover:bg-primary/90 transition-colors'
        >
          Back to Sign In
        </Link>
        <Link href='/' className='block text-primary hover:underline'>
          Go to Home
        </Link>
      </div>
    </div>
  )
}
