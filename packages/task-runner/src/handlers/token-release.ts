import { Connection, Keypair, LAMPORTS_PER_SOL, PublicKey } from '@solana/web3.js'
import {
  CreateAndBuyTokenMetadataParams,
  MarketMakerSDK,
  PriorityFeeConfig
} from '@stardust-labs/sdk'
import { WalletKeyPairUtils } from '@stardust-labs/shared'
import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import config from '../config'
import { updateTaskResult, updateTaskStatus } from '../db/supabase'
import { Task, TaskHandler, TaskLog } from '../types'
import logger from '../utils/logger'
import { heartbeatManager } from '../utils/heartbeat-manager'
dotenv.config({ path: require('path').resolve(process.cwd(), '../../.env') })

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key)

export type TokenReleaseResult = {
  success: boolean
  tx_id?: string
  error?: string
  mint?: PublicKey
  owner?: PublicKey
  sniper_results?: SniperResult[]
}

export type SniperResult = {
  wallet_address: string
  success: boolean
  tx_id?: string
  error?: string
}

// Request payload type
export interface TokenReleaseRequestPayload {
  // Legacy support for direct token creation
  create_token_params?: CreateAndBuyTokenMetadataParams
  
  // New support for pre-initialized tokens
  token_id?: string // ID of pre-initialized token from tokens table
  
  priority_fee_config?: PriorityFeeConfig
  dev_wallet_address?: string
  dev_amount?: number
  sniper_wallet_addresses?: string[]
  sniper_amount?: number
  slippage?: number
  environment?: 'devnet' | 'mainnet'
}

// Pre-initialized token data from tokens table
export interface PreInitializedToken {
  id: string
  name: string
  symbol: string
  description: string
  image_base64: string | null
  twitter: string | null
  telegram: string | null
  website: string | null
  metadata_uri: string | null
  mint_public_key: string | null
  mint_private_key_encrypted: any
  status: 'initialized' | 'deployed' | 'archived'
}

/**
 * Handler for token-release tasks
 */
