#!/bin/bash

# 紧急数据库重置脚本
# ⚠️ 警告：这将删除所有数据！

echo "🚨 紧急数据库重置脚本"
echo "⚠️  警告：这将删除所有数据库数据！"
echo ""
read -p "确定要继续吗？输入 'YES' 继续，其他任何输入将取消: " confirm

if [ "$confirm" != "YES" ]; then
    echo "❌ 操作已取消"
    exit 1
fi

echo "🛑 停止所有 Docker 服务..."
docker compose down

echo "🗑️ 删除数据库数据目录..."
rm -rf volumes/db/data

echo "📊 检查磁盘空间释放..."
du -sh volumes/db 2>/dev/null || echo "数据目录已删除"

echo "🚀 重新启动数据库服务..."
docker compose up -d db

echo "⏳ 等待数据库初始化..."
sleep 30

echo "🔄 运行数据库迁移..."
bunx supabase db push --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --confirm

echo "✅ 数据库重置完成！"
echo ""
echo "📊 新的磁盘使用情况："
du -sh volumes/db/data

echo ""
echo "🎯 下一步操作："
echo "1. 启动完整服务: docker compose up -d"
echo "2. 设置自动清理: bash scripts/setup-auto-cleanup.sh"
echo "3. 检查应用是否正常: http://localhost:3000" 
