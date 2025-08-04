#!/bin/bash

# 关闭/最小化 WAL 日志收集脚本
# ⚠️ 注意：完全关闭WAL可能影响数据库可靠性

echo "🔧 WAL 日志配置调整脚本"
echo ""

# 检查 Docker 是否运行
if ! docker compose ps db >/dev/null 2>&1; then
    echo "🚀 启动数据库服务..."
    docker compose up -d db
    sleep 30
fi

echo "📊 当前 WAL 配置："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT name, setting, unit, context 
FROM pg_settings 
WHERE name IN (
    'wal_level',
    'max_wal_size',
    'min_wal_size',
    'wal_buffers',
    'checkpoint_timeout',
    'archive_mode',
    'archive_command'
)
ORDER BY name;
"

echo ""
echo "🔧 应用最小化 WAL 配置..."

# 设置最小化的 WAL 配置
docker exec supabase-db psql -U postgres -d postgres -c "
-- 设置最小的 WAL 级别（replica 是 Supabase 需要的最低级别）
ALTER SYSTEM SET wal_level = 'replica';

-- 显著减少 WAL 文件大小
ALTER SYSTEM SET max_wal_size = '256MB';
ALTER SYSTEM SET min_wal_size = '64MB';

-- 减少 WAL 缓冲区
ALTER SYSTEM SET wal_buffers = '16MB';

-- 更频繁的检查点，减少 WAL 积累
ALTER SYSTEM SET checkpoint_timeout = '1min';
ALTER SYSTEM SET checkpoint_completion_target = 0.8;

-- 关闭 WAL 归档（如果不需要时间点恢复）
ALTER SYSTEM SET archive_mode = 'off';
ALTER SYSTEM SET archive_command = '';

-- 设置更激进的 WAL 清理
ALTER SYSTEM SET checkpoint_warning = '30s';

-- 重新加载配置
SELECT pg_reload_conf();
"

echo ""
echo "⚠️ 重要说明："
echo "1. wal_level 不能设置为 'minimal'，因为 Supabase 需要复制功能"
echo "2. 需要重启数据库才能完全生效"
echo ""

read -p "是否要重启数据库使配置完全生效？(y/N): " restart_db

if [[ $restart_db =~ ^[Yy]$ ]]; then
    echo "🔄 重启数据库服务..."
    docker compose restart db
    sleep 30
    echo "✅ 数据库已重启"
else
    echo "ℹ️ 跳过重启，配置将在下次重启时完全生效"
fi

echo ""
echo "📊 更新后的 WAL 配置："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT name, setting, unit, context 
FROM pg_settings 
WHERE name IN (
    'wal_level',
    'max_wal_size',
    'min_wal_size',
    'wal_buffers',
    'checkpoint_timeout',
    'archive_mode'
)
ORDER BY name;
"

echo ""
echo "✅ WAL 日志配置已优化！"
echo ""
echo "🎯 配置效果："
echo "- WAL 文件最大大小：256MB（原来可能是1GB+）"
echo "- WAL 文件最小大小：64MB"
echo "- 检查点间隔：1分钟（更频繁清理）"
echo "- WAL 归档：已关闭" 
