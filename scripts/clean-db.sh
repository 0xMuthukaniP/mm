#!/bin/bash

# 数据库清理脚本
# 用于清理 Supabase 数据库中的大量数据和日志

echo "🚀 开始数据库深度清理..."

# 检查 Docker 是否运行
if ! docker compose ps >/dev/null 2>&1; then
    echo "启动 Docker Compose 服务..."
    docker compose up -d db
    sleep 30
fi

# 首先检查当前磁盘使用情况
echo "📊 清理前磁盘使用情况："
du -sh volumes/db/data

# 激进清理：删除7天前的所有任务日志（而不是30天）
echo "🧹 激进清理任务日志（保留最近7天）..."
docker exec supabase-db psql -U postgres -d postgres -c "
DELETE FROM task_logs 
WHERE timestamp < EXTRACT(EPOCH FROM (NOW() - INTERVAL '7 days')) * 1000;
"

# 清理任务状态历史 - 保留最近7天
echo "🧹 清理任务状态历史（保留最近7天）..."
docker exec supabase-db psql -U postgres -d postgres -c "
DELETE FROM task_states 
WHERE timestamp < EXTRACT(EPOCH FROM (NOW() - INTERVAL '7 days')) * 1000;
"

# 清理分析日志（新增）
echo "🧹 清理分析日志表..."
docker exec supabase-db psql -U postgres -d postgres -c "
DO \$\$
DECLARE
    table_name TEXT;
    deleted_count BIGINT;
    total_deleted BIGINT := 0;
BEGIN
    -- 遍历所有 log_events 表
    FOR table_name IN 
        SELECT tablename 
        FROM pg_tables 
        WHERE schemaname = '_analytics' 
        AND tablename LIKE 'log_events_%'
    LOOP
        -- 删除3天前的记录（激进模式）
        EXECUTE 'DELETE FROM _analytics.' || quote_ident(table_name) || 
               ' WHERE timestamp < NOW() - INTERVAL ''3 days''';
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
        total_deleted := total_deleted + deleted_count;
        
        RAISE NOTICE '表 % 删除了 % 条记录', table_name, deleted_count;
    END LOOP;
    
    RAISE NOTICE '总共删除了 % 条分析日志记录', total_deleted;
END
\$\$;
"

# 清理已完成的任务 - 保留最近3天的成功任务
echo "🧹 清理已完成任务（保留最近3天的成功任务）..."
docker exec supabase-db psql -U postgres -d postgres -c "
DELETE FROM tasks 
WHERE status IN ('SUCCESS', 'ERRORED') 
AND updated_time < EXTRACT(EPOCH FROM (NOW() - INTERVAL '3 days')) * 1000;
"

# 强制切换WAL并清理
echo "🧹 强制清理 WAL 日志..."
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT pg_switch_wal();
SELECT pg_switch_wal();
SELECT pg_switch_wal();
CHECKPOINT;
"

# 执行更激进的 VACUUM FULL 来回收更多空间
echo "🧹 执行 VACUUM FULL 回收磁盘空间（这可能需要几分钟）..."
docker exec supabase-db psql -U postgres -d postgres -c "
VACUUM FULL VERBOSE;
"

# 清理孤立的WAL文件
echo "🧹 清理过期的WAL文件..."
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT pg_walfile_name(pg_current_wal_lsn());
"

# 重建统计信息
echo "📊 重建数据库统计信息..."
docker exec supabase-db psql -U postgres -d postgres -c "
ANALYZE;
"

echo "✅ 数据库清理完成！"

# 显示清理后的磁盘使用情况
echo "📊 清理后磁盘使用情况："
du -sh volumes/db/data
du -sh volumes/db/data/pg_wal

echo ""
echo "🎯 建议的后续操作："
echo "1. 如果磁盘使用量仍然很高，考虑重置数据库"
echo "2. 设置自动清理任务: bash scripts/setup-auto-cleanup.sh"
echo "3. 监控磁盘使用: bash scripts/monitor-disk.sh" 
