# Supabase Realtime Configuration for Task Tables

This document describes how to configure Supabase Realtime for task-related tables across all environments.

## Overview

Our application uses Supabase Realtime to display real-time updates for tasks, task states, and task logs in the UI. This requires specific configuration in the Supabase project.

## Migration-Based Configuration

We use **database migrations** to configure Realtime to ensure consistency across all environments and avoid manual UI configuration. This approach guarantees that all environments (development, staging, production) have identical Realtime configurations.

## Implementation Details

The configuration consists of:

1. Creating a publication for the `tasks`, `task_states`, and `task_logs` tables
2. Setting the replication identity to `FULL` for all these tables

This is implemented across two migration files:

### Initial Setup (task_logs only)

`supabase/migrations/20250511175400_enable_realtime_for_task_logs.sql`

```sql
-- Enable Realtime for task logs
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime FOR TABLE task_logs;

-- Set replica identity to FULL for task_logs to ensure all data is included in change events
ALTER TABLE task_logs REPLICA IDENTITY FULL;
```

### Extended Setup (all task tables)

`supabase/migrations/20250511175500_enable_realtime_for_task_tables.sql`

```sql
-- Enable Realtime for all task-related tables
DROP PUBLICATION IF EXISTS supabase_realtime;
CREATE PUBLICATION supabase_realtime FOR TABLE tasks, task_states, task_logs;

-- Set replica identity to FULL for tasks and task_states tables
ALTER TABLE tasks REPLICA IDENTITY FULL;
ALTER TABLE task_states REPLICA IDENTITY FULL;
```

## Deployment

The migrations will automatically run as part of your standard database migration process in both development and production environments:

### Development Environment

```bash
# The migrations are applied when starting Supabase
supabase start

# Or when explicitly running migrations
bunx supabase db push
```

### Production Environment

In production, the migrations are applied as part of your standard deployment process along with other database migrations.

## Verifying Configuration

To verify that Realtime is properly configured:

1. Check the Supabase Dashboard > Database > Replication
2. Ensure the publication `supabase_realtime` exists and includes all task-related tables
3. Test the real-time functionality in the app by viewing tasks and observing real-time updates

## Client-Side Implementation

On the client side, you can subscribe to these tables with code like this:

```typescript
// Subscribe to changes in tasks, task states, and task logs
const channel = supabase
  .channel('tasks-channel')
  .on('postgres_changes', { event: '*', schema: 'public', table: 'tasks' }, payload =>
    handleTaskChange(payload)
  )
  .on('postgres_changes', { event: '*', schema: 'public', table: 'task_states' }, payload =>
    handleTaskStateChange(payload)
  )
  .on('postgres_changes', { event: '*', schema: 'public', table: 'task_logs' }, payload =>
    handleTaskLogChange(payload)
  )
  .subscribe()
```

We provide a custom hook `useTaskRealtime` that handles these subscriptions:

```typescript
import { useTaskRealtime } from '@/hooks/useTaskRealtime'

function TaskDetailView() {
  const { task, isRealtime } = useTaskRealtime({
    taskId: 123,
    initialTask: initialTaskData
  })

  // Use task and isRealtime in your component
}
```

## Troubleshooting

If real-time updates are not working:

1. Ensure the publication exists in your Supabase project
2. Verify the `REPLICA IDENTITY` is set to `FULL` for all task-related tables
3. Check that your client-side Supabase configuration has Realtime enabled
4. Verify that the client is subscribing to the correct tables and channel
