/**
 * Wallet Key Pair utilities for secure handling of wallet private keys
 * Implements hybrid encryption: using AES for data encryption and modern ECDH for key exchange
 */

import { Keypair } from '@solana/web3.js'
import { createClient } from '@supabase/supabase-js'
import bs58 from 'bs58'
import * as crypto from 'crypto'

/**
 * Interface for the wallet key pair encrypted JSON structure
 */
export interface WalletKeyPairEncrypted {
  // Version of the encryption scheme (v2 for modern secp256k1)
  version: number
  // Public key used for the key exchange (base64)
  publicKey: string
  // Initialization vector for AES encryption
  iv: string
  // AES encrypted private key
  encryptedData: string
  // Authentication tag from AES-GCM
  authTag: string
}

/**
 * Class for handling wallet key pair operations
 * Uses modern ECDH with secp256k1 for key exchange and AES-GCM for encryption
 */
export class WalletKeyPairUtils {
  private static publicKey: Buffer | null = null
  private static privateKey: Buffer | null = null

  /**
   * Initialize the utility with secp256k1 keys
   * Must be called before any other operations
   * @returns boolean indicating success
   */
  public static initialize(): boolean {
    try {
      // Load environment variables securely
      const envPublicKey = process.env.SECP256K1_PUBLIC_KEY
      const envPrivateKey = process.env.SECP256K1_PRIVATE_KEY

      if (!envPublicKey) {
        console.error('Missing required environment variable: SECP256K1_PUBLIC_KEY')
        return false
      }

      // Use base64 format for secp256k1 keys
      this.publicKey = Buffer.from(envPublicKey, 'base64')

      // If private key is available, store it (for decryption operations)
      if (envPrivateKey) {
        this.privateKey = Buffer.from(envPrivateKey, 'base64')
      }

      return true
    } catch (error) {
      console.error('Error initializing WalletKeyPairUtils:', error)
      return false
    }
  }

  /**
   * Encrypts a wallet key pair using hybrid encryption
   * @param keypair The Solana keypair to encrypt
   * @param recipientPublicKey Recipient's public key for key exchange (base64)
   * @returns The encrypted wallet key pair structure
   */
  public static encryptWalletKeyPair(
    keypair: Keypair,
    recipientPublicKey: Buffer
  ): WalletKeyPairEncrypted {
    // Convert keypair private key to string format
    const privateKeyBytes = keypair.secretKey
    const privateKeyString = bs58.encode(privateKeyBytes)

    // Generate ephemeral key pair for secp256k1
    const ephemeralKeypair = crypto.createECDH('secp256k1')
    ephemeralKeypair.generateKeys()

    // Get the public key
    const ephemeralPublicKey = ephemeralKeypair.getPublicKey()

    // Compute shared secret with recipient's public key
    const sharedSecret = ephemeralKeypair.computeSecret(recipientPublicKey)

    // Derive encryption key using SHA-256
    const encryptionKey = crypto.createHash('sha256').update(sharedSecret).digest()

    // Generate initialization vector for AES
    const iv = crypto.randomBytes(16)

    // Encrypt the private key with AES-GCM
    const cipher = crypto.createCipheriv('aes-256-gcm', encryptionKey, iv)
    let encryptedData = cipher.update(privateKeyString, 'utf8', 'base64')
    encryptedData += cipher.final('base64')
    const authTag = cipher.getAuthTag()

    // Return the encrypted structure (version 2 for secp256k1)
    return {
      version: 2,
      publicKey: ephemeralPublicKey.toString('base64'),
      iv: iv.toString('base64'),
      encryptedData: encryptedData,
      authTag: authTag.toString('base64')
    }
  }

