import { Connection, Keypair, PublicKey, Transaction, LAMPORTS_PER_SOL } from '@solana/web3.js'
import {
  createTransferInstruction,
  getAssociatedTokenAddress,
  getAccount,
  createAssociatedTokenAccountInstruction
} from '@solana/spl-token'
import { Task, WalletKeyPairUtils } from '@stardust-labs/shared'
import logger from '../utils/logger'
import { TaskHandler } from '../types'
import { updateTaskResult } from '../db/supabase'
import { heartbeatManager } from '../utils/heartbeat-manager'
import { createClient } from '@supabase/supabase-js'
import config from '../config'
import { 
  TransactionService, 
  TransactionMethod, 
  NetworkEnvironment,
  TransactionConfig
} from '@stardust-labs/sdk'

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key)

// Request payload types
export interface TokenTransferRequestPayload {
  source_wallet_address: string
  target_address: string
  amount: number // Amount in token units (considering decimals)
  token_address: string
  // Transaction acceleration configuration
  transaction_methods?: TransactionMethod[]
  jito_tip_lamports?: number
  bloxroute_config?: {
    auth_token?: string
    tip_lamports?: number
    front_running?: boolean
  }
  priority_fee_config?: {
    unit_limit?: number
    unit_price?: number
  }
}

// Response types
export interface TokenTransferResult {
  success: boolean
  tx_id?: string
  source_address?: string
  target_address?: string
  amount?: number
  token_address?: string
  error?: string
}

