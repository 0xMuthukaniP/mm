/**
 * Gets the value of a command line argument
 */
export function getArgumentValue(argName: string): string | undefined {
    const args = process.argv;
    const argIndex = args.findIndex(arg => arg === argName);

    if (argIndex >= 0 && argIndex < args.length - 1) {
        return args[argIndex + 1];
    }

    return undefined;
}

/**
 * Parses a task ID from a string
 */
export function parseTaskId(taskIdStr: string): number {
    const taskId = parseInt(taskIdStr, 10);

    if (isNaN(taskId) || taskId <= 0) {
        throw new Error(`Invalid task ID: ${taskIdStr}`);
    }

    return taskId;
} 