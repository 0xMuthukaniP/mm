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
 * Test configuration for address boost distribution task
 */
interface AddressBoostDistributionTestConfig {
    target_token: string;
    address_count: number;
    tokens_per_address: number;
    sol_per_address?: number;
    source_wallet_address: string;
    use_random_amounts?: boolean;
    min_random_amount?: number;
    max_random_amount?: number;
    add_delays?: boolean;
    min_delay?: number;
    max_delay?: number;
    use_mnemonic?: boolean;
    enable_cleanup?: boolean;
    destroy_tokens_on_cleanup?: boolean;
}

/**
 * Create an address-boost-distribution task for testing
 */
async function createAddressBoostDistributionTask(config: AddressBoostDistributionTestConfig) {
    try {
        console.log('🚀 Creating address-boost-distribution task...');
        console.log('Configuration:', JSON.stringify(config, null, 2));

        // Prepare task metadata
        const taskMetadata = {
            description: `Test address boost distribution: Create ${config.address_count} addresses and distribute ${config.tokens_per_address} tokens to each`,
            rpc_endpoint: 'https://api.mainnet-beta.solana.com',
            target_token: config.target_token,
            operation_type: 'address_boost_distribution'
        };

        // Prepare task request payload
        const requestPayload = {
            target_token: config.target_token,
            address_count: config.address_count,
            tokens_per_address: config.tokens_per_address,
            sol_per_address: config.sol_per_address,
            source_wallet_address: config.source_wallet_address,
            use_random_amounts: config.use_random_amounts || false,
            min_random_amount: config.min_random_amount,
            max_random_amount: config.max_random_amount,
            add_delays: config.add_delays || true,
            min_delay: config.min_delay || 1000,
            max_delay: config.max_delay || 3000,
            use_mnemonic: config.use_mnemonic || false,
            enable_cleanup: config.enable_cleanup || false,
            destroy_tokens_on_cleanup: config.destroy_tokens_on_cleanup || false
        };

        // Insert the task
        const { data: task, error: taskError } = await supabase
            .from('tasks')
            .insert({
                type: 'address-boost-distribution',
                status: 'SUBMITTED',
                priority: 5,
                user_id: 'test-user',
                target_token: config.target_token,
                title: `Address Boost Distribution - ${config.address_count} addresses`,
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
        if (config.sol_per_address) {
            console.log(`   - Each address will receive ${config.sol_per_address} SOL for fees`);
        }
        if (config.use_random_amounts) {
            console.log(`   - Random token amounts: ${config.min_random_amount} - ${config.max_random_amount} tokens`);
        } else {
            console.log(`   - Each address will receive ${config.tokens_per_address} tokens`);
        }
        console.log(`   - Delays between operations: ${config.add_delays ? 'enabled' : 'disabled'}`);
        console.log(`   - Cleanup mode: ${config.enable_cleanup ? 'enabled' : 'disabled'}`);
        if (config.enable_cleanup) {
            console.log(`   - Token destruction: ${config.destroy_tokens_on_cleanup ? 'enabled' : 'disabled'}`);
        }

        return task;

    } catch (error) {
        console.error('❌ Unexpected error:', error);
        return null;
    }
}

/**
 * Run the test with predefined configurations
 */
async function runAddressBoostDistributionTest() {
    console.log('🧪 Address Boost Distribution Task Test');
    console.log('=======================================\n');

    // Test configuration - MODIFY THESE VALUES FOR YOUR TEST
    const testConfigs: AddressBoostDistributionTestConfig[] = [
        // Configuration 1: Basic distribution without cleanup
        {
            target_token: 'YOUR_TOKEN_MINT_HERE', // UPDATE THIS
            address_count: 5, // Small number for testing
            tokens_per_address: 100, // Tokens to distribute to each address
            sol_per_address: 0.005, // Minimal SOL for fees
            source_wallet_address: 'YOUR_WALLET_ADDRESS_HERE', // UPDATE THIS
            use_random_amounts: false,
            add_delays: true,
            min_delay: 1000,
            max_delay: 2000,
            enable_cleanup: false
        },
        
        // Configuration 2: Random amounts with cleanup
        {
            target_token: 'YOUR_TOKEN_MINT_HERE', // UPDATE THIS
            address_count: 3,
            tokens_per_address: 100, // Base amount (ignored when using random)
            sol_per_address: 0.005,
            source_wallet_address: 'YOUR_WALLET_ADDRESS_HERE', // UPDATE THIS
            use_random_amounts: true,
            min_random_amount: 50,
            max_random_amount: 200,
            add_delays: true,
            min_delay: 500,
            max_delay: 1500,
            enable_cleanup: true,
            destroy_tokens_on_cleanup: false // Transfer tokens back instead of destroying
        },
        
        // Configuration 3: Token destruction mode
        {
            target_token: 'YOUR_TOKEN_MINT_HERE', // UPDATE THIS
            address_count: 2,
            tokens_per_address: 50,
            sol_per_address: 0.005,
            source_wallet_address: 'YOUR_WALLET_ADDRESS_HERE', // UPDATE THIS
            use_random_amounts: false,
            add_delays: false,
            enable_cleanup: true,
            destroy_tokens_on_cleanup: true // Destroy tokens to increase scarcity
        }
    ];

    // Validate configuration
    if (testConfigs[0].source_wallet_address === 'YOUR_WALLET_ADDRESS_HERE' ||
        testConfigs[0].target_token === 'YOUR_TOKEN_MINT_HERE') {
        console.error('❌ Please update the configuration in the test file');
        console.log('   Edit the testConfigs array with your actual:');
        console.log('   - source_wallet_address: Your wallet containing the tokens');
        console.log('   - target_token: The token mint address you want to distribute');
        return;
    }

    // Run tests based on user selection or run all
    const testIndex = process.argv[2] ? parseInt(process.argv[2]) - 1 : -1;
    const configsToRun = testIndex >= 0 && testIndex < testConfigs.length 
        ? [testConfigs[testIndex]] 
        : testConfigs;

    for (let i = 0; i < configsToRun.length; i++) {
        const config = configsToRun[i];
        console.log(`\n🔧 Running test configuration ${i + 1}/${configsToRun.length}`);
        console.log(`   Type: ${config.use_random_amounts ? 'Random amounts' : 'Fixed amounts'}`);
        console.log(`   Cleanup: ${config.enable_cleanup ? 'enabled' : 'disabled'}`);
        
        const task = await createAddressBoostDistributionTask(config);
        
        if (task) {
            console.log('✅ Test completed successfully');
            console.log(`   Task ID ${task.id} is ready for execution by task runner`);
            console.log('   Monitor the task progress in the dashboard or database');
        } else {
            console.log('❌ Test failed');
        }

        // Add delay between tests if running multiple
        if (i < configsToRun.length - 1) {
            console.log('   Waiting 3 seconds before next test...');
            await new Promise(resolve => setTimeout(resolve, 3000));
        }
    }

    console.log('\n🎉 All tests completed!');
    console.log('\n📝 Next Steps:');
    console.log('   1. Ensure your source wallet has sufficient token balance');
    console.log('   2. Ensure your source wallet has sufficient SOL for fees');
    console.log('   3. Start the task runner to execute the task');
    console.log('   4. Monitor task execution in the dashboard');
    console.log('   5. Check that new token holders are created');
    if (configsToRun.some(c => c.enable_cleanup)) {
        console.log('   6. Verify cleanup operations (if enabled)');
    }
}

/**
 * Estimate costs for the operation
 */
async function estimateCosts(config: AddressBoostDistributionTestConfig) {
    console.log('\n💰 Cost Estimation:');
    console.log('===================');
    
    const solFundingCost = config.sol_per_address ? config.address_count * config.sol_per_address : 0;
    const estimatedFees = config.address_count * 0.001; // Rough estimate for transaction fees
    const ataCreationCost = config.address_count * 0.00203928; // ATA creation cost
    
    let tokenCost = 0;
    if (config.use_random_amounts && config.min_random_amount && config.max_random_amount) {
        const avgTokens = (config.min_random_amount + config.max_random_amount) / 2;
        tokenCost = config.address_count * avgTokens;
    } else {
        tokenCost = config.address_count * config.tokens_per_address;
    }
    
    console.log(`   SOL funding cost: ${solFundingCost} SOL`);
    console.log(`   Token distribution: ${tokenCost} tokens`);
    console.log(`   Estimated fees: ~${estimatedFees} SOL`);
    console.log(`   ATA creation: ~${ataCreationCost} SOL`);
    console.log(`   Total SOL needed: ~${solFundingCost + estimatedFees + ataCreationCost} SOL`);
    
    if (config.enable_cleanup) {
        console.log('   Note: Cleanup mode will recover SOL and tokens (or destroy tokens)');
    } else {
        console.log('   Note: Tokens will remain distributed (permanent holder increase)');
    }
}

/**
 * Show available test configurations
 */
function showTestConfigurations() {
    console.log('\n📋 Available Test Configurations:');
    console.log('==================================');
    console.log('1. Basic distribution (no cleanup) - Permanent holder increase');
    console.log('2. Random amounts with cleanup - Temporary holder increase');
    console.log('3. Token destruction mode - Permanent distribution with token burn');
    console.log('\nUsage:');
    console.log('  npm run test:address-boost-distribution     # Run all configurations');
    console.log('  npm run test:address-boost-distribution 1   # Run specific configuration');
}

// Show configurations, cost estimation, and run test
if (require.main === module) {
    showTestConfigurations();
    
    // Example cost estimation
    estimateCosts({
        target_token: 'YOUR_TOKEN_MINT_HERE',
        address_count: 5,
        tokens_per_address: 100,
        sol_per_address: 0.005,
        source_wallet_address: 'YOUR_WALLET_ADDRESS_HERE',
        use_random_amounts: false,
        enable_cleanup: false
    });

    runAddressBoostDistributionTest().catch(console.error);
}

export { createAddressBoostDistributionTask, runAddressBoostDistributionTest };