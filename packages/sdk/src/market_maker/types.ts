export type ExecuteResult = {
  success: boolean
  signature?: string
  error?: string
}

export type PriorityFee = {
  unitLimit: number
  unitPrice: number
}

export type JitoConfig = {
  tipLamports: number
  useJito: boolean
}

export type PriorityFeeConfig = {
  priorityFee?: PriorityFee
  jitoConfig?: JitoConfig
  // New fields for global network configuration
  priorityFeeMultiplier?: number
  maxPriorityFeeLamports?: number
}

export type CreateAndBuyTokenMetadataParams = {
  name: string
  symbol: string
  description: string
  amount: number
  twitter?: string
  telegram?: string
  website?: string
  icon_base64?: string
}

export type SinglePumpSwapParams = {
  from: string
  target: string
  amount: number
  payer: string
  slippage: number
  buy?: boolean
}
