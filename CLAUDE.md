# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Core Commands

### Development
- `bun run dev` - Start both Next.js dashboard (port 3000) and task runner services
- `bun run start` - Start production services
- `bun run build` - Build all packages in the monorepo
- `bun run clean-rebuild` - Clean build artifacts and rebuild entire project
- Use `stop.sh` and `start.sh` to manager service processes

### Testing
- `bun test` - Run Jest tests across all packages
- `bun test:bun` - Run Bun native tests
- `bun test:watch` - Run tests in watch mode
- `bun test:shared` - Test the shared package specifically

### Database Management
- `bun supabase migration new <name>` - Create new database migration (manual operation)
- `bun supabase db push --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --confirm` - Push migrations to local database
- `bun supabase db reset --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --confirm` - ⚠️ **DESTRUCTIVE**: Reset database and delete all data
- `bash scripts/clean-db.sh` - Clean up old task logs and database bloat (safe)
- `bash scripts/monitor-disk.sh` - Check database disk usage

### Setup
- `./setup-supabase.sh` - Initialize Supabase configuration
- `docker compose up -d` - Start local Supabase stack (PostgreSQL, Auth, Realtime, Storage)
- `bun i` - Install dependencies using Bun package manager

## Architecture Overview

This is a **Market Maker Bot** platform for automated cryptocurrency trading on Solana. The system uses a microservices architecture with clear separation between UI, scheduling, and execution layers.

### Key Components

1. **Web Dashboard** (`packages/app/`)
   - Next.js 15 application with React 18
   - Manages wallets, tasks, and trading operations
   - Real-time updates via Supabase subscriptions
   - Server-side rendering with App Router

2. **Task System**
   - **Task Scheduler** (`packages/task-scheduler/`) - Creates and manages task lifecycle
   - **Task Runner** (`packages/task-runner/`) - Executes tasks with retry logic
   - Priority-based execution with dependency management
   - Heartbeat monitoring for process health

3. **SDK** (`packages/sdk/`)
   - Solana blockchain integration using @solana/web3.js
   - Trading operations: token releases, sniping, AMM swaps
   - Wallet management with encryption
   - Transaction building and execution

4. **Database Architecture**
   - PostgreSQL via Supabase with row-level security
   - Key tables: `wallets`, `wallet_groups`, `tasks`, `task_states`, `task_logs`
   - Real-time subscriptions enabled for live updates
   - Automatic cleanup policies for log retention

5. **Shared Utilities** (`packages/shared/`)
   - Common types and interfaces
   - Database client configuration
   - Logging utilities
   - Encryption helpers

### Security Considerations
- Wallet private keys are encrypted at rest
- Row-level security enforces user data isolation
- Authentication handled by Supabase Auth
- Never commit sensitive data or keys

### Development Workflow
1. All packages use TypeScript with strict configuration
2. Bun workspace manages monorepo dependencies
3. Docker Compose provides local development environment
4. Database migrations track schema changes
5. Real-time features use Supabase Realtime subscriptions

### Task Types
The system supports various automated trading operations:
- `token-release` - Deploy new tokens to blockchain
- `token-snipe` - Monitor and buy newly launched tokens
- `batch-buy` / `batch-sell` - Execute multiple trades
- `auto-market-maker` - Provide liquidity with automated strategies
- `sol-transfer` / `token-transfer` - Move assets between wallets
- `script-execution` - Run custom trading scripts

## Known Issues & Solutions

### Database Function Issues (RESOLVED)
If you encounter `safe_update_task_status` function parameter errors:

**Problem**: PostgREST schema cache issues causing function signature mismatches
**Solution**:
1. Drop and recreate the function:
   ```sql
   DROP FUNCTION IF EXISTS safe_update_task_status CASCADE; 
   CREATE FUNCTION safe_update_task_status(
       p_task_id BIGINT,
       p_new_status task_status,
       p_expected_status task_status DEFAULT NULL
   ) RETURNS BOOLEAN AS $$
   -- function body
   $$ LANGUAGE plpgsql;
   ```
2. Restart PostgREST: `docker restart supabase-rest`
3. Rebuild packages: `bun run build`

### Task Assignment Issues (RESOLVED)
If you see "task undefined" errors:

**Problem**: `assign_tasks_to_runners` function returns `task_id` but TypeScript expects `id`
**Solution**: Update function to return correct column names:
```sql
RETURNS TABLE (id BIGINT, type task_type, status task_status)
```

### Process Management (RESOLVED)
If `./stop.sh` doesn't stop all processes:

**Problem**: Script doesn't catch all process patterns
**Solution**: Enhanced `stop.sh` script now handles:
- `bun --hot src/index.ts` (task scheduler)
- `bun run dev` (development servers)
- `tsc --watch` (TypeScript compilers)
- Generic market-maker process cleanup

### Troubleshooting Steps
1. **Database Issues**: 
   - Check function exists: `docker exec supabase-db psql -U postgres -d postgres -c "\df safe_update_task_status"`
   - Restart PostgREST: `docker restart supabase-rest`
   - Rebuild and restart services

2. **Process Issues**:
   - Use enhanced `./stop.sh` script
   - Manually check: `ps aux | grep -E "(bun|task|scheduler)" | grep -v grep`
   - Force kill if needed: `pkill -f "market-maker"`

3. **Module Resolution**:
   - Run `bun run build` to rebuild all packages
   - Check node_modules symlinks: `bun i`

## Operational Guidelines
- Auto update memory-bank after every operator

## Environment Support
- just support devnet and mainnet