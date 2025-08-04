import {
  Connection,
  Keypair,
  LAMPORTS_PER_SOL,
  PublicKey,
  Transaction,
  VersionedTransaction
} from '@solana/web3.js'
import { BN } from '@coral-xyz/anchor'
import { WalletKeyPairUtils } from '@stardust-labs/shared'
import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import config from '../config'
import { updateTaskResult } from '../db/supabase'
import { Task, TaskHandler, TaskLog } from '../types'
import logger from '../utils/logger'

// 使用相对路径导入，避免编译后路径问题
import { PumpAmmSdk } from '../../../sdk/dist/solana/pump-swap-sdk/pumpAmm'
import { Direction } from '../../../sdk/dist/solana/types/pump_fum_amm'

dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') })

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key)

export type PumpAmmSwapResult = {
  success: boolean
  tx_id?: string
  error?: string
  from_mint?: PublicKey
  to_mint?: PublicKey
  amount_in?: number
  amount_out?: number
  owner?: PublicKey
}

// Request payload type
export interface PumpAmmSwapRequestPayload {
  wallet_address: string
  pool_address: string
  from_mint_address: string
  to_mint_address: string
  amount: number
  amount_type: 'input' | 'output' // 是否为输入金额或输出金额
  swap_direction: 'buy' | 'sell' // buy = quoteToBase, sell = baseToQuote
  slippage: number
  use_base_amount?: boolean // 是否使用base代币数量，false则使用quote数量
}

/**
 * Handler for pump-amm-swap tasks using PumpAmmSdk
 */
