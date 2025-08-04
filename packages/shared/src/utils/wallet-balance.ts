// Removed SDK import to avoid circular dependency
// These functions should be imported directly from SDK when used

export interface WalletBalanceOptions {
    network?: 'mainnet' | 'devnet' | 'custom'
    includeZeroBalances?: boolean
}

export interface WalletBalance {
    address: string
    solBalance: number
    tokens: Record<string, number>
    timestamp: number
}

/**
 * Get wallet balance including SOL and token balances
 * @param address - Wallet address
 * @param options - Balance options
 * @returns Promise resolving to wallet balance data
 * 
 * Note: Implementation moved to SDK to avoid circular dependency
 */
export async function getWalletBalance(
    address: string,
    options: WalletBalanceOptions = {}
): Promise<WalletBalance> {
    throw new Error('getWalletBalance has been moved to SDK package to avoid circular dependency. Import from @stardust-labs/sdk instead.')
}

/**
 * Get token balance for a specific token mint
 * @param address - Wallet address
 * @param tokenMint - Token mint address
 * @param options - Balance options
 * @returns Promise resolving to token balance (0 if not found)
 * 
 * Note: Implementation moved to SDK to avoid circular dependency
 */
export async function getTokenBalance(
    address: string,
    tokenMint: string,
    options: WalletBalanceOptions = {}
): Promise<number> {
    throw new Error('getTokenBalance has been moved to SDK package to avoid circular dependency. Import from @stardust-labs/sdk instead.')
}

/**
 * Calculate sell amount based on percentage and token balance
 * @param address - Wallet address
 * @param tokenMint - Token mint address
 * @param percentage - Percentage to sell (0-100)
 * @param options - Balance options
 * @returns Promise resolving to calculated token amount to sell
 */
export async function calculateSellAmount(
    address: string,
    tokenMint: string,
    percentage: number,
    options: WalletBalanceOptions = {}
): Promise<number> {
    if (percentage < 0 || percentage > 100) {
        throw new Error('Percentage must be between 0 and 100')
    }

    throw new Error('calculateSellAmount has been moved to SDK package to avoid circular dependency. Import from @stardust-labs/sdk instead.')
} 