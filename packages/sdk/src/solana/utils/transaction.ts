import {
  Commitment,
  ComputeBudgetProgram,
  Connection,
  Finality,
  Keypair,
  PublicKey,
  sendAndConfirmTransaction,
  SendTransactionError,
  Transaction,
  TransactionInstruction,
  TransactionMessage,
  VersionedTransaction,
  VersionedTransactionResponse
} from '@solana/web3.js'
import { encode } from 'bs58'
import dotenv from 'dotenv'
import { PriorityFeeConfig } from '../../market_maker/types.js'
import { sendBundleNoWaitResultByRpc } from '../jito/bundle.js'
import { getRandomTipAccount } from '../jito/config.js'
import { addTipTx } from '../jito/tip.js'
import { TransactionResult } from '../types/common.js'

dotenv.config()

export const DEFAULT_COMMITMENT: Commitment = 'finalized'
export const DEFAULT_FINALITY: Finality = 'finalized'

export const calculateWithSlippageBuy = (amount: bigint, basisPoints: bigint) => {
  return amount + (amount * basisPoints) / 10000n
}

export const calculateWithSlippageSell = (amount: bigint, basisPoints: bigint) => {
  return amount - (amount * basisPoints) / 10000n
}

export async function sendTxByJito(
  connection: Connection,
  tx: Transaction,
  payer: PublicKey,
  signers: Keypair[],
  priorityFeesConfig?: PriorityFeeConfig
) { }

export async function sendTx(
  connection: Connection,
  tx: Transaction,
  payer: PublicKey,
  signers: Keypair[],
  latestBlockhash: string,
  priorityFeesConfig?: PriorityFeeConfig,
  commitment: Commitment = DEFAULT_COMMITMENT,
  finality: Finality = DEFAULT_FINALITY
): Promise<TransactionResult> {
  let newTx = new Transaction()

  if (priorityFeesConfig && priorityFeesConfig.priorityFee) {
    const modifyComputeUnits = ComputeBudgetProgram.setComputeUnitLimit({
      units: priorityFeesConfig.priorityFee.unitLimit
    })

    const addPriorityFee = ComputeBudgetProgram.setComputeUnitPrice({
      microLamports: priorityFeesConfig.priorityFee.unitPrice
    })
    newTx.add(modifyComputeUnits)
    newTx.add(addPriorityFee)
  }

  newTx.add(tx)

  let versionedTx = await buildVersionedTx(connection, payer, newTx, commitment)
  versionedTx.sign(signers)

  if (
    priorityFeesConfig &&
    priorityFeesConfig.jitoConfig &&
    priorityFeesConfig.jitoConfig.useJito
  ) {
    const serializedTXs = []
    serializedTXs.push(encode(versionedTx.serialize()))

    const tipTxRes = await addTipTx(
      signers[0],
      priorityFeesConfig.jitoConfig.tipLamports,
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
        error: 'Transaction failed'
      }
    }
  } else {
    try {
      const sig = await connection.sendTransaction(versionedTx, {
        skipPreflight: false
      })
      let txLink = `https://solscan.io/tx/${sig}`
      if (process.env.SOLANA_NETWORK === 'devnet') {
        txLink += `?cluster=${process.env.SOLANA_NETWORK}`
      }
      console.log('Tx link:', txLink)

      let txResult = await getTxDetails(connection, sig, commitment, finality)
      if (!txResult) {
        return {
          success: false,
          error: 'Transaction failed',
          results: txResult || undefined
        }
      }
      return {
        success: true,
        signature: sig,
        results: txResult
      }
    } catch (e) {
      if (e instanceof SendTransactionError) {
        let ste = e as SendTransactionError
        console.error('SendTransactionError:', e)
        console.log('SendTransactionError message:', e.message)

        // Get detailed logs from the error - SendTransactionError has logs property
        const logs = (ste as any).logs || []
        console.log('Transaction logs:', logs)

        // Include transaction message and logs in the error
        return {
          error: {
            type: 'SendTransactionError',
            message: e.message,
            logs: logs,
            details: e.toString()
          },
          success: false
        }
      } else {
        console.error('Transaction error:', e)
      }
      return {
        error: e,
        success: false
      }
    }
  }
}

export const buildVersionedTx = async (
  connection: Connection,
  payer: PublicKey,
  tx: Transaction,
  commitment: Commitment = DEFAULT_COMMITMENT
): Promise<VersionedTransaction> => {
  const blockHash = (await connection.getLatestBlockhash(commitment)).blockhash

  let messageV0 = new TransactionMessage({
    payerKey: payer,
    recentBlockhash: blockHash,
    instructions: tx.instructions
  }).compileToV0Message()

  return new VersionedTransaction(messageV0)
}

