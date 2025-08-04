import { Keypair } from '@solana/web3.js'
import * as fs from 'fs'
import dotenv from 'dotenv'

// Load environment variables from the root .env file
// Try multiple paths to handle different working directories
const envPaths = [
  require('path').resolve(process.cwd(), '../../.env'), // When running from packages/sdk
  require('path').resolve(process.cwd(), '.env'), // When running from project root
  require('path').resolve(__dirname, '../../../.env'), // Alternative path using __dirname
];

let envLoaded = false;
for (const envPath of envPaths) {
  if (require('fs').existsSync(envPath)) {
    console.log(`SDK Keypair: Loading environment variables from: ${envPath}`);
    dotenv.config({ path: envPath });
    envLoaded = true;
    break;
  }
}

if (!envLoaded) {
  console.warn('SDK Keypair: No .env file found in expected locations:', envPaths);
}

export function getLocalKeypair(path: string): Keypair {
  const jsonData = fs.readFileSync(path, 'utf8')
  const keypairData = JSON.parse(jsonData)
  const privateKey = Uint8Array.from(keypairData)
  const wallet = Keypair.fromSecretKey(privateKey)
  return wallet
}

export function getLocalKeypairFromEnv(base64Str: string): Keypair {
  const privateKey = Buffer.from(base64Str, 'base64')
  const jsonData = JSON.parse(privateKey.toString('utf8'))
  return Keypair.fromSecretKey(new Uint8Array(jsonData))
}

export function getKeypair(path?: string, base64?: string): Keypair {
  if (path && path !== '') {
    return getLocalKeypair(path)
  }
  if (base64 && base64 !== '') {
    return getLocalKeypairFromEnv(base64)
  }
  throw new Error('SOLANA_WALLET_PATH or SOLANA_WALLET_BASE64 environment variable is not set')
}
