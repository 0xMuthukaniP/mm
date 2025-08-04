import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';
import path from 'path';

// Load environment variables
dotenv.config({ path: path.resolve(__dirname, '../../../../.env') });

// Verify required environment variables
const requiredEnvVars = ['SUPABASE_URL', 'SUPABASE_ANON_KEY'];
for (const envVar of requiredEnvVars) {
    if (!process.env[envVar]) {
        console.error(`❌ Missing required environment variable: ${envVar}`);
        process.exit(1);
    }
}

// Create Supabase client
const supabase = createClient(
    process.env.SUPABASE_URL!,
    process.env.SUPABASE_ANON_KEY!
);

/**
 * Test configuration for address boost buy task
 */
interface AddressBoostBuyTestConfig {
    target_token: string;
    address_count: number;
    sol_per_address: number;
    buy_amount_per_address: number;
    slippage: number;
    main_wallet_address: string;
    use_mnemonic?: boolean;
    add_delays?: boolean;
    min_delay?: number;
    max_delay?: number;
}

/**
 * Create an address-boost-buy task for testing
 */
async function createAddressBoostBuyTask(config: AddressBoostBuyTestConfig) {
    try {
        console.log('🚀 Creating address-boost-buy task...');
        console.log('Configuration:', JSON.stringify(config, null, 2));

        // Prepare task metadata
        const taskMetadata = {
            description: `Test address boost buy: Create ${config.address_count} addresses, buy ${config.buy_amount_per_address} SOL worth of ${config.target_token}, then cleanup`,
            rpc_endpoint: 'https://api.mainnet-beta.solana.com',
            target_token: config.target_token,
            operation_type: 'address_boost_buy'
        };

        // Prepare task request payload
        const requestPayload = {
            target_token: config.target_token,
            address_count: config.address_count,
            sol_per_address: config.sol_per_address,
            buy_amount_per_address: config.buy_amount_per_address,
            slippage: config.slippage,
            main_wallet_address: config.main_wallet_address,
            use_mnemonic: config.use_mnemonic || false,
            add_delays: config.add_delays || true,
            min_delay: config.min_delay || 1000,
            max_delay: config.max_delay || 3000,
            priority_fee_config: {
                auto_priority_fee: true,
                priority_fee_level: 'medium'
            }
        };

        // Insert the task
        const { data: task, error: taskError } = await supabase
            .from('tasks')
            .insert({
                type: 'address-boost-buy',
                status: 'SUBMITTED',
                priority: 5,
                user_id: 'test-user',
                target_token: config.target_token,
                title: `Address Boost Buy - ${config.address_count} addresses`,
                metadata: taskMetadata,
                created_time: Date.now(),
                updated_time: Date.now()
            })
            .select()
            .single();

        if (taskError) {
            console.error('❌ Error creating task:', taskError);
            return null;
        }

        console.log('✅ Task created successfully:');
        console.log(`   Task ID: ${task.id}`);
        console.log(`   Type: ${task.type}`);
        console.log(`   Status: ${task.status}`);
        console.log(`   Target Token: ${task.target_token}`);

        // Add initial task state with request payload
        const { error: stateError } = await supabase
            .from('task_states')
            .insert({
                task_id: task.id,
                status: 'SUBMITTED',
                timestamp: Date.now(),
                req: requestPayload
            });

        if (stateError) {
            console.error('❌ Error creating task state:', stateError);
            return null;
        }

        console.log('✅ Task state created with request payload');
        console.log('\n📋 Task Summary:');
        console.log(`   - Will create ${config.address_count} new addresses`);
        console.log(`   - Each address will be funded with ${config.sol_per_address} SOL`);
        console.log(`   - Each address will buy ${config.buy_amount_per_address} SOL worth of tokens`);
        console.log(`   - Using slippage tolerance of ${config.slippage * 100}%`);
        console.log(`   - Delays between operations: ${config.add_delays ? 'enabled' : 'disabled'}`);
        console.log(`   - All funds will be recovered to main wallet after buying`);

        return task;

    } catch (error) {
        console.error('❌ Unexpected error:', error);
        return null;
    }
}

