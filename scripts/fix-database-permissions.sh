#!/bin/bash

# Fix database permissions for task scheduler and runner services
# This script addresses RLS policy issues that prevent system services from accessing tables

echo "🔧 Fixing database permissions for task scheduler and runner services..."

# Define database connection
DB_URL="postgresql://postgres:0d80b89ad6d3df4caf55e3b730ede231@localhost:5433/postgres"

# Check if database is accessible
if ! docker exec supabase-db pg_isready -U postgres > /dev/null 2>&1; then
    echo "❌ Database is not accessible. Please ensure Supabase is running."
    echo "Run: docker compose up -d"
    exit 1
fi

echo "✅ Database is accessible"

# Create a service role for system operations
echo "🔑 Creating service role for system operations..."
docker exec supabase-db psql -U postgres -d postgres -c "
DO \$\$
BEGIN
    -- Create service role if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN
        CREATE ROLE service_role WITH LOGIN PASSWORD 'service_password';
    END IF;
    
    -- Grant necessary permissions
    GRANT USAGE ON SCHEMA public TO service_role;
    GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO service_role;
    GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO service_role;
    
    -- Grant permissions on specific tables
    GRANT ALL ON tasks TO service_role;
    GRANT ALL ON task_runners TO service_role;
    GRANT ALL ON task_states TO service_role;
    GRANT ALL ON task_logs TO service_role;
    
    -- Allow service role to bypass RLS
    ALTER TABLE tasks DISABLE ROW LEVEL SECURITY;
    ALTER TABLE task_runners DISABLE ROW LEVEL SECURITY;
    ALTER TABLE task_states DISABLE ROW LEVEL SECURITY;
    ALTER TABLE task_logs DISABLE ROW LEVEL SECURITY;
    
    RAISE NOTICE 'Service role created and permissions granted';
END
\$\$;
"

# Alternative: Create policies that allow system access
echo "🛡️ Creating system access policies..."
docker exec supabase-db psql -U postgres -d postgres -c "
-- Re-enable RLS but add system policies
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_runners ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_logs ENABLE ROW LEVEL SECURITY;

-- Create system access policy for tasks
DROP POLICY IF EXISTS \"system_access_tasks\" ON tasks;
CREATE POLICY \"system_access_tasks\" ON tasks
  FOR ALL 
  TO service_role
  USING (true);

-- Create system access policy for task_runners
DROP POLICY IF EXISTS \"system_access_task_runners\" ON task_runners;
CREATE POLICY \"system_access_task_runners\" ON task_runners
  FOR ALL 
  TO service_role
  USING (true);

-- Create system access policy for task_states
DROP POLICY IF EXISTS \"system_access_task_states\" ON task_states;
CREATE POLICY \"system_access_task_states\" ON task_states
  FOR ALL 
  TO service_role
  USING (true);

-- Create system access policy for task_logs
DROP POLICY IF EXISTS \"system_access_task_logs\" ON task_logs;
CREATE POLICY \"system_access_task_logs\" ON task_logs
  FOR ALL 
  TO service_role
  USING (true);
"

# Grant function execution permissions
echo "⚡ Granting function execution permissions..."
docker exec supabase-db psql -U postgres -d postgres -c "
-- Grant execute permissions on functions
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO service_role;

-- Specifically grant permissions on task-related functions
GRANT EXECUTE ON FUNCTION assign_tasks_to_runners(integer) TO service_role;
GRANT EXECUTE ON FUNCTION safe_update_task_status(bigint, task_status, task_status) TO service_role;
GRANT EXECUTE ON FUNCTION get_orphaned_processes(integer) TO service_role;
"

# Update environment variables for service role
echo "🔧 Creating environment configuration..."
cat > /root/market-maker/.env.service << 'EOF'
# Service role configuration for system operations
DATABASE_URL=postgresql://service_role:service_password@localhost:5433/postgres
SERVICE_ROLE_KEY=service_password
EOF

echo "✅ Database permissions fixed!"
echo ""
echo "📋 Next steps:"
echo "1. Update your task scheduler and runner to use the service role"
echo "2. Use DATABASE_URL from .env.service for system operations"
echo "3. Restart your services: ./stop.sh && ./start.sh"
echo ""
echo "🔍 To verify permissions:"
echo "docker exec supabase-db psql -U service_role -d postgres -c 'SELECT COUNT(*) FROM tasks;'"