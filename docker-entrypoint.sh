#!/bin/sh

set -e

echo "=== NuxtHub Self-Hosted Startup ==="

# 等待数据库就绪
echo "等待 PostgreSQL 启动..."
while ! nc -z postgres 5432; do
  sleep 1
done
echo "PostgreSQL 已就绪"

# 等待 Redis 就绪
echo "等待 Redis 启动..."
while ! nc -z redis 6379; do
  sleep 1
done
echo "Redis 已就绪"

# 等待 MinIO 就绪
echo "等待 MinIO 启动..."
while ! curl -f http://minio:9000/minio/health/live > /dev/null 2>&1; do
  sleep 1
done
echo "MinIO 已就绪"

# 运行数据库迁移
echo "运行数据库迁移..."
node .output/server/db/migrate.mjs || true

# 启动应用
echo "启动 NuxtHub 应用..."
exec node .output/server/index.mjs
