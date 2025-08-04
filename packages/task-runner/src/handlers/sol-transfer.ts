import {
  Connection,
  Keypair,
  PublicKey,
  SystemProgram,
  Transaction,
  LAMPORTS_PER_SOL
} from '@solana/web3.js'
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
export interface SolTransferRequestPayload {
  source_wallet_address: string
  target_address?: string // For single transfer (backward compatibility)
  amount?: number // Amount in SOL (for single transfer)
  // New multi-recipient support
  recipients?: Array<{
    address: string
    amount: number // Amount in SOL
  }>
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
export interface SolTransferResult {
  success: boolean
  tx_id?: string
  source_address?: string
  target_address?: string // For single transfer
  amount_sol?: number // For single transfer
  // For multi-recipient transfers
  recipients?: Array<{
    address: string
    amount: number
  }>
  total_amount_sol?: number
  error?: string
  confirmation_failed?: boolean // New field for confirmation failure
}

export class SolTransferHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    logger.info(`开始执行SOL转账任务`, { taskId: task.id })
    logger.setTaskId(task.id)

    try {
      // 启动心跳管理器
      await heartbeatManager.sendHeartbeat()

      // Parse request payload from the submitted state
      const submittedState = task.states.find(state => state.status === 'SUBMITTED')
      if (!submittedState) {
        throw new Error('No SUBMITTED state found for SOL transfer task')
      }

      const req = submittedState.req as SolTransferRequestPayload
      if (!req) {
        throw new Error('Invalid request payload for SOL transfer task')
      }

      // Normalize request to determine transfer type
      const isMultiRecipient = req.recipients && req.recipients.length > 0
      const recipients = isMultiRecipient 
        ? req.recipients!
        : req.target_address && req.amount 
          ? [{ address: req.target_address, amount: req.amount }]
          : []

      if (recipients.length === 0) {
        throw new Error('No recipients specified for SOL transfer')
      }

      logger.info(`SOL转账请求参数`, {
        taskId: task.id,
        sourceWallet: req.source_wallet_address,
        recipientCount: recipients.length,
        isMultiRecipient,
        recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
      })

      // Log acceleration configuration details
      logger.info(`SOL转账加速配置详情`, {
        taskId: task.id,
        rpcEndpoint: task.metadata.rpc_endpoint,
        transactionMethods: req.transaction_methods || ['rpc'],
        priorityFeeConfig: req.priority_fee_config || 'default',
        jitoTipLamports: req.jito_tip_lamports || 'not set',
        bloxrouteConfig: req.bloxroute_config ? {
          authToken: req.bloxroute_config.auth_token ? '***SET***' : 'not set',
          tipLamports: req.bloxroute_config.tip_lamports,
          frontRunning: req.bloxroute_config.front_running
        } : 'not configured',
        hasAccelerationConfig: !!(req.transaction_methods || req.priority_fee_config || req.jito_tip_lamports || req.bloxroute_config)
      })

      // Log initial progress
      logger.info(`SOL转账任务开始执行`, { taskId: task.id })

      const startTime = Date.now()

      // Execute the SOL transfer
      const result = await this.solTransferExecution(task, req, recipients)

      const endTime = Date.now()
      const executionTime = endTime - startTime

      if (result.success) {
        logger.info(`SOL转账完成成功`, {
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
            success_count: result.recipients ? result.recipients.length : 1,
            failed_count: 0,
            tx_ids: txIds,
            execution_time: executionTime,
            source_address: result.source_address,
            target_address: result.target_address,
            amount_sol: result.amount_sol,
            total_amount_sol: result.total_amount_sol,
            recipients: result.recipients
          },
          {
            res: {
              success: true,
              txIds,
              source_address: result.source_address,
              target_address: result.target_address, 
              amount_sol: result.amount_sol,
              total_amount_sol: result.total_amount_sol,
              recipients: result.recipients
            },
            logs: logger.getLogs()
          }
        )
      } else {
        const errorMessage = result.error || 'SOL转账失败'
        logger.error(`SOL转账失败`, new Error(errorMessage), {
          taskId: task.id
        })

        // Throw error to let runner handle the status update
        throw new Error(`SOL Transfer failed: ${errorMessage}`)
      }
    } catch (error) {
      logger.error(`SOL转账任务执行失败`, error as Error, { taskId: task.id })
      
      // Re-throw the error to let the runner handle status updates consistently
      throw error
    }
  }

  private async solTransferExecution(
    task: Task,
    req: SolTransferRequestPayload,
    recipients: Array<{ address: string; amount: number }>
  ): Promise<SolTransferResult> {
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

      // Validate all recipient addresses and convert amounts
      const transferInstructions: Array<{
        instruction: any
        recipient: { address: string; amount: number }
        amountLamports: number
      }> = []
      
      let totalAmountLamports = 0

      for (const recipient of recipients) {
        // Validate recipient address
        let targetPublicKey: PublicKey
        try {
          targetPublicKey = new PublicKey(recipient.address)
        } catch (error) {
          return {
            success: false,
            error: `无效的目标钱包地址格式: ${recipient.address}`
          }
        }

        // Convert SOL amount to lamports
        const amountLamports = Math.floor(recipient.amount * LAMPORTS_PER_SOL)

        if (amountLamports <= 0) {
          return {
            success: false,
            error: `转账金额必须大于0: ${recipient.address} - ${recipient.amount} SOL`
          }
        }

        // Create transfer instruction
        const transferInstruction = SystemProgram.transfer({
          fromPubkey: sourceKeypair.publicKey,
          toPubkey: targetPublicKey,
          lamports: amountLamports
        })

        transferInstructions.push({
          instruction: transferInstruction,
          recipient,
          amountLamports
        })

        totalAmountLamports += amountLamports
      }

      const totalAmountSol = totalAmountLamports / LAMPORTS_PER_SOL

      logger.info(`准备SOL转账交易`, {
        taskId: task.id,
        sourceAddress: req.source_wallet_address,
        recipientCount: recipients.length,
        totalAmountSol,
        totalAmountLamports,
        recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
      })

      // Check source wallet balance
      const sourceBalance = await connection.getBalance(sourceKeypair.publicKey)
      
      // Get minimum rent exemption amount (minimum balance to keep account active)
      const rentExemption = await connection.getMinimumBalanceForRentExemption(0)
      
      // Calculate total required: transfer amount + transaction fees + rent exemption
      // Estimate higher fee for multi-instruction transaction
      const estimatedTxFee = 5000 + (recipients.length - 1) * 1000 // Base fee + extra per instruction
      const totalRequired = totalAmountLamports + estimatedTxFee + rentExemption
      
      if (sourceBalance < totalRequired) {
        const availableForTransfer = Math.max(0, sourceBalance - rentExemption - estimatedTxFee)
        return {
          success: false,
          error: `转账金额过大，会导致账户余额低于租金豁免要求。
当前余额: ${(sourceBalance / LAMPORTS_PER_SOL).toFixed(6)} SOL
租金豁免要求: ${(rentExemption / LAMPORTS_PER_SOL).toFixed(6)} SOL  
预估交易费: ${(estimatedTxFee / LAMPORTS_PER_SOL).toFixed(6)} SOL
最大可转账: ${(availableForTransfer / LAMPORTS_PER_SOL).toFixed(6)} SOL
请求转账总计: ${totalAmountSol} SOL`
        }
      }
      
      if (sourceBalance < totalAmountLamports) {
        return {
          success: false,
          error: `源钱包余额不足。当前余额: ${sourceBalance / LAMPORTS_PER_SOL} SOL，需要: ${totalAmountSol} SOL`
        }
      }

      // Create transaction with all transfer instructions
      const transaction = new Transaction()
      for (const transferData of transferInstructions) {
        transaction.add(transferData.instruction)
      }

      // Setup transaction service with network detection
      const transactionService = TransactionService.create(connection)

      // Prepare transaction configuration with enhanced defaults
      const transactionConfig: Partial<TransactionConfig> = {
        methods: req.transaction_methods || [TransactionMethod.RPC],
        commitment: 'confirmed',
        timeout: 60000, // Increased timeout to 60 seconds
        jitoTipLamports: req.jito_tip_lamports,
        ...(req.bloxroute_config && {
          bloxrouteConfig: {
            authToken: req.bloxroute_config.auth_token,
            tipLamports: req.bloxroute_config.tip_lamports,
            frontRunning: req.bloxroute_config.front_running
          }
        }),
        // Enhanced priority fees for better confirmation rates
        priorityFeeConfig: {
          priorityFee: {
            unitLimit: req.priority_fee_config?.unit_limit || 300000, // Increased default
            unitPrice: req.priority_fee_config?.unit_price || 50000   // Increased default to 0.00005 SOL per compute unit
          }
        }
      }

      // Log detailed transaction configuration before sending
      logger.info(`TransactionService配置详情`, {
        taskId: task.id,
        rpcEndpoint: task.metadata.rpc_endpoint,
        requestedMethods: transactionConfig.methods,
        commitment: transactionConfig.commitment,
        timeout: transactionConfig.timeout,
        jitoTipLamports: transactionConfig.jitoTipLamports,
        bloxrouteConfig: transactionConfig.bloxrouteConfig ? {
          hasAuthToken: !!transactionConfig.bloxrouteConfig.authToken,
          tipLamports: transactionConfig.bloxrouteConfig.tipLamports,
          frontRunning: transactionConfig.bloxrouteConfig.frontRunning
        } : 'not set',
        priorityFeeConfig: transactionConfig.priorityFeeConfig
      })

      logger.info(`发送SOL转账交易`, {
        taskId: task.id,
        sourceAddress: req.source_wallet_address,
        recipientCount: recipients.length,
        totalAmountSol,
        methods: transactionConfig.methods,
        recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
      })

      // Send transaction using TransactionService
      const result = await transactionService.sendTransaction(
        transaction,
        sourceKeypair.publicKey,
        [sourceKeypair],
        transactionConfig
      )

      if (!result.success) {
        // Enhanced error message with more details
        const errorDetails = typeof result.error === 'object' 
          ? JSON.stringify(result.error, null, 2)
          : (result.error || 'Unknown error')
          
        logger.error(`交易发送失败详情`, 
          result.error instanceof Error ? result.error : undefined, 
          {
            taskId: task.id,
            methods: transactionConfig.methods,
            priorityFee: transactionConfig.priorityFeeConfig,
            errorMessage: errorDetails,
            signature: result.signature // Log signature even if confirmation failed
          }
        )
        
        // If we have a signature but confirmation failed, still record the transaction
        if (result.signature) {
          logger.info(`交易已发送但确认失败，记录交易签名`, {
            taskId: task.id,
            signature: result.signature,
            sourceAddress: req.source_wallet_address,
            recipientCount: recipients.length,
            totalAmountSol,
            recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
          })

          // Store the transaction even though confirmation failed
          const txIds = [result.signature]
          await updateTaskResult(
            task.id,
            'PARTIALLY_COMPLETED', // Status for sent but unconfirmed
            75, // 75% progress - sent but not confirmed
            {
              success_count: recipients.length,
              failed_count: 0,
              tx_ids: txIds,
              source_address: req.source_wallet_address,
              total_amount_sol: totalAmountSol,
              recipients: recipients,
              confirmation_status: 'pending',
              error_details: errorDetails
            },
            {
              res: {
                success: false,
                confirmation_failed: true,
                txIds,
                source_address: req.source_wallet_address,
                total_amount_sol: totalAmountSol,
                recipients: recipients,
                error: errorDetails
              },
              logs: logger.getLogs()
            }
          )

          return {
            success: true, // Mark as success since transaction was sent
            tx_id: result.signature,
            source_address: req.source_wallet_address,
            recipients: recipients,
            total_amount_sol: totalAmountSol,
            confirmation_failed: true
          }
        }
        
        return {
          success: false,
          error: `交易发送失败: ${errorDetails}`
        }
      }

      const signature = result.signature!

      logger.info(`SOL转账交易已发送`, {
        taskId: task.id,
        signature,
        bundleId: result.bundleId,
        sourceAddress: req.source_wallet_address,
        recipientCount: recipients.length,
        totalAmountSol,
        recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
      })

      logger.info(`SOL转账交易确认成功`, {
        taskId: task.id,
        signature,
        bundleId: result.bundleId,
        sourceAddress: req.source_wallet_address,
        recipientCount: recipients.length,
        totalAmountSol,
        recipients: recipients.map(r => ({ address: r.address, amount: r.amount }))
      })

      // Return result compatible with both single and multi-recipient transfers
      const isMultiRecipient = recipients.length > 1
      return {
        success: true,
        tx_id: signature,
        source_address: req.source_wallet_address,
        ...(isMultiRecipient ? {
          recipients: recipients,
          total_amount_sol: totalAmountSol
        } : {
          target_address: recipients[0].address,
          amount_sol: recipients[0].amount
        })
      }
    } catch (error) {
      logger.error(`SOL转账执行错误`, error as Error, {
        taskId: task.id,
        sourceWallet: req.source_wallet_address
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
      'no confirmation received': '交易确认超时，网络拥堵或手续费不足',
      'Blockhash not found': '区块哈希未找到，请重试',
      'Invalid account': '无效账户',
      'Account not found': '账户未找到',
      'Network error': '网络错误',
      'RPC error': 'RPC连接错误',
      'timeout': '交易超时，请增加手续费或稍后重试'
    }

    for (const [english, chinese] of Object.entries(errorTranslations)) {
      if (errorMessage.toLowerCase().includes(english.toLowerCase())) {
        return chinese
      }
    }

    return errorMessage
  }

}

export default SolTransferHandler
