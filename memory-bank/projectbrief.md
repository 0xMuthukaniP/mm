# Market Maker Project Brief

## Overview

Market Maker is a blockchain automation platform that provides various market-making and trading functionalities on cryptocurrency networks. The system automates trading tasks, wallet management, and allows for scheduled and on-demand operations.

## Core Requirements

### Functional Requirements

1. **Task Management System**

   - Submit, track, and manage various blockchain operation tasks
   - Support for different task types (trading, transfers, market making)
   - Priority-based execution with dependency management

2. **Wallet Management**

   - Group wallets into logical collections
   - Secure storage of wallet credentials
   - Multi-wallet operations
   - Network-aware balance displays with real-time updates
   - Clear network context indicators throughout the interface

3. **Trading Operations**

   - Token release operations
   - Token sniping
   - Batch buying/selling
   - Auto market making
   - Random trading operations
   - Network-specific trading with clear network indicators
   - Real-time balance updates when switching networks

4. **Blockchain Utilities**
   - Address generation
   - SOL and token transfers
   - Custom script execution

### Technical Requirements

1. **Scalable Architecture**

   - Microservice design with clear separation of concerns
   - Task scheduler and runner system
   - Containerized deployment

2. **Security**

   - Row-level security for user data
   - Encrypted storage for sensitive information
   - Authentication and authorization

3. **Monitoring and Logging**

   - Detailed task logs with levels (debug, info, warning, error)
   - Task state tracking
   - Process monitoring with heartbeat system

4. **User Interface**
   - Dashboard for task monitoring
   - Network-aware wallet management interface with real-time balance updates
   - Task submission and configuration with network context
   - Clear network indicators throughout the interface

## Project Goals

1. Build a reliable and secure platform for cryptocurrency trading automation
2. Provide a user-friendly interface for managing complex blockchain operations
3. Support various trading strategies and market operations
4. Enable scalable execution of blockchain tasks
5. Deliver network-aware user experience with real-time data updates
6. Maintain clear context of network-specific information throughout the interface

## Constraints

1. Must work with Solana blockchain (primary focus)
2. Performance critical for time-sensitive operations
3. Security is paramount for handling private keys and transactions
4. Must handle network failures gracefully
