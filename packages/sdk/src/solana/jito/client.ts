import { searcherClient as jitoSearcherClient } from 'jito-ts/dist/sdk/block-engine/searcher.js'
import { getKeypair } from '../config/keypair'
import { JITO_FRANKFURT_API_URL } from '../config/jito'
import dotenv from 'dotenv'

// Load environment variables from multiple possible locations
const envPaths = [
  require('path').resolve(process.cwd(), '../../.env'),
  require('path').resolve(process.cwd(), '.env'),
  require('path').resolve(__dirname, '../../../.env'),
];

for (const envPath of envPaths) {
  if (require('fs').existsSync(envPath)) {
    dotenv.config({ path: envPath });
    break;
  }
}

const keypair = getKeypair(
  process.env.JITO_AUTH_KEYPAIR_PATH || '',
  process.env.JITO_AUTH_KEYPAIR_BASE64 || ''
)

// 提供默认值，避免空URL
const url = process.env.BLOCK_ENGINE_URLS || JITO_FRANKFURT_API_URL
const searcherClient = jitoSearcherClient(url, keypair, {
  'grpc.keepalive_timeout_ms': 4000
})

export { searcherClient }
