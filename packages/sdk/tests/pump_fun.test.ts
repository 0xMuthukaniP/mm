import { getKeypair } from '@stardust-labs/sdk/src/solana/config/keypair'
import { PumpFunSDK } from '@stardust-labs/sdk/src/solana/methods/pump_fun'
import { CreateTokenMetadata } from '@stardust-labs/sdk/src/solana/types/pump_fun'
import { AnchorProvider, Wallet } from '@coral-xyz/anchor'
import { Connection, Keypair, LAMPORTS_PER_SOL, PublicKey } from '@solana/web3.js'
import dotenv from 'dotenv'
import { printSOLBalance } from './utils'
import { JitoConfig, PriorityFee, PriorityFeeConfig } from '../src'
import * as fs from 'fs'
import * as path from 'path'

function getIconBase64() {
  const iconPath = path.join(__dirname, 'example_coin.png')
  const buffer = fs.readFileSync(iconPath)
  return buffer.toString('base64')
}

describe('PumpFunSDK', () => {
  let sdk: PumpFunSDK
  let creator: Keypair
  let mint: Keypair
  let connection: Connection
  let payer: Keypair
  let testKeypair: Keypair
  let testMint: PublicKey

  const SLIPPAGE_BASIS_POINTS = 500n
  let latestBlockhash: string
  beforeEach(async () => {
    console.log('path', require('path').resolve(process.cwd(), '../../../.env'))

    console.log('Start init test environment...')
    console.log('RPC URL:', process.env.SOLANA_RPC_URL)
    console.log('Wallet Path:', process.env.SOLANA_WALLET_PATH)

    connection = new Connection(process.env.SOLANA_RPC_URL || '')
    testKeypair = getKeypair(
      process.env.SOLANA_WALLET_PATH || '',
      process.env.SOLANA_WALLET_BASE64 || ''
    )

    const wallet = new Wallet(testKeypair)
    const provider = new AnchorProvider(connection, wallet, {
      commitment: 'finalized'
    })

    console.log('Wallet:', wallet.publicKey.toBase58())
    sdk = new PumpFunSDK(provider)
    creator = Keypair.generate()
    mint = Keypair.generate()
    payer = Keypair.generate()

    console.log('Check wallet balance...')
    await printSOLBalance(connection, testKeypair.publicKey, 'Test Account keypair')

    const latestBlockhashResult = await connection.getLatestBlockhash()
    latestBlockhash = latestBlockhashResult.blockhash

    testMint = new PublicKey('CqwNH9c9oggAhXyhp9CpgqNyNTYjNXk5MxwdmY7sJehv')
    console.log('Test environment initialized')
  })

  test('createAndBuy', async () => {
    console.log('start crcreateAndBuy coin...')

    const createTokenMetadata: CreateTokenMetadata = {
      name: 'Test Token',
      symbol: 'TEST',
      description: 'Test token description',
      twitter: 'https://twitter.com/test',
      telegram: 'https://t.me/test',
      website: 'https://test.com',
      icon_base64: getIconBase64(),
      amount: 0.001
    }

    const priorityFee: PriorityFee = {
      unitLimit: 250000,
      unitPrice: 250000
    }
    const jitoConfig: JitoConfig = {
      tipLamports: 1000000,
      useJito: false
    }

    const priorityFeeConfig: PriorityFeeConfig = {
      priorityFee,
      jitoConfig
    }

    const result = await sdk.createAndBuy(
      testKeypair,
      mint,
      createTokenMetadata,
      BigInt(0.0001 * LAMPORTS_PER_SOL),
      SLIPPAGE_BASIS_POINTS,
      latestBlockhash,
      priorityFeeConfig
    )

    console.log('Transaction result:', JSON.stringify(result, null, 2))

    expect(result).toBeDefined()
    expect(result.signature).toBeDefined()
  }, 60000) // 增加到60秒

  test('buy', async () => {
    const buyer = testKeypair
    const buyAmountSol = BigInt(0.00001 * LAMPORTS_PER_SOL)
    const slippageBasisPoints = SLIPPAGE_BASIS_POINTS

    const result = await sdk.buy(
      buyer,
      testMint,
      buyAmountSol,
      slippageBasisPoints,
      latestBlockhash
    )

    expect(result).toBeDefined()
    expect(result.signature).toBeDefined()
  })

  test('sell', async () => {
    const sellTokenAmount = 1000n
    const slippageBasisPoints = 500n
    const seller = testKeypair
    const result = await sdk.sell(
      seller,
      testMint,
      sellTokenAmount,
      slippageBasisPoints,
      latestBlockhash
    )

    expect(result).toBeDefined()
    expect(result.signature).toBeDefined()
  })

  test('getBondingCurveAccount', async () => {
    const account = await sdk.getBondingCurveAccount(testMint)
    console.log('Bonding curve account:', account)
    expect(account).toBeDefined()
  })

  test('getGlobalAccount', async () => {
    const account = await sdk.getGlobalAccount()
    console.log('Global account:', account)
    expect(account).toBeDefined()
  })

  test('getBondingCurvePDA', () => {
    const pda = sdk.getBondingCurvePDA(testMint)
    console.log('Bonding curve PDA:', pda)
    expect(pda).toBeDefined()
    expect(pda).toBeInstanceOf(PublicKey)
  })
})
