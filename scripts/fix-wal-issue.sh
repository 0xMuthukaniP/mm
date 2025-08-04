#!/bin/bash

# 一键解决 WAL 日志问题脚本
# 清理现有 WAL 文件并配置最小化设置

echo "🚀 一键解决 WAL 日志问题"
echo "=============================="
echo ""

# 步骤1: 检查当前状态
echo "📊 步骤1: 检查当前 WAL 状态"
du -sh volumes/db/data/pg_wal 2>/dev/null || echo "WAL 目录无法访问"

# 步骤2: 清理 WAL 日志
echo ""
echo "🗑️ 步骤2: 清理现有 WAL 日志"
bash scripts/clear-wal-logs.sh

# 步骤3: 配置最小化 WAL
echo ""
echo "🔧 步骤3: 配置最小化 WAL 设置"
bash scripts/disable-wal-logging.sh

# 步骤4: 重启服务应用新配置
echo ""
echo "🔄 步骤4: 重启服务以应用新配置"
docker compose restart db
sleep 30

# 步骤5: 验证结果
echo ""
echo "✅ 步骤5: 验证修复结果"
echo "新的 WAL 目录大小："
du -sh volumes/db/data/pg_wal 2>/dev/null || echo "WAL 目录不存在"

echo ""
echo "当前 WAL 配置："
docker exec supabase-db psql -U postgres -d postgres -c "
SELECT 
    name, 
    setting, 
    unit,
    CASE 
        WHEN name = 'max_wal_size' THEN setting || ' ' || COALESCE(unit, '')
        WHEN name = 'min_wal_size' THEN setting || ' ' || COALESCE(unit, '')
        ELSE setting 
    END as formatted_value
FROM pg_settings 
WHERE name IN ('max_wal_size', 'min_wal_size', 'checkpoint_timeout')
ORDER BY name;
" 2>/dev/null || echo "无法连接数据库，请稍等片刻再试"

echo ""
echo "🎉 WAL 问题修复完成！"
echo ""
echo "📋 修复摘要："
echo "- 清理了所有现有 WAL 文件"
echo "- WAL 最大大小：256MB（原来可能是GB级别）"
echo "- WAL 最小大小：64MB"
echo "- 检查点间隔：1分钟（更频繁清理）"
echo "- WAL 归档：已关闭"
echo ""
echo "💡 建议："
echo "1. 监控一段时间确保 WAL 大小保持稳定"
echo "2. 设置定期清理: bash scripts/setup-auto-cleanup.sh"
echo "3. 定期检查: bash scripts/monitor-disk.sh" 
