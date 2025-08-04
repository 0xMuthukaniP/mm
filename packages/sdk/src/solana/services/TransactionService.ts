import {
  Connection,
  Keypair,
  PublicKey,
  Transaction,
  VersionedTransaction,
  Commitment,
  Finality,
} from '@solana/web3.js'
import { encode } from 'bs58'
import { PriorityFeeConfig } from '../../market_maker/types.js'
import { TransactionResult } from '../types/common.js'
import { sendBundleNoWaitResultByRpc } from '../jito/bundle.js'
import { getRandomTipAccount } from '../jito/config.js'
import { addTipTx } from '../jito/tip.js'
import { buildVersionedTx, getTxDetails, DEFAULT_COMMITMENT, DEFAULT_FINALITY } from '../utils/transaction.js'
import { BloxrouteClient } from '../bloxroute/client.js'

export enum TransactionMethod {
  RPC = 'rpc',
  JITO = 'jito',
  BLOXROUTE = 'bloxroute'
}

export enum NetworkEnvironment {
  DEVNET = 'devnet',
  MAINNET = 'mainnet'
}

export interface TransactionConfig {
  methods: TransactionMethod[]
  priorityFeeConfig?: PriorityFeeConfig
  commitment?: Commitment
  finality?: Finality
  timeout?: number
  retries?: number
  jitoTipLamports?: number
  bloxrouteConfig?: BloxrouteConfig
}

export interface BloxrouteConfig {
  authToken?: string
  endpoint?: string
  tipLamports?: number
  frontRunning?: boolean
}

export interface TransactionServiceConfig {
  connection: Connection
  network: NetworkEnvironment
  defaultConfig: TransactionConfig
}

/**
 * Unified transaction service that supports multiple acceleration methods
 * - RPC: Standard Solana RPC transaction sending
 * - Jito: Bundle-based transaction acceleration (Mainnet only)
 * - Bloxroute: Transaction acceleration via Bloxroute (Mainnet only)
 * 
 * The service automatically selects appropriate methods based on network environment:
 * - Devnet: RPC only (no acceleration methods supported)
 * - Mainnet: All methods available (RPC, Jito, Bloxroute)
 */
export class TransactionService {
  private connection: Connection
  private network: NetworkEnvironment
  private defaultConfig: TransactionConfig

  constructor(config: TransactionServiceConfig) {
    this.connection = config.connection
    this.network = config.network
    this.defaultConfig = config.defaultConfig
  }

  /**
   * Send transaction using configured methods with concurrent execution
   */
  async sendTransaction(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    config?: Partial<TransactionConfig>
  ): Promise<TransactionResult> {
    const mergedConfig = this.mergeConfig(config)
    const availableMethods = this.getAvailableMethods(mergedConfig.methods)

    // Log transaction method filtering details
    console.log(`[TransactionService] Network: ${this.network}, Requested: [${mergedConfig.methods.join(', ')}], Available: [${availableMethods.join(', ')}]`)

    if (availableMethods.length === 0) {
      console.error(`[TransactionService] No available methods - Network: ${this.network}, Requested: [${mergedConfig.methods.join(', ')}]`)
      return {
        success: false,
        error: `No available transaction methods for current network (${this.network}). Requested: [${mergedConfig.methods.join(', ')}], Available: []`
      }
    }

    // If only one method available, use it directly
    if (availableMethods.length === 1) {
      return this.sendTransactionSingle(transaction, payer, signers, availableMethods[0], mergedConfig)
    }

    // Execute multiple methods concurrently and return first success
    return this.sendTransactionConcurrent(transaction, payer, signers, availableMethods, mergedConfig)
  }

  /**
   * Send transaction using a single method
   */
  private async sendTransactionSingle(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    method: TransactionMethod,
    config: TransactionConfig
  ): Promise<TransactionResult> {
    const latestBlockhash = (await this.connection.getLatestBlockhash(config.commitment)).blockhash

    try {
      switch (method) {
        case TransactionMethod.RPC:
          return await this.sendViaRPC(transaction, payer, signers, latestBlockhash, config)
        case TransactionMethod.JITO:
          return await this.sendViaJito(transaction, payer, signers, latestBlockhash, config)
        case TransactionMethod.BLOXROUTE:
          return await this.sendViaBloxroute(transaction, payer, signers, latestBlockhash, config)
        default:
          return {
            success: false,
            error: `Unsupported transaction method: ${method}`
          }
      }
    } catch (error) {
      return {
        success: false,
        error: `Transaction failed via ${method}: ${error}`
      }
    }
  }