export class PumpAmmSwapHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    logger.info(`Executing pump-amm-swap task`, { taskId: task.id })
    console.log('execute pump-amm-swap task')

    try {
      logger.setTaskId(task.id)

      // Get parameters from the SUBMITTED state's req field
      const submittedState = task.states.find(state => state.status === 'SUBMITTED')
      if (!submittedState || !submittedState.req) {
        throw new Error('No SUBMITTED state with request parameters found')
      }

      const req = submittedState.req as PumpAmmSwapRequestPayload

      logger.info(`Pump AMM swap request`, { req })

      if (!task.metadata.rpc_endpoint) {
        throw new Error('RPC endpoint is required')
      }
      if (!req.wallet_address) {
        throw new Error('Wallet address is required')
      }
      if (!req.pool_address) {
        throw new Error('Pool address is required')
      }
      if (!req.from_mint_address || !req.to_mint_address) {
        throw new Error('From and to mint addresses are required')
      }
      if (!req.amount || req.amount <= 0) {
        throw new Error('Valid amount is required')
      }

      // Update initial progress using RPC call
      await this.addTaskStateWithLogs(
        task.id,
        'IN_PROGRESS',
        process.pid?.toString() || 'unknown',
        { started: true },
        null,
        logger.getLogs()
      )

      const startTime = Date.now()
      const result = await this.pumpAmmSwapExecution(task, req)
      const endTime = Date.now()
      const executionTime = endTime - startTime

      if (result.success) {
        logger.info(`Pump AMM swap completed successfully`, {
          taskId: task.id,
          duration: `${executionTime}ms`,
          result: result
        })

        const txIds = [result.tx_id].filter(Boolean)

        // Update with success status using RPC call
        await this.addTaskStateWithLogs(
          task.id,
          'SUCCESS',
          process.pid?.toString() || 'unknown',
          null,
          {
            success: true,
            txIds,
            execution_time: executionTime,
            from_mint: result.from_mint?.toString(),
            to_mint: result.to_mint?.toString(),
            amount_in: result.amount_in,
            amount_out: result.amount_out
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          'SUCCESS',
          100,
          {
            success_count: 1,
            failed_count: 0,
            tx_ids: txIds,
            execution_time: executionTime,
            from_mint: result.from_mint?.toString(),
            to_mint: result.to_mint?.toString(),
            amount_in: result.amount_in,
            amount_out: result.amount_out
          },
          {
            res: {
              success: true,
              txIds,
              from_mint: result.from_mint?.toString(),
              to_mint: result.to_mint?.toString(),
              amount_in: result.amount_in,
              amount_out: result.amount_out
            },
            logs: logger.getLogs()
          }
        )
      } else {
        const errorMessage = result.error || 'Pump AMM swap failed'

        logger.error(`Pump AMM swap failed`, new Error(errorMessage), {
          taskId: task.id
        })

        // Update with error status using RPC call
        await this.addTaskStateWithLogs(
          task.id,
          'ERRORED',
          process.pid?.toString() || 'unknown',
          null,
          {
            error: errorMessage,
            success_count: 0,
            failed_count: 1
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          'ERRORED',
          50,
          {
            success_count: 0,
            failed_count: 1,
            error: errorMessage
          },
          { error: errorMessage, logs: [] }
        )
      }
    } catch (error) {
      logger.error(`Pump AMM swap failed`, error as Error, { taskId: task.id })
      
      // Re-throw the error to let the runner handle status updates consistently
      throw error
    }
  }

  private async pumpAmmSwapExecution(
    task: Task,
    req: PumpAmmSwapRequestPayload
  ): Promise<PumpAmmSwapResult> {
    const initialWalletUtils = WalletKeyPairUtils.initialize()
    if (!initialWalletUtils) {
      throw new Error('Failed to initialize wallet utils')
    }

    const keypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([req.wallet_address])
    if (keypairs.length !== 1) {
      throw new Error('Invalid number of keypairs found for wallet address')
    }
    const keypair = keypairs[0]

    try {
      const connection = new Connection(task.metadata.rpc_endpoint!)
      const pumpAmmSdk = new PumpAmmSdk(connection)

      const poolAddress = new PublicKey(req.pool_address)
      const fromMint = new PublicKey(req.from_mint_address)
      const toMint = new PublicKey(req.to_mint_address)

      // Determine swap direction
      const direction: Direction = req.swap_direction === 'buy' ? 'quoteToBase' : 'baseToQuote'

      // Convert amount to BN (assuming it's in the smallest unit)
      const amount = new BN(req.amount)

      logger.info(`Preparing pump AMM swap`, {
        taskId: task.id,
        wallet_address: req.wallet_address,
        pool_address: req.pool_address,
        from_mint: req.from_mint_address,
        to_mint: req.to_mint_address,
        amount: req.amount,
        direction: direction,
        slippage: req.slippage,
        use_base_amount: req.use_base_amount
      })

      // Check wallet balance before attempting transaction
      try {
        const balance = await connection.getBalance(keypair.publicKey)
        const balanceInSOL = balance / LAMPORTS_PER_SOL

        logger.info(`💰 Wallet balance check`, {
          taskId: task.id,
          wallet_address: req.wallet_address,
          balance_lamports: balance,
          balance_sol: balanceInSOL.toFixed(4)
        })

        // Estimate minimum required balance for transaction fees
        const estimatedFees = 0.01 // Estimate 0.01 SOL for transaction fees

        if (balanceInSOL < estimatedFees) {
          const errorMessage = `❌ Insufficient SOL for transaction fees. Required: ${estimatedFees.toFixed(
            4
          )} SOL, Available: ${balanceInSOL.toFixed(4)} SOL`
          logger.error(errorMessage, new Error(errorMessage), { taskId: task.id })
          return {
            success: false,
            error: errorMessage
          }
        }

        logger.info(`✅ Balance check passed. Proceeding with swap...`, {
          taskId: task.id,
          available_balance: balanceInSOL.toFixed(4)
        })
      } catch (balanceError) {
        logger.error(`⚠️ Failed to check wallet balance`, balanceError as Error, {
          taskId: task.id
        })
        // Continue with transaction attempt even if balance check fails
      }

      let instructions

      // Generate swap instructions based on amount type
      if (req.use_base_amount) {
        // Use base amount (token amount)
        instructions = await pumpAmmSdk.swapBaseInstructions(
          poolAddress,
          amount,
          req.slippage,
          direction,
          keypair.publicKey
        )
      } else {
        // Use quote amount (SOL amount)
        instructions = await pumpAmmSdk.swapQuoteInstructions(
          poolAddress,
          amount,
          req.slippage,
          direction,
          keypair.publicKey
        )
      }

      if (!instructions || instructions.length === 0) {
        return {
          success: false,
          error: 'Failed to generate swap instructions'
        }
      }

      // Create and send transaction
      const transaction = new Transaction()
      transaction.add(...instructions)

      // Get recent blockhash
      const { blockhash } = await connection.getLatestBlockhash()
      transaction.recentBlockhash = blockhash
      transaction.feePayer = keypair.publicKey

      // Sign and send transaction
      transaction.sign(keypair)
      const signature = await connection.sendTransaction(transaction, [keypair])

      // Confirm transaction
      const confirmation = await connection.confirmTransaction(signature, 'confirmed')

      if (confirmation.value.err) {
        return {
          success: false,
          error: `Transaction failed: ${JSON.stringify(confirmation.value.err)}`
        }
      }

      logger.info(`Pump AMM swap successful`, {
        taskId: task.id,
        tx_id: signature,
        from_mint: fromMint.toString(),
        to_mint: toMint.toString(),
        amount: req.amount
      })

      return {
        success: true,
        tx_id: signature,
        from_mint: fromMint,
        to_mint: toMint,
        amount_in: req.amount,
        owner: keypair.publicKey
      }
    } catch (error) {
      logger.error(`Pump AMM swap execution error`, error as Error, {
        taskId: task.id,
        wallet_address: req.wallet_address
      })

      const rawError = (error as Error).message
      return {
        success: false,
        error: this.translateErrorMessage(rawError)
      }
    }
  }

  /**
   * Call the Supabase RPC to add a task state with logs
   */
  private async addTaskStateWithLogs(
    taskId: number,
    status: string,
    executor: string | null,
    req: any | null,
    res: any | null,
    logs: TaskLog[]
  ): Promise<void> {
    try {
      const { error } = await supabase.rpc('add_task_state_with_logs', {
        p_task_id: taskId,
        p_status: status,
        p_executor: executor,
        p_req: req,
        p_res: res,
        p_logs: logs
      })

      if (error) {
        console.error('Error adding task state with logs:', error)
        throw error
      }

      // Clear logs after successful send
      logger.clearLogs()
    } catch (error) {
      console.error('Failed to add task state with logs:', error)
      throw error
    }
  }

  /**
   * Translate common error messages to Chinese
   */
  private translateErrorMessage(errorMessage: string): string {
    const errorTranslations: { [key: string]: string } = {
      'Insufficient funds': '余额不足',
      'Transaction failed': '交易失败',
      'Slippage tolerance exceeded': '滑点超出容忍范围',
      'Pool not found': '未找到流动性池',
      'Invalid pool': '无效的流动性池',
      'Token account not found': '未找到代币账户',
      'Swap amount too small': '交换金额过小',
      'Swap amount too large': '交换金额过大'
    }

    for (const [english, chinese] of Object.entries(errorTranslations)) {
      if (errorMessage.includes(english)) {
        return chinese
      }
    }

    return errorMessage
  }

}

export default PumpAmmSwapHandler
