import { NextRequest, NextResponse } from 'next/server'
import { getTokenBalance } from '@stardust-labs/sdk'

export async function GET(request: NextRequest) {
  const searchParams = request.nextUrl.searchParams
  const address = searchParams.get('address')
  const mint = searchParams.get('mint')

  try {
    if (!address || !mint) {
      return NextResponse.json(
        { message: 'Address and mint parameters are required' },
        { status: 400 }
      )
    }

    // Get token balance using shared utility
    const balance = await getTokenBalance(address, mint, {
      network: 'mainnet'
    })

    // For display purposes, we'll assume 9 decimals for most tokens
    // In a production app, you might want to fetch the actual decimals
    const decimals = 9
    const formattedBalance = balance.toFixed(Math.min(decimals, 4))

    return NextResponse.json({
      mint,
      balance,
      decimals,
      formattedBalance
    })
  } catch (error: any) {
    console.error('Error fetching token balance:', error)
    
    // If there's an error, return 0 balance
    return NextResponse.json({
      mint: mint || '',
      balance: 0,
      decimals: 9,
      formattedBalance: '0'
    })
  }
}