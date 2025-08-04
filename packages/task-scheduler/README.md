# Task Scheduler

A service that continuously monitors and processes tasks in near real-time.

## Overview

The Task Scheduler runs in an endless loop and is responsible for:

1. Processing new submitted tasks
2. Cleaning up completed tasks
3. Handling orphaned tasks
4. Managing concurrent task execution

## Architecture

The scheduler operates in an endless loop with a configurable polling interval (default: 1 second). This enables near real-time task processing while preventing excessive database load.

Key components:

- **Endless Loop Processor**: Continuously checks for new tasks
- **Concurrency Management**: Limits the number of concurrent task runners
- **Process Management**: Handles task runner processes
- **Error Recovery**: Detects and recovers from failures

## Configuration

Configuration options are available through environment variables:

| Variable                            | Description                           | Default                        |
| ----------------------------------- | ------------------------------------- | ------------------------------ |
| TASK_SCHEDULER_POLLING_INTERVAL     | Interval between iterations (seconds) | 1                              |
| TASK_SCHEDULER_MAX_CONCURRENT_TASKS | Maximum number of concurrent tasks    | 5                              |
| TASK_SCHEDULER_HEARTBEAT_TIMEOUT    | Timeout for task heartbeats (seconds) | 300 (5 minutes)                |
| TASK_RUNNER_PATH                    | Path to the task runner script        | ../task-runner/dist/index.js   |

## Configuration Examples

### Increasing Concurrent Tasks

To run more tasks in parallel, increase the `TASK_SCHEDULER_MAX_CONCURRENT_TASKS` value:

```bash
# In .env file
TASK_SCHEDULER_MAX_CONCURRENT_TASKS=10

# Or export before running
export TASK_SCHEDULER_MAX_CONCURRENT_TASKS=10
bun run start
```

### Adjusting Polling Interval

For less frequent polling (e.g., every 5 seconds):

```bash
TASK_SCHEDULER_POLLING_INTERVAL=5
```

## Running

```bash
# Development mode with hot reload
bun run dev

# Build
bun run build

# Production
bun run start
```

## Features

- Polls for tasks in the `SUBMITTED` state and starts task runner processes
- Monitors running task processes and handles process failures
- Manages task state transitions between `SUBMITTED`, `IN_PROGRESS`, `SUCCESS`, `ERRORED`, and `CANCELLED`
- Provides error handling and retry mechanisms
- Cleans up completed or failed tasks and their processes

## Database Schema

The Task Scheduler relies on two main tables in the database:

### `tasks` Table

Stores information about tasks and their current state.

### `task_processes` Table

Stores information about running task processes and their mapping to tasks.

## Implementation Details

- Uses Supabase for database storage and retrieval
- Implements a heartbeat mechanism to detect stalled processes
- Handles process clean-up to prevent resource leaks
