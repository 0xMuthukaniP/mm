import { Connection, Keypair, LAMPORTS_PER_SOL, PublicKey, Transaction, SystemProgram } from '@solana/web3.js'
import {
  createTransferInstruction,
  getAssociatedTokenAddress,
  createAssociatedTokenAccountInstruction,
  TOKEN_PROGRAM_ID
} from '@solana/spl-token'
import { WalletKeyPairUtils } from '@stardust-labs/shared'
import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import config from '../config'
import { updateTaskResult } from '../db/supabase'
import { Task, TaskHandler, TaskLog } from '../types'
import logger from '../utils/logger'
import { 
  TransactionService, 
  TransactionMethod, 
  NetworkEnvironment,
  TransactionConfig
} from '@stardust-labs/sdk'

dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') })

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key)

export type BatchTransferResult = {
  success: boolean
  total_transfers: number
  successful_transfers: number
  failed_transfers: number
  transfer_results: TransferResult[]
  error?: string
}

export type TransferResult = {
  from_wallet: string
  to_wallet?: string
  amount: number
  success: boolean
  tx_id?: string
  error?: string
}

// Request payload types
export interface BatchTransferMode1Payload {
  mode: 'distribute'
  source_wallet_address: string
  target_wallet_tag: string // 钱包组标签
  token_mint_address?: string // Optional - if not provided, will transfer SOL
  total_amount: number
  min_amount_per_wallet?: number
  max_amount_per_wallet?: number
  randomize_amounts: boolean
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

export interface BatchTransferMode2Payload {
  mode: 'collect'
  source_wallet_tag: string // 钱包组标签
  target_wallet_address: string
  token_mint_address?: string // Optional - if not provided, will transfer SOL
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

export type BatchTransferRequestPayload = BatchTransferMode1Payload | BatchTransferMode2Payload

/**
 * Handler for batch-transfer tasks
 */
export class BatchTransferHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    logger.info(`Executing batch-transfer task`, { taskId: task.id })
    console.log('execute batch-transfer task')