/**
 * Run the test with predefined configurations
 */
async function runAddressBoostBuyTest() {
    console.log('🧪 Address Boost Buy Task Test');
    console.log('================================\n');

    // Test configuration - MODIFY THESE VALUES FOR YOUR TEST
    const testConfigs: AddressBoostBuyTestConfig[] = [
        {
            // Example configuration - update with real values
            target_token: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v', // USDC for testing
            address_count: 3, // Small number for testing
            sol_per_address: 0.01, // Minimal SOL for fees
            buy_amount_per_address: 0.005, // Small buy amount
            slippage: 0.05, // 5% slippage
            main_wallet_address: 'YOUR_WALLET_ADDRESS_HERE', // UPDATE THIS
            use_mnemonic: false,
            add_delays: true,
            min_delay: 1000,
            max_delay: 2000
        }
    ];

    // Validate configuration
    if (testConfigs[0].main_wallet_address === 'YOUR_WALLET_ADDRESS_HERE') {
        console.error('❌ Please update the main_wallet_address in the test configuration');
        console.log('   Edit the testConfigs array in this file with your actual wallet address');
        return;
    }

    for (let i = 0; i < testConfigs.length; i++) {
        const config = testConfigs[i];
        console.log(`\n🔧 Running test configuration ${i + 1}/${testConfigs.length}`);
        
        const task = await createAddressBoostBuyTask(config);
        
        if (task) {
            console.log('✅ Test completed successfully');
            console.log(`   Task ID ${task.id} is ready for execution by task runner`);
            console.log('   Monitor the task progress in the dashboard or database');
        } else {
            console.log('❌ Test failed');
        }

        // Add delay between tests if running multiple
        if (i < testConfigs.length - 1) {
            console.log('   Waiting 3 seconds before next test...');
            await new Promise(resolve => setTimeout(resolve, 3000));
        }
    }

    console.log('\n🎉 All tests completed!');
    console.log('\n📝 Next Steps:');
    console.log('   1. Ensure your main wallet has sufficient SOL balance');
    console.log('   2. Start the task runner to execute the task');
    console.log('   3. Monitor task execution in the dashboard');
    console.log('   4. Check that new token holders are created');
    console.log('   5. Verify that funds are recovered to main wallet');
}

/**
 * Estimate costs for the operation
 */
async function estimateCosts(config: AddressBoostBuyTestConfig) {
    console.log('\n💰 Cost Estimation:');
    console.log('===================');
    
    const fundingCost = config.address_count * config.sol_per_address;
    const buyingCost = config.address_count * config.buy_amount_per_address;
    const estimatedFees = config.address_count * 0.001; // Rough estimate for transaction fees
    const ataCreationCost = config.address_count * 0.00203928; // ATA creation cost
    
    console.log(`   Funding cost: ${fundingCost} SOL`);
    console.log(`   Buying cost: ${buyingCost} SOL`);
    console.log(`   Estimated fees: ~${estimatedFees} SOL`);
    console.log(`   ATA creation: ~${ataCreationCost} SOL`);
    console.log(`   Total estimate: ~${fundingCost + buyingCost + estimatedFees + ataCreationCost} SOL`);
    console.log('   Note: Most SOL will be recovered after cleanup');
}

// Show cost estimation and run test
if (require.main === module) {
    // Example cost estimation
    estimateCosts({
        target_token: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v',
        address_count: 3,
        sol_per_address: 0.01,
        buy_amount_per_address: 0.005,
        slippage: 0.05,
        main_wallet_address: 'YOUR_WALLET_ADDRESS_HERE'
    });

    runAddressBoostBuyTest().catch(console.error);
}

export { createAddressBoostBuyTask, runAddressBoostBuyTest };