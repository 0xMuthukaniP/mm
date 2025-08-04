import { createClient } from '@/utils/supabase/server'
import { WalletKeyPairUtils } from '@stardust-labs/shared'
import { Keypair } from '@solana/web3.js'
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
    const { serverRuntimeConfig } = getConfig() || { serverRuntimeConfig: {} }
    
    return {
        SECP256K1_PUBLIC_KEY: serverRuntimeConfig.SECP256K1_PUBLIC_KEY || '',
        SECP256K1_PRIVATE_KEY: serverRuntimeConfig.SECP256K1_PRIVATE_KEY || ''
    }
}

// Check if secp256k1 curve is supported
const isSecp256k1Supported = (): boolean => {
    try {
        crypto.createECDH('secp256k1')
        return true
    } catch (error) {
        console.error('secp256k1 curve is not supported:', error)
        return false
    }
}

// Initialize wallet utils with server runtime config
const initializeWalletUtils = (): { success: boolean; error?: string } => {
    try {
        if (!isSecp256k1Supported()) {
            return {
                success: false,
                error: 'secp256k1 curve is not supported in this environment'
            }
        }

        const config = getServerConfig()

        if (!config.SECP256K1_PUBLIC_KEY || !config.SECP256K1_PRIVATE_KEY) {
            return {
                success: false,
                error: 'Missing SECP256K1 encryption keys in server configuration'
            }
        }

        process.env.SECP256K1_PUBLIC_KEY = config.SECP256K1_PUBLIC_KEY
        process.env.SECP256K1_PRIVATE_KEY = config.SECP256K1_PRIVATE_KEY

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

// Encrypt mint keypair using the same encryption as wallets
const encryptMintKeypair = (keypair: Keypair): any => {
    const bs58 = require('bs58')
    
    // Use the same encryption method as wallets - convert to base58
    const { walletKeyPairEncrypted } = WalletKeyPairUtils.importWalletFromPrivateKey(
        bs58.encode(keypair.secretKey)
    )
    
    return walletKeyPairEncrypted
}

export async function GET(request: NextRequest) {
    try {
        const supabase = await createClient()
        
        // Verify user is authenticated
        const { data: userData, error: userError } = await supabase.auth.getUser()
        
        if (userError || !userData?.user) {
            return NextResponse.json(
                { error: 'Not authenticated' },
                { status: 401 }
            )
        }

        // Get all tokens for the authenticated user
        const { data: tokens, error } = await supabase
            .from('tokens')
            .select('*')
            .order('created_time', { ascending: false })

        if (error) {
            return NextResponse.json(
                { error: error.message },
                { status: 500 }
            )
        }

        return NextResponse.json({
            success: true,
            data: tokens
        })
    } catch (error: any) {
        console.error('GET /api/tokens error:', error)
        return NextResponse.json(
            { error: error.message || 'Internal server error' },
            { status: 500 }
        )
    }
}

export async function POST(request: NextRequest) {
    try {
        const { action, ...payload } = await request.json()

        // Initialize the wallet key pair utils for encryption
        const initResult = initializeWalletUtils()
        if (!initResult.success) {
            console.error('Wallet encryption initialization failed:', initResult.error)
            return NextResponse.json(
                { error: `Could not initialize encryption system. ${initResult.error}` },
                { status: 500 }
            )
        }

        const supabase = await createClient()
        
        // Verify user is authenticated
        const { data: userData, error: userError } = await supabase.auth.getUser()
        
        if (userError || !userData?.user) {
            return NextResponse.json(
                { error: 'Not authenticated' },
                { status: 401 }
            )
        }

        if (action === 'create') {
            const { name, symbol, description, image_base64, twitter, telegram, website } = payload

            // Validate required fields
            if (!name || !symbol) {
                return NextResponse.json(
                    { error: 'Name and symbol are required' },
                    { status: 400 }
                )
            }

            // Generate mint keypair
            const mintKeypair = Keypair.generate()
            const mintPublicKey = mintKeypair.publicKey.toString()
            
            // Encrypt the mint private key
            const encryptedPrivateKey = encryptMintKeypair(mintKeypair)

            // Insert token into database
            const { data, error } = await supabase
                .from('tokens')
                .insert({
                    name,
                    symbol,
                    description: description || '',
                    image_base64,
                    twitter: twitter || '',
                    telegram: telegram || '',
                    website: website || '',
                    mint_public_key: mintPublicKey,
                    mint_private_key_encrypted: encryptedPrivateKey,
                    status: 'initialized',
                    user_id: userData.user.id
                })
                .select()
                .single()

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                data
            })
        }

        if (action === 'update') {
            const { id, ...updateData } = payload

            if (!id) {
                return NextResponse.json(
                    { error: 'Token ID is required' },
                    { status: 400 }
                )
            }

            // Remove fields that shouldn't be updated
            const allowedFields = ['name', 'symbol', 'description', 'image_base64', 'twitter', 'telegram', 'website']
            const filteredUpdateData = Object.keys(updateData)
                .filter(key => allowedFields.includes(key))
                .reduce((obj, key) => {
                    obj[key] = updateData[key]
                    return obj
                }, {} as any)

            const { data, error } = await supabase
                .from('tokens')
                .update(filteredUpdateData)
                .eq('id', id)
                .select()
                .single()

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                data
            })
        }

        if (action === 'delete') {
            const { id } = payload

            if (!id) {
                return NextResponse.json(
                    { error: 'Token ID is required' },
                    { status: 400 }
                )
            }

            const { error } = await supabase
                .from('tokens')
                .delete()
                .eq('id', id)

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                message: 'Token deleted successfully'
            })
        }

        if (action === 'upload_metadata') {
            const { id, createTokenParams } = payload

            if (!id || !createTokenParams) {
                return NextResponse.json(
                    { error: 'Token ID and metadata are required' },
                    { status: 400 }
                )
            }

            // Here we would implement the IPFS upload using the SDK
            // For now, we'll just simulate the metadata URI
            const metadataUri = `ipfs://Qm${Math.random().toString(36).substring(2, 15)}`

            const { data, error } = await supabase
                .from('tokens')
                .update({
                    metadata_uri: metadataUri
                })
                .eq('id', id)
                .select()
                .single()

            if (error) {
                return NextResponse.json(
                    { error: error.message },
                    { status: 500 }
                )
            }

            return NextResponse.json({
                success: true,
                data,
                metadata_uri: metadataUri
            })
        }

        return NextResponse.json(
            { error: 'Unknown action' },
            { status: 400 }
        )
    } catch (error: any) {
        console.error('POST /api/tokens error:', error)
        return NextResponse.json(
            { error: error.message || 'Internal server error' },
            { status: 500 }
        )
    }
}