  /**
   * Decrypts a wallet key pair using hybrid decryption
   * @param encryptedKeyPair The encrypted wallet key pair structure
   * @param privateKey The recipient's private key for key exchange
   * @returns The decrypted Solana keypair
   */
  public static decryptWalletKeyPair(
    encryptedKeyPair: WalletKeyPairEncrypted,
    privateKey: Buffer
  ): Keypair {
    try {
      // Validate inputs
      if (!encryptedKeyPair) {
        throw new Error('Encrypted key pair is missing or invalid')
      }

      if (!privateKey) {
        throw new Error('ECDH private key is missing or invalid')
      }

      // Ensure all required fields are present in the encrypted key pair
      if (
        !encryptedKeyPair.publicKey ||
        !encryptedKeyPair.iv ||
        !encryptedKeyPair.encryptedData ||
        !encryptedKeyPair.authTag
      ) {
        throw new Error('Encrypted key pair is missing required fields')
      }

      // Ensure version is 2 (secp256k1)
      if (encryptedKeyPair.version !== 2) {
        throw new Error(
          'Unsupported wallet key pair version. Only version 2 (secp256k1) is supported.'
        )
      }

      // Create an ECDH instance with our private key
      const ecdh = crypto.createECDH('secp256k1')
      ecdh.setPrivateKey(privateKey)

      // Compute shared secret using sender's public key
      const senderPublicKey = Buffer.from(encryptedKeyPair.publicKey, 'base64')
      const sharedSecret = ecdh.computeSecret(senderPublicKey)

      // Derive decryption key
      const decryptionKey = crypto.createHash('sha256').update(sharedSecret).digest()

      // Decrypt the private key
      const iv = Buffer.from(encryptedKeyPair.iv, 'base64')
      const authTag = Buffer.from(encryptedKeyPair.authTag, 'base64')

      const decipher = crypto.createDecipheriv('aes-256-gcm', decryptionKey, iv)
      decipher.setAuthTag(authTag)

      let decryptedPrivateKey = decipher.update(encryptedKeyPair.encryptedData, 'base64', 'utf8')
      decryptedPrivateKey += decipher.final('utf8')

      // Convert the decrypted private key back to a Solana keypair
      const privateKeyBytes = bs58.decode(decryptedPrivateKey)
      return Keypair.fromSecretKey(privateKeyBytes)
    } catch (error: any) {
      console.error('Detailed decryption error:', error)
      throw new Error(`Failed to decrypt wallet key pair: ${error.message}`)
    }
  }

  /**
   * Generates a new random Solana keypair
   * @returns A new Solana keypair
   */
  public static generateKeyPair(): Keypair {
    return Keypair.generate()
  }

  /**
   * Rebuilds a keypair from secret key bytes
   * @param secretKey Secret key in Uint8Array format
   * @returns Reconstructed Solana keypair
   */
  public static fromSecretKey(secretKey: Uint8Array): Keypair {
    return Keypair.fromSecretKey(secretKey)
  }

  /**
   * Creates a new wallet key pair
   * @returns Object containing the wallet address and encrypted key pair
   */
  public static createWalletKeyPair(): {
    address: string
    walletKeyPairEncrypted: WalletKeyPairEncrypted
  } {
    try {
      // Ensure the utility is initialized
      if (!this.publicKey) {
        throw new Error('WalletKeyPairUtils not properly initialized with secp256k1 public key')
      }

      // Generate a new Solana keypair
      const keypair = Keypair.generate()

      // Get the wallet address (public key in base58)
      const address = keypair.publicKey.toBase58()

      // Encrypt the wallet key pair
      const walletKeyPairEncrypted = this.encryptWalletKeyPair(keypair, this.publicKey)

      return {
        address,
        walletKeyPairEncrypted
      }
    } catch (error) {
      console.error('Error creating wallet key pair:', error)
      throw new Error('Failed to create wallet key pair')
    }
  }

