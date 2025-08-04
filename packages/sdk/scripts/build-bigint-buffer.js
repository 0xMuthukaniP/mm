/**
 * Script to build bigint-buffer native bindings
 *
 * This script attempts to build the native bindings for bigint-buffer
 * in various possible node_modules locations. If it fails, it falls back
 * to the pure JS implementation which should work fine in most cases.
 */

const { execSync } = require('child_process')
const fs = require('fs')
const path = require('path')

// Possible locations for bigint-buffer
const possibleLocations = [
  // Direct dependency of the SDK
  path.join(__dirname, '..', 'node_modules', 'bigint-buffer'),
  // Monorepo node_modules
  path.join(__dirname, '..', '..', '..', 'node_modules', 'bigint-buffer')
]

let found = false

for (const location of possibleLocations) {
  try {
    if (fs.existsSync(location)) {
      console.log(`Found bigint-buffer at ${location}`)
      found = true

      try {
        // Try to build native bindings
        console.log('Building native bindings...')
        process.chdir(location)
        execSync('npm run rebuild', { stdio: 'inherit' })
        console.log('✅ Successfully built native bindings for bigint-buffer')

        // Exit on success
        process.exit(0)
      } catch (err) {
        console.warn(`⚠️  Failed to build native bindings: ${err.message}`)
        console.warn('Pure JS implementation will be used as a fallback.')
      }
    }
  } catch (err) {
    console.warn(`Error checking location ${location}: ${err.message}`)
  }
}

if (!found) {
  console.warn('⚠️  Could not find bigint-buffer package')
  console.warn('Pure JS implementation will be used automatically when required.')
}

// Exit gracefully even if we couldn't build native bindings
process.exit(0)
