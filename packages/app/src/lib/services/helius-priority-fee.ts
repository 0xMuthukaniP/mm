/**
 * Helius Priority Fee Service
 * Fetches dynamic priority fee recommendations from Helius API
 */

export interface PriorityFeeRecommendation {
  slow: number
  standard: number
  fast: number
  turbo: number
}

export interface HeliusPriorityFeeOptions {
  accountKeys?: string[]
  lookbackSlots?: number
  percentile?: number
}

/**
 * Get priority fee recommendations from Helius API
 * @param rpcEndpoint - Helius RPC endpoint
 * @param options - Optional parameters for fee calculation
 * @returns Priority fee recommendations in micro-lamports
 */
export async function getHeliusPriorityFees(
  rpcEndpoint: string,
  options: HeliusPriorityFeeOptions = {}
): Promise<PriorityFeeRecommendation> {
  try {
    // Check if the RPC endpoint is a Helius endpoint
    if (!rpcEndpoint.includes('helius') && !rpcEndpoint.includes('rpc.helius.xyz')) {
      // Fallback to default recommendations if not using Helius
      return getDefaultPriorityFees()
    }

    const requestBody = {
      jsonrpc: '2.0',
      id: 'helius-priority-fee',
      method: 'getPriorityFeeEstimate',
      params: [
        {
          accountKeys: options.accountKeys,
          options: {
            lookbackSlots: options.lookbackSlots || 150,
            percentile: options.percentile || 50,
            includeAllPriorityFeeLevels: true
          }
        }
      ]
    }

    const response = await fetch(rpcEndpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(requestBody)
    })

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`)
    }

    const data = await response.json()

    if (data.error) {
      throw new Error(`Helius API error: ${data.error.message}`)
    }

    const result = data.result

    // Extract priority fee levels from Helius response
    const priorityFeeRecommendation: PriorityFeeRecommendation = {
      slow: result.priorityFeeLevels?.min || 100000,
      standard: result.priorityFeeLevels?.medium || 1000000,
      fast: result.priorityFeeLevels?.high || 5000000,
      turbo: result.priorityFeeLevels?.veryHigh || 10000000
    }

    return priorityFeeRecommendation
  } catch (error) {
    console.error('Error fetching Helius priority fees:', error)
    // Return default fees on error
    return getDefaultPriorityFees()
  }
}

/**
 * Get default priority fee recommendations when Helius API is not available
 */
function getDefaultPriorityFees(): PriorityFeeRecommendation {
  return {
    slow: 100000,      // 0.0001 SOL for 1M compute units
    standard: 1000000, // 0.001 SOL for 1M compute units  
    fast: 5000000,     // 0.005 SOL for 1M compute units
    turbo: 10000000    // 0.01 SOL for 1M compute units
  }
}

/**
 * Convert micro-lamports per compute unit to SOL for display
 * @param microLamports - Priority fee in micro-lamports
 * @param computeUnits - Number of compute units (default 1M)
 * @returns Fee in SOL
 */
export function microLamportsToSol(microLamports: number, computeUnits: number = 1000000): number {
  return (microLamports * computeUnits) / 1000000000
}

/**
 * Get Helius RPC endpoints for different networks
 */
export function getHeliusEndpoint(network: 'mainnet' | 'devnet', apiKey?: string): string {
  const key = apiKey || 'your-api-key-here'
  
  switch (network) {
    case 'mainnet':
      return `https://mainnet.helius-rpc.com/?api-key=${key}`
    case 'devnet':
      return `https://devnet.helius-rpc.com/?api-key=${key}`
    default:
      throw new Error(`Unsupported network: ${network}`)
  }
}

/**
 * Check if an RPC endpoint is a Helius endpoint
 */
export function isHeliusEndpoint(rpcEndpoint: string): boolean {
  return rpcEndpoint.includes('helius') || rpcEndpoint.includes('rpc.helius.xyz')
}

/**
 * Format priority fee for display
 */
export function formatPriorityFee(microLamports: number, computeUnits: number = 1000000): string {
  const sol = microLamportsToSol(microLamports, computeUnits)
  return `${sol.toFixed(6)} SOL`
}