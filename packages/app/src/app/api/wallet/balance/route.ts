import { getSOLBalance, getTokenBalances, getMultipleSOLBalances } from '@stardust-labs/sdk';
import { NextRequest, NextResponse } from 'next/server';
import { initializeSDKNetwork } from '@/lib/sdk-network-init';

// Set cache headers for SSR optimization
export const dynamic = 'force-dynamic'; // Ensures the route is not statically optimized
export const revalidate = 30; // Revalidate the data every 30 seconds

/**
 * GET handler for wallet balance API
 * 
 * Query parameters:
 * - address: Wallet address to get balance for (required)
 * - network: Solana network to use (optional, defaults to 'mainnet', supports 'mainnet' or 'devnet')
 * - includeTokens: Whether to include token balances (optional, defaults to false)
 * - includeZeroBalances: Whether to include tokens with zero balance (optional, defaults to false)
 */
export async function GET(request: NextRequest) {
    try {
        // Initialize SDK with user's network configuration
        await initializeSDKNetwork();

        const searchParams = request.nextUrl.searchParams;

        // Get wallet address from query parameters
        const address = searchParams.get('address');
        if (!address) {
            return NextResponse.json(
                { error: 'Wallet address is required' },
                { status: 400 }
            );
        }

        // Get optional parameters
        const includeTokens = searchParams.get('includeTokens') === 'true';
        const includeZeroBalances = searchParams.get('includeZeroBalances') === 'true';

        // Get SOL balance using SDK (now uses user's configured network)
        const solBalance = await getSOLBalance(address);

        // Prepare response object
        const response: {
            address: string;
            solBalance: number;
            tokens?: Record<string, number>;
            timestamp: number;
        } = {
            address,
            solBalance,
            timestamp: Date.now()
        };

        // Include token balances if requested
        if (includeTokens) {
            const tokenBalances = await getTokenBalances(address, { 
                includeZeroBalances 
            });
            response.tokens = tokenBalances;
        }

        return NextResponse.json(response);
    } catch (error: any) {
        console.error('Error fetching wallet balance:', error);
        return NextResponse.json(
            {
                error: 'Failed to fetch wallet balance',
                message: error.message
            },
            { status: 500 }
        );
    }
}

/**
 * POST handler for batch wallet balance requests
 * 
 * Request body should contain:
 * {
 *   addresses: string[],  // Array of wallet addresses
 *   network?: 'mainnet' | 'devnet',
 *   includeTokens?: boolean,
 *   includeZeroBalances?: boolean
 * }
 */
export async function POST(request: NextRequest) {
    try {
        // Initialize SDK with user's network configuration
        await initializeSDKNetwork();

        const body = await request.json();

        // Validate request body
        if (!body.addresses || !Array.isArray(body.addresses) || body.addresses.length === 0) {
            return NextResponse.json(
                { error: 'Addresses array is required' },
                { status: 400 }
            );
        }

        // Get optional parameters
        const includeTokens = !!body.includeTokens;
        const includeZeroBalances = !!body.includeZeroBalances;

        // Limit batch size for performance reasons
        const addresses: string[] = body.addresses.slice(0, 50);

        // Get SOL balances in batch using SDK (now uses user's configured network)
        const solBalances = await getMultipleSOLBalances(addresses);

        // Get token balances if requested
        let tokenBalances: Record<string, Record<string, number>> = {};
        if (includeTokens) {
            const tokenBalancePromises = addresses.map(async (address) => {
                try {
                    const tokens = await getTokenBalances(address, { includeZeroBalances });
                    return { address, tokens };
                } catch (error: any) {
                    console.error(`Error fetching token balances for ${address}:`, error);
                    return { address, tokens: {} };
                }
            });
            
            const tokenResults = await Promise.all(tokenBalancePromises);
            tokenBalances = tokenResults.reduce((acc, { address, tokens }) => {
                acc[address] = tokens;
                return acc;
            }, {} as Record<string, Record<string, number>>);
        }

        // Construct the response
        const response: Record<string, { solBalance: number; tokens: Record<string, number> }> = {};

        for (const address of addresses) {
            response[address] = {
                solBalance: solBalances[address] || 0,
                tokens: includeTokens ? (tokenBalances[address] || {}) : {}
            };
        }

        return NextResponse.json({
            balances: response,
            timestamp: Date.now()
        });
    } catch (error: any) {
        console.error('Error fetching wallet balances:', error);
        return NextResponse.json(
            {
                error: 'Failed to fetch wallet balances',
                message: error.message
            },
            { status: 500 }
        );
    }
} 