import { AnchorProvider, Wallet } from '@coral-xyz/anchor'
import { Connection, Keypair } from '@solana/web3.js'
import { PumpFunSDK } from '../solana/methods/pump_fun'
import { CreateTokenMetadata } from '../solana/types/pump_fun'

/**
 * Example showing how to use PumpFunSDK with a proxy server
 */
async function main() {
    // Set up connection and keypair
    const connection = new Connection('https://api.mainnet-beta.solana.com')
    const keypair = Keypair.generate() // In a real app, you'd use your wallet

    // Create an Anchor compatible wallet
    const wallet = {
        publicKey: keypair.publicKey,
        signTransaction: async (tx: any) => {
            tx.partialSign(keypair);
            return tx;
        },
        signAllTransactions: async (txs: any[]) => {
            return txs.map((tx) => {
                tx.partialSign(keypair);
                return tx;
            });
        },
    };

    // Create the provider
    const provider = new AnchorProvider(connection, wallet as unknown as Wallet, {})

    // Initialize PumpFun SDK
    const pumpFunSDK = new PumpFunSDK(provider)

    // Example metadata
    const metadata: CreateTokenMetadata = {
        name: 'Test Token',
        symbol: 'TEST',
        description: 'A test token created with proxy support',
        amount: 1000, // Required field
        icon_base64: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==' // 1x1 pixel
    }

    try {
        // Example 1: Without proxy
        console.log('Creating token metadata without proxy...')
        const result1 = await pumpFunSDK.createTokenMetadata(metadata)
        console.log('Success:', result1.metadataUri)

        // Example 2: With proxy
        console.log('Creating token metadata with proxy...')
        const proxyUrl = 'http://your-proxy-server:8080' // Replace with your actual proxy
        const result2 = await pumpFunSDK.createTokenMetadata(metadata, proxyUrl)
        console.log('Success with proxy:', result2.metadataUri)

        // Example 3: With createAndBuy method using proxy
        console.log('Creating and buying token with proxy...')
        const mint = Keypair.generate()
        const latestBlockhash = await pumpFunSDK.getLatestBlockHash()
        const result3 = await pumpFunSDK.createAndBuy(
            keypair,
            mint,
            metadata,
            1000000n, // buyAmountSol: 0.001 SOL
            500n, // slippageBasisPoints: 5%
            latestBlockhash,
            undefined, // priorityFeeConfig
            'confirmed', // commitment
            'confirmed', // finality
            proxyUrl // proxy URL
        )
        console.log('Transaction signature:', result3.signature)
    } catch (error) {
        console.error('Error:', error)
    }
}

// Run the example
main().catch(console.error) 