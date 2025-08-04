import { Provider } from '@coral-xyz/anchor'
import {
  createAssociatedTokenAccountInstruction,
  getAccount,
  getAssociatedTokenAddress
} from '@solana/spl-token'
import { Commitment, Connection, Finality, Keypair, PublicKey, Transaction } from '@solana/web3.js'
import { BN } from 'bn.js'
import { PriorityFeeConfig } from '../../market_maker/types'
import { BondingCurveAccount } from '../account/bondingCurveAccount'
import { GlobalAccount } from '../account/globalAccount'
import { PUMP_AMM_PROGRAM_ID, PUMP_FUN_PROGRAM_ID } from '../config/pumpSDK'
import { PumpSdk } from '../pump-sdk/sdk'
import { TransactionResult } from '../types/common'
import { CreateTokenMetadata, TokenMetadataResponse } from '../types/pump_fun'
import {
  DEFAULT_COMMITMENT,
  DEFAULT_FINALITY,
  calculateWithSlippageBuy,
  calculateWithSlippageSell,
  sendTx
} from '../utils/transaction'

export const GLOBAL_ACCOUNT_SEED = 'global'
export const MINT_AUTHORITY_SEED = 'mint-authority'
export const BONDING_CURVE_SEED = 'bonding-curve'
export const METADATA_SEED = 'metadata'

export const DEFAULT_DECIMALS = 6
const superagent = require('superagent')

export class PumpFunSDK {
  // public program: Program<PumpFun>
  public connection: Connection
  private latestBlockhash: string
  private pumpSDK: PumpSdk
  constructor(provider: Provider) {
    // this.program = new Program<PumpFun>(PUMPFUN_IDL as PumpFun, provider)
    this.connection = provider.connection
    this.latestBlockhash = ''
    this.pumpSDK = new PumpSdk(
      provider.connection,
      new PublicKey(PUMP_FUN_PROGRAM_ID),
      new PublicKey(PUMP_AMM_PROGRAM_ID)
    )
  }

  async getLatestBlockHash() {
    try {
      const blockHashRes = await this.connection.getLatestBlockhash('confirmed')
      this.latestBlockhash = blockHashRes.blockhash
      return blockHashRes.blockhash
    } catch (e) {
      // throw new Error('getLatestBlockHash error', e)
    }
    return this.latestBlockhash
  }

  async createAndBuy(
    creator: Keypair,
    mint: Keypair,
    createTokenMetadata: CreateTokenMetadata,
    buyAmountSol: bigint,
    slippageBasisPoints: bigint = 500n,
    latestBlockhash: string,
    priorityFeeConfig?: PriorityFeeConfig,
    commitment: Commitment = DEFAULT_COMMITMENT,
    finality: Finality = DEFAULT_FINALITY,
    proxyUrl?: string
  ): Promise<TransactionResult> {
    let tokenMetadata = await this.createTokenMetadata(createTokenMetadata, proxyUrl)

    let createTxResult = await this.getCreateInstructions(
      creator.publicKey,
      createTokenMetadata.name,
      createTokenMetadata.symbol,
      tokenMetadata.metadataUri!,
      mint
    )

    let newTx = new Transaction()
    if (Array.isArray(createTxResult)) {
      newTx.add(...createTxResult)
    } else {
      newTx.add(createTxResult)
    }

    if (buyAmountSol > 0) {
      const globalAccount = await this.getGlobalAccount(commitment)
      const buyAmount = globalAccount.getInitialBuyPrice(buyAmountSol)
      const buyAmountWithSlippage = calculateWithSlippageBuy(buyAmountSol, slippageBasisPoints)
      const slippage = Number(slippageBasisPoints) / 10000

      const buyTxResult = await this.getBuyInstructions(
        creator.publicKey,
        mint.publicKey,
        buyAmount,
        buyAmountWithSlippage,
        slippage,
        creator.publicKey
      )

      if (Array.isArray(buyTxResult)) {
        newTx.add(...buyTxResult)
      } else {
        newTx.add(buyTxResult)
      }
    }

    let createResults = await sendTx(
      this.connection,
      newTx,
      creator.publicKey,
      [creator, mint],
      latestBlockhash,
      priorityFeeConfig,
      commitment,
      finality
    )
    return createResults
  }