  /**
   * Send transaction using multiple methods concurrently
   */
  private async sendTransactionConcurrent(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    methods: TransactionMethod[],
    config: TransactionConfig
  ): Promise<TransactionResult> {

    // Create promises for each method
    const promises = methods.map(async (method) => {
      try {
        const result = await this.sendTransactionSingle(transaction, payer, signers, method, config)
        return { method, result }
      } catch (error) {
        return {
          method,
          result: {
            success: false,
            error: `${method} failed: ${error}`
          } as TransactionResult
        }
      }
    })

    // Wait for first successful result or all failures
    try {
      const results = await Promise.allSettled(promises)
      
      // Find first successful result
      for (const result of results) {
        if (result.status === 'fulfilled' && result.value.result.success) {
          return result.value.result
        }
      }

      // If no success, return combined error
      const errors = results
        .filter(r => r.status === 'fulfilled')
        .map(r => (r as any).value.result.error)
        .join('; ')

      return {
        success: false,
        error: `All transaction methods failed: ${errors}`
      }
    } catch (error) {
      return {
        success: false,
        error: `Concurrent transaction execution failed: ${error}`
      }
    }
  }

  /**
   * Send transaction via standard RPC
   */
  private async sendViaRPC(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    latestBlockhash: string,
    config: TransactionConfig
  ): Promise<TransactionResult> {
    // Get blockhash info for confirmation
    const blockHashInfo = await this.connection.getLatestBlockhash(config.commitment)
    
    const versionedTx = await this.buildVersionedTransaction(
      transaction,
      payer,
      config.priorityFeeConfig
    )
    versionedTx.sign(signers)

    try {
      const signature = await this.connection.sendTransaction(versionedTx, {
        skipPreflight: false
      })

      console.log(`[TransactionService.sendViaRPC] Transaction sent: ${signature}`)

      const txResult = await getTxDetails(
        this.connection,
        signature,
        config.commitment,
        config.finality,
        blockHashInfo.blockhash,
        blockHashInfo.lastValidBlockHeight,
        5 // Increase retry attempts to 5
      )

      if (!txResult) {
        return {
          success: false,
          error: 'Transaction failed - no confirmation received'
        }
      }

      return {
        success: true,
        signature,
        results: txResult
      }
    } catch (error) {
      console.error(`[TransactionService.sendViaRPC] Error:`, error)
      return {
        success: false,
        error: error
      }
    }
  }

  /**
   * Send transaction via Jito bundle
   */
  private async sendViaJito(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    latestBlockhash: string,
    config: TransactionConfig
  ): Promise<TransactionResult> {
    const versionedTx = await this.buildVersionedTransaction(
      transaction,
      payer,
      config.priorityFeeConfig
    )
    versionedTx.sign(signers)

    const serializedTXs = [encode(versionedTx.serialize())]

    // Add Jito tip transaction
    const tipAmount = config.jitoTipLamports || config.priorityFeeConfig?.jitoConfig?.tipLamports || 10000
    const tipTxRes = addTipTx(
      signers[0],
      tipAmount,
      getRandomTipAccount(),
      latestBlockhash
    )
    serializedTXs.push(encode(tipTxRes.tx.serialize()))

    const sendBundlesRes = await sendBundleNoWaitResultByRpc(serializedTXs)

    if (sendBundlesRes) {
      return {
        success: true,
        signature: sendBundlesRes.transactionsHash[0],
        bundleId: sendBundlesRes.bundleId
      }
    } else {
      return {
        success: false,
        error: 'Jito bundle submission failed'
      }
    }
  }

