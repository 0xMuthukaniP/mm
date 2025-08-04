#!/bin/bash

REMOTE_HOST="root@66.42.96.109"
# 转发多个端口以匹配env.remote中的配置
PORTS=(
    "54322:localhost:5432"   # PostgreSQL数据库 (远程5432 -> 本地54322)
)

case "$1" in
    start)
        echo "🚀 启动SSH隧道连接到远程Supabase服务..."
        echo "远程服务器: $REMOTE_HOST"
        
        # 检查是否已经有SSH隧道在运行
        if pgrep -f "ssh.*$REMOTE_HOST" > /dev/null; then
            echo "⚠️  SSH隧道已经在运行中"
            exit 1
        fi
        
        # 构建SSH命令参数
        SSH_ARGS="-i ~/.ssh/market_maker_key -N"
        for port in "${PORTS[@]}"; do
            SSH_ARGS="$SSH_ARGS -L $port"
        done
        
        # 启动SSH隧道
        ssh $SSH_ARGS $REMOTE_HOST &
        SSH_PID=$!
        
        echo "✅ SSH隧道已启动 (PID: $SSH_PID)"
        echo "📋 转发的端口:"
        echo "   - 数据库: localhost:5432"
        
        # 保存PID到文件
        echo $SSH_PID > /tmp/ssh-tunnel.pid
        ;;
        
    stop)
        echo "🛑 停止SSH隧道..."
        
        if [ -f /tmp/ssh-tunnel.pid ]; then
            PID=$(cat /tmp/ssh-tunnel.pid)
            if kill $PID 2>/dev/null; then
                echo "✅ SSH隧道已停止 (PID: $PID)"
                rm /tmp/ssh-tunnel.pid
            else
                echo "⚠️  进程 $PID 不存在，可能已经停止"
                rm /tmp/ssh-tunnel.pid
            fi
        fi
        
        # 清理所有相关的SSH进程
        pkill -f "ssh.*$REMOTE_HOST"
        echo "🧹 已清理所有SSH隧道进程"
        ;;
        
    status)
        echo "📊 检查SSH隧道状态..."
        
        if pgrep -f "ssh.*$REMOTE_HOST" > /dev/null; then
            echo "✅ SSH隧道正在运行"
            echo "📋 活动连接:"
            pgrep -f "ssh.*$REMOTE_HOST" | while read pid; do
                echo "   - PID: $pid"
            done
            
            echo "📋 端口转发状态:"
            for port in "${PORTS[@]}"; do
                local_port=$(echo $port | cut -d':' -f1)
                if lsof -i :$local_port > /dev/null 2>&1; then
                    echo "   ✅ 端口 $local_port 正在监听"
                else
                    echo "   ❌ 端口 $local_port 未监听"
                fi
            done
        else
            echo "❌ SSH隧道未运行"
        fi
        ;;
        
    test)
        echo "🧪 测试连接..."
        echo "测试数据库连接..."
        if pg_isready -h localhost -p 54322 > /dev/null 2>&1; then
            echo "✅ 数据库连接成功"
        else
            echo "❌ 数据库连接失败 (可能需要安装postgresql-client)"
        fi
        ;;
        
    *)
        echo "SSH隧道管理脚本"
        echo ""
        echo "用法: $0 {start|stop|status|test}"
        echo ""
        echo "命令:"
        echo "  start   - 启动SSH隧道"
        echo "  stop    - 停止SSH隧道"
        echo "  status  - 查看隧道状态"
        echo "  test    - 测试连接"
        echo ""
        echo "转发端口:"
        echo "  54322 - PostgreSQL数据库"
        exit 1
        ;;
esac 
