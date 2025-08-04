import { startScheduler } from './services/scheduler';
import logger from './utils/logger';

// Configure console to handle colored output
process.stdout.isTTY = true;

// Flag to track if we are already shutting down
let isShuttingDown = false;

// Graceful shutdown function
async function gracefulShutdown(signal: string): Promise<void> {
  // Prevent multiple shutdown calls
  if (isShuttingDown) return;
  isShuttingDown = true;

  logger.info(`Received ${signal} signal, shutting down...`);

  try {
    // Any cleanup here if needed
    logger.info('Cleanup completed, exiting');
    process.exit(0);
  } catch (error) {
    logger.error('Error during shutdown', { error });
    process.exit(1);
  }
}

// Register process signal handlers for graceful shutdown
process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
  logger.error('Uncaught exception', { error });
  gracefulShutdown('UNCAUGHT_EXCEPTION');
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (reason) => {
  logger.error('Unhandled promise rejection', { reason });
  // Don't exit for unhandled rejections, just log them
});

// Log startup information
logger.info('Task Scheduler starting up');

// Start the scheduler (this will not return as it runs in an endless loop)
(async () => {
  try {
    logger.info('Task scheduler is running...');
    await startScheduler();
  } catch (error) {
    logger.error('Fatal error in scheduler', { error });
    process.exit(1);
  }
})(); 