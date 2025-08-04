# Wallet Key Pair Encryption Flow

## Encryption Process

```
┌─────────────┐     ┌────────────────┐     ┌─────────────────┐
│             │     │  Ephemeral     │     │                 │
│  Keypair    │────▶│  secp256k1     │────▶│  Recipient's    │
│             │     │  Key Pair      │     │  Public Key     │
└─────────────┘     └────────┬───────┘     └────────┬────────┘
       │                     │                      │
       │                     ▼                      ▼
       │             ┌────────────────┐    ┌────────────────┐
       │             │                │    │                │
       │             │  ECDH Shared   │    │  SHA-256 Key   │
       │             │  Secret        │────▶  Derivation    │
       │             │                │    │                │
       │             └────────────────┘    └────────┬───────┘
       │                                            │
       ▼                                            ▼
┌─────────────┐                           ┌────────────────┐
│             │                           │                │
│ Private Key │────────────────────────▶ │  AES-GCM with  │
│ (bs58)      │                          │  IV + Auth Tag │
│             │                          │                │
└─────────────┘                          └────────┬───────┘
                                                  │
                                                  ▼
                                         ┌────────────────┐
                                         │                │
                                         │ Final Wallet   │
                                         │ Key Pair       │
                                         │ Structure      │
                                         └────────────────┘
```

## Decryption Process

```
┌─────────────┐     ┌────────────────┐     ┌─────────────────┐
│ Wallet Key  │     │  Sender's      │     │                 │
│ Pair JSON   │────▶│  Public Key    │────▶│  Recipient's    │
│             │     │                │     │  Private Key    │
└─────────────┘     └────────┬───────┘     └────────┬────────┘
                             │                      │
                             │                      ▼
                             │              ┌────────────────┐
                             │              │                │
                             │              │  ECDH Shared   │
                             │              │  Secret        │
                             │              │                │
                             │              └────────┬───────┘
                             │                       │
┌─────────────┐     ┌────────────────┐              │
│             │     │                │              ▼
│ Encrypted   │     │  AES-GCM with  │     ┌────────────────┐
│ Private Key │────▶│  IV + Auth Tag │◀────│  SHA-256 Key   │
│             │     │                │     │  Derivation    │
└─────────────┘     └────────┬───────┘     └────────────────┘
                             │
                             ▼
                     ┌────────────────┐    ┌────────────────┐
                     │                │    │                │
                     │ Decrypted      │    │ Solana         │
                     │ Private Key    │────▶ Keypair        │
                     │ (bs58)         │    │                │
                     └────────────────┘    └────────────────┘
```

## JSON Structure

The encrypted wallet key pair is stored as a JSONB structure with the following fields:

```json
{
  "version": 2,
  "publicKey": "base64-encoded ephemeral secp256k1 public key",
  "iv": "base64-encoded initialization vector",
  "encryptedData": "base64-encoded AES-encrypted private key",
  "authTag": "base64-encoded authentication tag"
}
```

## Security Features

1. **Modern Elliptic Curve Cryptography**: Uses secp256k1 curve for key exchange, which is widely used in blockchain applications and offers excellent security
2. **Ephemeral Key Pairs**: Each encryption operation uses a fresh ephemeral key pair for forward secrecy
3. **Strong Key Derivation**: Derives encryption keys using SHA-256 from the ECDH shared secret
4. **Authenticated Encryption**: AES-GCM provides both confidentiality and authentication
5. **Secure Key Generation**: All random values are generated using cryptographically secure random number generation
6. **Memory Wiping**: Sensitive data is securely wiped from memory when no longer needed

## Versioning

- **Version 1**: Legacy RSA-OAEP with SHA-256 for data key encryption (deprecated)
- **Version 2**: Modern secp256k1 curve for ECDH key exchange with AES-256-GCM for private key encryption (current)
