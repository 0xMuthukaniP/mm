// Define common constants used throughout the application

// Task status constants
export const TASK_STATUS = {
    SUBMITTED: 'SUBMITTED',
    IN_PROGRESS: 'IN_PROGRESS',
    SUCCESS: 'SUCCESS',
    ERRORED: 'ERRORED'
};

// Task types
export const TASK_TYPES = {
    SCRIPT_EXECUTION: 'SCRIPT_EXECUTION',
    TOKEN_RELEASE: 'TOKEN_RELEASE',
    WALLET_CREATION: 'WALLET_CREATION',
    MARKET_MAKING: 'MARKET_MAKING'
};

// Common time intervals (in milliseconds)
export const TIME = {
    SECOND: 1000,
    MINUTE: 60 * 1000,
    HOUR: 60 * 60 * 1000,
    DAY: 24 * 60 * 60 * 1000
};

// Blockchain networks
export const NETWORKS = {
    MAINNET: 'mainnet',
    DEVNET: 'devnet'
};

// Solana constants
export const SOLANA = {
    SOL_MINT_ADDRESS: 'So11111111111111111111111111111111111111112',
    NATIVE_MINT: 'So11111111111111111111111111111111111111112' // Alias for clarity
};

// API rate limits
export const RATE_LIMITS = {
    DEFAULT: 100,
    AUTHENTICATED: 300,
    ADMIN: 1000
};

// Default pagination values
export const PAGINATION = {
    DEFAULT_PAGE_SIZE: 10,
    MAX_PAGE_SIZE: 100
}; 