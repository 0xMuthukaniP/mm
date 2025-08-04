import { Keypair } from '@solana/web3.js';
import { afterEach, beforeEach, describe, expect, test } from 'bun:test';
import * as crypto from 'crypto';
import { WalletKeyPairUtils } from '../src/utils/walletKeyPairUtils';

// Generate secp256k1 key pair for testing
const generateSecp256k1KeyPair = () => {
    const ecdh = crypto.createECDH('secp256k1');
    ecdh.generateKeys();
    return {
        publicKey: ecdh.getPublicKey().toString('base64'),
        privateKey: ecdh.getPrivateKey().toString('base64')
    };
};

// Supabase client will be mocked in individual tests as needed

describe('WalletKeyPairUtils', () => {
    // Create mock secp256k1 keys for testing
    const { publicKey: secp256k1PublicKey, privateKey: secp256k1PrivateKey } = generateSecp256k1KeyPair();

    beforeEach(() => {
        // Setup environment variables for testing
        process.env.SECP256K1_PUBLIC_KEY = secp256k1PublicKey;
        process.env.SECP256K1_PRIVATE_KEY = secp256k1PrivateKey;
    });

    afterEach(() => {
        // Clean up environment variables
        delete process.env.SECP256K1_PUBLIC_KEY;
        delete process.env.SECP256K1_PRIVATE_KEY;
    });

    test('initialize() should properly set up the utility with keys', () => {
        const result = WalletKeyPairUtils.initialize();
        expect(result).toBe(true);
    });

    test('initialize() should fail if public key is missing', () => {
        delete process.env.SECP256K1_PUBLIC_KEY;
        const result = WalletKeyPairUtils.initialize();
        expect(result).toBe(false);
    });

    test('createWalletKeyPair() should create a wallet address and encrypted key pair', () => {
        WalletKeyPairUtils.initialize();
        const wallet = WalletKeyPairUtils.createWalletKeyPair();

        expect(wallet).toBeDefined();
        expect(wallet.address).toBeDefined();
        expect(wallet.walletKeyPairEncrypted).toBeDefined();
        expect(wallet.walletKeyPairEncrypted.version).toBe(2);
        expect(wallet.walletKeyPairEncrypted.publicKey).toBeDefined();
        expect(wallet.walletKeyPairEncrypted.iv).toBeDefined();
        expect(wallet.walletKeyPairEncrypted.encryptedData).toBeDefined();
        expect(wallet.walletKeyPairEncrypted.authTag).toBeDefined();
    });

    test('loadWalletKeyPair() should decrypt the wallet key pair', () => {
        WalletKeyPairUtils.initialize();
        const wallet = WalletKeyPairUtils.createWalletKeyPair();
        const keypair = WalletKeyPairUtils.loadWalletKeyPair(wallet.walletKeyPairEncrypted, wallet.address);

        expect(keypair).toBeDefined();
        expect(keypair.publicKey.toBase58()).toBe(wallet.address);
    });

    test('validateWalletKeyPair() should return true for a valid key pair', () => {
        WalletKeyPairUtils.initialize();
        const wallet = WalletKeyPairUtils.createWalletKeyPair();
        const isValid = WalletKeyPairUtils.validateWalletKeyPair(wallet.walletKeyPairEncrypted, wallet.address);

        expect(isValid).toBe(true);
    });

    test('validateWalletKeyPair() should return false for an invalid address', () => {
        WalletKeyPairUtils.initialize();
        const wallet = WalletKeyPairUtils.createWalletKeyPair();
        const isValid = WalletKeyPairUtils.validateWalletKeyPair(wallet.walletKeyPairEncrypted, 'invalid-address');

        expect(isValid).toBe(false);
    });

    test('importWalletFromPrivateKey() should import a wallet from a private key', () => {
        WalletKeyPairUtils.initialize();
        const keypair = Keypair.generate();
        const privateKeyBase58 = Buffer.from(keypair.secretKey).toString('base64');
        const address = keypair.publicKey.toBase58();

        const wallet = WalletKeyPairUtils.importWalletFromPrivateKey(privateKeyBase58);
        expect(wallet).toBeDefined();
        expect(wallet.address).toBeDefined();
        expect(wallet.walletKeyPairEncrypted).toBeDefined();
    });

    test('generateSecp256k1KeyPair() should generate a valid key pair', () => {
        const keyPair = WalletKeyPairUtils.generateSecp256k1KeyPair();
        expect(keyPair).toBeDefined();
        expect(keyPair.publicKey).toBeDefined();
        expect(keyPair.privateKey).toBeDefined();
    });
}); 