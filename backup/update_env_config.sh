#!/bin/bash

# 环境配置更新脚本
# 用于更新.env.local文件以使用新的Supabase服务器

NEW_SUPABASE_URL="https://supabase.starstarlight.work"

echo "更新环境配置文件..."

# 备份原始.env.local文件
if [ -f "/root/market-maker/packages/app/.env.local" ]; then
    cp "/root/market-maker/packages/app/.env.local" "/root/market-maker/packages/app/.env.local.backup"
    echo "✓ 已备份原始.env.local文件"
fi

# 更新Supabase URL
sed -i "s|NEXT_PUBLIC_SUPABASE_URL=.*|NEXT_PUBLIC_SUPABASE_URL=$NEW_SUPABASE_URL|" /root/market-maker/packages/app/.env.local

echo "✓ 已更新NEXT_PUBLIC_SUPABASE_URL"
echo ""
echo "重要提醒："
echo "1. 你需要从新的Supabase项目仪表板获取新的API密钥"
echo "2. 更新以下配置项："
echo "   - NEXT_PUBLIC_SUPABASE_ANON_KEY"
echo "   - SUPABASE_SERVICE_ROLE_KEY"
echo ""
echo "这些密钥可以在Supabase项目设置 > API 页面找到"