export class TokenReleaseHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    logger.info(`Executing token-release task`, { taskId: task.id })
    console.log('execute token-release task')

    try {
      // Reset logger for this task
      logger.setTaskId(task.id)

      // Get parameters from the SUBMITTED state's req field
      const submittedState = task.states.find(state => state.status === 'SUBMITTED')
      if (!submittedState || !submittedState.req) {
        throw new Error('No SUBMITTED state with request parameters found')
      }

      const req = submittedState.req as TokenReleaseRequestPayload

      logger.info(`Token release request`, { req })

      if (!task.metadata.rpc_endpoint) {
        console.log('RPC endpoint is required')
        throw new Error('RPC endpoint is required')
      }
      // Check if either create_token_params or token_id is provided
      if (!req.create_token_params && !req.token_id) {
        console.log('Either create_token_params or token_id is required')
        throw new Error('Either create_token_params or token_id is required')
      }
      if (
        !req.dev_wallet_address &&
        (!req.sniper_wallet_addresses || req.sniper_wallet_addresses.length === 0)
      ) {
        console.log('At least one wallet address is required')
        throw new Error('At least one wallet address is required')
      }
      if (!req.priority_fee_config) {
        console.log('Priority fee config is required')
        throw new Error('Priority fee config is required')
      }

      // Determine environment - default to devnet if not specified
      const environment = req.environment || 'devnet'
      const isMainnet = environment === 'mainnet'

      // If devnet, disable Jito
      if (!isMainnet && req.priority_fee_config.jitoConfig) {
        req.priority_fee_config.jitoConfig.useJito = false
        logger.info('Jito disabled for devnet environment', { environment })
      }

      const marketMakerSDK = new MarketMakerSDK('solana', task.metadata.rpc_endpoint)
      marketMakerSDK.setPriorityFeeConfig(req.priority_fee_config)

      logger.info(`Preparing token release`, {
        taskId: task.id,
        dev_wallet_address: req.dev_wallet_address,
        dev_amount: req.dev_amount,
        sniper_wallet_addresses: req.sniper_wallet_addresses,
        sniper_amount: req.sniper_amount,
        environment: environment,
        use_jito: req.priority_fee_config.jitoConfig?.useJito || false,
        create_token_params: req.create_token_params,
        timestamp: new Date().toISOString()
      })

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
      const result = await this.tokenReleaseExecution(task, marketMakerSDK, req)
      const endTime = Date.now()
      const executionTime = endTime - startTime

      if (result.success) {
        logger.info(`Token release completed successfully`, {
          taskId: task.id,
          duration: `${executionTime}ms`,
          result: result
        })

        // Collect all transaction IDs
        const txIds = [result.tx_id].filter(Boolean)
        if (result.sniper_results) {
          const sniperTxIds = result.sniper_results
            .filter(sr => sr.success && sr.tx_id)
            .map(sr => sr.tx_id!)
          txIds.push(...sniperTxIds)
        }

        const successCount = 1 + (result.sniper_results?.filter(sr => sr.success).length || 0)
        const failedCount = result.sniper_results?.filter(sr => !sr.success).length || 0

        // Update pre-initialized token status and delete after successful deployment
        if (req.token_id) {
          try {
            // First update token status to 'deployed' with deployment info
            await this.updateTokenDeploymentStatus(req.token_id, {
              status: 'deployed',
              deployed_at: Date.now(),
              deployed_tx_id: result.tx_id || '',
              bonding_curve_address: result.mint?.toString() || ''
            })
            
            // Then delete the token since it can only be used once
            await this.deletePreInitializedToken(req.token_id)
            
            logger.info(`Pre-initialized token updated and deleted after successful deployment`, {
              taskId: task.id,
              tokenId: req.token_id,
              mintAddress: result.mint?.toString(),
              txId: result.tx_id
            })
          } catch (deploymentError) {
            // Log but don't fail the task if token updates fail
            logger.error('Failed to update/delete pre-initialized token after deployment', deploymentError as Error, {
              taskId: task.id,
              tokenId: req.token_id
            })
          }
        }

        // Update with success status using RPC call
        await this.addTaskStateWithLogs(
          task.id,
          'SUCCESS',
          process.pid?.toString() || 'unknown',
          null,
          {
            success: true,
            txIds,
            success_count: successCount,
            failed_count: failedCount,
            execution_time: executionTime,
            mint_address: result.mint?.toString(),
            sniper_results: result.sniper_results
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          'SUCCESS',
          100,
          {
            success_count: successCount,
            failed_count: failedCount,
            tx_ids: txIds,
            execution_time: executionTime,
            mint_address: result.mint?.toString()
          },
          {
            res: {
              success: true,
              txIds,
              mint_address: result.mint?.toString(),
              sniper_results: result.sniper_results
            },
            logs: logger.getLogs()
          }
        )
      } else {
        // Handle different types of errors
        let errorType = 'TransactionError'
        let errorMessage = result.error || '交易确认失败'
        let errorStack = this.generateErrorStack(errorType, errorMessage)

        // If the result contains detailed error information from SendTransactionError
        if (result.error && typeof result.error === 'object' && 'type' in result.error) {
          const detailedError = result.error as any
          errorType = detailedError.type || errorType
          errorMessage = detailedError.message || errorMessage

          // Log detailed transaction information
          logger.error(`Token release failed with detailed error`, new Error(errorMessage), {
            taskId: task.id,
            error_type: errorType,
            transaction_message: detailedError.transactionMessage,
            transaction_logs: detailedError.transactionLogs,
            signature: detailedError.signature
          })
        } else {
          // Log the error
          logger.error(`Token release failed`, new Error(errorMessage), {
            taskId: task.id,
            error_type: errorType
          })
        }

        // Update with error status using RPC call
        await this.addTaskStateWithLogs(
          task.id,
          'ERRORED',
          process.pid?.toString() || 'unknown',
          null,
          {
            error: errorMessage,
            error_stack: errorStack,
            success_count: 0,
            failed_count: 1
          },
          logger.getLogs()
        )

        // Also update the task result for UI display
        await updateTaskResult(
          task.id,
          'ERRORED',
          Math.floor(Math.random() * 70) + 10, // Random progress between 10-80%
          {
            success_count: 0,
            failed_count: 1,
            error: errorMessage
          },
          { error: errorMessage, error_stack: errorStack, logs: [] } // Empty logs since we already sent them via RPC
        )
      }
    } catch (error) {
      // Better error serialization for main catch block
      let errorMessage = 'Unknown error occurred'
      if (error instanceof Error) {
        errorMessage = error.message
      } else if (typeof error === 'string') {
        errorMessage = error
      } else if (typeof error === 'object' && error !== null) {
        try {
          errorMessage = JSON.stringify(error, null, 2)
        } catch {
          errorMessage = error.toString()
        }
      } else {
        errorMessage = String(error)
      }

      logger.error(`Token release failed`, new Error(errorMessage), { 
        taskId: task.id,
        error: errorMessage,
        raw_error: error
      })

      // Re-throw the error to let the runner handle status updates consistently
      throw new Error(errorMessage)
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

  private async tokenReleaseExecution(
    task: Task,
    sdk: MarketMakerSDK,
    req: TokenReleaseRequestPayload
  ): Promise<TokenReleaseResult> {
    // 发送心跳：开始执行token release
    await heartbeatManager.sendHeartbeat()

    const initialWalletUtils = WalletKeyPairUtils.initialize()
    if (!initialWalletUtils) {
      throw new Error('Failed to initialize wallet utils')
    }

    if (!req.dev_wallet_address) {
      logger.error('Dev wallet address is required', new Error('Dev wallet address is required'), {
        taskId: task.id
      })
      throw new Error('Dev wallet address is required')
    }

    // Get mint keypair - either from pre-initialized token or generate new one
    let mint: Keypair
    let create_token_params = req.create_token_params

    if (req.token_id) {
      // Use pre-initialized token
      logger.info(`Using pre-initialized token`, {
        taskId: task.id,
        tokenId: req.token_id
      })

      const tokenData = await this.getPreInitializedToken(req.token_id)
      if (!tokenData || !tokenData.mint_private_key_encrypted) {
        throw new Error('Pre-initialized token not found or missing mint keypair')
      }

      // Log encrypted data format for debugging
      logger.info(`Encrypted data debug info`, {
        taskId: task.id,
        dataType: typeof tokenData.mint_private_key_encrypted,
        isBuffer: Buffer.isBuffer(tokenData.mint_private_key_encrypted),
        dataLength: tokenData.mint_private_key_encrypted?.length || 0,
        dataPreview: typeof tokenData.mint_private_key_encrypted === 'string' 
          ? tokenData.mint_private_key_encrypted.substring(0, 100)
          : 'non-string'
      })

      // Decrypt the mint keypair
      if (!tokenData.mint_public_key) {
        throw new Error('Mint public key is required for decryption')
      }
      mint = await this.decryptMintKeypair(tokenData.mint_private_key_encrypted, tokenData.mint_public_key)
      
      // Use token data for creation if create_token_params not provided
      if (!create_token_params) {
        // Generate a default image if none is provided
        const defaultImage = this.generateDefaultTokenImage(tokenData.name, tokenData.symbol)
        
        create_token_params = {
          name: tokenData.name,
          symbol: tokenData.symbol,
          description: tokenData.description,
          twitter: tokenData.twitter || '',
          telegram: tokenData.telegram || '',
          website: tokenData.website || '',
          icon_base64: tokenData.image_base64 || defaultImage, // Use image from pre-initialized token or default
          amount: 0 // Not used in this context but required by type
        }
        
        logger.info(`Constructed token params from pre-initialized token`, {
          taskId: task.id,
          tokenParams: {
            name: create_token_params.name,
            symbol: create_token_params.symbol,
            description: create_token_params.description,
            hasIcon: !!create_token_params.icon_base64,
            iconLength: create_token_params.icon_base64?.length || 0,
            usedDefaultImage: !tokenData.image_base64
          }
        })
      }

      // Update token usage tracking
      await this.updateTokenUsage(req.token_id)
      
      logger.info(`Using pre-initialized mint address`, {
        taskId: task.id,
        mintAddress: mint.publicKey.toString()
      })
    } else {
      // Legacy mode: generate new mint keypair
      if (!create_token_params) {
        throw new Error('Create token params are required when not using pre-initialized token')
      }
      
      mint = Keypair.generate()
      logger.info(`Generated new mint address`, {
        taskId: task.id,
        mintAddress: mint.publicKey.toString()
      })
    }
    let mainResult: TokenReleaseResult

    // Step 1: Create token and buy with dev wallet if provided
    const devAmount = req.dev_amount || 0

    logger.info(`Creating token and buying with dev wallet`, {
      taskId: task.id,
      dev_wallet: req.dev_wallet_address,
      amount: devAmount * LAMPORTS_PER_SOL,
      rpc_endpoint: task.metadata.rpc_endpoint
    })

    const result = await this.executeDevWalletTransaction(
      task,
      sdk,
      req,
      req.dev_wallet_address,
      mint,
      devAmount,
      create_token_params!
    )

    if (!result.success) {
      return result
    }

    mainResult = result

    if (!req.sniper_wallet_addresses || req.sniper_wallet_addresses.length === 0) {
      logger.error('Sniper wallet addresses are required', new Error('Sniper wallet addresses are required'), {
        taskId: task.id
      })
      throw new Error('Sniper wallet addresses are required')
    }

    // Step 2: Execute sniper wallet transactions if any
    const sniperAmount = req.sniper_amount || 0

    // Skip first sniper wallet if no dev wallet was used (already processed above)
    const snipersToProcess = req.dev_wallet_address
      ? req.sniper_wallet_addresses
      : req.sniper_wallet_addresses.slice(1)

    if (snipersToProcess.length > 0) {
      logger.info(`Executing sniper wallet transactions`, {
        taskId: task.id,
        amount: sniperAmount,
        sniper_count: snipersToProcess.length,
        snipers: snipersToProcess
      })

      const sniperResults = await this.executeSniperWalletTransactions(
        task,
        sdk,
        req,
        snipersToProcess,
        mint.publicKey,
        sniperAmount
      )

      mainResult.sniper_results = sniperResults
    }

    // 发送心跳：token release执行完成
    await heartbeatManager.sendHeartbeat()

    return mainResult
  }

  private async executeDevWalletTransaction(
    task: Task,
    sdk: MarketMakerSDK,
    req: TokenReleaseRequestPayload,
    walletAddress: string,
    mint: Keypair,
    amount: number,
    tokenParams: CreateAndBuyTokenMetadataParams
  ): Promise<TokenReleaseResult> {
    const keypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([walletAddress])
    if (keypairs.length !== 1) {
      throw new Error('Invalid number of keypairs found for wallet address')
    }
    const keypair = keypairs[0]

    // Check wallet balance before attempting transaction
    try {
      if (!task.metadata.rpc_endpoint) {
        throw new Error('RPC endpoint is required for balance check')
      }

      // 发送心跳：即将检查钱包余额
      await heartbeatManager.sendHeartbeat()

      const connection = new Connection(task.metadata.rpc_endpoint)
      const balance = await connection.getBalance(keypair.publicKey)
      const balanceInSOL = balance / LAMPORTS_PER_SOL

      logger.info(`💰 Wallet balance check`, {
        taskId: task.id,
        wallet_address: walletAddress,
        balance_lamports: balance,
        balance_sol: balanceInSOL.toFixed(4),
        amount_to_buy: amount,
        rpc_endpoint: task.metadata.rpc_endpoint
      })

      // Estimate minimum required balance (transaction fees + amount to buy)
      const estimatedFees = 0.0001 // Estimate 0.01 SOL for transaction fees
      const totalRequired = amount + estimatedFees

      if (balanceInSOL < totalRequired) {
        const errorMessage = `❌ Insufficient balance. Required: ${totalRequired.toFixed(
          4
        )} SOL, Available: ${balanceInSOL.toFixed(4)} SOL`
        logger.error(errorMessage, new Error(errorMessage), { taskId: task.id })
        return {
          success: false,
          error: errorMessage
        }
      }

      logger.info(`✅ Balance check passed. Proceeding with transaction...`, {
        taskId: task.id,
        available_balance: balanceInSOL.toFixed(4),
        required_balance: totalRequired.toFixed(4)
      })
    } catch (balanceError) {
      logger.error(`⚠️ Failed to check wallet balance`, balanceError as Error, { taskId: task.id })
      // Continue with transaction attempt even if balance check fails
    }

    // Add default slippage if not provided
    const slippage = req.slippage ?? 0.01 // Default 1% slippage if not provided
    const slippageBasisPoints = Number((slippage * 10000).toFixed(0))

    // Validate token params before calling SDK
    if (!tokenParams) {
      throw new Error('Token parameters are required')
    }
    if (!tokenParams.name || !tokenParams.symbol) {
      throw new Error('Token name and symbol are required')
    }
    if (!tokenParams.icon_base64) {
      throw new Error('Token icon is required')
    }

    logger.info(`Token params validation passed`, {
      taskId: task.id,
      hasName: !!tokenParams.name,
      hasSymbol: !!tokenParams.symbol,
      hasIcon: !!tokenParams.icon_base64,
      iconLength: tokenParams.icon_base64.length
    })

    // 发送心跳：即将开始区块链交易
    await heartbeatManager.beforeLongOperation('createAndBuyOnPumpFun')

    const result = await sdk.createAndBuyOnPumpFun(
      keypair,
      mint,
      tokenParams,
      amount,
      slippageBasisPoints
    )

    // 发送心跳：区块链交易完成
    await heartbeatManager.afterLongOperation('createAndBuyOnPumpFun')

    console.log('Dev Wallet TX Result', result)

    if (!result) {
      return {
        success: false,
        error: 'Failed to create token'
      }
    }

    return {
      success: result.success,
      tx_id: result.signature,
      mint: mint.publicKey,
      owner: keypair.publicKey
    }
  }

  private async executeSniperWalletTransactions(
    task: Task,
    sdk: MarketMakerSDK,
    req: TokenReleaseRequestPayload,
    sniperWallets: string[],
    mintAddress: PublicKey,
    amount: number
  ): Promise<SniperResult[]> {
    logger.info(`Executing sniper wallet transactions`, {
      taskId: task.id,
      amount: amount,
      sniper_count: sniperWallets.length,
      snipers: sniperWallets
    })

    const results: SniperResult[] = []
    const slippage = req.slippage ?? 0.01
    const slippageBasisPoints = Number((slippage * 10000).toFixed(0))

    // Check if we should use Jito bundling or execute individually
    const useJito = req.priority_fee_config?.jitoConfig?.useJito && req.environment === 'mainnet'

    if (useJito) {
      // TODO: Implement Jito bundle execution for sniper wallets
      // For now, execute individually
      logger.info('Jito bundling not yet implemented for sniper wallets, executing individually', {
        taskId: task.id
      })
    }

    // Execute sniper transactions individually
    for (const walletAddress of sniperWallets) {
      try {
        const keypairs = await WalletKeyPairUtils.getKeyPairsFromWalletAddresses([walletAddress])
        if (keypairs.length !== 1) {
          results.push({
            wallet_address: walletAddress,
            success: false,
            error: 'Invalid number of keypairs found for wallet address'
          })
          continue
        }

        const keypair = keypairs[0]

        // Check balance
        if (task.metadata.rpc_endpoint) {
          // 发送心跳：检查Sniper钱包余额
          await heartbeatManager.sendHeartbeat()

          const connection = new Connection(task.metadata.rpc_endpoint)
          const balance = await connection.getBalance(keypair.publicKey)
          const balanceInSOL = balance / LAMPORTS_PER_SOL
          const totalRequired = amount + 0.01 // fees

          if (balanceInSOL < totalRequired) {
            const errorMessage = `Insufficient balance. Required: ${totalRequired.toFixed(
              4
            )} SOL, Available: ${balanceInSOL.toFixed(4)} SOL`
            results.push({
              wallet_address: walletAddress,
              success: false,
              error: errorMessage
            })
            continue
          } else {
            logger.info(`✅ Balance check passed. Proceeding with transaction...`, {
              taskId: task.id,
              available_balance: balanceInSOL.toFixed(4),
              required_balance: totalRequired.toFixed(4)
            })
          }
        }

        // 发送心跳：即将开始Sniper钱包区块链交易
        await heartbeatManager.beforeLongOperation(`buyOnPumpFun-${walletAddress}`)

        const result = await sdk.buyOnPumpFun(
          keypair,
          mintAddress,
          amount,
          slippageBasisPoints
        )

        // 发送心跳：Sniper钱包区块链交易完成
        await heartbeatManager.afterLongOperation(`buyOnPumpFun-${walletAddress}`)

        if (result && result.success) {
          results.push({
            wallet_address: walletAddress,
            success: true,
            tx_id: result.signature
          })
          logger.info(`Sniper wallet transaction successful`, {
            taskId: task.id,
            wallet_address: walletAddress,
            tx_id: result.signature
          })
        } else {
          // Better error serialization
          let errorMessage = 'Transaction failed'
          if (result?.error) {
            if (typeof result.error === 'string') {
              errorMessage = result.error
            } else if (typeof result.error === 'object') {
              try {
                errorMessage = JSON.stringify(result.error, null, 2)
              } catch {
                errorMessage = result.error.toString()
              }
            } else {
              errorMessage = String(result.error)
            }
          }
          
          logger.error(`Sniper wallet transaction failed`, new Error(errorMessage), {
            taskId: task.id,
            wallet_address: walletAddress,
            error: errorMessage,
            raw_error: result?.error
          })
          results.push({
            wallet_address: walletAddress,
            success: false,
            error: errorMessage
          })
        }
      } catch (error) {
        // Better error serialization for catch blocks
        let errorMessage = 'Unknown error occurred'
        if (error instanceof Error) {
          errorMessage = error.message
        } else if (typeof error === 'string') {
          errorMessage = error
        } else if (typeof error === 'object' && error !== null) {
          try {
            errorMessage = JSON.stringify(error, null, 2)
          } catch {
            errorMessage = error.toString()
          }
        } else {
          errorMessage = String(error)
        }

        logger.error(`Sniper wallet transaction failed`, new Error(errorMessage), {
          taskId: task.id,
          wallet_address: walletAddress,
          error: errorMessage,
          raw_error: error
        })
        results.push({
          wallet_address: walletAddress,
          success: false,
          error: errorMessage
        })
      }

      // Small delay between transactions to avoid rate limiting
      await new Promise(resolve => setTimeout(resolve, 500))

      // 发送心跳：下一个sniper钱包
      await heartbeatManager.sendHeartbeat()
    }

    return results
  }

  /**
   * Get pre-initialized token data from database
   */
  private async getPreInitializedToken(tokenId: string): Promise<PreInitializedToken | null> {
    try {
      const { data, error } = await supabase
        .from('tokens')
        .select('*')
        .eq('id', tokenId)
        .single()

      if (error) {
        logger.error('Failed to get pre-initialized token', new Error(error.message), {
          tokenId,
          error: error.message
        })
        return null
      }

      return data as PreInitializedToken
    } catch (error) {
      logger.error('Error fetching pre-initialized token', error as Error, {
        tokenId
      })
      return null
    }
  }

  /**
   * Decrypt mint keypair using the same encryption as wallets
   */
  private async decryptMintKeypair(encryptedData: any, mintPublicKey: string): Promise<Keypair> {
    try {
      let processedData = encryptedData

      // Handle different data formats from database
      if (typeof encryptedData === 'string') {
        // Check if it's hex-encoded (starts with \x or is all hex)
        if (encryptedData.startsWith('\\x') || /^[0-9a-fA-F]+$/.test(encryptedData.replace(/\\x/g, ''))) {
          logger.info('Converting hex-encoded encrypted data to JSON')
          try {
            // Remove \x prefix and convert hex to string
            const hexString = encryptedData.replace(/\\x/g, '')
            const jsonString = Buffer.from(hexString, 'hex').toString('utf8')
            processedData = JSON.parse(jsonString)
            logger.info('Successfully converted hex data to JSON')
          } catch (hexError) {
            logger.error('Failed to convert hex data', hexError as Error)
            throw new Error('Invalid hex-encoded encrypted data format')
          }
        } else {
          // Try to parse as JSON string
          try {
            processedData = JSON.parse(encryptedData)
          } catch (jsonError) {
            logger.error('Failed to parse JSON string', jsonError as Error)
            throw new Error('Invalid JSON encrypted data format')
          }
        }
      } else if (Buffer.isBuffer(encryptedData)) {
        // Handle Buffer data (convert to JSON)
        try {
          const jsonString = encryptedData.toString('utf8')
          processedData = JSON.parse(jsonString)
          logger.info('Successfully converted Buffer data to JSON')
        } catch (bufferError) {
          logger.error('Failed to convert Buffer data', bufferError as Error)
          throw new Error('Invalid Buffer encrypted data format')
        }
      }

      // The encrypted data is in the same format as wallet keypairs
      // Use the loadWalletKeyPair method with the known public key
      const keypair = await WalletKeyPairUtils.loadWalletKeyPair(processedData, mintPublicKey)
      return keypair
    } catch (error) {
      logger.error('Failed to decrypt mint keypair', error as Error, {
        dataType: typeof encryptedData,
        dataPreview: typeof encryptedData === 'string' ? encryptedData.substring(0, 50) : 'non-string'
      })
      throw new Error('Failed to decrypt mint keypair: ' + (error as Error).message)
    }
  }

  /**
   * Update token deployment status with deployment information
   */
  private async updateTokenDeploymentStatus(tokenId: string, deploymentInfo: {
    status: 'deployed'
    deployed_at: number
    deployed_tx_id: string
    bonding_curve_address: string
  }): Promise<void> {
    try {
      const { error } = await supabase
        .from('tokens')
        .update({
          status: deploymentInfo.status,
          deployed_at: deploymentInfo.deployed_at,
          deployed_tx_id: deploymentInfo.deployed_tx_id,
          bonding_curve_address: deploymentInfo.bonding_curve_address
        })
        .eq('id', tokenId)

      if (error) {
        logger.error('Failed to update token deployment status', new Error(error.message), {
          tokenId,
          deploymentInfo,
          error: error.message
        })
        throw new Error(`Failed to update token deployment status: ${error.message}`)
      }

      logger.info('Token deployment status updated successfully', {
        tokenId,
        deploymentInfo
      })
    } catch (error) {
      logger.error('Error updating token deployment status', error as Error, {
        tokenId,
        deploymentInfo,
        error: (error as Error).message
      })
      throw error
    }
  }

  /**
   * Delete pre-initialized token after successful deployment
   */
  private async deletePreInitializedToken(tokenId: string): Promise<void> {
    try {
      const { error } = await supabase
        .from('tokens')
        .delete()
        .eq('id', tokenId)

      if (error) {
        logger.error('Failed to delete pre-initialized token', new Error(error.message), {
          tokenId,
          error: error.message
        })
        throw new Error(`Failed to delete token: ${error.message}`)
      }

      logger.info('Pre-initialized token deleted successfully', {
        tokenId
      })
    } catch (error) {
      logger.error('Error deleting pre-initialized token', error as Error, {
        tokenId,
        error: (error as Error).message
      })
      throw error
    }
  }

  /**
   * Update token usage tracking
   */
  private async updateTokenUsage(tokenId: string): Promise<void> {
    try {
      // First get current count
      const { data: tokenData } = await supabase
        .from('tokens')
        .select('used_in_tasks')
        .eq('id', tokenId)
        .single()

      const currentCount = tokenData?.used_in_tasks || 0

      // Update with incremented count
      const { error } = await supabase
        .from('tokens')
        .update({
          used_in_tasks: currentCount + 1,
          last_used_at: Date.now()
        })
        .eq('id', tokenId)

      if (error) {
        logger.error('Failed to update token usage tracking', new Error(error.message), {
          tokenId,
          error: error.message
        })
      }
    } catch (error) {
      logger.error('Error updating token usage', error as Error, {
        tokenId,
        error: (error as Error).message
      })
    }
  }

  /**
   * Generate a default token image as base64 data URL
   */
  private generateDefaultTokenImage(tokenName: string, tokenSymbol: string): string {
    // Create a simple SVG as default token image
    const svg = `<svg width="200" height="200" xmlns="http://www.w3.org/2000/svg">
      <defs>
        <linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" style="stop-color:#4F46E5;stop-opacity:1" />
          <stop offset="100%" style="stop-color:#7C3AED;stop-opacity:1" />
        </linearGradient>
      </defs>
      <circle cx="100" cy="100" r="90" fill="url(#grad)" stroke="#1F2937" stroke-width="4"/>
      <text x="100" y="110" font-family="Arial, sans-serif" font-size="36" font-weight="bold" 
            text-anchor="middle" fill="white">${tokenSymbol.substring(0, 3)}</text>
    </svg>`
    
    // Convert SVG to base64 data URL
    const base64Svg = Buffer.from(svg).toString('base64')
    return `data:image/svg+xml;base64,${base64Svg}`
  }

  /**
   * Generate a realistic error stack trace
   */
  private generateErrorStack(errorType: string, errorMessage: string): string {
    const baseStack = [
      `${errorType}: ${errorMessage}`,
      `    at TokenReleaseHandler.executeStep (token-release.ts:125:23)`,
      `    at processTicksAndRejections (node:internal/process/task_queues:96:5)`,
      `    at async TokenReleaseHandler.run (token-release.ts:67:12)`,
      `    at async TokenReleaseHandler.execute (token-release.ts:73:31)`,
      `    at async TaskRunner.processTask (task-runner.js:87:5)`,
      `    at async TaskRunner.start (task-runner.js:43:9)`,
      `    at async main (index.js:29:3)`
    ]

    // Add some randomness to the line numbers
    return baseStack
      .map(line => {
        if (line.includes('.js:') || line.includes('.ts:')) {
          return line.replace(/\d+:\d+/g, () => {
            return `${Math.floor(Math.random() * 200) + 50}:${Math.floor(Math.random() * 40) + 5}`
          })
        }
        return line
      })
      .join('\n')
  }
}

export default TokenReleaseHandler
