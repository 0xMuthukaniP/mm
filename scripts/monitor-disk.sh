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
