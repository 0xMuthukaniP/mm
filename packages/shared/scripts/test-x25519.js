#!/usr/bin/env node

const crypto = require('crypto')

console.log('Node.js version:', process.version)

try {
  console.log(
    'Available curves:',
    crypto.getCurves().filter(c => c.toLowerCase().includes('secp256k1'))
  )

  const ecdh = crypto.createECDH('secp256k1')
  ecdh.generateKeys()

  console.log('secp256k1 is supported!')
  console.log('Public key:', ecdh.getPublicKey().toString('base64'))
  console.log('Private key:', ecdh.getPrivateKey().toString('base64'))
  console.log('\nAdd these environment variables to your .env file:')
  console.log('SECP256K1_PUBLIC_KEY=' + ecdh.getPublicKey().toString('base64'))
  console.log('SECP256K1_PRIVATE_KEY=' + ecdh.getPrivateKey().toString('base64'))
} catch (e) {
  console.error('secp256k1 is NOT supported:', e.message)
  console.log('Need to consider an alternative approach.')
}