  async buy(
    buyer: Keypair,
    mint: PublicKey,
    buyAmountSol: bigint,
    slippageBasisPoints: bigint = 500n,
    latestBlockhash: string,
    priorityFeeConfig?: PriorityFeeConfig,
    commitment: Commitment = DEFAULT_COMMITMENT,
    finality: Finality = DEFAULT_FINALITY
  ): Promise<TransactionResult> {
    const bondungCurve = await this.pumpSDK.fetchBondingCurve(mint)

    let buyTx = await this.getBuyInstructionsBySolAmount(
      buyer.publicKey,
      mint,
      buyAmountSol,
      slippageBasisPoints,
      bondungCurve.creator,
      commitment
    )

    let buyResults = await sendTx(
      this.connection,
      buyTx,
      buyer.publicKey,
      [buyer],
      latestBlockhash,
      priorityFeeConfig,
      commitment,
      finality
    )
    return buyResults
  }

  async sell(
    seller: Keypair,
    mint: PublicKey,
    sellTokenAmount: bigint,
    slippageBasisPoints: bigint = 500n,
    latestBlockhash: string,
    priorityFeeConfig?: PriorityFeeConfig,
    commitment: Commitment = DEFAULT_COMMITMENT,
    finality: Finality = DEFAULT_FINALITY
  ): Promise<TransactionResult> {
    let sellTx = await this.getSellInstructionsByTokenAmount(
      seller.publicKey,
      mint,
      sellTokenAmount,
      slippageBasisPoints,
      commitment
    )

    let sellResults = await sendTx(
      this.connection,
      sellTx,
      seller.publicKey,
      [seller],
      latestBlockhash,
      priorityFeeConfig,
      commitment,
      finality
    )
    return sellResults
  }

  async deployWithMetadataUri(
    creator: Keypair,
    mint: Keypair,
    name: string,
    symbol: string,
    metadataUri: string,
    buyAmountSol: bigint,
    slippageBasisPoints: bigint = 500n,
    latestBlockhash: string,
    priorityFeeConfig?: PriorityFeeConfig,
    commitment: Commitment = DEFAULT_COMMITMENT,
    finality: Finality = DEFAULT_FINALITY
  ): Promise<TransactionResult> {
    // Skip metadata creation and use provided URI
    let createTxResult = await this.getCreateInstructions(
      creator.publicKey,
      name,
      symbol,
      metadataUri,
      mint
    )

    let newTx = new Transaction()
    if (Array.isArray(createTxResult)) {
      newTx.add(...createTxResult)
    } else {
      newTx.add(createTxResult)
    }

    if (buyAmountSol > 0) {
      const globalAccount = await this.getGlobalAccount(commitment)
      const buyAmount = globalAccount.getInitialBuyPrice(buyAmountSol)
      const buyAmountWithSlippage = calculateWithSlippageBuy(buyAmountSol, slippageBasisPoints)
      const slippage = Number(slippageBasisPoints) / 10000

      const buyTxResult = await this.getBuyInstructions(
        creator.publicKey,
        mint.publicKey,
        buyAmount,
        buyAmountWithSlippage,
        slippage,
        creator.publicKey,
        commitment
      )

      if (Array.isArray(buyTxResult.instructions)) {
        newTx.add(...buyTxResult.instructions)
      } else {
        newTx.add(buyTxResult)
      }
    }

    const result = await sendTx(
      this.connection,
      newTx,
      creator.publicKey,
      [creator, mint],
      latestBlockhash,
      priorityFeeConfig,
      commitment,
      finality
    )
    return result
  }

  async getCreateInstructions(
    creator: PublicKey,
    name: string,
    symbol: string,
    uri: string,
    mint: Keypair
  ) {
    const createInstruction = await this.pumpSDK.createInstruction(
      mint.publicKey,
      name,
      symbol,
      uri,
      creator,
      creator
    )

    return createInstruction
  }

  async getBuyInstructions(
    buyer: PublicKey,
    mint: PublicKey,
    amount: bigint,
    solAmount: bigint,
    slippage: number,
    bondingCurveCreator: PublicKey,
    commitment: Commitment = DEFAULT_COMMITMENT
  ): Promise<Transaction> {
    const associatedUser = await getAssociatedTokenAddress(mint, buyer, false)

    let transaction = new Transaction()

    try {
      await getAccount(this.connection, associatedUser, commitment)
    } catch (e) {
      transaction.add(createAssociatedTokenAccountInstruction(buyer, associatedUser, buyer, mint))
    }

    const global = await this.pumpSDK.fetchGlobal()
    const bondingCurveAccountInfo = await this.connection.getAccountInfo(
      this.getBondingCurvePDA(mint),
      commitment
    )

    const buyInstructionResult = await this.pumpSDK.buyInstructions(
      global,
      bondingCurveAccountInfo,
      bondingCurveCreator,
      mint,
      buyer,
      new BN(amount.toString()),
      new BN(solAmount.toString()),
      slippage,
      buyer
    )

    if (Array.isArray(buyInstructionResult)) {
      transaction.add(...buyInstructionResult)
    } else {
      transaction.add(buyInstructionResult)
    }

    return transaction
  }

