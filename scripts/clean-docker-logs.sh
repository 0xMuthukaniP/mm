#!/bin/bash

# Clean Docker logs script
echo "🧹 Cleaning up Docker container logs..."

# Find and truncate all container logs larger than 100MB
find /var/lib/docker/containers -name "*.log" -size +100M -exec sh -c 'echo "Truncating: {}"; truncate -s 0 {}' \;

# Show current disk usage
echo "📊 Current disk usage:"
df -h /

# Clean up dangling Docker images and volumes
echo "🗑️ Cleaning up unused Docker resources..."
docker system prune -f --volumes

echo "✅ Docker log cleanup completed!"