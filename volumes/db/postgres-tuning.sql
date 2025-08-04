-- PostgreSQL 调优配置，用于限制磁盘使用

-- 设置 WAL 日志限制
ALTER SYSTEM SET max_wal_size = '2GB';
ALTER SYSTEM SET min_wal_size = '512MB';

-- 设置检查点间隔，更频繁的检查点有助于控制磁盘使用
ALTER SYSTEM SET checkpoint_timeout = '5min';
ALTER SYSTEM SET checkpoint_completion_target = 0.9;

-- 设置日志级别，减少不必要的日志
ALTER SYSTEM SET log_min_messages = 'WARNING';
ALTER SYSTEM SET log_min_error_statement = 'ERROR';

-- 设置自动清理参数
ALTER SYSTEM SET autovacuum = on;
ALTER SYSTEM SET autovacuum_max_workers = 3;
ALTER SYSTEM SET autovacuum_naptime = '1min';

-- 启用自动分析
ALTER SYSTEM SET track_counts = on;
ALTER SYSTEM SET autovacuum_analyze_threshold = 50;
ALTER SYSTEM SET autovacuum_vacuum_threshold = 50;

-- 重新加载配置
SELECT pg_reload_conf(); 
