#!/bin/bash

echo "Stopping market maker services..."

# Function to kill processes by name
kill_process() {
    local process_name=$1
    local pids=$(pgrep -f "$process_name" 2>/dev/null || true)
    
    if [ -n "$pids" ]; then
        echo "Stopping $process_name processes (PIDs: $pids)..."
        kill $pids 2>/dev/null || true
        sleep 2
        
        # Force kill if still running
        local remaining_pids=$(pgrep -f "$process_name" 2>/dev/null || true)
        if [ -n "$remaining_pids" ]; then
            echo "Force stopping $process_name processes (PIDs: $remaining_pids)..."
            kill -9 $remaining_pids 2>/dev/null || true
        fi
    else
        echo "No $process_name processes found."
    fi
}

# Stop specific market maker services
echo "Step 1: Stopping Task Scheduler..."
kill_process "packages/task-scheduler"
kill_process "bun --hot src/index.ts"

echo "Step 2: Stopping Task Runner processes..."
kill_process "packages/task-runner"

echo "Step 3: Stopping Next.js App..."
kill_process "packages/app"
kill_process "next"

echo "Step 4: Stopping any remaining bun processes related to market maker..."
kill_process "bun.*packages"
kill_process "bun run dev"

echo "Step 5: Stopping TypeScript compiler processes..."
kill_process "tsc --watch"

echo "Step 6: Stopping the start script if running..."
kill_process "packages/scripts/start.ts"

echo "Step 7: Cleaning up any remaining market-maker processes..."
# Kill any processes with market-maker in the command line
pids=$(ps aux | grep "market-maker" | grep -v grep | awk '{print $2}' || true)
if [ -n "$pids" ]; then
    echo "Stopping remaining market-maker processes (PIDs: $pids)..."
    kill $pids 2>/dev/null || true
    sleep 2
    # Force kill if still running
    remaining_pids=$(ps aux | grep "market-maker" | grep -v grep | awk '{print $2}' || true)
    if [ -n "$remaining_pids" ]; then
        echo "Force stopping remaining processes (PIDs: $remaining_pids)..."
        kill -9 $remaining_pids 2>/dev/null || true
    fi
else
    echo "No remaining market-maker processes found."
fi

# Stop any processes using our specific ports
echo "Step 8: Stopping processes on market maker ports..."
for port in 3000; do
    pid=$(lsof -ti:$port 2>/dev/null || true)
    if [ -n "$pid" ]; then
        echo "Stopping process on port $port (PID: $pid)..."
        kill $pid 2>/dev/null || true
        sleep 1
        # Force kill if still running
        if kill -0 $pid 2>/dev/null; then
            echo "Force stopping process on port $port..."
            kill -9 $pid 2>/dev/null || true
        fi
    fi
done

echo ""
echo "Market maker services stopped successfully!"
echo ""
echo "Note: Supabase services (database, etc.) are still running."
echo "To stop Supabase services, run: bun supabase stop"
echo ""
echo "To start services again, run: ./start.sh"