  /**
   * Imports a wallet from a private key
   * @param privateKeyBase58 - The private key in base58 format
   * @returns Object containing the wallet address and encrypted key pair
   */
  public static importWalletFromPrivateKey(privateKeyBase58: string): {
    address: string
    walletKeyPairEncrypted: WalletKeyPairEncrypted
  } {
    try {
      // Ensure the utility is initialized
      if (!this.publicKey) {
        throw new Error('WalletKeyPairUtils not properly initialized with secp256k1 public key')
      }

      // Convert the base58 private key to a Uint8Array
      const secretKey = bs58.decode(privateKeyBase58)

      // Create a Solana keypair from the secret key
      const keypair = Keypair.fromSecretKey(secretKey)

      // Get the wallet address (public key in base58)
      const address = keypair.publicKey.toBase58()

      // Encrypt the wallet key pair
      const walletKeyPairEncrypted = this.encryptWalletKeyPair(keypair, this.publicKey)

      return {
        address,
        walletKeyPairEncrypted
      }
    } catch (error) {
      console.error('Error importing wallet from private key:', error)
      throw new Error('Failed to import wallet from private key')
    }
  }

  /**
   * Loads a wallet keypair from an encrypted key pair
   * @param walletKeyPairEncrypted - The encrypted wallet key pair JSON object or string
   * @param address - The wallet address (public key in base58)
   * @returns The Solana Keypair
   */
  public static loadWalletKeyPair(
    walletKeyPairEncrypted: WalletKeyPairEncrypted | string,
    address: string
  ): Keypair {
    try {
      // Ensure the utility is initialized
      if (!this.privateKey) {
        throw new Error('WalletKeyPairUtils not properly initialized with secp256k1 private key')
      }

      if (!walletKeyPairEncrypted) {
        throw new Error('Encrypted wallet key pair is missing or invalid')
      }

      if (!address) {
        throw new Error('Wallet address is missing or invalid')
      }

      // Parse the encrypted key pair if it's a string
      let walletKeyPair: WalletKeyPairEncrypted

      if (typeof walletKeyPairEncrypted === 'string') {
        try {
          walletKeyPair = JSON.parse(walletKeyPairEncrypted) as WalletKeyPairEncrypted
        } catch (parseError) {
          console.error('Error parsing wallet key pair JSON:', parseError)
          throw new Error('Invalid wallet key pair format')
        }
      } else {
        walletKeyPair = walletKeyPairEncrypted
      }

      // Check if all required fields are present
      if (
        !walletKeyPair.publicKey ||
        !walletKeyPair.iv ||
        !walletKeyPair.encryptedData ||
        !walletKeyPair.authTag
      ) {
        throw new Error('Wallet key pair is missing required fields')
      }

      // Ensure version exists
      if (walletKeyPair.version === undefined) {
        console.warn('Wallet key pair version not specified, assuming version 2')
        walletKeyPair.version = 2
      }

      // Decrypt the wallet key pair
      const keypair = this.decryptWalletKeyPair(walletKeyPair, this.privateKey)

      // Verify the address matches the keypair
      const decryptedAddress = keypair.publicKey.toBase58()
      if (decryptedAddress !== address) {
        throw new Error('Decrypted keypair address does not match the provided address')
      }

      return keypair
    } catch (error) {
      console.error('Error loading wallet key pair:', error)
      throw new Error('Failed to load wallet key pair')
    }
  }

  /**
   * Validates an encrypted wallet key pair
   * @param walletKeyPairEncrypted - The encrypted wallet key pair JSON object or string
   * @param address - The wallet address to validate against
   * @returns Boolean indicating if the key pair is valid
   */
  public static validateWalletKeyPair(
    walletKeyPairEncrypted: WalletKeyPairEncrypted | string,
    address: string
  ): boolean {
    try {
      // Ensure the utility is initialized
      if (!this.privateKey) {
        console.error('WalletKeyPairUtils not properly initialized with secp256k1 private key')
        return false
      }

      // Parse the encrypted key pair if it's a string
      const walletKeyPair =
        typeof walletKeyPairEncrypted === 'string'
          ? (JSON.parse(walletKeyPairEncrypted) as WalletKeyPairEncrypted)
          : walletKeyPairEncrypted

      // Decrypt the wallet key pair
      const keypair = this.decryptWalletKeyPair(walletKeyPair, this.privateKey)

      // Check if the public key matches the provided address
      const isValid = keypair.publicKey.toBase58() === address

      return isValid
    } catch (error) {
      console.error('Error validating wallet key pair:', error)
      return false
    }
  }

