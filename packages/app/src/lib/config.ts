import getConfig from 'next/config'

// Type definition for server runtime config
interface ServerRuntimeConfig {
    SECP256K1_PUBLIC_KEY: string
    SECP256K1_PRIVATE_KEY: string
}

/**
 * Get server-side runtime configuration
 * This should only be used in server components or API routes
 */
export function getServerConfig(): ServerRuntimeConfig {
    // Get the runtime config from Next.js
    const { serverRuntimeConfig } = getConfig() || { serverRuntimeConfig: {} }

    return {
        SECP256K1_PUBLIC_KEY: serverRuntimeConfig.SECP256K1_PUBLIC_KEY || '',
        SECP256K1_PRIVATE_KEY: serverRuntimeConfig.SECP256K1_PRIVATE_KEY || ''
    }
} 