# System Patterns

## Architecture Overview

The Market Maker system follows a microservice architecture pattern with the following key components:

```
┌────────────┐       ┌────────────┐       ┌────────────┐
│    App     │       │    Task    │       │    Task    │
│  (Next.js) │◄─────►│ Scheduler  │◄─────►│  Runners   │
└────────────┘       └────────────┘       └────────────┘
       ▲                    ▲                   ▲
       │                    │                   │
       ▼                    ▼                   ▼
┌─────────────────────────────────────────────────┐
│                   Supabase                       │
│  (Database, Authentication, Storage, Functions)  │
└─────────────────────────────────────────────────┘
```

### Components

1. **App (Next.js Frontend)**

   - User interface for all system interactions
   - Authentication and session management
   - Task configuration and submission
   - Wallet management interface
   - Task monitoring and reporting

2. **Task Scheduler**

   - Manages the task queue
   - Prioritizes tasks based on configuration
   - Assigns tasks to available runners
   - Monitors runner health through heartbeats
   - Handles task dependencies and scheduling

3. **Task Runners**

   - Process individual tasks
   - Implement type-specific task handling
   - Report progress and status updates
   - Handle errors and retries
   - Maintain heartbeat with scheduler

4. **Supabase Backend**
   - PostgreSQL database with RLS policies
   - Authentication and user management
   - Secure storage for sensitive information
   - Real-time subscriptions for updates
   - Database functions for complex operations

## Design Patterns

### Task Processing Pattern

The system uses a worker pattern for task processing:

1. Tasks are inserted into the `tasks` table with status `SUBMITTED`
2. Task scheduler assigns tasks to available runners
3. Task runners claim tasks by updating status to `IN_PROGRESS`
4. Task execution details are stored as states in `task_states`
5. Logs are captured in `task_logs` with appropriate level
6. Final status (SUCCESS/ERRORED) is set upon completion

### Task Creation with Initial State Pattern

The system supports creating tasks with custom initial states using the `create_task_with_states` function:

1. Client prepares task metadata and request payload
2. Client structures the initial state with status, timestamp, req, and logs
3. Client calls `create_task_with_states` with properly structured data
4. Function safely parses the JSON string to JSONB with error handling
5. Task and initial state are created in a single transaction
6. Task handlers retrieve the request payload from the SUBMITTED state's req field

```typescript
// Example of task creation with initial state
const initialState = {
  status: 'SUBMITTED',
  timestamp: Date.now(),
  req: requestPayload, // Task-specific payload
  logs: initialLogs
}

// Create task with the initial state containing the request payload
const { data: taskId } = await supabase.rpc('create_task_with_states', {
  p_type: 'token-release',
  p_priority: 5,
  p_metadata: metadata,
  p_max_retries: 3,
  p_dependencies: [],
  p_initial_states: JSON.stringify([initialState])
})
```

### Handler Pattern for Task Types

Task processing follows a handler pattern:

```typescript
interface TaskHandler {
  execute(task: Task, context: TaskContext): Promise<TaskResult>
  updateProgress(progress: number): void
  handleError(error: Error): void
}

// Implementation for specific task types
class TokenReleaseHandler implements TaskHandler {
  async execute(task: Task): Promise<void> {
    // Get parameters from the SUBMITTED state's req field
    const submittedState = task.states.find(state => state.status === 'SUBMITTED')
    if (!submittedState || !submittedState.req) {
      throw new Error('No SUBMITTED state with request parameters found')
    }

    const req = submittedState.req as TokenReleaseRequestPayload

    // Task-specific implementation using the req parameters
  }
}
```

### Heartbeat Pattern

To prevent orphaned tasks:

1. Task runners register with ID and process information
2. Runners send periodic heartbeats to update `last_heartbeat`
3. Scheduler detects stale runners and reassigns their tasks
4. Process monitoring ensures resource cleanup

### Wallet Encryption Pattern

For secure wallet management:

1. Wallets store encrypted key pairs using the `wallet_key_pair_encrypted` JSONB field with a structured format:

   ```typescript
   interface WalletKeyPairEncrypted {
     version: number // 2 for secp256k1-based encryption
     publicKey: string // base64-encoded ephemeral public key
     iv: string // base64-encoded initialization vector
     encryptedData: string // base64-encoded encrypted private key
     authTag: string // base64-encoded authentication tag
   }
   ```

