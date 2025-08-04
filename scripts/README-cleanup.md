# 清理脚本说明文档

## Kong API 日志清理

### 问题描述
Kong API Gateway 会产生大量访问日志，特别是当 task-runner 频繁轮询时。在我们的案例中，Kong 日志文件增长到了 46GB，导致磁盘空间耗尽。

### 解决方案

#### 1. 紧急清理命令
```bash
# 查找 Kong 容器日志
docker ps | grep kong
# 输出示例: a060bab21a6d supabase-kong

# 清空日志文件
truncate -s 0 /var/lib/docker/containers/a060bab21a6d*/*.log
```

#### 2. 使用清理脚本
```bash
# 运行 Kong 日志清理脚本
bash scripts/clean-kong-logs.sh

# 运行通用 Docker 日志清理脚本
bash scripts/clean-docker-logs.sh
```

#### 3. 预防措施已实施

1. **Kong 日志配置** (docker-compose.yml):
   ```yaml
   KONG_LOG_LEVEL: warn
   KONG_PROXY_ACCESS_LOG: /dev/null
   KONG_ADMIN_ACCESS_LOG: /dev/null
   ```

2. **Docker 日志轮转** (/etc/docker/daemon.json):
   ```json
   {
     "log-driver": "json-file",
     "log-opts": {
       "max-size": "100m",
       "max-file": "3"
     }
   }
   ```

3. **自动清理任务** (crontab):
   ```bash
   # 每6小时清理一次 Docker 日志
   0 */6 * * * /root/market-maker/scripts/clean-docker-logs.sh
   ```

### 监控命令

```bash
# 查看磁盘使用情况
df -h /

# 查看最大的日志文件
du -sh /var/lib/docker/containers/*/*.log | sort -rh | head -10

# 监控特定容器日志增长
watch -n 60 "du -sh /var/lib/docker/containers/*kong*/*.log"
```

### 故障排除

如果数据库因磁盘满而损坏：
```bash
# 紧急重置数据库
echo "YES" | bash scripts/emergency-reset-db.sh
```

### 定期维护建议

1. 每周检查磁盘使用情况
2. 每月运行一次完整的 Docker 系统清理：
   ```bash
   docker system prune -a --volumes -f
   ```
3. 定期检查 cron 任务是否正常运行：
   ```bash
   tail -n 50 logs/docker-cleanup.log
   ```