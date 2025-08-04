import { PublicKey } from '@solana/web3.js'
import { CreateAndBuyTokenMetadataParams } from '../../market_maker/types'

export type CreateTokenMetadata = CreateAndBuyTokenMetadataParams

export type TokenMetadata = {
  name: string
  symbol: string
  description: string
  image: string
  showName: boolean
  createdOn: string
  twitter: string
}

export type TokenMetadataResponse = {
  uri: string
  metadataUri?: string
  [key: string]: any
}

export type CreateEvent = {
  name: string
  symbol: string
  uri: string
  mint: PublicKey
  bondingCurve: PublicKey
  user: PublicKey
}

export type TradeEvent = {
  mint: PublicKey
  solAmount: bigint
  tokenAmount: bigint
  isBuy: boolean
  user: PublicKey
  timestamp: number
  virtualSolReserves: bigint
  virtualTokenReserves: bigint
  realSolReserves: bigint
  realTokenReserves: bigint
}

export type CompleteEvent = {
  user: PublicKey
  mint: PublicKey
  bondingCurve: PublicKey
  timestamp: number
}

export type SetParamsEvent = {
  feeRecipient: PublicKey
  initialVirtualTokenReserves: bigint
  initialVirtualSolReserves: bigint
  initialRealTokenReserves: bigint
  tokenTotalSupply: bigint
  feeBasisPoints: bigint
}

export interface PumpFunEventHandlers {
  createEvent: CreateEvent
  tradeEvent: TradeEvent
  completeEvent: CompleteEvent
  setParamsEvent: SetParamsEvent
}

export type PumpFunEventType = keyof PumpFunEventHandlers
