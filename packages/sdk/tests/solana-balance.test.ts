import { afterEach, beforeEach, describe, expect, test } from 'bun:test';
import { getRpcUrl } from '../src/solana/utils/common';

// These tests focus on the getRpcUrl function which handles environment variables
describe('Solana RPC URL utils', () => {
    // Store original environment variables
    let originalEnvVars: {
        SOLANA_RPC_URL?: string;
        SOLANA_DEVNET_RPC_URL?: string;
        SOLANA_TESTNET_RPC_URL?: string;
    };

    // Save original environment variables before each test
    beforeEach(() => {
        originalEnvVars = {
            SOLANA_RPC_URL: process.env.SOLANA_RPC_URL,
            SOLANA_DEVNET_RPC_URL: process.env.SOLANA_DEVNET_RPC_URL,
            SOLANA_TESTNET_RPC_URL: process.env.SOLANA_TESTNET_RPC_URL,
        };
    });

    // Restore original environment variables after each test
    afterEach(() => {
        // Clean approach to restore environment variables
        if (originalEnvVars.SOLANA_RPC_URL === undefined) {
            delete process.env.SOLANA_RPC_URL;
        } else {
            process.env.SOLANA_RPC_URL = originalEnvVars.SOLANA_RPC_URL;
        }

        if (originalEnvVars.SOLANA_DEVNET_RPC_URL === undefined) {
            delete process.env.SOLANA_DEVNET_RPC_URL;
        } else {
            process.env.SOLANA_DEVNET_RPC_URL = originalEnvVars.SOLANA_DEVNET_RPC_URL;
        }

        if (originalEnvVars.SOLANA_TESTNET_RPC_URL === undefined) {
            delete process.env.SOLANA_TESTNET_RPC_URL;
        } else {
            process.env.SOLANA_TESTNET_RPC_URL = originalEnvVars.SOLANA_TESTNET_RPC_URL;
        }
    });

    test('getRpcUrl should use env var when available', () => {
        const customUrl = 'https://custom-env-url.com';
        process.env.SOLANA_RPC_URL = customUrl;
        const url = getRpcUrl({ network: 'mainnet' });
        expect(url).toBe(customUrl);

        const devnetUrl = 'https://custom-devnet.com';
        process.env.SOLANA_DEVNET_RPC_URL = devnetUrl;
        const devUrl = getRpcUrl({ network: 'devnet' });
        expect(devUrl).toBe(devnetUrl);
    });

    test('getRpcUrl should fall back to default when env var not set', () => {
        // Store original values
        const originalRpcUrl = process.env.SOLANA_RPC_URL;
        const originalDevnetUrl = process.env.SOLANA_DEVNET_RPC_URL;
        const originalMainnetUrl = process.env.SOLANA_MAINNET_RPC_URL;
        
        // Clear all RPC env vars
        delete process.env.SOLANA_RPC_URL;
        delete process.env.SOLANA_DEVNET_RPC_URL;
        delete process.env.SOLANA_MAINNET_RPC_URL;

        const mainnetUrl = getRpcUrl({ network: 'mainnet' });
        expect(mainnetUrl).toBe('https://api.mainnet-beta.solana.com');

        const devnetUrl = getRpcUrl({ network: 'devnet' });
        expect(devnetUrl).toBe('https://api.devnet.solana.com');
        
        // Restore original values
        if (originalRpcUrl) process.env.SOLANA_RPC_URL = originalRpcUrl;
        if (originalDevnetUrl) process.env.SOLANA_DEVNET_RPC_URL = originalDevnetUrl;
        if (originalMainnetUrl) process.env.SOLANA_MAINNET_RPC_URL = originalMainnetUrl;
    });

    test('getRpcUrl should use custom URL for custom network', () => {
        const customUrl = 'https://my-custom-rpc.com';
        const url = getRpcUrl({ network: 'custom', customRpcUrl: customUrl });
        expect(url).toBe(customUrl);
    });

    test('getRpcUrl should throw error for custom network without URL', () => {
        delete process.env.SOLANA_RPC_URL;
        expect(() => getRpcUrl({ network: 'custom' })).toThrow();
    });
});
