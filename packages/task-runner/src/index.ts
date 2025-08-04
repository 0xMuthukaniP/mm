#!/usr/bin/env node
import { runTaskRunner } from './runner';
import { getArgumentValue, parseTaskId } from './utils/cli';

async function main() {
    try {
        // Parse task ID from command line arguments
        const taskIdArg = getArgumentValue('--task-id') || process.env.TASK_ID;

        if (!taskIdArg) {
            console.error('Error: Task ID is required. Please provide a task ID using --task-id or TASK_ID environment variable.');
            process.exit(1);
        }

        const taskId = parseTaskId(taskIdArg);

        // Run the task runner
        await runTaskRunner(taskId);

        // Exit with success
        process.exit(0);
    } catch (error) {
        console.error('Task runner failed:', error);
        process.exit(1);
    }
}

main(); 