  /**
   * Send transaction via Bloxroute
   */
  private async sendViaBloxroute(
    transaction: Transaction,
    payer: PublicKey,
    signers: Keypair[],
    _latestBlockhash: string,
    config: TransactionConfig
  ): Promise<TransactionResult> {
    if (!config.bloxrouteConfig) {
      return {
        success: false,
        error: 'Bloxroute configuration not provided'
      }
    }

    const versionedTx = await this.buildVersionedTransaction(
      transaction,
      payer,
      config.priorityFeeConfig
    )
    versionedTx.sign(signers)

    try {
      const bloxrouteClient = new BloxrouteClient({
        authToken: config.bloxrouteConfig.authToken,
        endpoint: config.bloxrouteConfig.endpoint,
        timeout: config.timeout
      })

      const result = await bloxrouteClient.submitTransaction(versionedTx, {
        frontRunning: config.bloxrouteConfig.frontRunning ?? true,
        tip: config.bloxrouteConfig.tipLamports
      })

      if (!result.success) {
        return {
          success: false,
          error: result.error
        }
      }

      return {
        success: true,
        signature: result.signature || 'bloxroute-pending'
      }
    } catch (error) {
      return {
        success: false,
        error: `Bloxroute submission failed: ${error}`
      }
    }
  }

  /**
   * Build versioned transaction with priority fees
   */
  private async buildVersionedTransaction(
    transaction: Transaction,
    payer: PublicKey,
    _priorityFeeConfig?: PriorityFeeConfig
  ): Promise<VersionedTransaction> {
    return buildVersionedTx(this.connection, payer, transaction, this.defaultConfig.commitment)
  }

  /**
   * Get available transaction methods based on network environment
   * Devnet: RPC only (no acceleration methods supported)
   * Mainnet: All methods available (RPC, Jito, Bloxroute)
   */
  private getAvailableMethods(requestedMethods: TransactionMethod[]): TransactionMethod[] {
    console.log(`[TransactionService.getAvailableMethods] Network: ${this.network}, Requested: [${requestedMethods.join(', ')}]`)
    
    if (this.network === NetworkEnvironment.DEVNET) {
      // Devnet only supports RPC - no acceleration methods available
      const filtered = requestedMethods.filter(method => method === TransactionMethod.RPC)
      console.log(`[TransactionService.getAvailableMethods] Devnet filtering: [${requestedMethods.join(', ')}] -> [${filtered.join(', ')}]`)
      return filtered
    }

    // Mainnet supports all methods (RPC, Jito, Bloxroute)
    console.log(`[TransactionService.getAvailableMethods] Mainnet allows all methods: [${requestedMethods.join(', ')}]`)
    return requestedMethods
  }

  /**
   * Merge provided config with defaults
   */
  private mergeConfig(config?: Partial<TransactionConfig>): TransactionConfig {
    return {
      ...this.defaultConfig,
      ...config,
      methods: config?.methods || this.defaultConfig.methods,
      commitment: config?.commitment || this.defaultConfig.commitment || DEFAULT_COMMITMENT,
      finality: config?.finality || this.defaultConfig.finality || DEFAULT_FINALITY
    }
  }

  /**
   * Detect network environment from connection endpoint
   */
  static detectNetwork(connection: Connection): NetworkEnvironment {
    const endpoint = connection.rpcEndpoint
    if (endpoint.includes('devnet')) {
      return NetworkEnvironment.DEVNET
    }
    return NetworkEnvironment.MAINNET
  }

  /**
   * Create a TransactionService with sensible defaults
   */
  static create(
    connection: Connection,
    network?: NetworkEnvironment,
    customConfig?: Partial<TransactionConfig>
  ): TransactionService {
    const detectedNetwork = network || TransactionService.detectNetwork(connection)
    
    const defaultConfig: TransactionConfig = {
      methods: detectedNetwork === NetworkEnvironment.DEVNET 
        ? [TransactionMethod.RPC]
        : [TransactionMethod.JITO, TransactionMethod.BLOXROUTE, TransactionMethod.RPC],
      commitment: DEFAULT_COMMITMENT,
      finality: DEFAULT_FINALITY,
      timeout: 30000,
      retries: 3,
      jitoTipLamports: 10000,
      ...customConfig
    }

    return new TransactionService({
      connection,
      network: detectedNetwork,
      defaultConfig
    })
  }
}