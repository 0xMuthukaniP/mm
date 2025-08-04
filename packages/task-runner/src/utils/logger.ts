import { TaskLog } from '../types';

class Logger {
    private taskId?: number;
    private logs: TaskLog[] = [];

    /**
     * Set the task ID for this logger instance
     */
    setTaskId(taskId: number): void {
        this.taskId = taskId;
    }

    /**
     * Log a debug message
     */
    debug(message: string, context?: Record<string, any>): void {
        this.log('debug', message, context);
    }

    /**
     * Log an info message
     */
    info(message: string, context?: Record<string, any>): void {
        this.log('info', message, context);
    }

    /**
     * Log a warning message
     */
    warning(message: string, context?: Record<string, any>): void {
        this.log('warning', message, context);
    }

    /**
     * Log an error message
     */
    error(message: string, error?: Error, context?: Record<string, any>): void {
        this.log('error', message, {
            ...context,
            ...(error && {
                errorMessage: error.message,
                stack: error.stack
            })
        });
    }

    /**
     * Get all logs
     */
    getLogs(): TaskLog[] {
        return this.logs;
    }

    /**
     * Clear logs
     */
    clearLogs(): void {
        this.logs = [];
    }

    /**
     * Internal log method
     */
    private log(level: TaskLog['level'], message: string, context?: Record<string, any>): void {
        const timestamp = Date.now();
        const taskIdStr = this.taskId ? `[Task ${this.taskId}] ` : '';

        // Format for console
        const formattedMsg = `${new Date(timestamp).toISOString()} ${level.toUpperCase()} ${taskIdStr}${message}`;

        // Log to console based on level
        switch (level) {
            case 'debug':
                console.debug(formattedMsg, context || '');
                break;
            case 'info':
                console.info(formattedMsg, context || '');
                break;
            case 'warning':
                console.warn(formattedMsg, context || '');
                break;
            case 'error':
                console.error(formattedMsg, context || '');
                break;
        }

        // Store in logs array
        const logEntry: TaskLog = {
            level,
            message,
            timestamp,
            context
        };

        this.logs.push(logEntry);
    }
}

export default new Logger(); 