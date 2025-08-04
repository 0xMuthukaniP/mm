import { Keypair } from '@solana/web3.js'

export function getKeypairFromBase64(base64Keypair: string): Keypair {
  const privateKey = Buffer.from(base64Keypair, 'base64')
  const jsonData = JSON.parse(privateKey.toString('utf8'))
  return Keypair.fromSecretKey(new Uint8Array(jsonData))
}