export class TokenTransferHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    logger.info(`开始执行代币转账任务`, { taskId: task.id })
    logger.setTaskId(task.id)

    try {
      // 启动心跳管理器
      await heartbeatManager.sendHeartbeat()

      // Parse request payload from the submitted state
      const submittedState = task.states.find(state => state.status === 'SUBMITTED')
      if (!submittedState) {
        throw new Error('No SUBMITTED state found for token transfer task')
      }

      const req = submittedState.req as TokenTransferRequestPayload
      if (!req) {
        throw new Error('Invalid request payload for token transfer task')
      }

      logger.info(`代币转账请求参数`, {
        taskId: task.id,
        sourceWallet: req.source_wallet_address,
        targetAddress: req.target_address,
        amount: req.amount,
        tokenAddress: req.token_address
      })

      // Log initial progress
      logger.info(`代币转账任务开始执行`, { taskId: task.id })

      const startTime = Date.now()

      // Execute the token transfer
      const result = await this.tokenTransferExecution(task, req)

      const endTime = Date.now()
      const executionTime = endTime - startTime

      if (result.success) {
        logger.info(`代币转账完成成功`, {
          taskId: task.id,
          duration: `${executionTime}ms`,
          txId: result.tx_id
        })

        const txIds = [result.tx_id].filter(Boolean)

        // Single unified status update - only update task result
        await updateTaskResult(
          task.id,
          'SUCCESS',
          100,
          {
            success_count: 1,
            failed_count: 0,
            tx_ids: txIds,
            execution_time: executionTime,
            source_address: result.source_address,
            target_address: result.target_address,
            amount: result.amount,
            token_address: result.token_address
          },
          {
            res: {
              success: true,
              txIds,
              source_address: result.source_address,
              target_address: result.target_address,
              amount: result.amount,
              token_address: result.token_address
            },
            logs: logger.getLogs()
          }
        )
      } else {
        const errorMessage = result.error || '代币转账失败'
        logger.error(`代币转账失败`, new Error(errorMessage), {
          taskId: task.id
        })

        // Throw error to let runner handle the status update
        throw new Error(`Token Transfer failed: ${errorMessage}`)
      }
    } catch (error) {
      logger.error(`代币转账任务执行失败`, error as Error, { taskId: task.id })
      
      // Re-throw the error to let the runner handle status updates consistently
      throw error
    }
  }

  private async tokenTransferExecution(
    task: Task,
    req: TokenTransferRequestPayload
  ): Promise<TokenTransferResult> {
    const initialWalletUtils = WalletKeyPairUtils.initialize()
    if (!initialWalletUtils) {
      throw new Error('Failed to initialize wallet utils')
    }

    // Get source wallet keypair
    const keypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([
      req.source_wallet_address
    ])
    if (keypairs.length !== 1) {
      throw new Error('Invalid number of keypairs found for source wallet address')
    }
    const sourceKeypair = keypairs[0]

    try {
      const connection = new Connection(task.metadata.rpc_endpoint!)

      // Validate addresses
      let targetPublicKey: PublicKey
      let tokenMintPublicKey: PublicKey

      try {
        targetPublicKey = new PublicKey(req.target_address)
        tokenMintPublicKey = new PublicKey(req.token_address)
      } catch (error) {
        return {
          success: false,
          error: '无效的钱包地址或代币地址格式'
        }
      }

      if (req.amount <= 0) {
        return {
          success: false,
          error: '转账金额必须大于0'
        }
      }

      logger.info(`准备代币转账交易`, {
        taskId: task.id,
        sourceAddress: req.source_wallet_address,
        targetAddress: req.target_address,
        tokenAddress: req.token_address,
        amount: req.amount
      })

      // Get associated token accounts
      const sourceTokenAccount = await getAssociatedTokenAddress(
        tokenMintPublicKey,
        sourceKeypair.publicKey
      )

      const targetTokenAccount = await getAssociatedTokenAddress(
        tokenMintPublicKey,
        targetPublicKey
      )

      // Create transaction
      const transaction = new Transaction()

      // Check if source token account exists, if not create it
      let sourceAccountInfo
      try {
        sourceAccountInfo = await getAccount(connection, sourceTokenAccount)
      } catch (error) {
        // Source account doesn't exist, add instruction to create it
        const createSourceAccountInstruction = createAssociatedTokenAccountInstruction(
          sourceKeypair.publicKey, // payer
          sourceTokenAccount,
          sourceKeypair.publicKey, // owner
          tokenMintPublicKey // mint
        )
        transaction.add(createSourceAccountInstruction)

        logger.info(`源代币账户不存在，将创建新账户`, {
          taskId: task.id,
          sourceTokenAccount: sourceTokenAccount.toString()
        })

        // After creating the account, it will have 0 balance
        // We need to return an error since there's nothing to transfer
        return {
          success: false,
          error: '源钱包中未找到此代币账户。请先向该钱包转入一些代币，或确认代币地址是否正确。'
        }
      }

      // Convert amount considering token decimals
      const tokenAmount = BigInt(
        Math.floor(
          req.amount *
            Math.pow(
              10,
              sourceAccountInfo.mint.toString() === tokenMintPublicKey.toString() ? 9 : 6
            )
        )
      ) // Default to 9 decimals for most tokens

      if (sourceAccountInfo.amount < tokenAmount) {
        return {
          success: false,
          error: `源钱包代币余额不足。当前余额: ${
            Number(sourceAccountInfo.amount) / Math.pow(10, 9)
          }，需要: ${req.amount}`
        }
      }

      // Check if target token account exists, if not create it
      let targetAccountInfo
      try {
        targetAccountInfo = await getAccount(connection, targetTokenAccount)
      } catch (error) {
        // Target account doesn't exist, add instruction to create it
        const createAccountInstruction = createAssociatedTokenAccountInstruction(
          sourceKeypair.publicKey, // payer
          targetTokenAccount,
          targetPublicKey, // owner
          tokenMintPublicKey // mint
        )
        transaction.add(createAccountInstruction)

        logger.info(`目标代币账户不存在，将创建新账户`, {
          taskId: task.id,
          targetTokenAccount: targetTokenAccount.toString()
        })
      }

      // Add transfer instruction
      const transferInstruction = createTransferInstruction(
        sourceTokenAccount,
        targetTokenAccount,
        sourceKeypair.publicKey,
        tokenAmount
      )
      transaction.add(transferInstruction)

      // Setup transaction service with network detection
      const transactionService = TransactionService.create(connection)

      // Prepare transaction configuration
      const transactionConfig: Partial<TransactionConfig> = {
        methods: req.transaction_methods || [TransactionMethod.RPC],
        commitment: 'confirmed',
        timeout: 30000,
        jitoTipLamports: req.jito_tip_lamports,
        ...(req.bloxroute_config && {
          bloxrouteConfig: {
            authToken: req.bloxroute_config.auth_token,
            tipLamports: req.bloxroute_config.tip_lamports,
            frontRunning: req.bloxroute_config.front_running
          }
        }),
        ...(req.priority_fee_config && {
          priorityFeeConfig: {
            priorityFee: {
              unitLimit: req.priority_fee_config.unit_limit || 250000,
              unitPrice: req.priority_fee_config.unit_price || 250000
            }
          }
        })
      }

      logger.info(`发送代币转账交易`, {
        taskId: task.id,
        sourceAddress: req.source_wallet_address,
        targetAddress: req.target_address,
        tokenAddress: req.token_address,
        amount: req.amount,
        methods: transactionConfig.methods
      })

      // Send transaction using TransactionService
      const result = await transactionService.sendTransaction(
        transaction,
        sourceKeypair.publicKey,
        [sourceKeypair],
        transactionConfig
      )

      if (!result.success) {
        return {
          success: false,
          error: `交易发送失败: ${result.error}`
        }
      }

      const signature = result.signature!

      logger.info(`代币转账交易已发送`, {
        taskId: task.id,
        signature,
        bundleId: result.bundleId,
        sourceAddress: req.source_wallet_address,
        targetAddress: req.target_address,
        tokenAddress: req.token_address,
        amount: req.amount
      })

      logger.info(`代币转账交易确认成功`, {
        taskId: task.id,
        signature,
        bundleId: result.bundleId,
        sourceAddress: req.source_wallet_address,
        targetAddress: req.target_address,
        tokenAddress: req.token_address,
        amount: req.amount
      })

      return {
        success: true,
        tx_id: signature,
        source_address: req.source_wallet_address,
        target_address: req.target_address,
        amount: req.amount,
        token_address: req.token_address
      }
    } catch (error) {
      logger.error(`代币转账执行错误`, error as Error, {
        taskId: task.id,
        sourceWallet: req.source_wallet_address,
        tokenAddress: req.token_address
      })

      const rawError = (error as Error).message
      return {
        success: false,
        error: this.translateErrorMessage(rawError)
      }
    }
  }

  /**
   * Translate common error messages to Chinese
   */
  private translateErrorMessage(errorMessage: string): string {
    const errorTranslations: { [key: string]: string } = {
      'Insufficient funds': '余额不足',
      'Invalid signature': '签名无效',
      'Transaction failed': '交易失败',
      'Blockhash not found': '区块哈希未找到',
      'Invalid account': '无效账户',
      'Account not found': '账户未找到',
      'Token account not found': '代币账户未找到',
      'Insufficient token balance': '代币余额不足',
      'Invalid mint': '无效的代币合约',
      'Network error': '网络错误',
      'RPC error': 'RPC连接错误'
    }

    for (const [english, chinese] of Object.entries(errorTranslations)) {
      if (errorMessage.includes(english)) {
        return chinese
      }
    }

    return errorMessage
  }

}

export default TokenTransferHandler
