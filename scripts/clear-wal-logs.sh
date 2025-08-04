#!/bin/bash

# WAL 日志清理脚本
# 专门用于清理 PostgreSQL WAL 日志文件

echo "🗑️ WAL 日志清理脚本"
echo ""

# 检查当前 WAL 目录大小
echo "📊 清理前 WAL 日志大小："
du -sh volumes/db/data/pg_wal 2>/dev/null || echo "WAL 目录不存在或无法访问"

# 检查 Docker 是否运行
if ! docker compose ps db >/dev/null 2>&1; then
    echo "🚀 启动数据库服务..."
    docker compose up -d db
    sleep 30
fi

echo "🔄 执行 WAL 日志清理..."

# 方法1: 通过 PostgreSQL 命令清理
echo "📝 步骤1: 强制 WAL 切换和检查点"
docker exec supabase-db psql -U postgres -d postgres -c "
-- 强制切换当前 WAL 文件
SELECT pg_switch_wal();
SELECT pg_switch_wal();
SELECT pg_switch_wal();

-- 立即执行检查点，强制写入磁盘
CHECKPOINT;

-- 显示当前 WAL 位置
SELECT pg_current_wal_lsn();
"

# 方法2: 如果数据库运行中，先停止后手动清理
echo "📝 步骤2: 停止数据库并手动清理 WAL 文件"
read -p "是否要停止数据库并手动清理所有 WAL 文件？这会暂时中断服务 (y/N): " cleanup_manual

if [[ $cleanup_manual =~ ^[Yy]$ ]]; then
    echo "🛑 停止数据库服务..."
    docker compose stop db
    
    echo "🗑️ 手动删除 WAL 文件..."
    # 备份当前 WAL 目录内容（以防需要恢复）
    if [ -d "volumes/db/data/pg_wal" ]; then
        echo "💾 备份 WAL 目录列表..."
        ls -la volumes/db/data/pg_wal > wal-backup-list-$(date +%Y%m%d-%H%M%S).txt
        
        # 删除所有 WAL 文件（保留 archive_status 目录）
        find volumes/db/data/pg_wal -type f -name "0*" -delete
        echo "✅ WAL 文件已删除"
    fi
    
    echo "🚀 重新启动数据库..."
    docker compose up -d db
    sleep 20
    
    echo "✅ 数据库已重启"
else
    echo "ℹ️ 跳过手动清理，仅执行 PostgreSQL 内部清理"
fi

# 最终检查
echo ""
echo "📊 清理后 WAL 日志大小："
du -sh volumes/db/data/pg_wal 2>/dev/null || echo "WAL 目录不存在"

echo ""
echo "✅ WAL 日志清理完成！" 
