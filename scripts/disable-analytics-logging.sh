#!/bin/bash

# 禁用/限制分析日志脚本
# 防止 _analytics.log_events_* 表再次变得巨大

echo "🔧 分析日志配置脚本"
echo "选择处理方式："
echo "1. 完全禁用分析日志收集（推荐）"
echo "2. 设置分析日志自动清理"
echo "3. 限制分析日志表大小"
echo ""

read -p "请选择 (1/2/3): " choice

case $choice in
    1)
        echo "🚫 禁用分析日志收集..."
        
        # 方法1: 修改 Docker Compose 环境变量
        echo "📝 更新 Docker Compose 配置..."
        
        # 检查当前分析服务状态
        echo "📊 当前分析服务状态："
        docker compose ps analytics
        
        echo ""
        echo "⚠️ 要完全禁用分析日志，需要："
        echo "1. 停止 analytics 服务"
        echo "2. 修改 docker-compose.yml 禁用分析后端"
        echo ""
        
        read -p "是否要停止分析服务？(y/N): " stop_analytics
        
        if [[ $stop_analytics =~ ^[Yy]$ ]]; then
            echo "🛑 停止分析服务..."
            docker compose stop analytics
            echo "✅ 分析服务已停止"
            
            echo ""
            echo "📝 手动步骤："
            echo "1. 编辑 docker-compose.yml"
            echo "2. 在 studio 服务中设置: NEXT_PUBLIC_ENABLE_LOGS: false"
            echo "3. 注释掉 analytics 服务的整个配置块"
            echo "4. 重启服务: docker compose up -d"
        fi
        ;;
        
    2)
        echo "🔄 设置分析日志自动清理..."
        
        # 创建清理函数
        docker exec supabase-db psql -U postgres -d postgres -c "
        -- 创建分析日志清理函数
        CREATE OR REPLACE FUNCTION cleanup_analytics_logs()
        RETURNS void AS \$\$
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
                -- 删除3天前的记录
                EXECUTE 'DELETE FROM _analytics.' || quote_ident(table_name) || 
                       ' WHERE timestamp < NOW() - INTERVAL ''3 days''';
                GET DIAGNOSTICS deleted_count = ROW_COUNT;
                total_deleted := total_deleted + deleted_count;
                
                RAISE NOTICE '表 % 删除了 % 条记录', table_name, deleted_count;
            END LOOP;
            
            RAISE NOTICE '总共删除了 % 条分析日志记录', total_deleted;
            
            -- 执行 VACUUM
            PERFORM pg_stat_reset();
        END
        \$\$;
        "
        
        echo "✅ 已创建自动清理函数"
        echo "💡 可以通过以下命令手动执行清理："
        echo "docker exec supabase-db psql -U postgres -d postgres -c \"SELECT cleanup_analytics_logs();\""
        ;;
        
    3)
        echo "📏 设置分析日志表大小限制..."
        
        # 创建表大小监控和清理
        docker exec supabase-db psql -U postgres -d postgres -c "
        -- 创建表大小限制函数
        CREATE OR REPLACE FUNCTION limit_analytics_table_size()
        RETURNS void AS \$\$
        DECLARE
            table_name TEXT;
            table_size_bytes BIGINT;
            max_size_bytes BIGINT := 1073741824; -- 1GB 限制
            deleted_count BIGINT;
        BEGIN
            FOR table_name IN 
                SELECT tablename 
                FROM pg_tables 
                WHERE schemaname = '_analytics' 
                AND tablename LIKE 'log_events_%'
            LOOP
                -- 检查表大小
                SELECT pg_total_relation_size('_analytics.' || table_name) INTO table_size_bytes;
                
                IF table_size_bytes > max_size_bytes THEN
                    RAISE NOTICE '表 % 大小超过限制 (% bytes)，开始清理...', table_name, table_size_bytes;
                    
                    -- 删除最旧的50%记录
                    EXECUTE 'DELETE FROM _analytics.' || quote_ident(table_name) || 
                           ' WHERE timestamp < (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY timestamp) FROM _analytics.' || quote_ident(table_name) || ')';
                    GET DIAGNOSTICS deleted_count = ROW_COUNT;
                    
                    RAISE NOTICE '表 % 删除了 % 条旧记录', table_name, deleted_count;
                    
                    -- 执行 VACUUM
                    EXECUTE 'VACUUM ANALYZE _analytics.' || quote_ident(table_name);
                END IF;
            END LOOP;
        END
        \$\$;
        "
        
        echo "✅ 已创建表大小限制函数（1GB限制）"
        echo "💡 可以通过以下命令手动执行："
        echo "docker exec supabase-db psql -U postgres -d postgres -c \"SELECT limit_analytics_table_size();\""
        ;;
        
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo ""
echo "✅ 分析日志配置完成！"
echo ""
echo "🎯 建议的后续操作："
echo "1. 先清理现有大表: bash scripts/clear-analytics-logs.sh"
echo "2. 设置定期清理: bash scripts/setup-auto-cleanup.sh"
echo "3. 监控磁盘使用: bash scripts/monitor-disk.sh" 
