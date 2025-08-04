#!/bin/bash

# Kong API 日志清理脚本
# 用于清理 Kong API Gateway 的日志文件，防止磁盘空间耗尽

echo "🧹 Kong API 日志清理脚本"
echo "========================"

# 1. 查找 Kong 容器 ID
KONG_CONTAINER=$(docker ps -q -f name=supabase-kong)
if [ -z "$KONG_CONTAINER" ]; then
    echo "❌ 错误：找不到 Kong 容器"
    exit 1
fi

echo "📦 找到 Kong 容器: $KONG_CONTAINER"

# 2. 获取 Kong 容器的日志文件路径
KONG_LOG_FILE="/var/lib/docker/containers/${KONG_CONTAINER}/${KONG_CONTAINER}-json.log"

# 3. 检查日志文件大小
if [ -f "$KONG_LOG_FILE" ]; then
    LOG_SIZE=$(du -sh "$KONG_LOG_FILE" 2>/dev/null | cut -f1)
    echo "📊 当前 Kong 日志大小: $LOG_SIZE"
    
    # 4. 清空日志文件
    echo "🗑️ 正在清空 Kong 日志文件..."
    truncate -s 0 "$KONG_LOG_FILE"
    echo "✅ Kong 日志已清空"
else
    echo "⚠️ 找不到 Kong 日志文件"
fi

# 5. 检查所有容器日志大小
echo ""
echo "📋 所有容器日志大小（前10个最大的）："
echo "======================================"
du -sh /var/lib/docker/containers/*/*.log 2>/dev/null | sort -rh | head -10

# 6. 清理所有超过 100MB 的容器日志
echo ""
echo "🔍 查找并清理超过 100MB 的日志文件..."
CLEANED_COUNT=0
while IFS= read -r log_file; do
    if [ -f "$log_file" ]; then
        SIZE=$(du -sh "$log_file" | cut -f1)
        echo "  清理: $log_file (大小: $SIZE)"
        truncate -s 0 "$log_file"
        ((CLEANED_COUNT++))
    fi
done < <(find /var/lib/docker/containers -name "*.log" -size +100M 2>/dev/null)

echo "✅ 共清理了 $CLEANED_COUNT 个大日志文件"

# 7. 显示磁盘使用情况
echo ""
echo "💾 当前磁盘使用情况："
df -h /

# 8. 提醒用户其他优化措施
echo ""
echo "💡 提示："
echo "  - Kong 访问日志已配置为输出到 /dev/null"
echo "  - Docker 日志轮转已配置（最大 100MB，保留 3 个文件）"
echo "  - 建议定期运行此脚本或将其加入 cron 定时任务"