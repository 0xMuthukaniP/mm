#!/bin/bash

# 设置自动清理定时任务

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "设置自动清理定时任务..."

# 创建 cron job，每天凌晨2点执行清理
CRON_JOB="0 2 * * * cd $PROJECT_DIR && bash scripts/clean-db.sh >> logs/cleanup.log 2>&1"

# 检查是否已经存在这个 cron job
if crontab -l 2>/dev/null | grep -q "clean-db.sh"; then
    echo "自动清理任务已经存在"
else
    # 添加 cron job
    (crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
    echo "已添加自动清理任务：每天凌晨2点执行"
fi

# 创建日志目录
mkdir -p "$PROJECT_DIR/logs"

# 创建磁盘监控脚本
cat > "$PROJECT_DIR/scripts/monitor-disk.sh" << 'EOF'
#!/bin/bash

# 磁盘使用监控脚本

VOLUMES_DIR="$(dirname "$(dirname "${BASH_SOURCE[0]}")")/volumes"
DB_SIZE=$(du -sh "$VOLUMES_DIR/db" | cut -f1)
TOTAL_SIZE=$(du -sh "$VOLUMES_DIR" | cut -f1)
DB_SIZE_GB=$(du -s "$VOLUMES_DIR/db" | awk '{print $1/1024/1024}')

echo "$(date): 数据库大小: $DB_SIZE, 总大小: $TOTAL_SIZE"

# 如果数据库超过 20GB，发出警告
if (( $(echo "$DB_SIZE_GB > 20" | bc -l) )); then
    echo "⚠️  警告：数据库大小超过 20GB ($DB_SIZE)，建议执行清理"
    echo "运行: bash scripts/clean-db.sh"
fi

# 如果数据库超过 50GB，强制执行清理
if (( $(echo "$DB_SIZE_GB > 50" | bc -l) )); then
    echo "🚨 严重警告：数据库大小超过 50GB ($DB_SIZE)，自动执行清理"
    cd "$(dirname "$(dirname "${BASH_SOURCE[0]}")")"
    bash scripts/clean-db.sh
fi
EOF

chmod +x "$PROJECT_DIR/scripts/monitor-disk.sh"

# 添加磁盘监控 cron job（每小时检查一次）
MONITOR_CRON="0 * * * * cd $PROJECT_DIR && bash scripts/monitor-disk.sh >> logs/disk-monitor.log 2>&1"

if crontab -l 2>/dev/null | grep -q "monitor-disk.sh"; then
    echo "磁盘监控任务已经存在"
else
    (crontab -l 2>/dev/null; echo "$MONITOR_CRON") | crontab -
    echo "已添加磁盘监控任务：每小时检查一次"
fi

echo "自动清理和监控设置完成！"
echo ""
echo "已设置的定时任务："
echo "- 每天凌晨2点：自动清理数据库"
echo "- 每小时：监控磁盘使用情况"
echo ""
echo "日志文件位置："
echo "- 清理日志：logs/cleanup.log"
echo "- 监控日志：logs/disk-monitor.log"
echo ""
echo "手动执行清理："
echo "bash scripts/clean-db.sh"
echo ""
echo "检查磁盘使用："
echo "bash scripts/monitor-disk.sh" 
