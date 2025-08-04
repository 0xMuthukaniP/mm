#!/bin/bash

# 清理分析日志表脚本
# 专门用于清理 _analytics.log_events_* 表

echo "🗑️ 分析日志表清理脚本"
echo "⚠️  这将清理所有分析日志数据！"
echo ""

# 检查当前分析表大小
echo "📊 当前分析表大小："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS total_size,
    pg_size_pretty(pg_relation_size(schemaname||'.'||tablename)) AS table_size
FROM pg_tables 
WHERE schemaname = '_analytics' 
AND tablename LIKE 'log_events_%'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
"

echo ""
read -p "确定要清理所有分析日志表吗？输入 'YES' 继续: " confirm

if [ "$confirm" != "YES" ]; then
    echo "❌ 操作已取消"
    exit 1
fi

echo ""
echo "🧹 开始清理分析日志表..."

# 获取所有 log_events 表名并清理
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
        -- 清空表
        EXECUTE 'TRUNCATE TABLE _analytics.' || quote_ident(table_name);
        RAISE NOTICE '已清空表: %', table_name;
    END LOOP;
    
    RAISE NOTICE '所有分析日志表已清空';
END
\$\$;
"

echo ""
echo "🧹 执行 VACUUM 回收空间..."
docker exec supabase-db psql -U postgres -d postgres -c "
VACUUM FULL _analytics.log_events_68f57cc0_4733_4b93_9658_c0fffc413209;
VACUUM FULL VERBOSE;
"

echo ""
echo "📊 清理后的表大小："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS total_size,
    pg_size_pretty(pg_relation_size(schemaname||'.'||tablename)) AS table_size
FROM pg_tables 
WHERE schemaname = '_analytics' 
AND tablename LIKE 'log_events_%'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
"

echo ""
echo "✅ 分析日志表清理完成！"
echo ""
echo "📊 检查磁盘空间释放："
du -sh volumes/db/data 
