import {
  Keypair,
  PublicKey,
  SystemProgram,
  TransactionMessage,
  VersionedTransaction
} from '@solana/web3.js'
import { encode } from 'bs58'

export type TipTxRes = {
  signature: string
  tx: VersionedTransaction
}

export function addTipTx(
  keypair: Keypair,
  tipLamports: number,
  tipAccount: PublicKey,
  recentBlockhash: string
): TipTxRes {
  const tipIx = SystemProgram.transfer({
    fromPubkey: keypair.publicKey,
    toPubkey: tipAccount,
    lamports: tipLamports
  })
  const instructions = [tipIx]
  const messageV0 = new TransactionMessage({
    payerKey: keypair.publicKey,
    recentBlockhash: recentBlockhash,
    instructions
  }).compileToV0Message()
  const tx = new VersionedTransaction(messageV0)
  tx.sign([keypair])
  const signature = encode(tx.signatures[0])
  return {
    signature,
    tx
  }
}
