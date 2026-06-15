#!/bin/bash

# NuxtHub 数据恢复脚本
# 用法: bash scripts/restore.sh <backup_dir>

set -e

if [ -z "$1" ]; then
    echo "用法: bash scripts/restore.sh <backup_directory>"
    echo "示例: bash scripts/restore.sh ./backups/20240115-120000"
    exit 1
fi

BACKUP_DIR="$1"

if [ ! -d "$BACKUP_DIR" ]; then
    echo "错误: 备份目录不存在: $BACKUP_DIR"
    exit 1
fi

echo "开始恢复 NuxtHub 数据..."
echo "备份目录: $BACKUP_DIR"

read -p "这将覆盖现有数据，是否继续？(y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "取消恢复"
    exit 0
fi

# 恢复 PostgreSQL
if [ -f "$BACKUP_DIR/postgres.sql.gz" ]; then
    echo "恢复 PostgreSQL..."
    gunzip < "$BACKUP_DIR/postgres.sql.gz" | \
      docker-compose exec -T postgres psql -U nuxthub_user nuxthub_db
    echo "✓ PostgreSQL 恢复完成"
else
    echo "⚠ 未找到 PostgreSQL 备份文件"
fi

# 恢复 MinIO
if [ -f "$BACKUP_DIR/minio.tar.gz" ]; then
    echo "恢复 MinIO..."
    docker run --rm \
      -v nuxthub-self-hosted_minio_data:/data \
      -v "$(pwd)/$BACKUP_DIR":/backup \
      alpine tar xzf /backup/minio.tar.gz -C /
    echo "✓ MinIO 恢复完成"
else
    echo "⚠ 未找到 MinIO 备份文件"
fi

echo ""
echo "恢复完成！"
echo "请重新启动应用: docker-compose restart nuxthub"
