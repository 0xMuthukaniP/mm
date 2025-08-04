import { Keypair } from '@solana/web3.js';
import { generateMnemonic, mnemonicToSeedSync } from 'bip39';
import { derivePath } from 'ed25519-hd-key';
import nacl from 'tweetnacl';

/**
 * Interface for generated address information
 */
export interface GeneratedAddress {
    /** The Solana keypair */
    keypair: Keypair;
    /** The public key as base58 string */
    address: string;
    /** The private key as base58 string */
    privateKey: string;
    /** Optional mnemonic if generated from mnemonic */
    mnemonic?: string;
    /** Derivation path if generated from mnemonic */
    derivationPath?: string;
}

/**
 * Options for address generation
 */
export interface AddressGenerationOptions {
    /** Number of addresses to generate */
    count?: number;
    /** Whether to use mnemonic-based generation */
    useMnemonic?: boolean;
    /** Custom mnemonic (if not provided, a new one will be generated) */
    mnemonic?: string;
    /** Starting derivation index (default: 0) */
    startIndex?: number;
}

/**
 * Generate a single random Solana address
 * @returns Generated address information
 */
export function generateRandomAddress(): GeneratedAddress {
    const keypair = Keypair.generate();
    
    return {
        keypair,
        address: keypair.publicKey.toBase58(),
        privateKey: Array.from(keypair.secretKey).map(b => b.toString(16).padStart(2, '0')).join('')
    };
}

/**
 * Generate multiple random Solana addresses
 * @param count Number of addresses to generate
 * @returns Array of generated address information
 */
export function generateRandomAddresses(count: number): GeneratedAddress[] {
    const addresses: GeneratedAddress[] = [];
    
    for (let i = 0; i < count; i++) {
        addresses.push(generateRandomAddress());
    }
    
    return addresses;
}

/**
 * Generate addresses from a mnemonic phrase
 * @param options Address generation options
 * @returns Array of generated address information
 */
export function generateAddressesFromMnemonic(options: AddressGenerationOptions = {}): GeneratedAddress[] {
    const {
        count = 1,
        mnemonic = generateMnemonic(),
        startIndex = 0
    } = options;
    
    const addresses: GeneratedAddress[] = [];
    const seed = mnemonicToSeedSync(mnemonic);
    
    for (let i = 0; i < count; i++) {
        const derivationPath = `m/44'/501'/${startIndex + i}'/0'`;
        const derivedSeed = derivePath(derivationPath, seed.toString('hex'));
        
        // Generate keypair from derived seed
        const keypair = Keypair.fromSeed(nacl.sign.keyPair.fromSeed(derivedSeed.key).secretKey.slice(0, 32));
        
        addresses.push({
            keypair,
            address: keypair.publicKey.toBase58(),
            privateKey: Array.from(keypair.secretKey).map(b => b.toString(16).padStart(2, '0')).join(''),
            mnemonic,
            derivationPath
        });
    }
    
    return addresses;
}

/**
 * Generate addresses with specified options
 * @param options Address generation options
 * @returns Array of generated address information
 */
export function generateAddresses(options: AddressGenerationOptions = {}): GeneratedAddress[] {
    const { count = 1, useMnemonic = false } = options;
    
    if (useMnemonic) {
        return generateAddressesFromMnemonic(options);
    } else {
        return generateRandomAddresses(count);
    }
}

/**
 * Convert private key hex string back to Keypair
 * @param privateKeyHex Private key as hex string
 * @returns Solana Keypair
 */
export function keypairFromPrivateKeyHex(privateKeyHex: string): Keypair {
    const privateKeyBytes = new Uint8Array(
        privateKeyHex.match(/.{1,2}/g)?.map(byte => parseInt(byte, 16)) || []
    );
    return Keypair.fromSecretKey(privateKeyBytes);
}

/**
 * Batch generate addresses for distribution strategies
 * @param totalCount Total number of addresses needed
 * @param batchSize Size of each batch (default: 100)
 * @param useMnemonic Whether to use mnemonic-based generation
 * @returns Array of address batches
 */
export function generateAddressBatches(
    totalCount: number,
    batchSize: number = 100,
    useMnemonic: boolean = false
): GeneratedAddress[][] {
    const batches: GeneratedAddress[][] = [];
    let currentIndex = 0;
    
    while (currentIndex < totalCount) {
        const remainingCount = totalCount - currentIndex;
        const currentBatchSize = Math.min(batchSize, remainingCount);
        
        const batch = generateAddresses({
            count: currentBatchSize,
            useMnemonic,
            startIndex: currentIndex
        });
        
        batches.push(batch);
        currentIndex += currentBatchSize;
    }
    
    return batches;
}