#!/bin/bash

# Supabase数据库迁移脚本
# 用于将数据从本地迁移到新的Supabase服务器

# 新服务器配置
NEW_SUPABASE_URL="https://supabase.starstarlight.work"
NEW_DB_URL="postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@supabase.starstarlight.work:5432/postgres"

echo "开始数据库迁移过程..."

# 1. 测试新服务器连接
echo "步骤 1: 测试新服务器连接..."
if psql "$NEW_DB_URL" -c "SELECT version();" > /dev/null 2>&1; then
    echo "✓ 新服务器连接成功"
else
    echo "✗ 新服务器连接失败，请检查连接字符串"
    exit 1
fi

# 2. 恢复schema到新服务器
echo "步骤 2: 恢复数据库schema..."
if psql "$NEW_DB_URL" < /root/market-maker/backup/schema_backup.sql; then
    echo "✓ Schema恢复成功"
else
    echo "✗ Schema恢复失败"
    exit 1
fi

# 3. 恢复数据到新服务器
echo "步骤 3: 恢复数据..."
if psql "$NEW_DB_URL" < /root/market-maker/backup/database_backup.sql; then
    echo "✓ 数据恢复成功"
else
    echo "✗ 数据恢复失败"
    exit 1
fi

# 4. 验证数据迁移
echo "步骤 4: 验证数据迁移..."
echo "检查表结构..."
psql "$NEW_DB_URL" -c "\dt"

echo "检查数据行数..."
psql "$NEW_DB_URL" -c "
SELECT 
    schemaname,
    tablename,
    n_tup_ins as rows_count 
FROM pg_stat_user_tables 
ORDER BY n_tup_ins DESC;
"

echo ""
echo "迁移完成！"
echo "请更新你的.env.local文件中的配置："
echo "NEXT_PUBLIC_SUPABASE_URL=$NEW_SUPABASE_URL"
echo ""
echo "注意：你需要从新的Supabase项目设置中获取正确的ANON_KEY和SERVICE_ROLE_KEY"