  async getBuyInstructionsBySolAmount(
    buyer: PublicKey,
    mint: PublicKey,
    buyAmountSol: bigint,
    slippageBasisPoints: bigint = 500n,
    bondingCurveCreator: PublicKey,
    commitment: Commitment = DEFAULT_COMMITMENT
  ): Promise<Transaction> {
    let bondingCurveAccount = await this.getBondingCurveAccount(mint, commitment)
    if (!bondingCurveAccount) {
      throw new Error(`Bonding curve account not found: ${mint.toBase58()}`)
    }

    let buyAmount = bondingCurveAccount.getBuyPrice(buyAmountSol)
    let buyAmountWithSlippage = calculateWithSlippageBuy(buyAmountSol, slippageBasisPoints)

    // let globalAccount = await this.getGlobalAccount(commitment) // Not needed if getBuyInstructions handles global
    const slippage = Number(slippageBasisPoints) / 10000

    return await this.getBuyInstructions(
      buyer,
      mint,
      buyAmount,
      buyAmountWithSlippage,
      slippage,
      bondingCurveCreator
    )
  }

  //sell
  async getSellInstructionsByTokenAmount(
    seller: PublicKey,
    mint: PublicKey,
    sellTokenAmount: bigint,
    slippageBasisPoints: bigint = 500n,
    commitment: Commitment = DEFAULT_COMMITMENT
  ) {
    let bondingCurveAccount = await this.getBondingCurveAccount(mint, commitment)
    if (!bondingCurveAccount) {
      throw new Error(`Bonding curve account not found: ${mint.toBase58()}`)
    }

    let globalAccount = await this.getGlobalAccount(commitment)

    let minSolOutput = bondingCurveAccount.getSellPrice(
      sellTokenAmount,
      globalAccount.feeBasisPoints
    )

    let sellAmountWithSlippage = calculateWithSlippageSell(minSolOutput, slippageBasisPoints)

    return await this.getSellInstructions(
      seller,
      mint,
      globalAccount.feeRecipient,
      sellTokenAmount,
      sellAmountWithSlippage
    )
  }

  async getSellInstructions(
    seller: PublicKey,
    mint: PublicKey,
    feeRecipient: PublicKey,
    amount: bigint,
    minSolOutput: bigint
  ) {
    const global = await this.pumpSDK.fetchGlobal()
    const bondingCurveAccountInfo = await this.connection.getAccountInfo(
      this.getBondingCurvePDA(mint)
    )
    
    const slippage = 0.01 // 1% default slippage, can be adjusted
    
    const instructions = await this.pumpSDK.sellInstructions(
      global,
      bondingCurveAccountInfo,
      mint,
      seller,
      new BN(amount.toString()),
      new BN(minSolOutput.toString()),
      slippage
    )

    let transaction = new Transaction()
    transaction.add(...instructions)

    return transaction
  }

  async getBondingCurveAccount(mint: PublicKey, commitment: Commitment = DEFAULT_COMMITMENT) {
    const tokenAccount = await this.connection.getAccountInfo(
      this.getBondingCurvePDA(mint),
      commitment
    )
    if (!tokenAccount) {
      return null
    }
    return BondingCurveAccount.fromBuffer(tokenAccount!.data)
  }

  async getGlobalAccount(commitment: Commitment = DEFAULT_COMMITMENT) {
    const [globalAccountPDA] = PublicKey.findProgramAddressSync(
      [Buffer.from(GLOBAL_ACCOUNT_SEED)],
      new PublicKey(PUMP_FUN_PROGRAM_ID)
    )

    const tokenAccount = await this.connection.getAccountInfo(globalAccountPDA, commitment)

    return GlobalAccount.fromBuffer(tokenAccount!.data)
  }

  creatorVaultPda(programId: PublicKey, creator: PublicKey) {
    const [creatorVault] = PublicKey.findProgramAddressSync(
      [Buffer.from('creator-vault'), creator.toBuffer()],
      programId
    )
    return creatorVault
  }

  getBondingCurvePDA(mint: PublicKey) {
    return PublicKey.findProgramAddressSync(
      [Buffer.from(BONDING_CURVE_SEED), mint.toBuffer()],
      new PublicKey(PUMP_FUN_PROGRAM_ID)
    )[0]
  }

