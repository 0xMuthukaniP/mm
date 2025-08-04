#!/usr/bin/env bun
import dotenv from 'dotenv'
import fs from 'fs'
import path from 'path'
import { supabase } from '../common'

// 加载根目录的环境变量
dotenv.config({ path: path.resolve(process.cwd(), '../../.env') })

/**
 * 创建一个带有关联状态和日志的mock任务
 * 使用create_task_with_states_unsafe RPC函数而不是直接插入
 */
async function createMockTask() {
  try {
    // 创建初始日志
    const initialLogs = [
      {
        level: 'info',
        message: 'Mock single-pump-swap任务创建用于测试',
        context: {
          source: 'create-single-pump-swap-task.ts',
          created_by: 'service-script'
        }
      }
    ]

    // 代币地址示例（这些应该替换为实际的地址）
    const solAddress = 'So11111111111111111111111111111111111111112' // SOL的mint地址
    const targetTokenAddress = 'CqwNH9c9oggAhXyhp9CpgqNyNTYjNXk5MxwdmY7sJehv' // USDC的mint地址
    const walletAddress = '7nmbaPQovRYPzEHNLN7fzTZQ1HS4y6dRceC7h9sD4ex' // 钱包地址

    // 设置SinglePumpSwapParams
    const pumpSwapParams = {
      from: solAddress,
      target: targetTokenAddress,
      amount: 0.001, // 交易数量
      payer: walletAddress,
      slippage: 0.05, // 5%滑点
      buy: true // 设置为购买操作
    }

    // 设置优先级费用配置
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

    // 准备请求负载
    const requestPayload = {
      pump_swap_params: pumpSwapParams,
      priority_fee_config: priorityFeeConfig,
      wallet_address: [walletAddress]
    }

    // 准备初始状态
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
      p_type: 'single-pump-swap',
      p_priority: 5,
      p_metadata: {
        description: '单泵交换测试',
        script_type: 'single-pump-swap',
        rpc_endpoint: process.env.SOLANA_DEVNET_RPC_URL || 'https://api.devnet.solana.com',
        wallets: [walletAddress]
      },
      p_initial_states: JSON.stringify([initialState]),
      p_max_retries: 3,
      p_dependencies: []
    })

    if (rpcError) {
      console.error('创建任务时出错:', rpcError)
      throw rpcError
    }

    console.log('任务创建成功! 任务ID:', taskId)
    return taskId
  } catch (error) {
    console.error('createMockTask中出现意外错误:', error)
    throw error
  }
}

// 执行函数
;(async () => {
  try {
    const taskId = await createMockTask()
    process.exit(0)
  } catch (error) {
    console.error('脚本执行失败:', error)
    process.exit(1)
  }
})()
