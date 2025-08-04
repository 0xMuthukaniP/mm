# Task Runner

A specialized task runner for handling different types of blockchain operations through a task-based system.

## Overview

Task Runner processes individual tasks dispatched by the Task Scheduler. Each runner instance handles a single task at a time, executing the specific operations required for that task type. The system uses a task type handler pattern where different modules handle different task types.

## Features

- Type-based task handler system
- Modular architecture for adding new task types
- Real-time progress updates
- Detailed logging
- Automatic heartbeat to prevent orphaned tasks
- Clean error handling

## Task Types

The task runner supports the following task types:

- `token-release`: Token issuance operations
- `token-snipe`: Token sniping operations
- `batch-buy`: Batch buying tokens
- `batch-sell`: Batch selling tokens
- `auto-maker`: Auto market making (anti-squeeze volume)
- `random-trading`: Random trading (auto sideways)
- `address-gen`: New address generation
- `auto-transfer`: Auto transfer
- `sol-transfer`: SOL transfer and obfuscation
- `token-transfer`: Token transfer
- `script-execution`: Custom script execution

## Installation

```bash
cd packages/task-runner
npm install
```

## Configuration

Create a `.env` file in the project root with the following variables:

```
SUPABASE_URL=your_supabase_url
SUPABASE_KEY=your_supabase_key
TASKS_TABLE=tasks
PROCESSES_TABLE=processes
HEARTBEAT_INTERVAL=5000
```

## Development

To run the task runner in development mode:

```bash
bun run dev
```

## Adding a New Task Type

1. Create a new handler in `src/handlers/your-task-type.ts`
2. Implement the TaskHandler interface
3. Register your handler in `src/handlers/index.ts`

## Running a Task

The Task Runner is usually started by the Task Scheduler, but can be run manually:

```bash
bun run src/index.ts --task-id 123
```

## License

Private
