// Load environment variables from root .env
import dotenv from 'dotenv'
import path from 'path'
import { fileURLToPath } from 'url'

// Get the directory name of the current module
const __dirname = path.dirname(fileURLToPath(import.meta.url))
const rootPath = path.resolve(__dirname, '../../.env')

// Load environment variables from the root .env file
dotenv.config({ path: rootPath })

/** @type {import('next').NextConfig} */
const nextConfig = {
  allowedDevOrigins: ['stardustlabs.xyz'],
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: '**'
      }
    ]
  },
  async headers() {
    return [
      {
        source: '/:path*',
        headers: [
          {
            key: 'max-http-header-size',
            value: '32768' // 32KB
          }
        ]
      }
    ]
  },
  // Enable debug logging
  logging: {
    fetches: {
      fullUrl: true
    }
  },
  // Server-only runtime config (not exposed to the browser)
  serverRuntimeConfig: {
    SECP256K1_PUBLIC_KEY: process.env.SECP256K1_PUBLIC_KEY,
    SECP256K1_PRIVATE_KEY: process.env.SECP256K1_PRIVATE_KEY
  },
  // Client-side env variables (safe to expose)
  env: {
    // No sensitive data should be here
  },
  // Server components external packages configuration
  serverExternalPackages: ['lightningcss'],
  turbopack: {},
  webpack: (config, { isServer }) => {
    // Handle modules that use require.extensions
    config.module.exprContextCritical = false;

    // Fix for LightningCSS and dynamic requires
    if (!isServer) {
      config.resolve.fallback = {
        ...config.resolve.fallback,
        fs: false,
        path: false,
        os: false,
      };
    }

    // Handle dynamic requires in browserslist and lightningcss
    config.module.rules.push({
      test: /node_modules[/\\](lightningcss|browserslist)[/\\]/,
      resolve: {
        conditionNames: ['node', 'require', 'default'],
      },
    });

    // Exclude problematic packages from webpack processing
    config.externals = [...(config.externals || []),
      'vm2',
      'degenerator',
      'pac-resolver',
      'pac-proxy-agent',
    ];

    // For server-side, externalize native modules
    if (isServer) {
      config.externals = [...(config.externals || []),
        'lightningcss',
        /^lightningcss-.*/,
      ];
    }

    return config;
  }
}
export default nextConfig
