#!/usr/bin/env bun
import dotenv from 'dotenv'
import fs from 'fs'
import path from 'path'
import { getUserId, supabase } from '../common'

// Load environment variables from the root .env file
dotenv.config({ path: path.resolve(process.cwd(), '../../.env') })

/**
 * Convert an image file to base64 string
 */
async function imageToBase64(imagePath: string): Promise<string> {
  try {
    // Read the image file
    const imageBuffer = fs.readFileSync(imagePath)
    // Determine the MIME type from file extension
    const mimeType = imagePath.toLowerCase().endsWith('.png')
      ? 'image/png'
      : imagePath.toLowerCase().endsWith('.jpg') || imagePath.toLowerCase().endsWith('.jpeg')
      ? 'image/jpeg'
      : 'application/octet-stream'

    // Convert to base64 and return with data URL format
    return `data:${mimeType};base64,${imageBuffer.toString('base64')}`
  } catch (error) {
    console.error('Error converting image to base64:', error)
    throw error
  }
}

/**
 * Create a mock task with associated states and logs
 * This uses create_task_unsafe RPC function instead of direct insertion
 */
async function createMockTask() {
  try {
    // Read the token image and convert to base64
    const imagePath = path.resolve(process.cwd(), '../app/public/images/token.png')
    const iconBase64 = await imageToBase64(imagePath)

    // Create initial logs for the task
    const initialLogs = [
      {
        level: 'info',
        message: 'Mock task created for testing',
        context: {
          source: 'create-token-release-task.ts',
          created_by: 'service-script'
        }
      }
    ]

    const createTokenParams = {
      name: 'TestToken',
      symbol: 'TEST',
      description: 'Test token description',
      twitter: 'https://twitter.com/test',
      telegram: 'https://t.me/test',
      website: 'https://test.com',
      icon_base64: iconBase64,
      amount: 0.001,
      slippage: 0.05
    }
    const priorityFeeConfig = {
      priorityFee: {
        unitLimit: 1000000,
        unitPrice: 1000000
      },
      jitoConfig: {
        tipLamports: 1000000,
        useJito: false
      }
    }

    const devWalletAddress = '7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex'

    const requestPayload = {
      create_token_params: createTokenParams,
      priority_fee_config: priorityFeeConfig,
      dev_wallet_address: devWalletAddress,
      sniper_wallet_addresses: [devWalletAddress],
      amount: 0.001,
      slippage: 0.05
    }

    const initialState = {
      status: 'SUBMITTED',
      timestamp: Date.now(),
      req: requestPayload,
      logs: initialLogs
    }

    // 使用迁移文件中定义的测试用户ID
    const testUserId = 'd3fcdc48-f322-4816-9b7c-d65178511313'

    // 使用create_task_with_states_unsafe RPC创建任务
    const { data: taskId, error: rpcError } = await supabase.rpc('create_task_with_states_unsafe', {
      p_user_id: testUserId,
      p_type: 'token-release',
      p_priority: 5,
      p_metadata: {
        description: 'Mock task for testing token release',
        script_type: 'token-release',
        rpc_endpoint: process.env.SOLANA_DEVNET_RPC_URL || 'https://api.devnet.solana.com',
        wallets: [devWalletAddress]
      },
      p_initial_states: JSON.stringify([initialState]),
      p_max_retries: 3,
      p_dependencies: []
    })

    if (rpcError) {
      console.error('Error creating task:', rpcError)
      throw rpcError
    }

    console.log('Task created successfully! Task ID:', taskId)
    return taskId
  } catch (error) {
    console.error('Unexpected error in createMockTask:', error)
    throw error
  }
}

// Execute the function
;(async () => {
  try {
    const taskId = await createMockTask()
    process.exit(0)
  } catch (error) {
    console.error('Script failed:', error)
    process.exit(1)
  }
})()
