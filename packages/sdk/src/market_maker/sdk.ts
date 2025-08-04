import { Connection, Keypair, LAMPORTS_PER_SOL, PublicKey } from '@solana/web3.js'
import { AnchorProvider, Wallet } from '@coral-xyz/anchor'
import { PumpFunSDK } from '../solana/methods/pump_fun'
import { PriorityFeeConfig } from './types'
import { CreateTokenMetadata } from '../solana/types/pump_fun'
import { NetworkManager, NetworkConfigProvider, getCurrentConnection, getPriorityFeeConfig } from '../network/network-manager'
import { NetworkConfig } from '@stardust-labs/shared'

export class MarketMakerSDK implements NetworkConfigProvider {
  private chainName: string
  private rpcUrl?: string // Made optional since we can use network manager
  private solanaPumpSDK?: PumpFunSDK
  private priorityFeeConfig?: PriorityFeeConfig
  private latestBlockhash?: string
  private networkManager: NetworkManager
  private useNetworkManager: boolean

  constructor(chainName: string, rpcUrl?: string) {
    this.chainName = chainName
    this.rpcUrl = rpcUrl
    this.networkManager = NetworkManager.getInstance()
    this.useNetworkManager = !rpcUrl // Use network manager if no RPC URL provided
    
    if (this.useNetworkManager) {
      this.networkManager.registerProvider(this)
    }

    this.initializeSolanaSDK()
  }

  private initializeSolanaSDK() {
    if (this.chainName === 'solana') {
      const connection = this.getConnection()
      if (connection) {
        // Generate a new keypair for the wallet, this is the wallet that will not be used to create the bonding curve.
        const wallet = new Wallet(Keypair.generate())
        const provider = new AnchorProvider(connection, wallet, {
          commitment: 'finalized'
        })
        this.solanaPumpSDK = new PumpFunSDK(provider)
      }
    }
  }

  /**
   * Get connection from network manager or create new one from RPC URL
   */
  private getConnection(): Connection | null {
    if (this.useNetworkManager) {
      return getCurrentConnection()
    } else if (this.rpcUrl) {
      return new Connection(this.rpcUrl, { commitment: 'confirmed' })
    }
    return null
  }

  /**
   * Get effective priority fee config (from network manager or manual)
   */
  private getEffectivePriorityFeeConfig(): PriorityFeeConfig | undefined {
    if (this.priorityFeeConfig) {
      return this.priorityFeeConfig
    }
    
    if (this.useNetworkManager) {
      const config = getPriorityFeeConfig()
      if (config) {
        return {
          priorityFee: {
            unitPrice: config.unitPrice,
            unitLimit: config.unitLimit
          }
        }
      }
    }
    
    return undefined
  }

  /**
   * NetworkConfigProvider implementation
   */
  onNetworkConfigChanged(config: NetworkConfig): void {
    console.log('SDK: Network config changed to', config.network)
    // Reinitialize Solana SDK with new network
    this.initializeSolanaSDK()
  }

  onNetworkReset(): void {
    console.log('SDK: Network config reset')
    this.solanaPumpSDK = undefined
  }

  /**
   * Dispose of the SDK and cleanup resources
   */
  dispose(): void {
    if (this.useNetworkManager) {
      this.networkManager.unregisterProvider(this)
    }
  }

  setLatestBlockhash(latestBlockhash: string) {
    this.latestBlockhash = latestBlockhash
  }

  setPriorityFeeConfig(config?: PriorityFeeConfig) {
    this.priorityFeeConfig = config
  }

  async createTokenMetadata(createTokenMetadata: CreateTokenMetadata, proxyUrl?: string) {
    if (this.chainName === 'solana') {
      const result = await this.solanaPumpSDK?.createTokenMetadata(createTokenMetadata, proxyUrl)
      return result
    }
    throw new Error('Unsupported chain')
  }

  async deployTokenOnPumpFun(
    creator: Keypair,
    mint: Keypair,
    metadataUri: string,
    name: string,
    symbol: string,
    initialAmount: number,
    slippageBasisPoints: number
  ) {
    if (this.chainName === 'solana') {
      const amount = initialAmount * LAMPORTS_PER_SOL
      const initialSolAmount = BigInt(amount)
      
      // Use the new deployWithMetadataUri method
      const result = await this.solanaPumpSDK?.deployWithMetadataUri(
        creator,
        mint,
        name,
        symbol,
        metadataUri,
        initialSolAmount,
        BigInt(slippageBasisPoints),
        this.latestBlockhash || (await this.solanaPumpSDK?.getLatestBlockHash()),
        this.getEffectivePriorityFeeConfig()
      )

      console.log('Deploy TX Result', result)
      return result
    }

    throw new Error('Unsupported chain')
  }

  async createAndBuyOnPumpFun(
    creator: Keypair,
    mint: Keypair,
    createTokenMetadata: CreateTokenMetadata,
    initialAmount: number, // no decimals, eg: 0.1 sol = 100000000 sol
    slippageBasisPoints: number
  ) {
    if (this.chainName === 'solana') {
      const amount = initialAmount * LAMPORTS_PER_SOL
      const initialSolAmount = BigInt(amount)
      const result = await this.solanaPumpSDK?.createAndBuy(
        creator,
        mint,
        createTokenMetadata,
        initialSolAmount,
        BigInt(slippageBasisPoints),
        this.latestBlockhash || (await this.solanaPumpSDK?.getLatestBlockHash()),
        this.getEffectivePriorityFeeConfig()
      )
      console.log('Send TX Result', result)
      return result
    }

    throw new Error('Unsupported chain')
  }

  async buyOnPumpFun(
    buyer: Keypair,
    mint: PublicKey,
    buyAmount: number,
    slippageBasisPoints: number
  ) {
    if (this.chainName === 'solana') {
      const amount = buyAmount * LAMPORTS_PER_SOL
      const result = await this.solanaPumpSDK?.buy(
        buyer,
        mint,
        BigInt(amount),
        BigInt(slippageBasisPoints),
        this.latestBlockhash || (await this.solanaPumpSDK?.getLatestBlockHash()),
        this.getEffectivePriorityFeeConfig()
      )
      return result
    }
    throw new Error('Unsupported chain')
  }

  async sellOnPumpFun(
    seller: Keypair,
    mint: PublicKey,
    sellAmount: number,
    slippageBasisPoints: number
  ) {
    if (this.chainName === 'solana') {
      const result = await this.solanaPumpSDK?.sell(
        seller,
        mint,
        BigInt(sellAmount),
        BigInt(slippageBasisPoints),
        this.latestBlockhash || (await this.solanaPumpSDK?.getLatestBlockHash()),
        this.getEffectivePriorityFeeConfig()
      )
      return result
    }
    throw new Error('Unsupported chain')
  }
}
