#!/bin/bash

# 删除分析日志表脚本
# 直接 DROP 所有 _analytics.log_events_* 表

echo "🗑️ 删除分析日志表脚本"
echo "⚠️  这将直接删除所有分析日志表！"
echo ""

# 检查当前分析表
echo "📊 当前分析表："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS total_size
FROM pg_tables 
WHERE schemaname = '_analytics' 
AND tablename LIKE 'log_events_%'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
"

echo ""
read -p "确定要删除所有分析日志表吗？输入 'YES' 继续: " confirm

if [ "$confirm" != "YES" ]; then
    echo "❌ 操作已取消"
    exit 1
fi

echo ""
echo "🗑️ 开始删除分析日志表..."

# 直接 DROP 所有 log_events 表
docker exec supabase-db psql -U postgres -d postgres -c "
DO \$\$
DECLARE
    table_name TEXT;
BEGIN
    -- 遍历所有 log_events 表并删除
    FOR table_name IN 
        SELECT tablename 
        FROM pg_tables 
        WHERE schemaname = '_analytics' 
        AND tablename LIKE 'log_events_%'
    LOOP
        -- 直接删除表
        EXECUTE 'DROP TABLE IF EXISTS _analytics.' || quote_ident(table_name) || ' CASCADE';
        RAISE NOTICE '已删除表: %', table_name;
    END LOOP;
    
    RAISE NOTICE '所有分析日志表已删除';
END
\$\$;
"

echo ""
echo "🛑 停止分析服务..."
docker compose stop analytics

echo ""
echo "📊 检查磁盘空间释放："
du -sh volumes/db/data

echo ""
echo "✅ 分析日志表删除完成！"
echo ""
echo "🎯 下一步："
echo "1. 分析服务已停止"
echo "2. docker-compose.yml 中已设置 NEXT_PUBLIC_ENABLE_LOGS: false"
echo "3. 重启服务: docker compose up -d" 
