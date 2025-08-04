import { createClient } from '@supabase/supabase-js';
import config from '../config';
import { updateTaskResult, updateTaskStatus } from '../db/supabase';
import { Task, TaskHandler, TaskLog } from '../types';
import logger from '../utils/logger';

// Create Supabase client
const supabase = createClient(config.supabase.url, config.supabase.key);

/**
 * Handler for script-execution tasks
 * 
 * This handler simulates a script execution with random behavior:
 * - Every 1-3 seconds it logs task progress
 * - Randomly chooses between INFO and WARNING logs
 * - Eventually completes with either SUCCESS or ERROR status
 */
export class ScriptExecutionHandler implements TaskHandler {
    async execute(task: Task): Promise<void> {
        logger.info(`Starting script execution task`, { taskId: task.id });

        try {
            // Reset logger for this task
            logger.clearLogs();
            logger.setTaskId(task.id);

            // Update status to IN_PROGRESS
            await updateTaskStatus(task.id, 'IN_PROGRESS');

            // Initial log entries
            logger.info(`Script execution task initialized`, {
                taskId: task.id,
                scriptType: task.metadata.script_type || 'default',
                wallets: task.metadata.wallets,
            });
            logger.debug(`Script parameters parsed`, {
                params: task.metadata,
                timestamp: new Date().toISOString()
            });

            // Update initial progress using RPC call
            await this.addTaskStateWithLogs(
                task.id,
                'IN_PROGRESS',
                process.pid?.toString() || 'unknown',
                { started: true },
                null,
                logger.getLogs()
            );

            // Simulate script execution with random progress and logs
            const success = await this.simulateScriptExecution(task);

            if (success) {
                // Final success logs
                logger.info(`Script execution completed successfully`, {
                    taskId: task.id,
                    duration: `${Math.floor(Math.random() * 120) + 30}s`,
                    result: 'All steps completed'
                });

                // Random transaction ID generation
                const txIds = Array(Math.floor(Math.random() * 3) + 1)
                    .fill(0)
                    .map(() => this.generateRandomTxId());

                // Update with success status using RPC call
                await this.addTaskStateWithLogs(
                    task.id,
                    'SUCCESS',
                    process.pid?.toString() || 'unknown',
                    null,
                    {
                        success: true,
                        txIds,
                        success_count: 1,
                        failed_count: 0,
                        execution_time: Math.floor(Math.random() * 120) + 30
                    },
                    logger.getLogs()
                );

                // Also update the task result for UI display
                await updateTaskResult(
                    task.id,
                    'SUCCESS',
                    100,
                    {
                        success_count: 1,
                        failed_count: 0,
                        tx_ids: txIds,
                        execution_time: Math.floor(Math.random() * 120) + 30
                    },
                    { res: { success: true, txIds }, logs: [] } // Empty logs since we already sent them via RPC
                );
            } else {
                // Generate an error with stack trace
                const errorType = this.getRandomErrorType();
                const errorMessage = this.getRandomErrorMessage(errorType);
                const errorStack = this.generateErrorStack(errorType, errorMessage);

                // Log the error
                logger.error(`Script execution failed`, new Error(errorMessage), {
                    taskId: task.id,
                    error_type: errorType,
                });

                // Update with error status using RPC call
                await this.addTaskStateWithLogs(
                    task.id,
                    'ERRORED',
                    process.pid?.toString() || 'unknown',
                    null,
                    {
                        error: errorMessage,
                        error_stack: errorStack,
                        success_count: 0,
                        failed_count: 1
                    },
                    logger.getLogs()
                );

                // Also update the task result for UI display
                await updateTaskResult(
                    task.id,
                    'ERRORED',
                    Math.floor(Math.random() * 70) + 10, // Random progress between 10-80%
                    {
                        success_count: 0,
                        failed_count: 1,
                        error: errorMessage
                    },
                    { error: errorMessage, error_stack: errorStack, logs: [] } // Empty logs since we already sent them via RPC
                );
            }
        } catch (error) {
            logger.error(`Unexpected error in script execution handler`, error as Error, { taskId: task.id });
            
            // Re-throw the error to let the runner handle status updates consistently
            throw error;
        }
    }

