# Database Deployment Guide

This guide explains how to deploy the consolidated Market Maker Bot database schema to a new Supabase instance.

## Overview

The consolidated schema file `supabase/migrations/00000000000000_consolidated_schema.sql` contains the complete database structure including:

- **11 Tables**: wallets, tasks, tokens, network_settings, etc.
- **5 Custom Types**: task_status, task_type, log_level, token_status, network_type
- **25+ Functions**: Task management, wallet operations, network settings, cleanup utilities
- **Row Level Security**: Complete RLS policies for all tables
- **Indexes**: Optimized for performance
- **Triggers**: Real-time notifications
- **Views**: Convenience views for common queries
- **Test Data**: Development test user and default settings

## Deployment Options

### Option 1: Fresh Deployment (Recommended)

For a completely new Supabase instance:

1. **Create New Supabase Project**
   ```bash
   # Initialize Supabase in your project
   supabase init
   
   # Link to your new Supabase project
   supabase link --project-ref YOUR_PROJECT_REF
   ```

2. **Deploy the Consolidated Schema**
   ```bash
   # Run the consolidated migration
   supabase db push --db-url postgresql://postgres:YOUR_PASSWORD@db.YOUR_PROJECT_REF.supabase.co:5432/postgres --confirm
   ```

3. **Verify Deployment**
   ```bash
   # Check database status
   supabase db inspect
   
   # Verify tables exist
   supabase db inspect --table-names
   ```

### Option 2: Migrate Existing Data

If you have existing data and want to migrate:

1. **Backup Current Database**
   ```bash
   # Export existing data
   pg_dump "postgresql://postgres:PASSWORD@HOST:PORT/DATABASE" > backup.sql
   ```

2. **Deploy New Schema**
   ```bash
   # Deploy consolidated schema to new instance
   supabase db push --db-url postgresql://postgres:NEW_PASSWORD@NEW_HOST:5432/postgres --confirm
   ```

3. **Migrate Data**
   ```bash
   # Extract only INSERT statements from backup
   grep "^INSERT" backup.sql > data_only.sql
   
   # Import data to new instance
   psql "postgresql://postgres:NEW_PASSWORD@NEW_HOST:5432/postgres" -f data_only.sql
   ```

## Schema Components

### Tables Created

| Table | Purpose |
|-------|---------|
| `wallet_groups` | Wallet organization |
| `wallets` | Encrypted wallet storage |
| `wallet_audit_logs` | Audit trail for wallet operations |
| `wallet_balances` | Network-specific balance tracking |
| `tokens` | Pre-initialized token metadata |
| `network_settings` | Network configuration |
| `tasks` | Task management |
| `task_states` | Task state history |
| `task_logs` | Detailed task logging |
| `task_runners` | Active task runner tracking |
| `cleanup_history` | Database maintenance history |

### Key Features

- **Encryption**: Wallet private keys encrypted at rest
- **Multi-Network**: Support for mainnet/devnet/testnet
- **Task System**: Complete task lifecycle management
- **Real-time**: Supabase realtime enabled
- **Cleanup**: Automated maintenance functions
- **Security**: Row-level security for all tables

## Post-Deployment Steps

### 1. Verify Schema

```sql
-- Check all tables exist
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Check functions exist
SELECT routine_name FROM information_schema.routines 
WHERE routine_schema = 'public' 
AND routine_type = 'FUNCTION';

-- Check types exist
SELECT typname FROM pg_type 
WHERE typnamespace = (SELECT oid FROM pg_namespace WHERE nspname = 'public')
AND typtype = 'e';
```

### 2. Test Basic Operations

```sql
-- Test task creation
SELECT create_task('token-release', 1, NULL, 'TEST_TOKEN', '{"test": true}');

-- Test network settings
SELECT * FROM get_effective_network_settings();

-- Test wallet functions (requires authenticated user)
SELECT * FROM wallet_groups WHERE user_id = auth.uid();
```

### 3. Configure Realtime

The schema automatically enables realtime for:
- `tasks`
- `task_states` 
- `task_logs`
- `tokens`
- `network_settings`

### 4. Test Authentication

The schema includes a test user:
- Email: `test@stardust.com`
- Password: `stardust`
- User ID: `d3fcdc48-f322-4816-9b7c-d65178511313`

## Environment Variables

Update your application's environment variables:

```bash
# Your new Supabase project
NEXT_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR_ANON_KEY
SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY

# Database connection
DATABASE_URL=postgresql://postgres:PASSWORD@db.YOUR_PROJECT_REF.supabase.co:5432/postgres
```

## Maintenance

### Automated Cleanup

The schema includes cleanup functions:

```sql
-- Clean old task logs (older than 30 days)
SELECT cleanup_old_task_logs(30);

-- Clean completed tasks (older than 7 days)
SELECT cleanup_old_tasks(7);

-- Clean old wallet balances (older than 30 days)
SELECT cleanup_old_wallet_balances(30);

-- Vacuum and analyze all tables
SELECT * FROM vacuum_and_analyze_tables();
```

### Manual Maintenance

```sql
-- Check database size
SELECT pg_size_pretty(pg_database_size('postgres'));

-- Check table sizes
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

## Troubleshooting

### Common Issues

1. **Migration Fails**
   - Check PostgreSQL version compatibility
   - Verify all required extensions are available
   - Check for conflicting table names

2. **RLS Errors**
   - Ensure auth.users table exists
   - Verify JWT configuration
   - Check user authentication

3. **Function Errors**
   - Verify all dependencies are installed
   - Check function parameter types
   - Ensure proper permissions

### Recovery

If deployment fails:

```bash
# Reset database (DESTRUCTIVE)
supabase db reset --db-url postgresql://postgres:PASSWORD@HOST:5432/postgres

# Re-deploy schema
supabase db push --db-url postgresql://postgres:PASSWORD@HOST:5432/postgres --confirm
```

## Next Steps

After successful deployment:

1. Update application configuration
2. Test all API endpoints
3. Verify real-time functionality
4. Set up monitoring and alerting
5. Schedule regular maintenance
6. Update documentation

## Support

For issues with the schema or deployment:

1. Check the original migration files in `supabase/migrations/`
2. Review the CLAUDE.md file for context
3. Test individual components in isolation
4. Consult Supabase documentation for platform-specific issues

---

**Note**: This consolidated schema replaces all individual migration files. Once deployed successfully, you can archive the original migration files for reference.