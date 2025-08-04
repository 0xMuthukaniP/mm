export type BundleStatusResult = {
  transactionsHash: string[]
  bundleId: string
  slot: number
  timestamp: number
  attempts: number
}

export type BundleResult = {
  uuid: string
  timestamp: number
  validatorIdentity: string
  transactions: string[]
  slot: number
  status: string
  landedTipLamports: number
  signer: string
  __typename: string
}
