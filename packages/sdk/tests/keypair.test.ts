import { Keypair } from '@solana/web3.js'
import dotenv from 'dotenv'
import * as fs from 'fs'
import bs58 from 'bs58'

console.log('path', require('path').resolve(process.cwd(), '../../.env'))

describe('Keypair', () => {
  test('keypair to base64', async () => {
    console.log('Wallet Path:', process.env.SOLANA_WALLET_PATH)

    const path = process.env.SOLANA_WALLET_PATH!
    const jsonData = fs.readFileSync(path, 'utf8')
    const keypairData = JSON.parse(jsonData)
    const base64String = Buffer.from(keypairData).toString('base64')
    console.log(base64String)

    const uint8Array = Buffer.from(base64String, 'base64')
    const keypair = Keypair.fromSecretKey(uint8Array)
    const secretKey = keypair.secretKey
    const publicKey = keypair.publicKey
    const base58Str = secretKey.toString()
    const base64Str = Buffer.from(secretKey).toString('base64')
    console.log(base64Str)
    console.log(base58Str)
    console.log(keypair.publicKey.toString())
  }, 60000)

  test('from base64 to base58', async () => {
    const base64Str = process.env.SOLANA_SNIPER_BASEE64!
    const uint8Array = Buffer.from(base64Str, 'base64')
    const base58Str = bs58.encode(uint8Array)
    console.log('base58Str', base58Str)
  }, 60000)
})

function base64ToBase58(base64Str: string): string {
  const uint8Array = Buffer.from(base64Str, 'base64')
  return bs58.encode(uint8Array)
}