    try {
      logger.setTaskId(task.id)

      // Get parameters from the SUBMITTED state's req field
      const submittedState = task.states.find(state => state.status === 'SUBMITTED')
      if (!submittedState || !submittedState.req) {
        throw new Error('No SUBMITTED state with request parameters found')
      }

      const req = submittedState.req as BatchTransferRequestPayload

      logger.info(`Batch transfer request`, { req })

      if (!task.metadata.rpc_endpoint) {
        throw new Error('RPC endpoint is required')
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
      let result: BatchTransferResult

      if (req.mode === 'distribute') {
        result = await this.executeDistributeMode(task, req as BatchTransferMode1Payload)
      } else if (req.mode === 'collect') {
        result = await this.executeCollectMode(task, req as BatchTransferMode2Payload)
      } else {
        throw new Error('Invalid batch transfer mode')
      }

      const endTime = Date.now()
      const executionTime = endTime - startTime

      if (result.success || result.successful_transfers > 0) {
        logger.info(`Batch transfer completed`, {
          taskId: task.id,
          duration: `${executionTime}ms`,
          total_transfers: result.total_transfers,
          successful_transfers: result.successful_transfers,
          failed_transfers: result.failed_transfers
        })

        // Collect transaction IDs
        const txIds = result.transfer_results
          .filter(tr => tr.success && tr.tx_id)
          .map(tr => tr.tx_id!)

        // Update with success status using RPC call
        await this.addTaskStateWithLogs(
          task.id,
          result.success ? 'SUCCESS' : 'ERRORED',
          process.pid?.toString() || 'unknown',
          null,
          {
            success: result.success,
            txIds,
            total_transfers: result.total_transfers,
            successful_transfers: result.successful_transfers,
            failed_transfers: result.failed_transfers,
            execution_time: executionTime,
            transfer_results: result.transfer_results
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          result.success ? 'SUCCESS' : 'ERRORED',
          100,
          {
            total_transfers: result.total_transfers,
            successful_transfers: result.successful_transfers,
            failed_transfers: result.failed_transfers,
            tx_ids: txIds,
            execution_time: executionTime
          },
          {
            res: {
              success: result.success,
              total_transfers: result.total_transfers,
              successful_transfers: result.successful_transfers,
              failed_transfers: result.failed_transfers,
              txIds,
              transfer_results: result.transfer_results
            },
            logs: logger.getLogs()
          }
        )
      } else {
        const errorMessage = result.error || '批量转账失败'

        logger.error(`Batch transfer failed`, new Error(errorMessage), {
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
            total_transfers: result.total_transfers,
            successful_transfers: result.successful_transfers,
            failed_transfers: result.failed_transfers
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          'ERRORED',
          50,
          {
            total_transfers: result.total_transfers,
            successful_transfers: result.successful_transfers,
            failed_transfers: result.failed_transfers,
            error: errorMessage
          },
          { error: errorMessage, logs: [] }
        )
      }
    } catch (error) {
      logger.error(`Batch transfer failed`, error as Error, { taskId: task.id })
      
      // Re-throw the error to let the runner handle status updates consistently
      throw error
    }
  }

  /**
   * Mode 1: Distribute tokens from one wallet to multiple wallets with random amounts
   */
  private async executeDistributeMode(
    task: Task,
    req: BatchTransferMode1Payload
  ): Promise<BatchTransferResult> {
    logger.info(`Executing distribute mode`, {
      taskId: task.id,
      source_wallet: req.source_wallet_address,
      target_tag: req.target_wallet_tag,
      token_mint: req.token_mint_address,
      total_amount: req.total_amount
    })

    // Get target wallets from database by tag
    const targetWallets = await this.getWalletsByTag(req.target_wallet_tag)
    if (targetWallets.length === 0) {
      throw new Error(`No wallets found with tag: ${req.target_wallet_tag}`)
    }

    // Get source wallet keypair
    const sourceKeypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([
      req.source_wallet_address
    ])
    if (sourceKeypairs.length !== 1) {
      throw new Error('Invalid source wallet address')
    }
    const sourceKeypair = sourceKeypairs[0]

    // Generate random amounts for each target wallet
    const amounts = this.generateRandomAmounts(
      req.total_amount,
      targetWallets.length,
      req.min_amount_per_wallet,
      req.max_amount_per_wallet,
      req.randomize_amounts
    )

    const connection = new Connection(task.metadata.rpc_endpoint!)
    const isSOLTransfer = !req.token_mint_address
    const tokenMint = req.token_mint_address ? new PublicKey(req.token_mint_address) : null
    const results: TransferResult[] = []

    try {
      logger.info(`Creating batch ${isSOLTransfer ? 'SOL' : 'token'} transfer transaction`, {
        taskId: task.id,
        total_transfers: targetWallets.length,
        token_mint: req.token_mint_address || 'SOL'
      })

      // Create a single transaction with all transfer instructions
      const transaction = new Transaction()

      if (isSOLTransfer) {
        // SOL transfers: Add SystemProgram transfer instructions
        for (let i = 0; i < targetWallets.length; i++) {
          const targetWallet = targetWallets[i]
          const amount = amounts[i]
          const targetPublicKey = new PublicKey(targetWallet.address)

          // Convert SOL amount to lamports
          const amountLamports = Math.floor(amount * LAMPORTS_PER_SOL)

          // Add SOL transfer instruction
          transaction.add(
            SystemProgram.transfer({
              fromPubkey: sourceKeypair.publicKey,
              toPubkey: targetPublicKey,
              lamports: amountLamports
            })
          )

          logger.info(`Added SOL transfer instruction for wallet`, {
            taskId: task.id,
            target_wallet: targetWallet.address,
            amount: amount,
            amount_lamports: amountLamports
          })
        }
      } else {
        // SPL Token transfers: Add token account creation and transfer instructions
        const sourceTokenAccount = await getAssociatedTokenAddress(
          tokenMint!,
          sourceKeypair.publicKey
        )

        // First, check which target accounts need to be created and add those instructions
        for (let i = 0; i < targetWallets.length; i++) {
          const targetWallet = targetWallets[i]
          const targetPublicKey = new PublicKey(targetWallet.address)
          const targetTokenAccount = await getAssociatedTokenAddress(tokenMint!, targetPublicKey)

          // Check if target token account exists, create if not
          const targetAccountInfo = await connection.getAccountInfo(targetTokenAccount)
          if (!targetAccountInfo) {
            transaction.add(
              createAssociatedTokenAccountInstruction(
                sourceKeypair.publicKey, // payer
                targetTokenAccount,
                targetPublicKey, // owner
                tokenMint!
              )
            )
            logger.info(`Adding create account instruction for wallet`, {
              taskId: task.id,
              target_wallet: targetWallet.address
            })
          }
        }

        // Then, add all transfer instructions
        for (let i = 0; i < targetWallets.length; i++) {
          const targetWallet = targetWallets[i]
          const amount = amounts[i]
          const targetPublicKey = new PublicKey(targetWallet.address)
          const targetTokenAccount = await getAssociatedTokenAddress(tokenMint!, targetPublicKey)

          // Add token transfer instruction
          transaction.add(
            createTransferInstruction(
              sourceTokenAccount,
              targetTokenAccount,
              sourceKeypair.publicKey,
              amount
            )
          )

          logger.info(`Added token transfer instruction for wallet`, {
            taskId: task.id,
            target_wallet: targetWallet.address,
            amount: amount
          })
        }
      }

      // Setup transaction service with network detection
      const transactionService = TransactionService.create(connection)

      // Prepare transaction configuration
      const transactionConfig: Partial<TransactionConfig> = {
        methods: req.transaction_methods || [TransactionMethod.RPC],
        commitment: 'confirmed',
        timeout: 60000, // Increased timeout for larger transactions
        jitoTipLamports: req.jito_tip_lamports,
        ...(req.bloxroute_config && {
          bloxrouteConfig: {
            authToken: req.bloxroute_config.auth_token,
            tipLamports: req.bloxroute_config.tip_lamports,
            frontRunning: req.bloxroute_config.front_running
          }
        }),
        // Enhanced priority fees for batch operations
        priorityFeeConfig: {
          priorityFee: {
            unitLimit: req.priority_fee_config?.unit_limit || 1200000, // Higher limit for batch operations
            unitPrice: req.priority_fee_config?.unit_price || 500000  // Increased default priority fee
          }
        }
      }

      logger.info(`Sending batch transfer transaction`, {
        taskId: task.id,
        instruction_count: transaction.instructions.length,
        methods: transactionConfig.methods
      })

      // Send the single transaction with all transfers
      const result = await transactionService.sendTransaction(
        transaction,
        sourceKeypair.publicKey,
        [sourceKeypair],
        transactionConfig
      )

      if (!result.success) {
        throw new Error(`批量交易发送失败: ${result.error}`)
      }

      const signature = result.signature!

      // All transfers were successful since the transaction succeeded
      for (let i = 0; i < targetWallets.length; i++) {
        const targetWallet = targetWallets[i]
        const amount = amounts[i]

        results.push({
          from_wallet: req.source_wallet_address,
          to_wallet: targetWallet.address,
          amount: amount,
          success: true,
          tx_id: signature
        })

        logger.info(`Transfer successful in batch`, {
          taskId: task.id,
          target_wallet: targetWallet.address,
          amount: amount
        })
      }

      logger.info(`Batch transfer transaction successful`, {
        taskId: task.id,
        tx_id: signature,
        bundle_id: result.bundleId,
        total_transfers: targetWallets.length
      })

    } catch (error) {
      logger.error(`Batch transfer transaction failed`, error as Error, {
        taskId: task.id
      })

      // If the batch transaction failed, mark all transfers as failed
      for (let i = 0; i < targetWallets.length; i++) {
        const targetWallet = targetWallets[i]
        const amount = amounts[i]

        results.push({
          from_wallet: req.source_wallet_address,
          to_wallet: targetWallet.address,
          amount: amount,
          success: false,
          error: (error as Error).message
        })
      }
    }

    const successfulTransfers = results.filter(r => r.success).length
    const failedTransfers = results.filter(r => !r.success).length

    return {
      success: failedTransfers === 0,
      total_transfers: results.length,
      successful_transfers: successfulTransfers,
      failed_transfers: failedTransfers,
      transfer_results: results
    }
  }

  /**
   * Mode 2: Collect all tokens from multiple wallets to one wallet
   */
  private async executeCollectMode(
    task: Task,
    req: BatchTransferMode2Payload
  ): Promise<BatchTransferResult> {
    logger.info(`Executing collect mode`, {
      taskId: task.id,
      source_tag: req.source_wallet_tag,
      target_wallet: req.target_wallet_address,
      token_mint: req.token_mint_address
    })

    // Get source wallets from database by tag
    const sourceWallets = await this.getWalletsByTag(req.source_wallet_tag)
    if (sourceWallets.length === 0) {
      throw new Error(`No wallets found with tag: ${req.source_wallet_tag}`)
    }

    // Get all source wallet keypairs
    const sourceAddresses = sourceWallets.map(w => w.address)
    const sourceKeypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses(sourceAddresses)

    if (sourceKeypairs.length !== sourceWallets.length) {
      throw new Error('Unable to retrieve all source wallet keypairs')
    }

    const connection = new Connection(task.metadata.rpc_endpoint!)
    const isSOLTransfer = !req.token_mint_address
    const tokenMint = req.token_mint_address ? new PublicKey(req.token_mint_address) : null
    const targetPublicKey = new PublicKey(req.target_wallet_address)
    const results: TransferResult[] = []

    // Get target token account (only for SPL tokens)
    let targetTokenAccount: PublicKey | null = null
    if (!isSOLTransfer) {
      targetTokenAccount = await getAssociatedTokenAddress(tokenMint!, targetPublicKey)
    }

    // Ensure target token account exists (only for SPL tokens)
    if (!isSOLTransfer && targetTokenAccount) {
      const targetAccountInfo = await connection.getAccountInfo(targetTokenAccount)
      if (!targetAccountInfo) {
        // Use the first source wallet to pay for creating the target account
        const firstKeypair = sourceKeypairs[0]
        const createAccountTx = new Transaction().add(
          createAssociatedTokenAccountInstruction(
            firstKeypair.publicKey, // payer
            targetTokenAccount,
            targetPublicKey, // owner
            tokenMint!
          )
        )

        const transactionService = TransactionService.create(connection)
        const result = await transactionService.sendTransaction(
          createAccountTx,
          firstKeypair.publicKey,
          [firstKeypair],
          { methods: [TransactionMethod.RPC] }
        )

        if (!result.success) {
          throw new Error(`Failed to create target token account: ${result.error}`)
        }

        logger.info(`Created target token account`, {
          taskId: task.id,
          target_account: targetTokenAccount.toString()
        })
      }
    }

    // Execute transfers from each source wallet
    for (let i = 0; i < sourceKeypairs.length; i++) {
      const sourceKeypair = sourceKeypairs[i]
      const sourceWallet = sourceWallets[i]

      try {
        let balance: number
        let transaction: Transaction

        if (isSOLTransfer) {
          // SOL Collection: Check SOL balance
          const solBalance = await connection.getBalance(sourceKeypair.publicKey)
          
          // Convert lamports to SOL and account for transaction fees
          const solBalanceAmount = solBalance / LAMPORTS_PER_SOL
          const estimatedTxFee = 0.000005 // 5000 lamports
          const rentExemption = 0.00203928 // minimum rent exemption
          const availableBalance = Math.max(0, solBalanceAmount - estimatedTxFee - rentExemption)
          
          balance = availableBalance

          if (balance <= 0) {
            logger.info(`Skipping SOL wallet with insufficient balance`, {
              taskId: task.id,
              source_wallet: sourceWallet.address,
              sol_balance: solBalanceAmount
            })

            results.push({
              from_wallet: sourceWallet.address,
              to_wallet: req.target_wallet_address,
              amount: 0,
              success: true,
              tx_id: 'skipped_insufficient_balance'
            })
            continue
          }

          logger.info(`Transferring SOL from wallet`, {
            taskId: task.id,
            source_wallet: sourceWallet.address,
            balance: balance
          })

          // Create SOL transfer transaction
          transaction = new Transaction().add(
            SystemProgram.transfer({
              fromPubkey: sourceKeypair.publicKey,
              toPubkey: targetPublicKey,
              lamports: Math.floor(balance * LAMPORTS_PER_SOL)
            })
          )
        } else {
          // SPL Token Collection: Get source token account and check balance
          const sourceTokenAccount = await getAssociatedTokenAddress(
            tokenMint!,
            sourceKeypair.publicKey
          )

          // Check token balance
          const sourceAccountInfo = await connection.getTokenAccountBalance(sourceTokenAccount)
          balance = parseFloat(sourceAccountInfo.value.amount)

          if (balance <= 0) {
            logger.info(`Skipping token wallet with zero balance`, {
              taskId: task.id,
              source_wallet: sourceWallet.address
            })

            results.push({
              from_wallet: sourceWallet.address,
              to_wallet: req.target_wallet_address,
              amount: 0,
              success: true,
              tx_id: 'skipped_zero_balance'
            })
            continue
          }

          logger.info(`Transferring tokens from wallet`, {
            taskId: task.id,
            source_wallet: sourceWallet.address,
            balance: balance
          })

          // Create token transfer transaction
          transaction = new Transaction().add(
            createTransferInstruction(
              sourceTokenAccount,
              targetTokenAccount!,
              sourceKeypair.publicKey,
              balance
            )
          )
        }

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

        // Send transaction using TransactionService
        const result = await transactionService.sendTransaction(
          transaction,
          sourceKeypair.publicKey,
          [sourceKeypair],
          transactionConfig
        )

        if (!result.success) {
          throw new Error(`交易发送失败: ${result.error}`)
        }

        const signature = result.signature!

        results.push({
          from_wallet: sourceWallet.address,
          to_wallet: req.target_wallet_address,
          amount: balance,
          success: true,
          tx_id: signature
        })

        logger.info(`Collection successful`, {
          taskId: task.id,
          source_wallet: sourceWallet.address,
          amount: balance,
          tx_id: signature
        })
      } catch (error) {
        logger.error(`Collection failed`, error as Error, {
          taskId: task.id,
          source_wallet: sourceWallet.address
        })

        results.push({
          from_wallet: sourceWallet.address,
          to_wallet: req.target_wallet_address,
          amount: 0,
          success: false,
          error: (error as Error).message
        })
      }

      // Small delay between transfers
      await new Promise(resolve => setTimeout(resolve, 200))
    }

    const successfulTransfers = results.filter(r => r.success).length
    const failedTransfers = results.filter(r => !r.success).length

    return {
      success: failedTransfers === 0,
      total_transfers: results.length,
      successful_transfers: successfulTransfers,
      failed_transfers: failedTransfers,
      transfer_results: results
    }
  }

  /**
   * Get wallets by tag from database
   */
  private async getWalletsByTag(tag: string): Promise<Array<{ address: string }>> {
    try {
      // First get the wallet group by name (tag)
      const { data: walletGroups, error: groupError } = await supabase
        .from('wallet_groups')
        .select('id')
        .eq('name', tag)
        .limit(1)

      if (groupError) {
        throw new Error(`Failed to fetch wallet group: ${groupError.message}`)
      }

      if (!walletGroups || walletGroups.length === 0) {
        throw new Error(`Wallet group not found with tag: ${tag}`)
      }

      const groupId = walletGroups[0].id

      // Get wallets in this group
      const { data: wallets, error: walletsError } = await supabase
        .from('wallets')
        .select('address')
        .eq('wallet_group_id', groupId)

      if (walletsError) {
        throw new Error(`Failed to fetch wallets: ${walletsError.message}`)
      }

      return wallets || []
    } catch (error) {
      logger.error(`Failed to get wallets by tag`, error as Error, { tag })
      throw error
    }
  }

  /**
   * Generate random amounts for distribution
   */
  private generateRandomAmounts(
    totalAmount: number,
    walletCount: number,
    minAmount?: number,
    maxAmount?: number,
    randomize: boolean = true
  ): number[] {
    if (!randomize) {
      // Equal distribution
      const amountPerWallet = Math.floor(totalAmount / walletCount)
      return new Array(walletCount).fill(amountPerWallet)
    }

    const amounts: number[] = []
    let remainingAmount = totalAmount
    const minAmt = minAmount || Math.floor(totalAmount * 0.01) // Default 1% of total
    const maxAmt = maxAmount || Math.floor(totalAmount * 0.2) // Default 20% of total

    for (let i = 0; i < walletCount - 1; i++) {
      // Calculate a random amount within bounds
      const maxPossible = Math.min(maxAmt, remainingAmount - minAmt * (walletCount - i - 1))
      const minPossible = Math.max(minAmt, Math.floor(remainingAmount / (walletCount - i)) * 0.5)

      const amount = Math.floor(Math.random() * (maxPossible - minPossible + 1)) + minPossible
      amounts.push(amount)
      remainingAmount -= amount
    }

    // Give remaining amount to last wallet
    amounts.push(remainingAmount)

    // Shuffle the amounts to avoid pattern
    for (let i = amounts.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1))
      ;[amounts[i], amounts[j]] = [amounts[j], amounts[i]]
    }

    return amounts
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
      const { data, error } = await supabase.rpc('add_task_state_with_logs', {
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
}

export default BatchTransferHandler