    /**
     * Call the Supabase RPC to add a task state with logs
     */
    private async addTaskStateWithLogs(
        taskId: number,
        status: string,
        executor: string | null,
        req: any | null,
        res: any | null,
        logs: TaskLog[]
    ): Promise<void> {
        try {
            const { data, error } = await supabase.rpc('add_task_state_with_logs', {
                p_task_id: taskId,
                p_status: status,
                p_executor: executor,
                p_req: req,
                p_res: res,
                p_logs: logs
            });

            if (error) {
                console.error('Error adding task state with logs:', error);
                throw error;
            }

            // Clear logs after successful send
            logger.clearLogs();
        } catch (error) {
            console.error('Failed to add task state with logs:', error);
            throw error;
        }
    }

    /**
     * Simulates script execution with random logs and progress updates
     */
    private async simulateScriptExecution(task: Task): Promise<boolean> {
        // Determine if this execution will succeed or fail (70% success rate)
        const willSucceed = Math.random() < 0.7;

        // Number of log entries to generate (between 5-15)
        const totalSteps = Math.floor(Math.random() * 10) + 5;
        let currentStep = 1;

        // Simulate progress over time with random log entries
        while (currentStep <= totalSteps) {
            // Calculate progress percentage
            const progress = Math.min(Math.floor((currentStep / totalSteps) * 100), 95);

            // Generate a log message
            if (Math.random() < 0.8) {
                // 80% chance of info message
                logger.info(this.getRandomInfoMessage(currentStep, totalSteps), {
                    step: currentStep,
                    total: totalSteps,
                    timestamp: new Date().toISOString()
                });
            } else {
                // 20% chance of warning message
                logger.warning(this.getRandomWarningMessage(), {
                    step: currentStep,
                    total: totalSteps,
                    timestamp: new Date().toISOString()
                });
            }

            // Update task progress using RPC call
            await this.addTaskStateWithLogs(
                task.id,
                'IN_PROGRESS',
                process.pid?.toString() || 'unknown',
                null,
                {
                    progress: progress,
                    progress_details: {
                        step: currentStep,
                        total: totalSteps
                    }
                },
                logger.getLogs()
            );

            // Also update the task result for UI display
            await updateTaskResult(
                task.id,
                'IN_PROGRESS',
                progress,
                {
                    success_count: 0,
                    failed_count: 0,
                    progress: {
                        step: currentStep,
                        total: totalSteps
                    }
                },
                { logs: [] } // Empty logs since we already sent them via RPC
            );

            // If this is supposed to fail and we're more than halfway through, consider failing
            if (!willSucceed && currentStep > totalSteps / 2 && Math.random() < 0.4) {
                return false; // Simulate failure
            }

            currentStep++;

            // Random delay between 1-3 seconds
            const delay = Math.floor(Math.random() * 2000) + 1000;
            await new Promise(resolve => setTimeout(resolve, delay));
        }

        return willSucceed;
    }

    /**
     * Generate a random transaction ID
     */
    private generateRandomTxId(): string {
        const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        let txId = '';

        // Generate a 64-character transaction ID
        for (let i = 0; i < 64; i++) {
            txId += chars.charAt(Math.floor(Math.random() * chars.length));
        }

        return txId;
    }

    /**
     * Get a random info message for a step
     */
    private getRandomInfoMessage(step: number, total: number): string {
        const messages = [
            `执行脚本步骤 ${step}/${total}`,
            `处理数据中, 进度 ${Math.floor((step / total) * 100)}%`,
            `正在执行操作: ${this.getRandomOperation()}`,
            `钱包 ${this.getRandomWallet()} 操作已完成`,
            `正在连接到节点 ${this.getRandomNode()}`,
            `通过RPC发送请求`,
            `获取区块链数据`,
            `处理交易响应`,
            `验证交易结果`,
            `正在计算最优路径`,
            `数据分析完成，继续执行`,
            `正在执行智能合约调用`,
            `交易已确认，进行下一步`,
            `更新执行上下文`,
            `解析链上数据`
        ];

        return messages[Math.floor(Math.random() * messages.length)];
    }

    /**
     * Get a random warning message
     */
    private getRandomWarningMessage(): string {
        const messages = [
            '网络延迟高于预期，继续尝试',
            'RPC节点响应缓慢，切换节点',
            '检测到轻微网络波动',
            '交易确认时间延长',
            '节点同步延迟，等待同步',
            '钱包余额不足，使用备用钱包',
            '检测到轻微滑点变化',
            '发现非关键性错误，已自动修复',
            '操作超时，重试中',
            '资源利用率高，性能可能受影响'
        ];

        return messages[Math.floor(Math.random() * messages.length)];
    }

