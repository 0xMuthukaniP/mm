# Technical Context

## Technology Stack

### Frontend

- **Framework**: Next.js (React)
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **State Management**: React Hooks and Context
- **Data Fetching**: React Query
- **Authentication**: Supabase Auth

### Backend

- **Database**: PostgreSQL (via Supabase)
- **API**: Supabase API and Functions
- **Authentication**: Supabase Auth
- **Real-time**: Supabase Realtime
- **Storage**: Supabase Storage

### Task Processing

- **Runtime**: Bun.js
- **Libraries**:
  - Solana Web3.js for blockchain interactions
  - Solana SPL Token for token operations
  - Scheduler for task management
  - Crypto libraries for wallet encryption

### DevOps

- **Containerization**: Docker
- **Package Manager**: Bun
- **Development Workflow**: Local Docker setup
- **Version Control**: Git

## Development Setup

To set up the development environment:

```bash
# Clone the repository
git clone <repository-url>

# Setup Supabase locally
./setup-supabase.sh
docker compose up -d

# Install dependencies
bun i

# Start development servers
bun dev
```

Local development URLs:

- Next.js frontend: http://localhost:3000
- Supabase dashboard: https://supabase.starstarlight.work

## Key Dependencies

### Core Dependencies

- `bun`: JavaScript runtime and package manager
- `next.js`: React framework
- `supabase-js`: Supabase client library
- `@solana/web3.js`: Solana blockchain interaction
- `@solana/spl-token`: SPL token program interactions
- `crypto`: Cryptographic functions for wallet encryption
- `bs58`: Base58 encoding/decoding for Solana keypairs

### Project Structure

The project follows a monorepo structure with the following packages:

- `packages/app`: Next.js frontend application
- `packages/task-scheduler`: Task scheduling service
- `packages/task-runner`: Task execution service
- `packages/sdk`: Shared SDK for blockchain operations
- `packages/scripts`: Utility scripts
- `packages/vendors`: Third-party integrations
- `packages/shared`: Shared utilities and types

## Database Schema

The database uses PostgreSQL with the following key tables:

1. `wallet_groups`: Collection of wallets with metadata
2. `wallets`: Individual wallet information with encrypted key pairs (wallet_key_pair_encrypted as JSONB)
3. `tasks`: Task definitions and status
4. `task_states`: Historical record of task state changes
5. `task_logs`: Detailed logs for task execution
6. `task_runners`: Active task runners and their status
7. `wallet_audit_logs`: Security audit logs for wallet operations

### Key Database Functions

1. `insert_wallet_with_encrypted_key_pair`: Securely adds a wallet with encrypted credentials using JSONB
2. `update_wallet_key_pair_encrypted`: Updates a wallet's encrypted key pair with JSONB formatting
3. `get_wallet_with_key_pair`: Retrieves a wallet with its encrypted key pair
4. `delete_wallet`: Safely deletes a wallet with audit logging
5. `create_task`: Creates a new task in the system
6. `create_task_with_states`: Creates a task with custom initial states and request parameters
7. `get_tasks_by_status`: Retrieves tasks filtered by status
8. `add_task_state_with_logs`: Adds a state with request/response data and logs to a task
9. `add_wallet_audit_log`: Records security-sensitive wallet operations
10. `verify_wallet_ownership`: Verifies if a wallet belongs to the current user
11. `validate_wallet_key_pair_structure`: Validates the schema of a wallet_key_pair_encrypted JSONB object
12. **FIXED**: `safe_update_task_status`: Safely updates task status with proper parameter order (p_task_id, p_new_status, p_expected_status)
13. **FIXED**: `assign_tasks_to_runners`: Atomically assigns tasks with correct return columns (id, type, status)
14. **NEW**: `count_running_tasks`: Returns count of currently running tasks for capacity management

## Wallet Key Pair Encryption

The system uses a hybrid encryption approach for wallet key pairs:

- Private keys are encrypted using AES-GCM symmetric encryption
- Modern Elliptic Curve Diffie-Hellman (ECDH) with secp256k1 curve is used for key exchange
- The encrypted data is stored in a structured JSONB format with the following fields:
  - `version`: Schema version number (2 for secp256k1-based encryption)
  - `publicKey`: Ephemeral secp256k1 public key used for key exchange (base64)
  - `iv`: Initialization vector for AES encryption (base64)
  - `encryptedData`: AES-GCM encrypted private key (base64)
  - `authTag`: Authentication tag from AES-GCM (base64)
- Database schema validation enforces the required structure through constraints
- Wallets table uses the `wallet_key_pair_encrypted_valid_json` check constraint

## Task Creation and Execution

The system uses a structured approach for task creation and execution:

