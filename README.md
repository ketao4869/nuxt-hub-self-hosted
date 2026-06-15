# NuxtHub Self-Hosted Docker Deployment

这是一个完整的、生产级别的 NuxtHub 自建部署方案，不依赖任何云服务商。

## 🎯 架构概览

```
┌─────────────────────────────────────────────────────────────────────┐
│                    Nuxt Hub Application                             │
│                   (Port 3000 - Frontend)                            │
└─────────────────────────────────┬─────────────────────────────────┘
             │
    ┌────────┼────────┬────────┬──────────┐
    │        │        │        │          │
    ▼        ▼        ▼        ▼          ▼
┌─────────┐ ┌──────┐ ┌──────┐ ┌────────┐ ┌──────────┐
│Postgres │ │Redis │ │MinIO │ │pgAdmin │ │Networks  │
│Database │ │Cache │ │Storage│ │(Optional)   │(Docker) │
│        │ │  KV  │ │(S3)  │ │        │ │          │
└─────────┘ └──────┘ └──────┘ └────────┘ └──────────┘
```

## 📋 功能清单

✅ **数据库** - PostgreSQL 16  
✅ **缓存** - Redis 7  
✅ **对象存储** - MinIO (S3兼容)  
✅ **数据库管理工具** - pgAdmin  
✅ **自动备份脚本** - PostgreSQL & MinIO  
✅ **生产级配置** - 资源限制、日志、重启策略  
✅ **反向代理配置** - Nginx & Caddy  

## 🚀 快速开始

### 前置要求

- Docker (>= 20.10)
- Docker Compose (>= 2.0)
- 至少 4GB 内存
- 至少 20GB 可用磁盘空间

### 安装步骤

1. **克隆项目**
   ```bash
   git clone https://github.com/ketao4869/nuxt-hub-self-hosted.git
   cd nuxt-hub-self-hosted
   ```

2. **准备 Nuxt 应用**
   ```bash
   # 在 app 目录中放置你的 Nuxt 项目
   # 或创建一个新的 Nuxt 项目
   mkdir -p app
   cd app
   npx nuxi@latest init .
   ```

3. **配置环境变量**
   ```bash
   cp .env.example .env
   # 可选：编辑 .env 文件修改配置
   ```

4. **启动所有服务**
   ```bash
   # 开发模式
   docker-compose up -d
   
   # 生产模式（优化的资源配置）
   docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
   ```

5. **初始化 Nuxt 数据库**
   ```bash
   # 运行数据库迁移
   docker-compose exec nuxthub npm run db:migrate
   ```

6. **访问应用**
   - 应用首页: http://localhost:3000
   - MinIO 控制台: http://localhost:9001 (用户名: minioadmin, 密码: minioadmin)
   - pgAdmin: http://localhost:5050 (用户名: admin@example.com, 密码: admin)

## 📦 服务详情

### 1. PostgreSQL 数据库

- **镜像**: postgres:16-alpine
- **端口**: 5432
- **用户名**: nuxthub_user
- **密码**: nuxthub_password
- **数据库**: nuxthub_db
- **持久化**: `postgres_data` 卷

**连接字符串**:
```
postgresql://nuxthub_user:nuxthub_password@postgres:5432/nuxthub_db
```

### 2. Redis 缓存 & KV 存储

- **镜像**: redis:7-alpine
- **端口**: 6379
- **密码**: redis_password
- **持久化**: `redis_data` 卷 (AOF 启用)

**连接字符串**:
```
redis://:redis_password@redis:6379/0
```

### 3. MinIO 对象存储

- **镜像**: minio/minio:latest
- **API 端口**: 9000
- **控制台端口**: 9001
- **访问密钥**: minioadmin
- **秘密密钥**: minioadmin
- **默认 Bucket**: nuxthub-storage
- **持久化**: `minio_data` 卷

**端点**:
```
http://minio:9000
```

### 4. pgAdmin (可选)

- **镜像**: dpage/pgadmin4:latest
- **端口**: 5050
- **邮箱**: admin@example.com
- **密码**: admin

## 🔧 常用命令

### 查看服务状态
```bash
docker-compose ps
```

### 查看日志
```bash
# 查看所有日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f nuxthub
docker-compose logs -f postgres
docker-compose logs -f redis
```

### 进入容器
```bash
# 进入应用容器
docker-compose exec nuxthub sh

# 连接到 PostgreSQL
docker-compose exec postgres psql -U nuxthub_user -d nuxthub_db

# 连接到 Redis
docker-compose exec redis redis-cli -a redis_password
```

### 备份数据
```bash
# 使用备份脚本
bash scripts/backup.sh

# 或手动备份 PostgreSQL
docker-compose exec postgres pg_dump -U nuxthub_user nuxthub_db > backup.sql

# 备份 MinIO 数据
docker run --rm -v nuxthub-self-hosted_minio_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/minio-backup.tar.gz /data
```

