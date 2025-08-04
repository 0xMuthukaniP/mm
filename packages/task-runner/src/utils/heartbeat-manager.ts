import { updateHeartbeat } from '../db/supabase';
import logger from './logger';

export class HeartbeatManager {
  private processId: string | null = null;
  private interval: NodeJS.Timeout | null = null;
  private intervalMs: number;
  private isActive: boolean = false;
  private lastHeartbeatTime: number = 0;

  constructor(intervalMs: number = 5000) {
    this.intervalMs = intervalMs;
  }

  /**
   * 启动心跳管理器
   */
  async start(processId: string): Promise<void> {
    if (this.isActive) {
      logger.warning('Heartbeat manager is already active');
      return;
    }

    this.processId = processId;
    this.isActive = true;
    this.lastHeartbeatTime = Date.now();

    // 立即发送一次心跳
    await this.sendHeartbeat();

    // 设置定时心跳
    this.interval = setInterval(async () => {
      await this.sendHeartbeat();
    }, this.intervalMs);

    logger.info(`Heartbeat manager started for process ${processId}`, {
      processId,
      intervalMs: this.intervalMs
    });
  }

  /**
   * 停止心跳管理器
   */
  stop(): void {
    if (this.interval) {
      clearInterval(this.interval);
      this.interval = null;
    }
    this.isActive = false;
    logger.info(`Heartbeat manager stopped for process ${this.processId}`);
  }

  /**
   * 手动发送心跳（用于长时间操作期间）
   */
  async sendHeartbeat(): Promise<void> {
    if (!this.processId || !this.isActive) {
      return;
    }

    try {
      await updateHeartbeat(this.processId);
      this.lastHeartbeatTime = Date.now();
      
      logger.debug(`Heartbeat sent for process ${this.processId}`, {
        processId: this.processId,
        timestamp: this.lastHeartbeatTime
      });
    } catch (error) {
      logger.error('Failed to send heartbeat', error as Error, {
        processId: this.processId
      });
    }
  }

  /**
   * 获取距离上次心跳的时间（毫秒）
   */
  getTimeSinceLastHeartbeat(): number {
    return Date.now() - this.lastHeartbeatTime;
  }

  /**
   * 检查心跳是否健康
   */
  isHealthy(maxIntervalMs: number = this.intervalMs * 3): boolean {
    return this.getTimeSinceLastHeartbeat() <= maxIntervalMs;
  }

  /**
   * 在长时间操作前发送心跳
   */
  async beforeLongOperation(operationName: string): Promise<void> {
    logger.info(`Starting long operation: ${operationName}`, {
      processId: this.processId
    });
    await this.sendHeartbeat();
  }

  /**
   * 在长时间操作后发送心跳
   */
  async afterLongOperation(operationName: string): Promise<void> {
    logger.info(`Completed long operation: ${operationName}`, {
      processId: this.processId
    });
    await this.sendHeartbeat();
  }
}

// 全局心跳管理器实例
export const heartbeatManager = new HeartbeatManager(); 
