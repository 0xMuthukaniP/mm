import { NextRequest, NextResponse } from 'next/server'
import { getHeliusPriorityFees } from '@/lib/services/helius-priority-fee'
import { isValidSolanaNetwork } from '@/lib/network-validation'

/**
 * GET handler for priority fee recommendations
 * 
 * Query parameters:
 * - rpcEndpoint: RPC endpoint to query (required)
 * - network: Network type for validation (optional)
 * - accountKeys: Comma-separated account keys for targeted fee estimation (optional)
 * - lookbackSlots: Number of slots to look back for fee calculation (optional, default: 150)
 * - percentile: Percentile for fee calculation (optional, default: 50)
 */
export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url)
    const rpcEndpoint = searchParams.get('rpcEndpoint')
    const network = searchParams.get('network')
    const accountKeysParam = searchParams.get('accountKeys')
    const lookbackSlots = searchParams.get('lookbackSlots')
    const percentile = searchParams.get('percentile')

    if (!rpcEndpoint) {
      return NextResponse.json(
        { error: 'RPC endpoint is required' },
        { status: 400 }
      )
    }

    // Validate network if provided
    if (network && !isValidSolanaNetwork(network)) {
      return NextResponse.json(
        { error: 'Invalid network. Must be mainnet or devnet' },
        { status: 400 }
      )
    }

    // Parse account keys if provided
    const accountKeys = accountKeysParam 
      ? accountKeysParam.split(',').map(key => key.trim()).filter(Boolean)
      : undefined

    // Parse numeric parameters
    const options = {
      accountKeys,
      lookbackSlots: lookbackSlots ? parseInt(lookbackSlots) : undefined,
      percentile: percentile ? parseInt(percentile) : undefined
    }

    // Get priority fee recommendations
    const recommendations = await getHeliusPriorityFees(rpcEndpoint, options)

    return NextResponse.json({
      success: true,
      data: recommendations,
      metadata: {
        rpcEndpoint,
        network,
        options,
        timestamp: Date.now()
      }
    })
  } catch (error) {
    console.error('Error fetching priority fee recommendations:', error)
    
    return NextResponse.json(
      { 
        error: 'Failed to fetch priority fee recommendations',
        details: error instanceof Error ? error.message : 'Unknown error'
      },
      { status: 500 }
    )
  }
}

/**
 * POST handler for priority fee recommendations with custom parameters
 * 
 * Request body should contain:
 * {
 *   rpcEndpoint: string,
 *   network?: 'mainnet' | 'devnet',
 *   accountKeys?: string[],
 *   lookbackSlots?: number,
 *   percentile?: number
 * }
 */
export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const { rpcEndpoint, network, accountKeys, lookbackSlots, percentile } = body

    if (!rpcEndpoint) {
      return NextResponse.json(
        { error: 'RPC endpoint is required' },
        { status: 400 }
      )
    }

    // Validate network if provided
    if (network && !isValidSolanaNetwork(network)) {
      return NextResponse.json(
        { error: 'Invalid network. Must be mainnet or devnet' },
        { status: 400 }
      )
    }

    // Validate account keys if provided
    if (accountKeys && (!Array.isArray(accountKeys) || accountKeys.some(key => typeof key !== 'string'))) {
      return NextResponse.json(
        { error: 'accountKeys must be an array of strings' },
        { status: 400 }
      )
    }

    const options = {
      accountKeys,
      lookbackSlots,
      percentile
    }

    // Get priority fee recommendations
    const recommendations = await getHeliusPriorityFees(rpcEndpoint, options)

    return NextResponse.json({
      success: true,
      data: recommendations,
      metadata: {
        rpcEndpoint,
        network,
        options,
        timestamp: Date.now()
      }
    })
  } catch (error) {
    console.error('Error fetching priority fee recommendations:', error)
    
    return NextResponse.json(
      { 
        error: 'Failed to fetch priority fee recommendations',
        details: error instanceof Error ? error.message : 'Unknown error'
      },
      { status: 500 }
    )
  }
}