### 恢复数据
```bash
# 使用恢复脚本
bash scripts/restore.sh ./backups/20240115-120000

# 或手动恢复 PostgreSQL
cat backup.sql | docker-compose exec -T postgres psql -U nuxthub_user nuxthub_db

# 恢复 MinIO 数据
docker run --rm -v nuxthub-self-hosted_minio_data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/minio-backup.tar.gz -C /
```

### 停止服务
```bash
# 停止所有容器
docker-compose down

# 停止并删除卷（警告：会删除所有数据）
docker-compose down -v
```

## 🔐 安全性建议

### 生产环境配置

1. **更改默认密码**
   - PostgreSQL: `nuxthub_password`
   - Redis: `redis_password`
   - MinIO: `minioadmin`
   - pgAdmin: `admin`

2. **使用强密码**
   ```bash
   # 生成强密码
   openssl rand -base64 32
   ```

3. **配置防火墙**
   ```bash
   # 只允许必要的端口
   ufw allow 3000/tcp   # Nuxt 应用
   ufw allow 9001/tcp   # MinIO 控制台（可选）
   ufw allow 5050/tcp   # pgAdmin（可选）
   ```

4. **使用 HTTPS/SSL**
   - 在 Nginx/Caddy 反向代理前面配置
   - 使用 Let's Encrypt 获取免费证书
   - 参考下面的反向代理配置

5. **定期备份**
   ```bash
   # 创建定时备份任务（cron）
   0 2 * * * cd /path/to/nuxt-hub-self-hosted && bash scripts/backup.sh
   ```

## 🌐 反向代理配置

### Nginx 配置

```nginx
server {
    listen 80;
    server_name your-domain.com;
    client_max_body_size 100M;

    # HTTP 到 HTTPS 重定向
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com;
    client_max_body_size 100M;

    # SSL 证书配置
    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;

    # 安全头
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
        proxy_buffering off;
    }
}
```

### Caddy 配置

```caddyfile
your-domain.com {
    encode gzip
    
    reverse_proxy localhost:3000 {
        header_up X-Forwarded-For {http.request.header.X-Forwarded-For}
        header_up X-Forwarded-Proto {http.request.proto}
        header_up Host {http.request.host}
    }
}
```

## 📊 监控和维护

### 使用 Docker Stats 监控资源
```bash
docker stats --no-stream
```

### 清理未使用的资源
```bash
# 清理悬挂的容器
docker container prune -f

# 清理悬挂的镜像
docker image prune -f

# 清理悬挂的卷
docker volume prune -f
```

### 数据库维护
```bash
# 连接数据库
docker-compose exec postgres psql -U nuxthub_user -d nuxthub_db

# 常用 SQL 命令
\l              # 列出所有数据库
\dt             # 列出所有表
\du             # 列出所有用户
VACUUM;         # 清理垃圾
ANALYZE;        # 更新统计信息
```

## 🔄 扩展和自定义

### 使用外部数据库

修改 `.env` 文件:
```bash
POSTGRES_URL=postgresql://user:password@external-host:5432/db_name
REDIS_URL=redis://:password@external-host:6379/0
S3_ENDPOINT=https://s3.amazonaws.com
S3_ACCESS_KEY_ID=your-aws-key
S3_SECRET_ACCESS_KEY=your-aws-secret
```

然后停止相应的容器:
```bash
docker-compose down -v postgres redis
```

### 添加更多服务

在 `docker-compose.yml` 中添加新服务，例如 Elasticsearch:

```yaml
elasticsearch:
  image: docker.elastic.co/elasticsearch/elasticsearch:8.0.0
  environment:
    - discovery.type=single-node
  ports:
    - "9200:9200"
  volumes:
    - elasticsearch_data:/usr/share/elasticsearch/data
  networks:
    - nuxthub-network
```

## 🐛 故障排查

### 应用启动失败

```bash
# 查看详细日志
docker-compose logs nuxthub

# 检查依赖服务
docker-compose ps

# 确认网络连接
docker-compose exec nuxthub ping postgres
```

### 数据库连接错误

```bash
# 测试 PostgreSQL 连接
docker-compose exec nuxthub psql -h postgres -U nuxthub_user -d nuxthub_db -c "SELECT 1"

# 查看 PostgreSQL 日志
docker-compose logs postgres
```

### Redis 连接错误

```bash
# 测试 Redis 连接
docker-compose exec nuxthub redis-cli -h redis -p 6379 -a redis_password ping
```

### MinIO 文件上传失败

```bash
# 检查 MinIO 状态
docker-compose logs minio

# 验证 bucket 存在
docker-compose exec minio-init mc ls myminio
```

## 📚 相关资源

- [NuxtHub 官方文档](https://hub.nuxt.com)
- [Docker 文档](https://docs.docker.com)
- [PostgreSQL 文档](https://www.postgresql.org/docs)
- [Redis 文档](https://redis.io/docs)
- [MinIO 文档](https://docs.min.io)

## 📄 许可证

MIT License

## 💬 支持

如有问题或建议，请提交 Issue 或 Pull Request。