1. **Task Creation with Initial State**:

   - UI creates a task via `create_task_with_states` function
   - Function accepts JSON-stringified initial states array
   - Initial state includes status, timestamp, request payload, and logs
   - Function safely parses the JSON string to JSONB with error handling
   - Request payload is stored in the SUBMITTED state's `req` field

2. **Task Execution**:
   - Task runners retrieve tasks with their states
   - Task handlers extract request parameters from the SUBMITTED state's req field
   - Handlers validate required parameters
   - Handlers execute business logic based on parameters
   - Execution results are stored in new task states

## Implemented Task Handlers

1. `token-release`: Handles token release operations with configurable parameters

   - Extracts parameters from SUBMITTED state's req field
   - Creates and buys tokens on PumpFun with specified configuration
   - Handles wallet address selection from dev_wallet_address or sniper_wallet_addresses
   - Processes parameters like create_token_params, amount, and slippage

2. `token-snipe`: Implements token sniping strategies for new tokens
3. `script-execution`: Executes custom scripts with provided parameters

## Technical Constraints

### Security Requirements

- Private keys must be encrypted at rest using wallet_key_pair_encrypted JSONB format
- Row-level security must be enforced for all user data
- API access must be authenticated and authorized
- Sensitive operations must be logged for audit
- Wallet encryption must use industry-standard cryptography
- Schema validation must be applied to wallet data structures
- Task parameters must be properly validated before execution

### Performance Requirements

- Task execution must be efficient for time-sensitive operations
- UI must remain responsive during task execution
- Real-time updates must be delivered with minimal latency
- System must handle concurrent task execution
- Database queries must be optimized for the JSONB format
- Task state transitions should be optimized

### Scalability Considerations

- Task runners should be horizontally scalable
- Database operations should be optimized for increased load
- UI should handle displaying large numbers of tasks
- Monitoring should identify bottlenecks
- Task data structure should support high-volume operations

## Integration Points

### Blockchain Integration

- Solana RPC nodes for network interaction
- SPL token program for token operations
- Solana transaction processing

### External Services

- Potential price oracles for market data
- Wallet adapters for user wallet connections
- Notification services for alerts

## Testing Strategy

- Unit tests for core functionality including wallet encryption/decryption
- Integration tests for service communication
- End-to-end tests for critical user flows
- Blockchain testnet integration for operation validation
- Database migration testing in staging environment
- Task handler parameter validation testing

## Recent Technical Changes

### **LATEST FEATURES (January 2025)**

- **IMPLEMENTED**: Network-aware wallet balance display with real-time switching
- **ENHANCED**: useWalletBalances hook with network-aware caching and React Query integration
- **ADDED**: Network indicators throughout wallet balance displays
- **IMPLEMENTED**: Automatic cache invalidation when network changes
- **ENHANCED**: Wallet list with network badges and loading states
- **UPDATED**: Token balance viewer to use current network configuration
- **ADDED**: React Query integration for network-aware caching
- **IMPROVED**: User experience with visual network context

### **CRITICAL SYSTEM FIXES (January 2025)**

- **RESOLVED**: Fixed `safe_update_task_status` database function parameter order issues
- **RESOLVED**: Fixed `assign_tasks_to_runners` function column naming (task_id → id, task_type → type, task_status → status)
- **RESOLVED**: Enhanced `stop.sh` script to handle all process patterns:
  - Added `bun --hot src/index.ts` (task scheduler processes)
  - Added `bun run dev` (development servers)
  - Added `tsc --watch` (TypeScript compilers)
  - Added comprehensive market-maker process cleanup
- **RESOLVED**: PostgREST schema cache issues by implementing proper restart procedures
- **IMPLEMENTED**: Unified transaction acceleration system with multi-method support
- **IMPROVED**: Task Scheduler configuration with reduced excessive logging
- **OPTIMIZED**: Task runner performance and binary path corrections
- **ENHANCED**: Network-based RPC configuration system
- **FIXED**: SSR guards for window and document access in release-view
- **IMPLEMENTED**: Network-aware wallet balance display with real-time network switching
- **ADDED**: React Query cache invalidation for network changes
- **ENHANCED**: Wallet UI components with network indicators and loading states

### **PREVIOUS MAJOR CHANGES**

- Changed `wallet_key_pair_encrypted` field from TEXT to JSONB type (migration 20250510233152)
- Added schema validation via CHECK constraints for the wallet_key_pair_encrypted JSONB structure
- Updated database functions to work with JSONB format
- Improved the wallet key pair encryption implementation in walletKeyPairUtils.ts
- Added comprehensive unit tests for wallet key pair encryption and decryption
- Simplified validation by using the wallet address instead of duplicated publicKey
- Fixed token-release handler to properly extract and validate parameters from req field
- Created new create_task_with_states database function to support custom initial states
- Updated token-release UI to use the new task creation pattern
- Implemented safe JSON parsing in database functions with proper error handling
