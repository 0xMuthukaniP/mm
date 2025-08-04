-- 自动清理任务的数据库函数和触发器

-- 创建清理任务日志的函数
CREATE OR REPLACE FUNCTION cleanup_old_task_logs()
RETURNS void AS $$
BEGIN
    -- 删除30天前的任务日志
    DELETE FROM task_logs 
    WHERE created_at < NOW() - INTERVAL '30 days';
    
    -- 删除7天前的成功/失败任务
    DELETE FROM tasks 
    WHERE status IN ('SUCCESS', 'ERRORED') 
    AND updated_at < NOW() - INTERVAL '7 days';
    
    -- 记录清理操作
    RAISE NOTICE '清理完成：删除了过期的任务日志和任务记录';
END;
$$ LANGUAGE plpgsql;

-- 创建清理分析日志的函数（如果存在 _analytics 模式）
CREATE OR REPLACE FUNCTION cleanup_old_analytics_logs()
RETURNS void AS $$
BEGIN
    -- 检查是否存在 _analytics.log_entries 表
    IF EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = '_analytics' 
        AND table_name = 'log_entries'
    ) THEN
        -- 删除7天前的分析日志
        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';
        RAISE NOTICE '清理完成：删除了过期的分析日志';
    ELSE
        RAISE NOTICE '跳过：_analytics.log_entries 表不存在';
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 创建综合清理函数
CREATE OR REPLACE FUNCTION auto_cleanup()
RETURNS void AS $$
BEGIN
    PERFORM cleanup_old_task_logs();
    PERFORM cleanup_old_analytics_logs();
    
    -- 执行 VACUUM 和 ANALYZE
    VACUUM ANALYZE;
    
    RAISE NOTICE '自动清理任务完成';
END;
$$ LANGUAGE plpgsql;

-- 创建清理历史表，记录清理操作
CREATE TABLE IF NOT EXISTS cleanup_history (
    id SERIAL PRIMARY KEY,
    cleanup_type TEXT NOT NULL,
    records_deleted INTEGER,
    execution_time TIMESTAMP DEFAULT NOW(),
    notes TEXT
);

-- 创建改进的清理函数，带统计功能
CREATE OR REPLACE FUNCTION auto_cleanup_with_stats()
RETURNS void AS $$
DECLARE
    task_logs_deleted INTEGER;
    tasks_deleted INTEGER;
    analytics_deleted INTEGER := 0;
BEGIN
    -- 清理任务日志并记录删除数量
    DELETE FROM task_logs 
    WHERE created_at < NOW() - INTERVAL '30 days';
    GET DIAGNOSTICS task_logs_deleted = ROW_COUNT;
    
    -- 清理过期任务并记录删除数量
    DELETE FROM tasks 
    WHERE status IN ('SUCCESS', 'ERRORED') 
    AND updated_at < NOW() - INTERVAL '7 days';
    GET DIAGNOSTICS tasks_deleted = ROW_COUNT;
    
    -- 尝试清理分析日志
    IF EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = '_analytics' 
        AND table_name = 'log_entries'
    ) THEN
        EXECUTE 'DELETE FROM _analytics.log_entries WHERE timestamp < NOW() - INTERVAL ''7 days''';
        GET DIAGNOSTICS analytics_deleted = ROW_COUNT;
    END IF;
    
    -- 记录清理历史
    INSERT INTO cleanup_history (cleanup_type, records_deleted, notes) VALUES 
    ('task_logs', task_logs_deleted, '删除30天前的任务日志'),
    ('tasks', tasks_deleted, '删除7天前的成功/失败任务'),
    ('analytics', analytics_deleted, '删除7天前的分析日志');
    
    -- 执行 VACUUM 和 ANALYZE
    VACUUM ANALYZE;
    
    RAISE NOTICE '自动清理完成：task_logs删除%行，tasks删除%行，analytics删除%行', 
                 task_logs_deleted, tasks_deleted, analytics_deleted;
END;
$$ LANGUAGE plpgsql; 
