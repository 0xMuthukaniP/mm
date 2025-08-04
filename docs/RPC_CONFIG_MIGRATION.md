# RPC Configuration Migration Guide

## Overview
All hardcoded RPC endpoints have been replaced with environment variables and network-based selection for better security and configuration management. Users can now select the specific network environment (mainnet/devnet/testnet) through the UI.

## Environment Variables

### Root `.env` file
```env
# Solana RPC Configuration
SOLANA_RPC_URL="https://api.devnet.solana.com"
SOLANA_MAINNET_RPC_URL="https://api.mainnet-beta.solana.com"
SOLANA_DEVNET_RPC_URL="https://api.devnet.solana.com"
SOLANA_TESTNET_RPC_URL="https://api.testnet.solana.com"
```

### App `.env.local` file
```env
# Solana RPC Configuration (for Next.js client-side)
NEXT_PUBLIC_SOLANA_RPC_URL="https://api.devnet.solana.com"
NEXT_PUBLIC_SOLANA_MAINNET_RPC_URL="https://api.mainnet-beta.solana.com"
NEXT_PUBLIC_SOLANA_DEVNET_RPC_URL="https://api.devnet.solana.com"
NEXT_PUBLIC_SOLANA_TESTNET_RPC_URL="https://api.testnet.solana.com"
```

## Updated Files

### 1. Configuration Files
- `/root/market-maker/.env` - Added RPC environment variables
- `/root/market-maker/packages/app/.env.local` - Added Next.js public RPC variables

### 2. Utility Files Created
- `/root/market-maker/packages/app/src/lib/rpc-config.ts` - Client-side RPC configuration
- `/root/market-maker/packages/app/src/lib/server-rpc-config.ts` - Server-side RPC configuration
- `/root/market-maker/packages/app/src/lib/network-validation.ts` - Network validation utilities

### 3. Updated Components
- `packages/app/src/components/pages/release/release-view.tsx` - Added network selection UI and uses `getRpcEndpoint(selectedNetwork)`
- `packages/app/src/components/pages/funds-transfer/funds-transfer-view.tsx` - Added network selection UI and uses `getRpcEndpoint(selectedNetwork)`

### 4. Updated API Routes
- `packages/app/src/app/api/trading/pump-swap/route.ts` - Accepts network parameter and uses `getServerRpcEndpoint(network)`
- `packages/app/src/app/api/trading/amm-swap/route.ts` - Accepts network parameter and uses `getServerRpcEndpoint(network)`

### 5. Updated Tests
- `packages/task-scheduler/tests/create-task/token-release.ts` - Uses network-specific environment variables
- `packages/task-scheduler/tests/create-task/single-pump-swap.ts` - Uses network-specific environment variables
- `packages/sdk/tests/solana-balance.test.ts` - Fixed to handle environment variables correctly

## Usage

### Client-side (React components)
```typescript
import { getRpcEndpoint } from '@/lib/rpc-config'

// Network is now required, no default
const rpcUrl = getRpcEndpoint('devnet') // or 'mainnet', 'testnet'
```

### Server-side (API routes)
```typescript
import { getServerRpcEndpoint } from '@/lib/server-rpc-config'
import { isValidSolanaNetwork } from '@/lib/network-validation'

// Validate network first
if (!isValidSolanaNetwork(network)) {
  throw new Error('Invalid network')
}

const rpcUrl = getServerRpcEndpoint(network)
```

### Network Validation
```typescript
import { 
  isValidSolanaNetwork, 
  validateSolanaNetwork, 
  getSafeNetwork,
  shouldEnableJito,
  getTaskEnvironment 
} from '@/lib/network-validation'

// Check if network is valid
if (isValidSolanaNetwork('devnet')) { /* ... */ }

// Validate and throw if invalid
validateSolanaNetwork(userInput)

// Get safe network with fallback
const network = getSafeNetwork(userInput, 'devnet')

// Check if Jito should be enabled (only mainnet)
const enableJito = shouldEnableJito(network)

// Get task environment for task runner
const environment = getTaskEnvironment(network) // 'mainnet' or 'testnet'
```

### SDK Usage
The SDK already supports environment variables through its `getRpcUrl()` function:
```typescript
import { getRpcUrl } from '@stardust-labs/sdk'

const rpcUrl = getRpcUrl({ network: 'devnet' })
```

## Production Configuration

For production deployment:
1. Set your actual RPC endpoints in the environment variables
2. Use premium RPC providers (Helius, QuickNode, etc.) for better performance
3. Keep your API keys secure and never commit them to version control

Example production configuration:
```env
SOLANA_MAINNET_RPC_URL="https://mainnet.helius-rpc.com/?api-key=YOUR_API_KEY"
SOLANA_DEVNET_RPC_URL="https://devnet.helius-rpc.com/?api-key=YOUR_API_KEY"
```