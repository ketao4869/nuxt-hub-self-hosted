#!/bin/bash

# NuxtHub 自动备份脚本
# 用法: bash scripts/backup.sh

set -e

BACKUP_DIR="./backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "开始备份 NuxtHub 数据..."
echo "备份目录: $BACKUP_DIR"

# 备份 PostgreSQL
echo "备份 PostgreSQL..."
docker-compose exec -T postgres pg_dump -U nuxthub_user nuxthub_db | \
  gzip > "$BACKUP_DIR/postgres.sql.gz"
echo "✓ PostgreSQL 备份完成"

# 备份 MinIO
echo "备份 MinIO 数据..."
docker run --rm \
  -v nuxthub-self-hosted_minio_data:/data \
  -v "$(pwd)/$BACKUP_DIR":/backup \
  alpine tar czf /backup/minio.tar.gz /data
echo "✓ MinIO 备份完成"

# 备份配置文件
echo "备份配置文件..."
cp .env "$BACKUP_DIR/.env.backup"
cp nuxt.config.ts "$BACKUP_DIR/nuxt.config.ts.backup" 2>/dev/null || true
echo "✓ 配置文件备份完成"

# 创建备份清单
echo "创建备份清单..."
cat > "$BACKUP_DIR/backup-manifest.txt" << EOF
备份时间: $(date)
PostgreSQL 版本: $(docker-compose exec -T postgres postgres --version)
Redis 版本: $(docker-compose exec -T redis redis-server --version | head -1)
MinIO 版本: 最新

备份文件:
- postgres.sql.gz: PostgreSQL 数据库完整备份
- minio.tar.gz: MinIO 对象存储备份
- .env.backup: 环境变量备份

恢复说明:
1. PostgreSQL: cat $BACKUP_DIR/postgres.sql.gz | gunzip | docker-compose exec -T postgres psql -U nuxthub_user nuxthub_db
2. MinIO: docker run --rm -v nuxthub-self-hosted_minio_data:/data -v $BACKUP_DIR:/backup alpine tar xzf /backup/minio.tar.gz -C /
EOF

echo "✓ 备份清单已生成"
echo ""
echo "备份完成！"
echo "备份位置: $BACKUP_DIR"
echo "文件大小: $(du -sh $BACKUP_DIR | cut -f1)"