  /**
   * Securely wipes sensitive data from memory
   * @param data The data to wipe
   */
  public static secureWipe(data: string | Buffer): void {
    if (typeof data === 'string') {
      // For strings, overwrite with random data
      const buffer = Buffer.from(data)
      crypto.randomFillSync(buffer)
    } else if (Buffer.isBuffer(data)) {
      // For buffers, overwrite with random data
      crypto.randomFillSync(data)
    }
  }

  /**
   * Generates a new secp256k1 key pair for ECDH
   * @returns Object containing base64 encoded public and private keys
   */
  public static generateSecp256k1KeyPair(): { publicKey: string; privateKey: string } {
    const ecdh = crypto.createECDH('secp256k1')
    ecdh.generateKeys()

    return {
      publicKey: ecdh.getPublicKey().toString('base64'),
      privateKey: ecdh.getPrivateKey().toString('base64')
    }
  }

  /**
   * Retrieves key pairs for a list of wallet addresses
   * @param walletAddresses - Array of wallet addresses to get keypairs for
   * @returns Promise resolving to an array of keypairs corresponding to the addresses
   */
  public static async getKeyPairsFromWalletAddresses(
    walletAddresses: string[]
  ): Promise<Keypair[]> {
    try {
      // Ensure the utility is initialized
      if (!this.privateKey) {
        throw new Error('WalletKeyPairUtils not properly initialized with secp256k1 private key')
      }

      if (!walletAddresses || walletAddresses.length === 0) {
        return []
      }

      // Get Supabase configuration
      const supabaseUrl = process.env.SUPABASE_URL
      const supabaseServiceKey = process.env.SUPABASE_SERVICE_KEY

      if (!supabaseUrl || !supabaseServiceKey) {
        throw new Error('Supabase URL or service role key not available')
      }

      // Create Supabase client using the direct import
      const supabase = createClient(supabaseUrl, supabaseServiceKey)

      // Query wallets by addresses
      const { data: wallets, error } = await supabase
        .from('wallets')
        .select('address, wallet_key_pair_encrypted')
        .in('address', walletAddresses)

      if (error) {
        throw new Error(`Failed to query wallets: ${error.message}`)
      }

      if (!wallets || wallets.length === 0) {
        console.warn(`No wallets found for addresses: ${walletAddresses.join(', ')}`)
        return []
      }

      // Process each wallet and decrypt its key pair
      const keypairs: Keypair[] = []
      const errors: string[] = []

      for (const wallet of wallets) {
        if (wallet.wallet_key_pair_encrypted) {
          try {
            const keypair = this.loadWalletKeyPair(wallet.wallet_key_pair_encrypted, wallet.address)
            keypairs.push(keypair)
          } catch (decryptError: any) {
            const errorMsg = `Failed to decrypt wallet ${wallet.address}: ${decryptError.message}`
            console.error(errorMsg)
            errors.push(errorMsg)
            // Continue with the next wallet rather than failing completely
          }
        } else {
          console.warn(`Wallet ${wallet.address} has no encrypted key pair`)
        }
      }

      if (errors.length > 0) {
        console.warn(`Encountered ${errors.length} errors during wallet decryption`)
      }

      return keypairs
    } catch (error: any) {
      console.error('Error retrieving wallet keypairs:', error)
      throw new Error(`Failed to retrieve wallet keypairs: ${error.message}`)
    }
  }
}