2. Hybrid encryption approach:

   - AES-GCM for symmetric encryption of private keys
   - Elliptic Curve Diffie-Hellman (ECDH) with secp256k1 curve for key exchange

3. Database schema validation ensures proper JSON structure through constraints:

   ```sql
   ALTER TABLE wallets ADD CONSTRAINT wallet_key_pair_encrypted_valid_json
   CHECK (
     wallet_key_pair_encrypted IS NULL OR (
       wallet_key_pair_encrypted ? 'version' AND
       wallet_key_pair_encrypted ? 'publicKey' AND
       wallet_key_pair_encrypted ? 'iv' AND
       wallet_key_pair_encrypted ? 'encryptedData' AND
       wallet_key_pair_encrypted ? 'authTag'
     )
   );
   ```

4. Database functions enforce security by design:

   - `insert_wallet_with_encrypted_key_pair(address, name, wallet_group_id, wallet_key_pair_encrypted)`
   - `update_wallet_key_pair_encrypted(wallet_id, wallet_key_pair_encrypted)`
   - `get_wallet_with_key_pair(wallet_id)`
   - `delete_wallet(wallet_id)`
   - `validate_wallet_key_pair_structure(wallet_key_pair)`

5. Validation uses wallet address (stored separately in `address` column) rather than duplicating in the encrypted structure

6. Audit logging captures all sensitive operations

### Audit Logging Pattern

For security and compliance:

1. Security-sensitive operations are logged with timestamps and user context
2. Audit logs are stored in dedicated audit tables
3. Wallet operations use `add_wallet_audit_log` function
4. Logs capture operation type and relevant metadata
5. Logs are accessible for review but cannot be modified

### Wallet Group Pattern

For managing multiple wallets:

1. Wallets are organized into logical groups
2. Operations can target individual wallets or groups
3. Row-level security ensures users see only their wallets
4. Encrypted storage for sensitive wallet information

## Component Relationships

### Database Schema Relationships

```
wallet_groups 1──n wallets
       △
       │
       │
tasks ─┘
       │
       ▼
task_states 1──n task_logs
       △
       │
task_runners ─┘

wallet_audit_logs ──► wallets
```

### Data Flow

1. **Task Creation Flow**

   - User configures task in UI
   - App submits task to Supabase using create_task_with_states
   - App includes task-specific payload in the SUBMITTED state's req field
   - Task enters queue with `SUBMITTED` status
   - UI subscribes to task updates

2. **Task Execution Flow**

   - Scheduler assigns task to runner
   - Runner retrieves task with all states
   - Runner extracts request parameters from SUBMITTED state's req field
   - Runner updates task status to `IN_PROGRESS`
   - Runner creates task states for execution steps
   - Runner updates progress percentage
   - Runner sets final status and result

3. **Wallet Management Flow**

   - User creates or imports wallet
   - Client encrypts wallet key pair using hybrid encryption:
     - Generate ephemeral secp256k1 key pair
     - Compute shared secret using ECDH with recipient's public key
     - Derive encryption key using SHA-256 from the shared secret
     - Encrypt the private key with AES-GCM using the derived key
     - Create structured JSONB object with ephemeral public key and encrypted data
   - Encrypted data stored via secure function
   - Database validates the JSON structure
   - Audit log records operation details
   - Access controlled via row-level security

4. **Wallet Key Pair Decryption Flow**

   - Client retrieves encrypted wallet key pair from database
   - Client computes shared secret using sender's ephemeral public key and recipient's private key
   - Client derives decryption key using SHA-256 from the shared secret
   - Client decrypts the private key using the derived key and AES-GCM
   - Client validates the decrypted key pair matches the stored address
   - Client uses the keypair for blockchain operations

5. **Monitoring Flow**
   - UI subscribes to task updates
   - Real-time updates shown to user
   - Logs accessible for detailed review
   - Task history preserved for audit
   - **NEW**: Enhanced process monitoring with proper cleanup
   - **NEW**: Improved error tracking and resolution

6. **Network-Aware Balance Display Flow (NEW)**
   - User switches network configuration globally
   - NetworkProvider detects change and updates context
   - useWalletBalances hook invalidates React Query cache for affected queries
   - Wallet balance displays show loading states during network transition
   - New balance data fetched using current network configuration
   - UI updates with network-specific balance information and indicators
   - Cache segmented by network to prevent cross-network data contamination

