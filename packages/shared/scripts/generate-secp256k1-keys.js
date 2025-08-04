#!/usr/bin/env node

/**
 * Script to generate a new secp256k1 key pair for wallet encryption
 *
 * Usage:
 * node ./packages/shared/scripts/generate-secp256k1-keys.js
 *
 * This will output the key pair that should be added to your .env file
 */

const crypto = require('crypto')

console.log('Node.js version:', process.version)

// Check if secp256k1 is supported
try {
  const test = crypto.createECDH('secp256k1')
  console.log('✅ secp256k1 curve is supported in this environment')
} catch (error) {
  console.error('❌ secp256k1 curve is NOT supported in this environment:', error.message)
  console.error(
    'You may need to install a different version of Node.js or OpenSSL with secp256k1 support.'
  )
  process.exit(1)
}

// Generate the key pair
try {
  const ecdh = crypto.createECDH('secp256k1')
  ecdh.generateKeys()

  const publicKey = ecdh.getPublicKey().toString('base64')
  const privateKey = ecdh.getPrivateKey().toString('base64')

  console.log('\n=== SECP256K1 Key Pair Generated ===\n')
  console.log('Add these lines to your .env file:\n')
  console.log(`SECP256K1_PUBLIC_KEY="${publicKey}"`)
  console.log(`SECP256K1_PRIVATE_KEY="${privateKey}"`)
  console.log('\n=====================================\n')
  console.log('Note: This key pair is used for application-wide wallet encryption.')
  console.log('All wallets in the system will be encrypted using this key pair.')
  console.log('The private key should never be exposed to clients or logged anywhere.')
} catch (error) {
  console.error('❌ Error generating secp256k1 key pair:', error.message)
  process.exit(1)
}
