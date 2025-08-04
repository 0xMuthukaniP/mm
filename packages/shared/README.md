# Shared Package

This package contains shared utilities and types used across the market maker application.

## Installation

```bash
bun install
```

## Wallet Key Pair Encryption

This package includes utilities for secure wallet key pair management. We use a hybrid encryption approach with Elliptic Curve Diffie-Hellman (ECDH) for key exchange and AES-GCM for the actual encryption.

### Migration from RSA to ECDH

The wallet key pair encryption system has been migrated from RSA to modern Elliptic Curve Cryptography (specifically secp256k1) to:

1. Eliminate RSA padding vulnerabilities and compatibility issues
2. Improve security with modern ECC algorithms and blockchain-standard curves
3. Enhance performance with faster key exchange operations
4. Implement forward secrecy with ephemeral key pairs

#### Environment Variables

You'll need to set the following environment variables:

```
SECP256K1_PUBLIC_KEY=your-base64-encoded-public-key
SECP256K1_PRIVATE_KEY=your-base64-encoded-private-key
```

To generate a new key pair, you can use the provided script:

```bash
# Generate a new key pair
node scripts/generate-secp256k1-keys.js
```

Or programmatically:

```typescript
import { WalletKeyPairUtils } from '@stardust-labs/shared'

// Generate a new key pair
const keyPair = WalletKeyPairUtils.generateSecp256k1KeyPair()
console.log('Public Key:', keyPair.publicKey)
console.log('Private Key:', keyPair.privateKey)
```

### Storage Format

Wallet key pairs are stored in a JSON structure with the following fields:

```json
{
  "version": 2,
  "publicKey": "base64-encoded ephemeral public key",
  "iv": "base64-encoded initialization vector",
  "encryptedData": "base64-encoded encrypted private key",
  "authTag": "base64-encoded authentication tag"
}
```

### Versioning

- **Version 1**: Legacy RSA-OAEP encryption (deprecated)
- **Version 2**: Modern secp256k1 for ECDH key exchange with AES-GCM (current)

## Usage

```typescript
import { WalletKeyPairUtils } from '@stardust-labs/shared'

// Initialize the utility (must be called before other operations)
WalletKeyPairUtils.initialize()

// Create a new wallet key pair
const wallet = WalletKeyPairUtils.createWalletKeyPair()
console.log('Wallet Address:', wallet.address)
console.log('Encrypted Key Pair:', wallet.walletKeyPairEncrypted)

// Load a wallet key pair
const keypair = WalletKeyPairUtils.loadWalletKeyPair(wallet.walletKeyPairEncrypted, wallet.address)
```

## Documentation

For more details about the encryption flow, see [ENCRYPTION_FLOW.md](./ENCRYPTION_FLOW.md).