7. **System Reliability Patterns (NEW)**
   - Database function parameter validation
   - PostgREST schema cache management
   - Atomic task operations with proper error handling
   - Process lifecycle management with enhanced termination
   - Transaction acceleration with multi-method support

## UI Patterns

### Network-Aware Component Pattern (NEW)

This pattern ensures components display network-specific information and handle network changes gracefully:

```typescript
// Hook for network-aware data fetching
const useNetworkAwareData = (queryKey: string[], fetcher: Function) => {
  const networkName = useNetworkName()
  const { isInitialized } = useNetwork()
  const queryClient = useQueryClient()
  
  // Include network in query key for cache segmentation
  const networkAwareKey = [...queryKey, networkName]
  
  // Invalidate cache when network changes
  useEffect(() => {
    if (isInitialized) {
      queryClient.invalidateQueries({ queryKey })
    }
  }, [networkName, isInitialized])
  
  return useQuery({
    queryKey: networkAwareKey,
    queryFn: () => fetcher(networkName)
  })
}
```

### Network Indicator Pattern (NEW)

Consistent pattern for showing current network context:

```typescript
// Reusable network badge component
const NetworkBadge = ({ size = 'default' }) => {
  const networkName = useNetworkName()
  
  const variant = networkName.toLowerCase() === 'mainnet' 
    ? 'default' 
    : 'secondary'
    
  return (
    <Badge variant={variant} className={`text-xs ${sizeClasses[size]}`}>
      <Network className="h-3 w-3 mr-1" />
      {networkName}
    </Badge>
  )
}
```

### Loading State Pattern for Network Transitions (NEW)

Pattern for handling loading states during network switches:

```typescript
const NetworkAwareBalance = ({ wallet }) => {
  const [isNetworkTransitioning, setIsNetworkTransitioning] = useState(false)
  const networkName = useNetworkName()
  const previousNetwork = useRef(networkName)
  
  useEffect(() => {
    if (previousNetwork.current !== networkName) {
      setIsNetworkTransitioning(true)
      // Reset after transition period
      setTimeout(() => setIsNetworkTransitioning(false), 1000)
      previousNetwork.current = networkName
    }
  }, [networkName])
  
  return (
    <div className="flex items-center gap-2">
      <span className={isNetworkTransitioning ? 'opacity-50' : ''}>
        {wallet.balance} SOL
      </span>
      {isNetworkTransitioning && (
        <div className="animate-pulse w-2 h-2 bg-blue-500 rounded-full" />
      )}
    </div>
  )
}
```

## React Query Integration Patterns

### Network-Aware Cache Management (NEW)

```typescript
// Cache key strategy for network-segmented data
const getCacheKey = (baseKey: string[], network: string) => {
  return [...baseKey, 'network', network]
}

// Cache invalidation on network change
const useNetworkCacheInvalidation = () => {
  const queryClient = useQueryClient()
  const networkName = useNetworkName()
  const { isInitialized } = useNetwork()
  const previousNetwork = useRef<string>()
  
  useEffect(() => {
    if (isInitialized && previousNetwork.current !== networkName) {
      // Invalidate all network-sensitive queries
      queryClient.invalidateQueries({ 
        predicate: (query) => {
          return query.queryKey.includes('wallet-balance') ||
                 query.queryKey.includes('token-balance')
        }
      })
      previousNetwork.current = networkName
    }
  }, [networkName, isInitialized, queryClient])
}
```

### Optimistic Updates with Network Context (NEW)

```typescript
// Pattern for network-aware optimistic updates
const useNetworkAwareOptimisticUpdate = (queryKey: string[]) => {
  const queryClient = useQueryClient()
  const networkName = useNetworkName()
  
  return {
    onMutate: async (newData) => {
      const networkKey = getCacheKey(queryKey, networkName)
      await queryClient.cancelQueries({ queryKey: networkKey })
      
      const previousData = queryClient.getQueryData(networkKey)
      queryClient.setQueryData(networkKey, newData)
      
      return { previousData, networkKey }
    },
    onError: (err, newData, context) => {
      if (context?.previousData) {
        queryClient.setQueryData(context.networkKey, context.previousData)
      }
    },
    onSettled: () => {
      queryClient.invalidateQueries({ 
        queryKey: getCacheKey(queryKey, networkName) 
      })
    }
  }
}
```