  async createTokenMetadata(
    create: CreateTokenMetadata,
    proxyUrl?: string
  ): Promise<TokenMetadataResponse> {
    try {
      // Validate the image data
      if (!create.icon_base64) {
        console.warn('No image data provided')
        throw new Error('Image data is required')
      }

      // Convert base64 to buffer
      const base64Data = create.icon_base64.split(',').pop() || ''
      const imageBuffer = Buffer.from(base64Data, 'base64')

      // Use superagent to make the request
      const req = superagent.post('https://pump.fun/api/ipfs')
        .field('name', create.name)
        .field('symbol', create.symbol)
        .field('description', create.description)
        .field('showName', 'true')

      // Add optional fields only if they exist
      if (create.twitter) {
        req.field('twitter', create.twitter)
      }
      if (create.telegram) {
        req.field('telegram', create.telegram)
      }
      if (create.website) {
        req.field('website', create.website)
      }

      if (process.env.USE_DEV_PROXY) {
        // Set proxy if provided
        req.proxy("http://localhost:7890")
      }

      // Attach the image file and set headers
      const response = await req
        .attach('file', imageBuffer, {
          filename: `image_${Date.now()}.png`,
          contentType: 'image/png',
        })
        .set('User-Agent', 'Apifox/1.0.0 (https://apifox.com)')

      // Since TypeScript definitions aren't working properly, we'll cast response to any
      const responseAny = response as any

      // Check if the response status is not successful
      if (responseAny.status >= 400) {
        throw new Error(`Server responded with status: ${responseAny.status}, message: ${responseAny.body?.message || 'Unknown error'}`)
      }

      const responseData = responseAny.body as TokenMetadataResponse

      // Ensure the response has the metadataUri field
      if (!responseData.metadataUri && responseData.uri) {
        responseData.metadataUri = responseData.uri
      }

      return responseData
    } catch (error) {
      console.error('Error in createTokenMetadata:', error)
      throw error
    }
  }

  /**
   * Get bonding curve info for a token
   */
  async getBondingCurveInfo(mint: PublicKey, commitment: Commitment = DEFAULT_COMMITMENT) {
    return await this.getBondingCurveAccount(mint, commitment)
  }

  /**
   * Calculate expected token amount from buy
   */
  calculateBuyAmount(
    solAmount: bigint,
    virtualSolReserves: bigint,
    virtualTokenReserves: bigint
  ): bigint {
    // Using constant product formula: k = x * y
    // After buying: (x + dx) * (y - dy) = k
    // dy = y - k / (x + dx) = y - (x * y) / (x + dx) = y * dx / (x + dx)
    const k = virtualSolReserves * virtualTokenReserves
    const newSolReserves = virtualSolReserves + solAmount
    const newTokenReserves = k / newSolReserves
    const tokenAmount = virtualTokenReserves - newTokenReserves
    
    return tokenAmount
  }

  /**
   * Calculate expected SOL amount from sell
   */
  calculateSellAmount(
    tokenAmount: bigint,
    virtualSolReserves: bigint,
    virtualTokenReserves: bigint
  ): bigint {
    // Using constant product formula: k = x * y
    const k = virtualSolReserves * virtualTokenReserves
    const newTokenReserves = virtualTokenReserves + tokenAmount
    const newSolReserves = k / newTokenReserves
    const solAmount = virtualSolReserves - newSolReserves
    
    return solAmount
  }

  /**
   * Get buy instruction
   */
  async getBuyInstruction(
    buyer: PublicKey,
    mint: PublicKey,
    buyAmountSol: bigint,
    minTokens: bigint,
    slippageBps: bigint
  ) {
    const minTokensWithSlippage = calculateWithSlippageBuy(minTokens, slippageBps)
    
    return await this.getBuyInstructions(
      buyer,
      mint,
      minTokens,
      minTokensWithSlippage,
      Number(slippageBps) / 10000,
      buyer
    )
  }

  /**
   * Get sell instruction
   */
  async getSellInstruction(
    seller: PublicKey,
    mint: PublicKey,
    sellTokenAmount: bigint,
    minSol: bigint,
    slippageBps: bigint
  ) {
    const minSolWithSlippage = calculateWithSlippageSell(minSol, slippageBps)
    
    return await this.getSellInstructionsByTokenAmount(
      seller,
      mint,
      sellTokenAmount,
      slippageBps
    )
  }

}
