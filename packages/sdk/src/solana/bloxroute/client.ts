import axios, { AxiosInstance } from 'axios'
import { VersionedTransaction } from '@solana/web3.js'
import { encode } from 'bs58'

export interface BloxrouteClientConfig {
  authToken?: string
  endpoint?: string
  timeout?: number
}

export interface BloxrouteSubmitResponse {
  signature?: string
  error?: string
  success: boolean
}

export interface BloxrouteTransactionRequest {
  transaction: string
  frontRunning?: boolean
  tip?: number
  priorityFee?: number
}

/**
 * Bloxroute client for submitting transactions with acceleration
 * Based on the Bloxroute Solana API documentation
 */
export class BloxrouteClient {
  private client: AxiosInstance
  private config: BloxrouteClientConfig

  constructor(config: BloxrouteClientConfig = {}) {
    this.config = {
      endpoint: config.endpoint || 'https://api.bloxroute.com/v1/solana',
      timeout: config.timeout || 30000,
      ...config
    }

    this.client = axios.create({
      baseURL: this.config.endpoint,
      timeout: this.config.timeout,
      headers: {
        'Content-Type': 'application/json',
        ...(this.config.authToken && {
          'Authorization': `Bearer ${this.config.authToken}`
        })
      }
    })
  }

  /**
   * Submit a transaction to Bloxroute for acceleration
   */
  async submitTransaction(
    transaction: VersionedTransaction,
    options: {
      frontRunning?: boolean
      tip?: number
      priorityFee?: number
    } = {}
  ): Promise<BloxrouteSubmitResponse> {
    try {
      const request: BloxrouteTransactionRequest = {
        transaction: encode(transaction.serialize()),
        frontRunning: options.frontRunning ?? true,
        ...(options.tip && { tip: options.tip }),
        ...(options.priorityFee && { priorityFee: options.priorityFee })
      }

      const response = await this.client.post('/submit', request)

      if (response.data.error) {
        return {
          success: false,
          error: response.data.error
        }
      }

      return {
        success: true,
        signature: response.data.signature
      }
    } catch (error) {
      if (axios.isAxiosError(error)) {
        return {
          success: false,
          error: `Bloxroute API error: ${error.response?.data?.message || error.message}`
        }
      }
      return {
        success: false,
        error: `Bloxroute submission failed: ${error}`
      }
    }
  }

  /**
   * Submit multiple transactions as a bundle
   */
  async submitBundle(
    transactions: VersionedTransaction[],
    options: {
      frontRunning?: boolean
      tipPerTransaction?: number
    } = {}
  ): Promise<BloxrouteSubmitResponse> {
    try {
      const serializedTransactions = transactions.map(tx => encode(tx.serialize()))
      
      const request = {
        transactions: serializedTransactions,
        frontRunning: options.frontRunning ?? true,
        ...(options.tipPerTransaction && { 
          tip: options.tipPerTransaction * transactions.length 
        })
      }

      const response = await this.client.post('/bundle', request)

      if (response.data.error) {
        return {
          success: false,
          error: response.data.error
        }
      }

      return {
        success: true,
        signature: response.data.bundleHash || response.data.signature
      }
    } catch (error) {
      if (axios.isAxiosError(error)) {
        return {
          success: false,
          error: `Bloxroute bundle API error: ${error.response?.data?.message || error.message}`
        }
      }
      return {
        success: false,
        error: `Bloxroute bundle submission failed: ${error}`
      }
    }
  }

  /**
   * Get recommended tip amount for current network conditions
   */
  async getRecommendedTip(): Promise<number> {
    try {
      const response = await this.client.get('/tip-recommendations')
      return response.data.recommended_tip || 10000 // Default 10k lamports
    } catch (error) {
      console.warn('Failed to get Bloxroute tip recommendations, using default:', error)
      return 10000 // Default fallback
    }
  }

  /**
   * Check transaction status
   */
  async getTransactionStatus(signature: string): Promise<any> {
    try {
      const response = await this.client.get(`/transaction/${signature}`)
      return response.data
    } catch (error) {
      console.warn('Failed to get transaction status from Bloxroute:', error)
      return null
    }
  }

  /**
   * Update client configuration
   */
  updateConfig(config: Partial<BloxrouteClientConfig>): void {
    this.config = { ...this.config, ...config }
    
    // Update axios instance headers if auth token changed
    if (config.authToken) {
      this.client.defaults.headers['Authorization'] = `Bearer ${config.authToken}`
    }
  }
}