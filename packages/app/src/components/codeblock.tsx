import { useState } from 'react'

export const CodeBlock = ({
  code,
  language = 'typescript'
}: {
  code: string
  language?: string
}) => {
  const [copied, setCopied] = useState(false)

  const handleCopy = async () => {
    await navigator.clipboard.writeText(code)
    setCopied(true)
    setTimeout(() => setCopied(false), 2000)
  }

  const formatCode = (code: string) => {
    return code
      .replace(/(["'`])(.*?)\1/g, '<span class="text-green-300">$1$2$1</span>') // strings
      .replace(
        /\b(const|let|var|function|return|import|export|from|await)\b/g,
        '<span class="text-purple-300">$1</span>'
      ) // keywords
      .replace(/\b(true|false|null|undefined)\b/g, '<span class="text-yellow-300">$1</span>') // literals
      .replace(/(-H|-X|-d|GET|POST|PUT|DELETE)/g, '<span class="text-blue-300">$1</span>') // HTTP methods and curl flags
      .replace(/(https?:\/\/[^\s]+)/g, '<span class="text-blue-200">$1</span>') // URLs
      .replace(/\{|\}|\[|\]/g, '<span class="text-yellow-200">$&</span>') // brackets
      .replace(/([\w-]+):/g, '<span class="text-blue-300">$1</span>:') // object keys with hyphens
      .split('\n')
      .join('\n')
  }

  return (
    <div className='relative font-mono text-sm rounded-lg overflow-hidden bg-slate-950 text-left'>
      <pre className='p-4 overflow-x-auto'>
        <code
          className='text-slate-100'
          dangerouslySetInnerHTML={{
            __html: formatCode(code)
          }}
        />
      </pre>
      <button
        onClick={handleCopy}
        className='absolute top-3 right-3 p-2 rounded-md transition-colors hover:bg-slate-800'
      >
        {copied ? (
          <svg
            className='w-5 h-5 text-green-500'
            fill='none'
            strokeWidth='2'
            stroke='currentColor'
            viewBox='0 0 24 24'
          >
            <path strokeLinecap='round' strokeLinejoin='round' d='M5 13l4 4L19 7' />
          </svg>
        ) : (
          <svg
            className='w-5 h-5 text-slate-400'
            fill='none'
            strokeWidth='2'
            stroke='currentColor'
            viewBox='0 0 24 24'
          >
            <path
              strokeLinecap='round'
              strokeLinejoin='round'
              d='M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z'
            />
          </svg>
        )}
      </button>
    </div>
  )
}
