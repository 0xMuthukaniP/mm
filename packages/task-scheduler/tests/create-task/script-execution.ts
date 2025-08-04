#!/usr/bin/env bun
import dotenv from "dotenv";
import path from "path";
import { getUserId, supabase } from "../common";

// Load environment variables from the root .env file
dotenv.config({ path: path.resolve(process.cwd(), "../../.env") });

/**
 * Create a mock task with associated states and logs
 * This uses create_task_unsafe RPC function instead of direct insertion
 */
async function createMockTask() {
    try {
        // Get the user ID
        const userId = await getUserId();

        // Create initial logs for the task
        const initialLogs = [
            {
                level: 'info',
                message: 'Mock task created for testing',
                context: {
                    source: 'create-script-execution-task.ts',
                    created_by: 'service-script'
                }
            }
        ];

        // Use create_task_unsafe RPC to create the task
        const { data: taskId, error: rpcError } = await supabase.rpc('create_task_unsafe', {
            p_user_id: userId,
            p_type: 'script-execution',
            p_priority: 5,
            p_metadata: {
                description: 'Mock task for testing',
                script_name: 'test-script',
                parameters: {
                    param1: 'value1',
                    param2: 'value2'
                }
            },
            p_max_retries: 3,
            p_dependencies: [],
            p_initial_logs: initialLogs
        });

        if (rpcError) {
            console.error('Error creating task:', rpcError);
            throw rpcError;
        }

        console.log('Task created successfully! Task ID:', taskId);
        return taskId;
    } catch (error) {
        console.error('Unexpected error in createMockTask:', error);
        throw error;
    }
}

// Execute the function
(async () => {
    try {
        const taskId = await createMockTask();
        process.exit(0);
    } catch (error) {
        console.error('Script failed:', error);
        process.exit(1);
    }
})();
