import { createServerClient } from '@/lib/auth-server'
import { getServerRpcEndpoint } from '@/lib/server-rpc-config'
import { isValidSolanaNetwork } from '@/lib/network-validation'
import { getTokenAccountsInfo } from '@stardust-labs/sdk'
import { SOLANA } from '@stardust-labs/shared'
import { NextRequest, NextResponse } from 'next/server'
import { PublicKey } from '@solana/web3.js'
import { canonicalPumpPoolPda } from '@stardust-labs/sdk/src/solana/pump-swap-sdk/pda'
import { initializeSDKNetwork } from '@/lib/sdk-network-init'
import { getTaskNetworkConfig, getUserRpcEndpoint } from '@/lib/network/server-network-service'

export async function POST(request: NextRequest) {
  try {
    // Initialize SDK with user's network configuration
    await initializeSDKNetwork()
    
    const supabase = await createServerClient()

    // Verify authentication
    const {
      data: { user },
      error: authError
    } = await supabase.auth.getUser()
    if (authError || !user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const body = await request.json()
    const { wallet_address, token_address, amount, slippage, is_buy } = body

    // Get user's network configuration
    const taskNetworkConfig = await getTaskNetworkConfig(user.id)
    const userRpcEndpoint = await getUserRpcEndpoint(user.id)

    // Validate required fields
    if (
      !wallet_address ||
      !token_address ||
      !amount ||
      slippage === undefined ||
      is_buy === undefined
    ) {
      return NextResponse.json(
        {
          error: 'Missing required fields: wallet_address, token_address, amount, slippage, is_buy'
        },
        { status: 400 }
      )
    }

    // Validate token address format (basic Solana address validation)
    if (!/^[1-9A-HJ-NP-Za-km-z]{32,44}$/.test(token_address)) {
      return NextResponse.json(
        { error: 'Invalid token address format. Please enter a valid Solana token address.' },
        { status: 400 }
      )
    }

    // Prevent using SOL mint address as token address
    if (token_address === SOLANA.SOL_MINT_ADDRESS) {
      return NextResponse.json(
        {
          error:
            'Cannot use SOL mint address as token address. Please enter a valid token address for AMM trading.'
        },
        { status: 400 }
      )
    }

    // Validate wallet address belongs to user
    const { data: wallet, error: walletError } = await supabase
      .from('wallets')
      .select('id, address')
      .eq('address', wallet_address)
      .eq('user_id', user.id)
      .single()

    if (walletError || !wallet) {
      return NextResponse.json({ error: 'Wallet not found or unauthorized' }, { status: 404 })
    }

    // Parse amount based on buy/sell mode
    let parsedAmount: number
    if (is_buy) {
      // For buy orders, amount should be in SOL, convert to lamports
      if (amount === 'ALL') {
        // TODO: Get wallet SOL balance and use all of it
        parsedAmount = 0.1 * 1_000_000_000 // 0.1 SOL in lamports
      } else {
        const solMatch = amount.match(/^(\d+(?:\.\d+)?)\s*sol$/i)
        if (solMatch) {
          const solAmount = parseFloat(solMatch[1])
          parsedAmount = solAmount * 1_000_000_000 // Convert SOL to lamports
          console.log(
            `[DEBUG] AMM Buy amount conversion: ${amount} -> ${solAmount} SOL -> ${parsedAmount} lamports`
          )
        } else {
          return NextResponse.json(
            { error: 'Invalid buy amount format. Use "X sol" or "ALL"' },
            { status: 400 }
          )
        }
      }
    } else {
      // For sell orders, amount should be percentage - need to get actual token balance
      let sellPercentage: number
      if (amount === '100%') {
        sellPercentage = 100
      } else {
        const percentMatch = amount.match(/^(\d+(?:\.\d+)?)%$/)
        if (percentMatch) {
          sellPercentage = parseFloat(percentMatch[1])
        } else {
          return NextResponse.json(
            { error: 'Invalid sell amount format. Use "X%" format' },
            { status: 400 }
          )
        }
      }

      // Get raw token amount for sell operation
      try {
        // Get token account info to get raw amount and decimals
        const tokenAccountsInfo = await getTokenAccountsInfo(wallet_address, {
          includeZeroBalances: false
        })

        // Find the token account for the specific mint
        const tokenAccount = tokenAccountsInfo.find(account => account.mint === token_address)

        if (!tokenAccount || tokenAccount.rawAmount === BigInt(0)) {
          return NextResponse.json(
            { error: 'No tokens found in wallet for this token address' },
            { status: 400 }
          )
        }

        // Calculate raw amount to sell based on percentage
        const rawTokenBalance = tokenAccount.rawAmount
        const sellAmountRaw =
          (rawTokenBalance * BigInt(Math.floor(sellPercentage * 100))) / BigInt(10000)

        if (sellAmountRaw <= BigInt(0)) {
          return NextResponse.json(
            { error: 'Calculated sell amount is zero or negative' },
            { status: 400 }
          )
        }

        // Convert to number for the task payload (SDK will convert back to BigInt)
        parsedAmount = Number(sellAmountRaw)

        console.log(
          `[DEBUG] AMM Sell amount calculation: ${sellPercentage}% of ${tokenAccount.amount} tokens (${rawTokenBalance} raw) = ${sellAmountRaw} raw tokens = ${parsedAmount}`
        )
      } catch (error) {
        console.error('Error calculating sell amount:', error)
        const errorMessage =
          error instanceof Error ? error.message : 'Failed to calculate sell amount'
        return NextResponse.json({ error: errorMessage }, { status: 400 })
      }
    }

    // Validate slippage (should be between 0 and 1)
    if (slippage < 0 || slippage > 1) {
      return NextResponse.json({ error: 'Slippage must be between 0 and 1' }, { status: 400 })
    }

    // Calculate canonical pump pool PDA for the token
    let poolAddress: string
    try {
      const tokenMint = new PublicKey(token_address)
      const [poolPda] = canonicalPumpPoolPda(tokenMint)
      poolAddress = poolPda.toString()
      console.log(`[DEBUG] Calculated pool address for token ${token_address}: ${poolAddress}`)
    } catch (error) {
      console.error('Error calculating pool address:', error)
      return NextResponse.json(
        { error: 'Failed to calculate pool address for token' },
        { status: 400 }
      )
    }

    // Create pump AMM swap task
    const taskPayload = {
      task_type: 'pump-amm-swap',
      priority: 1,
      req: {
        wallet_address,
        pool_address: poolAddress,
        from_mint_address: is_buy ? SOLANA.SOL_MINT_ADDRESS : token_address,
        to_mint_address: is_buy ? token_address : SOLANA.SOL_MINT_ADDRESS,
        amount: parsedAmount,
        amount_type: 'input',
        swap_direction: is_buy ? 'buy' : 'sell',
        slippage,
        use_base_amount: !is_buy
      }
    }

    // Create initial state with request payload
    const initialState = {
      status: 'SUBMITTED',
      timestamp: Date.now(),
      req: taskPayload.req,
      res: null,
      logs: [
        {
          level: 'info',
          message: 'Pump AMM swap task created',
          timestamp: Date.now(),
          context: {
            task_type: taskPayload.task_type,
            wallet_address,
            token_address,
            amount: parsedAmount,
            is_buy
          }
        }
      ]
    }

    // Create task using the create_task_with_states function
    const { data: task, error: taskError } = await supabase.rpc('create_task_with_states', {
      p_type: taskPayload.task_type,
      p_priority: taskPayload.priority,
      p_metadata: {
        description: `Pump AMM swap: ${is_buy ? 'Buy' : 'Sell'} ${token_address}`,
        wallet_address,
        token_address,
        amount: parsedAmount,
        slippage,
        is_buy,
        rpc_endpoint: userRpcEndpoint,
        network_config: taskNetworkConfig
      },
      p_max_retries: 3,
      p_dependencies: [],
      p_initial_states: [initialState]
    })

    if (taskError) {
      console.error('Error creating pump AMM swap task:', taskError)
      return NextResponse.json({ error: 'Failed to create AMM trading task' }, { status: 500 })
    }

    return NextResponse.json({
      success: true,
      task_id: task,
      message: `AMM ${is_buy ? 'Buy' : 'Sell'} order submitted successfully`
    })
  } catch (error) {
    console.error('Error in AMM swap API:', error)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
