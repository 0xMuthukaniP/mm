# 手动数据库迁移指南

由于无法直接连接到新的Supabase服务器，以下是手动迁移步骤：

## 方案1：使用Supabase Dashboard

1. **访问新的Supabase项目仪表板**
   - 打开：https://supabase.starstarlight.work
   - 登录到你的项目

2. **导入Schema**
   - 在Supabase仪表板中，进入 SQL Editor
   - 复制 `/root/market-maker/backup/schema_backup.sql` 的内容
   - 粘贴并执行

3. **导入数据**
   - 继续在SQL Editor中
   - 复制 `/root/market-maker/backup/database_backup.sql` 的内容
   - 粘贴并执行

## 方案2：使用正确的连接字符串

新的Supabase服务器可能需要不同的连接参数。请提供：
- 完整的数据库连接字符串
- 或者项目的Database URL（通常在项目设置中）

## 方案3：分步骤文件导入

已准备好的备份文件：
- `schema_backup.sql` - 数据库结构（先导入这个）
- `database_backup.sql` - 数据内容（后导入这个）

## 验证迁移

迁移完成后，在新服务器上执行：
```sql
-- 检查表结构
\dt

-- 检查数据行数
SELECT schemaname, tablename, n_tup_ins as rows_count 
FROM pg_stat_user_tables 
ORDER BY n_tup_ins DESC;
```

## 更新应用配置

迁移完成后，更新 `.env.local`：
```
NEXT_PUBLIC_SUPABASE_URL=https://supabase.starstarlight.work
NEXT_PUBLIC_SUPABASE_ANON_KEY=[从新项目获取]
SUPABASE_SERVICE_ROLE_KEY=[从新项目获取]
```