    /**
     * Get a random error type
     */
    private getRandomErrorType(): string {
        const errorTypes = [
            'NetworkError',
            'TransactionError',
            'ValidationError',
            'TimeoutError',
            'AuthorizationError',
            'BlockchainError',
            'RpcNodeError',
            'InsufficientFundsError',
            'ContractExecutionError',
            'DataParsingError'
        ];

        return errorTypes[Math.floor(Math.random() * errorTypes.length)];
    }

    /**
     * Get a random error message based on error type
     */
    private getRandomErrorMessage(errorType: string): string {
        const errorMessages: Record<string, string[]> = {
            'NetworkError': [
                '无法连接到RPC节点',
                '网络连接中断',
                '连接超时',
                '请求被拒绝'
            ],
            'TransactionError': [
                '交易签名失败',
                '交易被拒绝',
                '交易执行异常',
                '交易确认失败'
            ],
            'ValidationError': [
                '参数验证失败',
                '无效的输入数据',
                '数据格式错误',
                '校验和不匹配'
            ],
            'TimeoutError': [
                '操作超时',
                '等待确认超时',
                '请求响应超时',
                'RPC调用超时'
            ],
            'AuthorizationError': [
                '权限不足',
                '未授权访问',
                '密钥验证失败',
                '认证失败'
            ],
            'BlockchainError': [
                '区块链状态异常',
                '共识失败',
                '区块验证错误',
                '链状态不一致'
            ],
            'RpcNodeError': [
                'RPC节点错误',
                '节点不可用',
                '节点响应异常',
                '节点拒绝请求'
            ],
            'InsufficientFundsError': [
                '余额不足',
                '手续费不足',
                '资金不足以完成交易',
                '钱包余额低于阈值'
            ],
            'ContractExecutionError': [
                '合约执行失败',
                '合约调用异常',
                '智能合约执行出错',
                '合约状态错误'
            ],
            'DataParsingError': [
                '数据解析失败',
                'JSON解析错误',
                '无效的数据结构',
                '响应格式错误'
            ]
        };

        const messages = errorMessages[errorType] || ['未知错误发生'];
        return messages[Math.floor(Math.random() * messages.length)];
    }

    /**
     * Generate a realistic error stack trace
     */
    private generateErrorStack(errorType: string, errorMessage: string): string {
        const baseStack = [
            `${errorType}: ${errorMessage}`,
            `    at ScriptExecutor.executeStep (script-executor.js:125:23)`,
            `    at processTicksAndRejections (node:internal/process/task_queues:96:5)`,
            `    at async ScriptExecutor.run (script-executor.js:67:12)`,
            `    at async ScriptExecutionHandler.simulateScriptExecution (script-execution.ts:73:31)`,
            `    at async ScriptExecutionHandler.execute (script-execution.ts:32:19)`,
            `    at async TaskRunner.processTask (task-runner.js:87:5)`,
            `    at async TaskRunner.start (task-runner.js:43:9)`,
            `    at async main (index.js:29:3)`
        ];

        // Add some randomness to the line numbers
        return baseStack.map(line => {
            if (line.includes('.js:') || line.includes('.ts:')) {
                return line.replace(/\d+:\d+/g, () => {
                    return `${Math.floor(Math.random() * 200) + 50}:${Math.floor(Math.random() * 40) + 5}`;
                });
            }
            return line;
        }).join('\n');
    }

    /**
     * Get a random wallet ID
     */
    private getRandomWallet(): string {
        const prefixes = ['TR', 'DEV', 'MAIN', 'TEST'];
        const prefix = prefixes[Math.floor(Math.random() * prefixes.length)];
        const number = Math.floor(Math.random() * 999) + 1;
        return `${prefix}-${number.toString().padStart(3, '0')}`;
    }

    /**
     * Get a random node URL
     */
    private getRandomNode(): string {
        const nodes = [
            'https://api.mainnet-beta.solana.com',
            'https://solana-api.projectserum.com',
            'https://solana-mainnet.rpc.jito.wtf',
            'https://rpc.ankr.com/solana',
            'https://solana.public-rpc.com'
        ];

        return nodes[Math.floor(Math.random() * nodes.length)];
    }

    /**
     * Get a random operation name
     */
    private getRandomOperation(): string {
        const operations = [
            '数据验证',
            '交易签名',
            '余额检查',
            'token兑换',
            '流动性添加',
            '池子分析',
            '链上监控',
            '地址生成',
            '价格预测',
            '执行交易'
        ];

        return operations[Math.floor(Math.random() * operations.length)];
    }
} 