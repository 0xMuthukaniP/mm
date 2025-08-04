import { createClient } from '@/utils/supabase/server'
import { WalletKeyPairUtils } from '@stardust-labs/shared'
import * as crypto from 'crypto'
import getConfig from 'next/config'
import { NextRequest, NextResponse } from 'next/server'

// Type definition for server runtime config
interface ServerRuntimeConfig {
    SECP256K1_PUBLIC_KEY: string
    SECP256K1_PRIVATE_KEY: string
}

/**
 * Get server-side runtime configuration
 */
function getServerConfig(): ServerRuntimeConfig {
    // Get the runtime config from Next.js
    const { serverRuntimeConfig } = getConfig() || { serverRuntimeConfig: {} }

    console.log('Server runtime config:', {
        hasPublicKey: !!serverRuntimeConfig.SECP256K1_PUBLIC_KEY,
        hasPrivateKey: !!serverRuntimeConfig.SECP256K1_PRIVATE_KEY
    })

    return {
        SECP256K1_PUBLIC_KEY: serverRuntimeConfig.SECP256K1_PUBLIC_KEY || '',
        SECP256K1_PRIVATE_KEY: serverRuntimeConfig.SECP256K1_PRIVATE_KEY || ''
    }
}

// Check if secp256k1 curve is supported in this environment
const isSecp256k1Supported = (): boolean => {
    try {
        crypto.createECDH('secp256k1')
        return true
    } catch (error) {
        console.error('secp256k1 curve is not supported in this environment:', error)
        return false
    }
}

// Initialize wallet utils with server runtime config
const initializeWalletUtils = (): { success: boolean; error?: string } => {
    try {
        // First check if the curve is supported
        if (!isSecp256k1Supported()) {
            return {
                success: false,
                error: 'secp256k1 curve is not supported in this environment'
            }
        }

        // Get server config and set environment variables
        const config = getServerConfig()

        // Check if we have the required keys
        if (!config.SECP256K1_PUBLIC_KEY || !config.SECP256K1_PRIVATE_KEY) {
            return {
                success: false,
                error: 'Missing SECP256K1 encryption keys in server configuration'
            }
        }

        // Set environment variables for WalletKeyPairUtils
        process.env.SECP256K1_PUBLIC_KEY = config.SECP256K1_PUBLIC_KEY
        process.env.SECP256K1_PRIVATE_KEY = config.SECP256K1_PRIVATE_KEY

        // Try to initialize
        const initialized = WalletKeyPairUtils.initialize()

        if (!initialized) {
            return {
                success: false,
                error: 'Failed to initialize WalletKeyPairUtils with the provided keys'
            }
        }

        return { success: true }
    } catch (error: any) {
        return {
            success: false,
            error: `Unexpected error initializing wallet utils: ${error.message}`
        }
    }
}

export async function POST(request: NextRequest) {
    try {
        // Parse request body
        const { action, name, groupId, privateKey, tags } = await request.json()

        // Initialize the wallet key pair utils
        const initResult = initializeWalletUtils()
        if (!initResult.success) {
            console.error('Wallet encryption initialization failed:', initResult.error)
            return NextResponse.json(
                { error: `Could not initialize wallet encryption system. ${initResult.error}` },
                { status: 500 }
            )
        }

        // Create Supabase client using the project's server utility
        const supabase = await createClient()
        console.log('Using server supabase client, checking auth...')

        // Verify user is authenticated
        const { data: userData, error: userError } = await supabase.auth.getUser()

        if (userError) {
            console.error('Authentication error:', userError)
            return NextResponse.json(
                { error: `Authentication failed: ${userError.message}` },
                { status: 401 }
            )
        }

        if (!userData || !userData.user) {
            console.error('No user data found in session')
            return NextResponse.json(
                { error: 'Not authenticated: No user session found' },
                { status: 401 }
            )
        }

        console.log('User authenticated:', {
            id: userData.user.id,
            email: userData.user.email
        })

        // Handle create wallet action
        if (action === 'create') {
            // Generate new Solana keypair
            const { address, walletKeyPairEncrypted } = WalletKeyPairUtils.createWalletKeyPair()

            // Insert wallet into database - ensure walletKeyPairEncrypted is passed as object (JSONB)
            const { data, error } = await supabase.rpc('insert_wallet_with_encrypted_key_pair', {
                p_address: address,
                p_name: name,
                p_wallet_group_id: groupId,
                p_wallet_key_pair_encrypted: typeof walletKeyPairEncrypted === 'string'
                    ? JSON.parse(walletKeyPairEncrypted)
                    : walletKeyPairEncrypted,
                p_tags: tags && tags.length > 0 ? tags : null
            })

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                data,
                address
            })
        }

        // Handle import wallet action
        if (action === 'import') {
            if (!privateKey) {
                return NextResponse.json(
                    { error: 'Private key is required' },
                    { status: 400 }
                )
            }

            // Import the wallet from private key
            const { address, walletKeyPairEncrypted } = WalletKeyPairUtils.importWalletFromPrivateKey(privateKey)

            // Insert wallet into database - ensure walletKeyPairEncrypted is passed as object (JSONB)
            const { data, error } = await supabase.rpc('insert_wallet_with_encrypted_key_pair', {
                p_address: address,
                p_name: name || null, // Allow empty name
                p_wallet_group_id: groupId,
                p_wallet_key_pair_encrypted: typeof walletKeyPairEncrypted === 'string'
                    ? JSON.parse(walletKeyPairEncrypted)
                    : walletKeyPairEncrypted,
                p_tags: tags && tags.length > 0 ? tags : null
            })

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                data,
                address
            })
        }

        // Handle batch import wallet action
        if (action === 'batchImport') {
            const { wallets, groupId: batchGroupId } = await request.json()
            
            if (!Array.isArray(wallets) || wallets.length === 0) {
                return NextResponse.json(
                    { error: 'Wallets array is required for batch import' },
                    { status: 400 }
                )
            }
            
            const results = []
            const errors = []
            
            for (const wallet of wallets) {
                try {
                    const { name, privateKey, tags } = wallet
                    
                    if (!privateKey) {
                        errors.push({ wallet, error: 'Private key is required' })
                        continue
                    }
                    
                    // Import the wallet from private key
                    const { address, walletKeyPairEncrypted } = WalletKeyPairUtils.importWalletFromPrivateKey(privateKey)
                    
                    // Insert wallet into database
                    const { data, error } = await supabase.rpc('insert_wallet_with_encrypted_key_pair', {
                        p_address: address,
                        p_name: name || null,
                        p_wallet_group_id: batchGroupId,
                        p_wallet_key_pair_encrypted: typeof walletKeyPairEncrypted === 'string'
                            ? JSON.parse(walletKeyPairEncrypted)
                            : walletKeyPairEncrypted,
                        p_tags: tags && tags.length > 0 ? tags : null
                    })
                    
                    if (error) {
                        errors.push({ wallet, error: error.message })
                    } else {
                        results.push({ wallet, data, address })
                    }
                } catch (error: any) {
                    errors.push({ wallet, error: error.message })
                }
            }
            
            return NextResponse.json({
                success: true,
                imported: results.length,
                failed: errors.length,
                results,
                errors
            })
        }

        // Handle unknown action
        return NextResponse.json(
            { error: 'Unknown action' },
            { status: 400 }
        )
    } catch (error: any) {
        console.error('API route error:', error)
        return NextResponse.json(
            { error: error.message || 'Internal server error' },
            { status: 500 }
        )
    }
}