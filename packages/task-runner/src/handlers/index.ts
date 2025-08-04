import { TaskHandler, TaskType } from '../types'
import logger from '../utils/logger'
import SinglePumpSwapHandler from './single-pump-swap'
import { ScriptExecutionHandler } from './script-execution'
import { TokenReleaseHandler } from './token-release'
import { TokenSnipeHandler } from './token-snipe'
import BatchTransferHandler from './batch-transfer'
import PumpAmmSwapHandler from './pump-amm-swap'
import SolTransferHandler from './sol-transfer'
import TokenTransferHandler from './token-transfer'
import { AddressBoostBuyHandler } from './address-boost-buy'
import { AddressBoostDistributionHandler } from './address-boost-distribution'
import { AutoMarketMakerHandler } from './auto-market-maker'
import { AntiMevVolumeBoostHandler } from './anti-mev-volume-boost'

// Default handler that logs unimplemented task types
class DefaultTaskHandler implements TaskHandler {
  async execute(task: any): Promise<void> {
    logger.warning(`No handler implemented for task type: ${task.type}`, { taskId: task.id })
    throw new Error(`Unimplemented task type: ${task.type}`)
  }
}

// Task type to handler mapping
const handlers: Record<string, TaskHandler> = {
  'token-release': new TokenReleaseHandler(),
  'token-snipe': new TokenSnipeHandler(),
  'script-execution': new ScriptExecutionHandler(),
  'single-pump-swap': new SinglePumpSwapHandler(),
  'batch-transfer': new BatchTransferHandler(),
  'pump-amm-swap': new PumpAmmSwapHandler(),
  'sol-transfer': new SolTransferHandler(),
  'token-transfer': new TokenTransferHandler(),
  'address-boost-buy': new AddressBoostBuyHandler(),
  'address-boost-distribution': new AddressBoostDistributionHandler(),
  'auto-market-maker': new AutoMarketMakerHandler(),
  'anti-mev-volume-boost': new AntiMevVolumeBoostHandler(),

  // Add placeholder handlers for other task types
  'batch-buy': new DefaultTaskHandler(),
  'batch-sell': new DefaultTaskHandler(),
  'auto-maker': new DefaultTaskHandler(),
  'random-trading': new DefaultTaskHandler(),
  'address-gen': new DefaultTaskHandler(),
  'auto-transfer': new DefaultTaskHandler()
}

/**
 * Get a task handler for a specific task type
 */
export function getTaskHandler(taskType: TaskType): TaskHandler {
  return handlers[taskType] || new DefaultTaskHandler()
}

export default {
  getTaskHandler
}
