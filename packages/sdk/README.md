# Market Maker SDK

This SDK provides utilities and functions for interacting with blockchain networks, particularly Solana.

## Installation

```bash
bun install @stardust-labs/sdk
```

## Usage

### Solana Balance Utilities

The SDK provides utilities for checking SOL and SPL token balances.

#### SOL Balance

```typescript
import { getSOLBalance, getMultipleSOLBalances } from '@stardust-labs/sdk'

// Get SOL balance for a single address
const balance = await getSOLBalance('7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV', {
  network: 'mainnet' // 'mainnet', 'devnet', or 'custom'
})
console.log(`SOL Balance: ${balance}`)

// Get SOL balances for multiple addresses
const addresses = [
  '7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV',
  'So11111111111111111111111111111111111111112'
]
const balances = await getMultipleSOLBalances(addresses, {
  network: 'devnet'
})
console.log('SOL Balances:', balances)
```

#### SPL Token Balances

```typescript
import { getTokenBalance, getTokenBalances, getTokenAccountsInfo } from '@stardust-labs/sdk'

// USDC mint address
const usdcMint = 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v'

// Get balance for a specific token
const tokenBalance = await getTokenBalance(
  '7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV',
  usdcMint,
  { network: 'mainnet' }
)
console.log(`USDC Balance: ${tokenBalance}`)

// Get all token balances
const allTokens = await getTokenBalances('7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV', {
  network: 'mainnet',
  includeZeroBalances: false // Skip tokens with zero balance
})
console.log('All token balances:', allTokens)

// Get detailed token account info
const tokenAccounts = await getTokenAccountsInfo('7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV', {
  network: 'mainnet'
})
console.log('Token accounts:', tokenAccounts)
```

### Custom RPC URLs

You can configure custom RPC URLs in multiple ways:

#### 1. Using Environment Variables

```bash
# Default RPC URL for all networks
SOLANA_RPC_URL=https://your-custom-rpc.com

# Network-specific RPC URLs
SOLANA_DEVNET_RPC_URL=https://your-devnet-rpc.com
```

Environment variables are resolved in this order:

1. Network-specific URL (e.g., `SOLANA_DEVNET_RPC_URL` for devnet)
2. General URL (`SOLANA_RPC_URL`)
3. Default public endpoints

#### 2. Using Options Parameter

```typescript
// Using a custom RPC URL for a specific request
const balance = await getSOLBalance('7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV', {
  network: 'custom',
  customRpcUrl: 'https://your-custom-rpc.com'
})

// Specifying commitment level
const balance = await getSOLBalance('7LiTpNUZpGhRc2Bw3cbpcYhCVe24iiJAV5RgTZ9ZpfKV', {
  network: 'mainnet',
  commitment: 'finalized' // 'processed', 'confirmed', or 'finalized'
})
```

## License

MIT

# PumpFun SDK

SDK for interacting with the Pump.fun platform on Solana.

## Installation

```bash
bun install
```

## Features

- Create and manage tokens on Pump.fun
- Buy and sell tokens
- Token metadata management
- Proxy support for API calls

## Using Proxy with the SDK

The SDK supports using a proxy server for API calls when creating token metadata or performing other operations that involve external API calls.

### Setting up proxy for token metadata creation

```typescript
import { Connection, Keypair } from '@solana/web3.js'
import { AnchorProvider } from '@coral-xyz/anchor'
import { PumpFunSDK } from './src/solana/methods/pump_fun'

// Initialize SDK
const connection = new Connection('https://api.mainnet-beta.solana.com')
const keypair = Keypair.generate()
const wallet = {
  publicKey: keypair.publicKey,
  signTransaction: async tx => {
    tx.partialSign(keypair)
    return tx
  },
  signAllTransactions: async txs => {
    return txs.map(tx => {
      tx.partialSign(keypair)
      return tx
    })
  }
}
const provider = new AnchorProvider(connection, wallet, {})
const pumpFunSDK = new PumpFunSDK(provider)

// Create token metadata with proxy
const metadata = {
  name: 'My Token',
  symbol: 'MYTOKEN',
  description: 'A test token',
  amount: 1000,
  icon_base64: '...' // Base64 encoded image
}

// Specify your proxy URL
const proxyUrl = 'http://your-proxy-server:8080'

// Create token metadata using proxy
const result = await pumpFunSDK.createTokenMetadata(metadata, proxyUrl)
console.log('Metadata URI:', result.metadataUri)

// Create and buy token using proxy
const mint = Keypair.generate()
const blockHash = await pumpFunSDK.getLatestBlockHash()
const createAndBuyResult = await pumpFunSDK.createAndBuy(
  keypair,
  mint,
  metadata,
  1000000n, // Buy amount in lamports
  500n, // Slippage in basis points
  blockHash,
  undefined, // Priority fee config
  'confirmed', // Commitment
  'confirmed', // Finality
  proxyUrl // Proxy URL
)
```

## Supported proxy formats

The SDK uses superagent-proxy internally, which supports the following proxy formats:

- HTTP: `http://proxy-server.com:3128`
- HTTPS: `https://proxy-server.com:3128`
- SOCKS: `socks://username:password@proxy-server.com:1080`

## Full example

See the complete example in `src/examples/proxy-example.ts`.

## Building

```bash
bun run build
```

## Testing

```bash
bun run test
```
