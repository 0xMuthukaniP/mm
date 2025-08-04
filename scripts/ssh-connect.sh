#!/bin/bash

# Market Maker SSH连接脚本
# 使用方法:
#   ./scripts/ssh-connect.sh               # 直接连接到服务器
#   ./scripts/ssh-connect.sh tunnel        # 启动SSH隧道
#   ./scripts/ssh-connect.sh tunnel-bg     # 后台启动SSH隧道

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 服务器信息
SERVER_HOST="66.42.96.109"
SERVER_USER="root"
SSH_KEY="~/.ssh/market_maker_key"

echo -e "${BLUE}🚀 Market Maker SSH 连接工具${NC}"
echo -e "${BLUE}═══════════════════════════════════${NC}"

case "${1:-connect}" in
    "connect"|"")
        echo -e "${GREEN}📡 直接连接到远程服务器...${NC}"
        echo -e "${YELLOW}服务器: ${SERVER_USER}@${SERVER_HOST}${NC}"
        ssh -i ~/.ssh/market_maker_key root@66.42.96.109
        ;;
    
    "tunnel")
        echo -e "${GREEN}🔗 启动SSH隧道连接到远程Supabase服务...${NC}"
        echo -e "${YELLOW}远程服务器: ${SERVER_USER}@${SERVER_HOST}${NC}"
        echo -e "${BLUE}📋 转发的端口:${NC}"
        echo -e "   - API网关 (Kong): http://localhost:54321 -> remote:8000"
        echo -e "   - 数据库: localhost:54322 -> remote:5432"
        echo -e "   - Studio管理界面: http://localhost:54323 -> remote:3000"
        echo -e "   - 直接数据库连接: localhost:5433 -> remote:5433"
        echo -e "${YELLOW}💡 按 Ctrl+C 退出隧道${NC}"
        ssh -i ~/.ssh/market_maker_key -N \
            -L 54321:localhost:8000 \
            -L 54322:localhost:5432 \
            -L 54323:localhost:3000 \
            -L 5433:localhost:5433 \
            root@66.42.96.109
        ;;
    
    "tunnel-bg")
        echo -e "${GREEN}🔗 后台启动SSH隧道...${NC}"
        
        # 检查是否已有隧道在运行
        if pgrep -f "ssh.*66.42.96.109.*54321" > /dev/null; then
            echo -e "${YELLOW}⚠️  SSH隧道已在运行中${NC}"
            echo "运行中的隧道进程:"
            pgrep -f "ssh.*66.42.96.109.*54321" | xargs ps -p
            exit 1
        fi
        
        # 启动后台隧道
        ssh -i ~/.ssh/market_maker_key -fN \
            -L 54321:localhost:8000 \
            -L 54322:localhost:5432 \
            -L 54323:localhost:3000 \
            -L 5433:localhost:5433 \
            root@66.42.96.109
        
        # 获取进程ID
        TUNNEL_PID=$(pgrep -f "ssh.*66.42.96.109.*54321")
        
        echo -e "${GREEN}✅ SSH隧道已启动 (PID: ${TUNNEL_PID})${NC}"
        echo -e "${BLUE}📋 转发的端口:${NC}"
        echo -e "   - API网关 (Kong): http://localhost:54321 -> remote:8000"
        echo -e "   - 数据库: localhost:54322 -> remote:5432"
        echo -e "   - Studio管理界面: http://localhost:54323 -> remote:3000"
        echo -e "   - 直接数据库连接: localhost:5433 -> remote:5433"
        echo -e "${YELLOW}💡 停止隧道: kill ${TUNNEL_PID}${NC}"
        ;;
    
    "stop")
        echo -e "${YELLOW}🛑 停止SSH隧道...${NC}"
        if pgrep -f "ssh.*66.42.96.109.*54321" > /dev/null; then
            pkill -f "ssh.*66.42.96.109.*54321"
            echo -e "${GREEN}✅ SSH隧道已停止${NC}"
        else
            echo -e "${RED}❌ 没有找到运行中的SSH隧道${NC}"
        fi
        ;;
    
    "status")
        echo -e "${BLUE}📊 SSH隧道状态:${NC}"
        if pgrep -f "ssh.*66.42.96.109.*54321" > /dev/null; then
            echo -e "${GREEN}✅ SSH隧道正在运行${NC}"
            echo "运行中的隧道进程:"
            pgrep -f "ssh.*66.42.96.109.*54321" | xargs ps -p
        else
            echo -e "${RED}❌ SSH隧道未运行${NC}"
        fi
        ;;
    
    "check-ports")
        echo -e "${BLUE}🔍 检查远程服务器端口状态...${NC}"
        ssh -i ~/.ssh/market_maker_key root@66.42.96.109 '
            echo "Docker容器状态:"
            docker ps --format "table {{.Names}}\t{{.Ports}}" | grep -E "(kong|db|studio|pooler)" || echo "未找到相关容器"
            echo ""
            echo "端口监听状态:"
            netstat -tlnp | grep -E ":54321|:3000|:5432|:5433" || echo "未找到监听端口"
        '
        ;;
    
    "help"|"-h"|"--help")
        echo -e "${BLUE}用法:${NC}"
        echo -e "  $0 [选项]"
        echo ""
        echo -e "${BLUE}选项:${NC}"
        echo -e "  connect      直接连接到服务器 (默认)"
        echo -e "  tunnel       启动SSH隧道 (前台运行)"
        echo -e "  tunnel-bg    后台启动SSH隧道"
        echo -e "  stop         停止SSH隧道"
        echo -e "  status       查看SSH隧道状态"
        echo -e "  check-ports  检查远程服务器端口状态"
        echo -e "  help         显示此帮助信息"
        ;;
    
    *)
        echo -e "${RED}❌ 未知选项: $1${NC}"
        echo -e "${YELLOW}使用 '$0 help' 查看可用选项${NC}"
        exit 1
        ;;
esac 
