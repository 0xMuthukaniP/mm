#!/usr/bin/env node

const crypto = require('crypto')
const fs = require('fs')
const path = require('path')

function generateJWTSecret(length = 64) {
  return crypto.randomBytes(length).toString('base64')
}

function generateKeyPair() {
  return crypto.generateKeyPairSync('ed25519', {
    publicKeyEncoding: { type: 'spki', format: 'pem' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' }
  })
}

function saveToEnvFile(secret, keyPair) {
  const envPath = path.join(process.cwd(), '.env.local')
  const envContent = `# Generated on ${new Date().toISOString()}
# JWT Configuration
JWT_SECRET="${secret}"

# Optional: If you need asymmetric signing
JWT_PRIVATE_KEY="${keyPair.privateKey.replace(/\n/g, '\\n')}"
JWT_PUBLIC_KEY="${keyPair.publicKey.replace(/\n/g, '\\n')}"
`

  fs.writeFileSync(envPath, envContent, 'utf8')
  return envPath
}

function saveToWranglerDevVars(secret, keyPair) {
  const devVarsPath = path.join(process.cwd(), '.dev.vars')
  const devVarsContent = `# Generated on ${new Date().toISOString()}
JWT_SECRET="${secret}"
JWT_PRIVATE_KEY="${keyPair.privateKey.replace(/\n/g, '\\n')}"
JWT_PUBLIC_KEY="${keyPair.publicKey.replace(/\n/g, '\\n')}"
`

  fs.writeFileSync(devVarsPath, devVarsContent, 'utf8')
  return devVarsPath
}

function main() {
  console.log('🔑 Generating JWT secrets...')

  // Generate secrets
  const jwtSecret = generateJWTSecret()
  const keyPair = generateKeyPair()

  // Save to files
  const envPath = saveToEnvFile(jwtSecret, keyPair)
  const devVarsPath = saveToWranglerDevVars(jwtSecret, keyPair)

  console.log('\n✨ Successfully generated JWT secrets!')
  console.log('\n📝 Secrets have been saved to:')
  console.log(`   - ${envPath}`)
  console.log(`   - ${devVarsPath}`)

  console.log('\n🚀 Next steps:')
  console.log('1. Add these files to .gitignore if not already present')
  console.log('2. Set the JWT_SECRET in your Cloudflare Worker using:')
  console.log(`   wrangler secret put JWT_SECRET`)

  console.log('\n⚠️  Keep these keys secure and never commit them to version control!')

  // Also output the secret for immediate use
  console.log('\n🔐 Your JWT_SECRET (for clipboard):')
  console.log(jwtSecret)
}

// Run the script
main()
