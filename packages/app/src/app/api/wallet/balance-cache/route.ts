import { createClient } from '@/utils/supabase/server'
import { NextRequest, NextResponse } from 'next/server'

export const dynamic = 'force-dynamic'

/**
 * GET handler for cached wallet balances
 * 
 * Query parameters:
 * - network: Solana network ('mainnet' or 'devnet') 
 * - walletIds: Comma-separated list of wallet IDs (optional)
 */
export async function GET(request: NextRequest) {
    try {
        const supabase = await createClient()
        
        // Check authentication
        const { data: { user }, error: authError } = await supabase.auth.getUser()
        if (authError || !user) {
            return NextResponse.json(
                { error: 'Unauthorized' },
                { status: 401 }
            )
        }

        const searchParams = request.nextUrl.searchParams
        const network = searchParams.get('network') || 'mainnet'
        const walletIdsParam = searchParams.get('walletIds')
        
        if (!['mainnet', 'devnet'].includes(network)) {
            return NextResponse.json(
                { error: 'Invalid network parameter' },
                { status: 400 }
            )
        }

        const walletIds = walletIdsParam ? walletIdsParam.split(',') : null

        const { data, error } = await supabase.rpc('get_wallet_balances_by_network', {
            p_network: network,
            p_wallet_ids: walletIds
        })

        if (error) {
            console.error('Error fetching cached balances:', error)
            return NextResponse.json(
                { error: 'Failed to fetch cached balances', message: error.message },
                { status: 500 }
            )
        }

        return NextResponse.json({
            balances: data || [],
            network,
            timestamp: Date.now()
        })
    } catch (error: any) {
        console.error('Error in balance-cache GET:', error)
        return NextResponse.json(
            { error: 'Internal server error', message: error.message },
            { status: 500 }
        )
    }
}

/**
 * POST handler for storing wallet balances in cache
 * 
 * Request body should contain:
 * {
 *   balances: Array<{
 *     wallet_id: string,
 *     network: string,
 *     sol_balance: number,
 *     token_balances: Record<string, number>
 *   }>
 * }
 */
export async function POST(request: NextRequest) {
    try {
        const supabase = await createClient()
        
        // Check authentication
        const { data: { user }, error: authError } = await supabase.auth.getUser()
        if (authError || !user) {
            return NextResponse.json(
                { error: 'Unauthorized' },
                { status: 401 }
            )
        }

        const body = await request.json()

        if (!body.balances || !Array.isArray(body.balances)) {
            return NextResponse.json(
                { error: 'Invalid request body. Expected balances array.' },
                { status: 400 }
            )
        }

        // Validate balance records
        for (const balance of body.balances) {
            if (!balance.wallet_id || !balance.network || balance.sol_balance === undefined) {
                return NextResponse.json(
                    { error: 'Invalid balance record. Missing required fields.' },
                    { status: 400 }
                )
            }
            
            if (!['mainnet', 'devnet'].includes(balance.network)) {
                return NextResponse.json(
                    { error: 'Invalid network in balance record' },
                    { status: 400 }
                )
            }
        }

        const { error } = await supabase.rpc('batch_upsert_wallet_balances', {
            p_balances: body.balances
        })

        if (error) {
            console.error('Error storing wallet balances:', error)
            return NextResponse.json(
                { error: 'Failed to store wallet balances', message: error.message },
                { status: 500 }
            )
        }

        return NextResponse.json({
            success: true,
            message: `Successfully stored ${body.balances.length} balance records`,
            timestamp: Date.now()
        })
    } catch (error: any) {
        console.error('Error in balance-cache POST:', error)
        return NextResponse.json(
            { error: 'Internal server error', message: error.message },
            { status: 500 }
        )
    }
}

/**
 * DELETE handler for clearing cached balances
 * 
 * Query parameters:
 * - network: Network to clear ('mainnet' or 'devnet') (optional, clears all if not specified)
 * - walletIds: Comma-separated list of wallet IDs (optional, clears all if not specified)
 */
export async function DELETE(request: NextRequest) {
    try {
        const supabase = await createClient()
        
        // Check authentication
        const { data: { user }, error: authError } = await supabase.auth.getUser()
        if (authError || !user) {
            return NextResponse.json(
                { error: 'Unauthorized' },
                { status: 401 }
            )
        }

        const searchParams = request.nextUrl.searchParams
        const network = searchParams.get('network')
        const walletIdsParam = searchParams.get('walletIds')
        
        let query = supabase
            .from('wallet_balances')
            .delete()

        // Apply filters
        if (network) {
            if (!['mainnet', 'devnet'].includes(network)) {
                return NextResponse.json(
                    { error: 'Invalid network parameter' },
                    { status: 400 }
                )
            }
            query = query.eq('network', network)
        }

        if (walletIdsParam) {
            const walletIds = walletIdsParam.split(',')
            query = query.in('wallet_id', walletIds)
        }

        // Get user's wallet IDs first
        const { data: userWallets, error: walletError } = await supabase
            .from('wallets')
            .select('id')
            .eq('user_id', user.id)

        if (walletError) {
            return NextResponse.json(
                { error: 'Failed to fetch user wallets', message: walletError.message },
                { status: 500 }
            )
        }

        const userWalletIds = userWallets.map(w => w.id)
        
        // Ensure user can only delete their own wallet balances
        query = query.in('wallet_id', userWalletIds)

        const { error } = await query

        if (error) {
            console.error('Error deleting cached balances:', error)
            return NextResponse.json(
                { error: 'Failed to delete cached balances', message: error.message },
                { status: 500 }
            )
        }

        return NextResponse.json({
            success: true,
            message: 'Successfully cleared cached balances',
            timestamp: Date.now()
        })
    } catch (error: any) {
        console.error('Error in balance-cache DELETE:', error)
        return NextResponse.json(
            { error: 'Internal server error', message: error.message },
            { status: 500 }
        )
    }
}