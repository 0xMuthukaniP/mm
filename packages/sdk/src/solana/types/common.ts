import { VersionedTransactionResponse } from '@solana/web3.js'

export type TransactionResult = {
  success: boolean
  signature?: string
  bundleId?: string
  error?: unknown
  results?: VersionedTransactionResponse
}
