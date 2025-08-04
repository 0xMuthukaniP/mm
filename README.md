# @stardust-labs/app

## Local Development

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) installed and daemon is running
- [bun](https://github.com/oven-sh/bun) `curl -fsSL https://bun.sh/install | bash`

### Set up supabase

```bash
./setup-supabase.sh
docker compose up -d
```

### Start local dev server

```bash
bun i # install dependencies
bun dev # start Next.js & Task Runner
```

Next.js server is listening on `localhost:3000` and supabase is listening on `localhost:8000`

### Utils

```bash
$ npx @next/codemod@canary next-async-request-api . # convert async request api to async/await
```

### Migrations

```bash
bunx supabase migration new postgres
# push migrations to supabase
bunx supabase db push --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --confirm

bunx supabase db reset --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --confirm
```

### 磁盘管理

#### 问题：Supabase 磁盘空间快速增长

**真正的问题不是迁移文件**，而是：

- **任务日志表** (`task_logs`) 快速增长
- **任务状态历史** (`task_states`) 大量记录
- **WAL 日志文件** 占用大量空间（可能 3-4GB）
- **分析日志** (`_analytics.log_entries`) 持续积累

这些表在生产环境中会快速生成大量数据，导致磁盘空间被占满。

#### 解决方案：

1. **立即清理巨大的分析日志表**（🔥 紧急！）

```bash
# 直接删除占用39GB的分析日志表
bash scripts/drop-analytics-tables.sh
```

2. **一键解决 WAL 问题**（推荐！）

```bash
# 清理 WAL 日志 + 配置最小化设置
bash scripts/fix-wal-issue.sh
```

3. **立即深度清理**（推荐先试这个）

```bash
# 激进清理：保留3-7天数据，清理WAL日志
bash scripts/clean-db.sh
```

4. **单独管理 WAL 日志**

```bash
# 只清理 WAL 日志文件
bash scripts/clear-wal-logs.sh

# 配置最小化 WAL 设置
bash scripts/disable-wal-logging.sh
```

5. **设置自动清理**

```bash
# 设置定时清理任务（每天凌晨2点自动清理）
bash scripts/setup-auto-cleanup.sh
```

6. **监控磁盘使用情况**

```bash
# 检查当前磁盘使用
bash scripts/monitor-disk.sh

# 检查数据库目录大小
du -sh volumes/db
du -sh volumes/db/data/pg_wal  # 检查WAL日志大小
```

7. **紧急情况：完全重置数据库**（⚠️ 会删除所有数据）

```bash
# 当磁盘空间严重不足时使用
bash scripts/emergency-reset-db.sh
```

#### 清理策略：

**激进清理模式**（磁盘空间紧急时）：

- **任务日志**：保留最近 7 天
- **完成的任务**：保留最近 3 天
- **分析日志**：保留最近 3 天
- **WAL 日志**：强制切换并清理

**正常清理模式**：

- **任务日志**：保留最近 30 天
- **完成的任务**：保留最近 7 天
- **分析日志**：保留最近 7 天
- **WAL 日志**：限制最大 2GB

#### 磁盘监控：

- 系统会每小时检查磁盘使用情况
- 超过 20GB 时发出警告
- 超过 50GB 时自动执行清理

#### 预防措施：

1. **禁用分析日志收集**：`bash scripts/disable-analytics-logging.sh`
2. **减少日志级别**：已配置为 WARNING 级别
3. **启用自动清理**：PostgreSQL autovacuum
4. **限制 WAL 大小**：最大 2GB
5. **定期检查**：自动监控脚本

### Real-time Task Updates

The application uses Supabase Realtime for displaying real-time updates for tasks, task states, and task logs. This is configured via the database migration `20250511175400_enable_realtime_for_task_logs.sql` rather than the Supabase UI to ensure consistency across environments.

For detailed information, see [Real-time Configuration Documentation](./docs/realtime-configuration.md).

### Task Scheduler

```bash
bun scheduler create-task:script-execution
```

### Run tests

```bash
bun test
```