export const getTxDetails = async (
  connection: Connection,
  sig: string,
  commitment: Commitment = DEFAULT_COMMITMENT,
  finality: Finality = DEFAULT_FINALITY,
  blockhash?: string,
  lastValidBlockHeight?: number,
  maxRetries: number = 3
): Promise<VersionedTransactionResponse | null> => {
  console.log(`[getTxDetails] Starting confirmation for tx: ${sig}, retries: ${maxRetries}`)
  
  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      console.log(`[getTxDetails] Attempt ${attempt}/${maxRetries} for tx: ${sig}`)
      
      let blockInfo
      if (blockhash && lastValidBlockHeight) {
        // Use provided blockhash from transaction
        blockInfo = { blockhash, lastValidBlockHeight }
      } else {
        // Fallback to latest blockhash (less reliable)
        const latestBlockHash = await connection.getLatestBlockhash()
        blockInfo = latestBlockHash
      }

      // Try to confirm transaction with timeout
      try {
        await connection.confirmTransaction(
          {
            blockhash: blockInfo.blockhash,
            lastValidBlockHeight: blockInfo.lastValidBlockHeight,
            signature: sig
          },
          commitment
        )
        console.log(`[getTxDetails] Transaction confirmed: ${sig}`)
      } catch (confirmError) {
        console.warn(`[getTxDetails] Confirmation failed on attempt ${attempt}: ${confirmError}`)
        
        // Don't fail immediately - try to get the transaction anyway
        if (attempt === maxRetries) {
          console.log(`[getTxDetails] Max retries reached, checking if transaction exists anyway`)
        } else {
          // Wait before retry
          await new Promise(resolve => setTimeout(resolve, 2000 * attempt))
          continue
        }
      }

      // Try to get transaction details
      const tx = await connection.getTransaction(sig, {
        maxSupportedTransactionVersion: 0,
        commitment: finality
      })

      if (tx) {
        console.log(`[getTxDetails] Transaction found: ${sig}, status: ${tx.meta?.err ? 'failed' : 'success'}`)
        return tx
      } else {
        console.warn(`[getTxDetails] Transaction not found yet: ${sig}`)
        
        // If this is not the last attempt, wait and retry
        if (attempt < maxRetries) {
          await new Promise(resolve => setTimeout(resolve, 3000 * attempt))
          continue
        }
      }
    } catch (error) {
      console.error(`[getTxDetails] Error on attempt ${attempt}: ${error}`)
      
      if (attempt === maxRetries) {
        console.error(`[getTxDetails] All attempts failed for tx: ${sig}`)
        break
      }
      
      // Wait before retry
      await new Promise(resolve => setTimeout(resolve, 2000 * attempt))
    }
  }

  // Final attempt: just try to get transaction without confirmation
  console.log(`[getTxDetails] Final fallback attempt for tx: ${sig}`)
  try {
    const tx = await connection.getTransaction(sig, {
      maxSupportedTransactionVersion: 0,
      commitment: 'confirmed' // Use confirmed instead of finalized as fallback
    })
    
    if (tx) {
      console.log(`[getTxDetails] Transaction found in fallback: ${sig}`)
      return tx
    }
  } catch (fallbackError) {
    console.error(`[getTxDetails] Fallback also failed: ${fallbackError}`)
  }

  console.error(`[getTxDetails] Transaction completely failed to confirm: ${sig}`)
  return null
}

export async function createTransaction(
  connection: Connection,
  instructions: TransactionInstruction[],
  payer: PublicKey,
  priorityFeeInSol: number = 0
): Promise<Transaction> {
  const modifyComputeUnits = ComputeBudgetProgram.setComputeUnitLimit({
    units: 1000000
  })

  const transaction = new Transaction().add(modifyComputeUnits)

  if (priorityFeeInSol > 0) {
    const microLamports = priorityFeeInSol * 1_000_000_000 // convert SOL to microLamports
    const addPriorityFee = ComputeBudgetProgram.setComputeUnitPrice({
      microLamports
    })
    transaction.add(addPriorityFee)
  }

  transaction.add(...instructions)

  transaction.feePayer = payer
  transaction.recentBlockhash = (await connection.getLatestBlockhash()).blockhash
  return transaction
}

export async function sendAndConfirmTransactionWrapper(
  connection: Connection,
  transaction: Transaction,
  signers: any[]
) {
  try {
    const signature = await sendAndConfirmTransaction(connection, transaction, signers, {
      skipPreflight: true,
      preflightCommitment: 'confirmed'
    })
    console.log('Transaction confirmed with signature:', signature)
    return signature
  } catch (error) {
    console.error('Error sending transaction:', error)
    return null
  }
}

export function bufferFromUInt64(value: number | string) {
  let buffer = Buffer.alloc(8)
  buffer.writeBigUInt64LE(BigInt(value))
  return buffer
}
