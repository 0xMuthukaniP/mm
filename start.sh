#!/bin/bash

set -e

echo "Starting market maker services..."

echo "Step 1: Pushing database migrations..."
bunx supabase db push --db-url postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres --include-all

echo "Step 2: Installing dependencies..."
bun i

echo "Step 3: Building project..."
bun run build

echo "Step 4: Starting services..."
bun start

echo "Market maker services started successfully!"
echo "- Next.js dashboard: http://localhost:3000"
echo "- Task Scheduler: Running in background"
echo ""
echo "To stop all services, run: ./stop.sh"