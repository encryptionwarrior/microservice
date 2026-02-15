# Docker Compose Setup Guide

This project uses separate Docker Compose configurations for development and production environments.

## 🏗️ Architecture

```
docker-compose.yaml          # Base configuration (shared)
docker-compose.dev.yaml      # Development overrides (hot reloading)
docker-compose.prod.yaml     # Production overrides (optimized)
```

## 🚀 Quick Start

### Development Environment

```bash
# Build containers
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml build

# Start services (attached mode - see logs)
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up

# Start services (detached mode - background)
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up -d

# View logs
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs -f

# Stop services
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down
```

### Production Environment

```bash
# Build containers
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml build

# Start services (always use -d in production)
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up -d

# View logs
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml logs -f

# Stop services
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml down
```

## 🛠️ Using Makefile (Recommended)

A Makefile is included for easier command execution:

```bash
# Development
make dev-build          # Build dev containers
make dev-up             # Start dev environment (attached)
make dev-up-d           # Start dev environment (detached)
make dev-down           # Stop dev environment
make dev-logs           # View dev logs
make dev-restart        # Restart dev services

# Production
make prod-build         # Build prod containers
make prod-up            # Start prod environment
make prod-down          # Stop prod environment
make prod-logs          # View prod logs

# Database operations
make db-migrate         # Run migrations
make db-seed            # Seed database

# Utilities
make clean              # Remove containers and volumes
make clean-all          # Remove everything including images
```

## 🔥 Hot Reloading in Development

In development mode:
- ✅ Source code is mounted as volumes
- ✅ Changes are detected automatically by nodemon
- ✅ No need to rebuild containers for code changes
- ✅ Shared module changes are also hot-reloaded

**Mounted directories:**
- `./services/*/src` → Service source code
- `./services/*/prisma` → Prisma schemas
- `./shared/src` → Shared module source

**Note:** Changes to `package.json`, Dockerfiles, or Prisma schema require a rebuild:
```bash
make dev-build
```

## 📁 File Structure

```
.
├── docker-compose.yaml              # Base configuration
├── docker-compose.dev.yaml          # Development overrides
├── docker-compose.prod.yaml         # Production overrides
├── Makefile                         # Command shortcuts
├── .dockerignore                    # Files to exclude from build
│
├── shared/
│   ├── Dockerfile                   # Shared module build
│   ├── src/                         # Shared source (mounted in dev)
│   └── package.json
│
├── services/
│   ├── notes-services/
│   │   ├── Dockerfile               # Production build
│   │   ├── Dockerfile.dev           # Development build
│   │   ├── src/                     # Source (mounted in dev)
│   │   └── package.json
│   │
│   └── auth-services/
│       ├── Dockerfile               # Production build
│       ├── Dockerfile.dev           # Development build
│       ├── src/                     # Source (mounted in dev)
│       └── package.json
│
└── docker/
    └── init-databases.sql           # Database initialization
```

## 🎯 Key Differences: Dev vs Prod

| Feature | Development | Production |
|---------|-------------|------------|
| **Hot Reloading** | ✅ Enabled via volumes | ❌ Disabled |
| **Build Target** | `development` | `production` |
| **NODE_ENV** | `development` | `production` |
| **Source Mounting** | ✅ Volumes | ❌ Copied to image |
| **DevDependencies** | ✅ Installed | ❌ Not installed |
| **Health Checks** | ❌ Disabled | ✅ Enabled |
| **Auto Restart** | `no` | `unless-stopped` |
| **Resource Limits** | None | CPU & Memory limits |
| **Optimization** | Fast iteration | Small image size |

## 🔧 Common Tasks

### Adding a New Service

1. Create service directory in `services/`
2. Add Dockerfile and Dockerfile.dev
3. Update both docker-compose files
4. Rebuild containers

### Database Migrations

```bash
# Development
make db-migrate

# Or manually
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma migrate dev
```

### Accessing Service Shell

```bash
# Development
make dev-shell-notes
make dev-shell-auth

# Or manually
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services sh
```

### Viewing Logs for Specific Service

```bash
# Development
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs -f notes-services

# Production
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml logs -f auth-services
```

### Rebuilding After Package Changes

```bash
# When you add/remove npm packages or change Dockerfile
make dev-build
make dev-up
```

### Clearing Everything and Starting Fresh

```bash
make clean-all    # Removes containers, volumes, and images
make dev-build    # Rebuild from scratch
make dev-up       # Start fresh environment
```

## 🐛 Troubleshooting

### Hot Reloading Not Working

1. Check volume mounts in docker-compose.dev.yaml
2. Verify nodemon is running (check logs)
3. Ensure NODE_ENV=development

### Port Already in Use

```bash
# Find process using port
lsof -i :3003

# Or change port in docker-compose.yaml
```

### Database Connection Issues

```bash
# Check if postgres is healthy
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml ps

# View postgres logs
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs postgres
```

### Permission Issues (Linux)

```bash
# Fix file permissions
sudo chown -R $USER:$USER .

# Or run with sudo (not recommended for dev)
sudo make dev-up
```

## 📝 Environment Variables

Create `.env` files for different environments:

```bash
# .env.development
NODE_ENV=development
DATABASE_URL=postgresql://microservices:microservices123@postgres:5432/notes_db

# .env.production
NODE_ENV=production
DATABASE_URL=postgresql://user:password@prod-host:5432/prod_db
```

Then load them in docker-compose:

```yaml
services:
  notes-services:
    env_file:
      - .env.production
```

## 🔒 Security Notes

### For Production:

1. **Change default passwords** in docker-compose.yaml
2. **Use secrets** instead of environment variables
3. **Enable TLS** for database connections
4. **Restrict network access** using firewall rules
5. **Use environment-specific** JWT secrets
6. **Enable logging** and monitoring

### Example with Docker Secrets:

```yaml
services:
  notes-services:
    secrets:
      - db_password
      - jwt_secret

secrets:
  db_password:
    file: ./secrets/db_password.txt
  jwt_secret:
    file: ./secrets/jwt_secret.txt
```

## 🚢 Deployment

### Building for Production

```bash
# Build optimized images
make prod-build

# Tag for registry
docker tag microservice-notes-services:latest your-registry/notes-services:v1.0.0

# Push to registry
docker push your-registry/notes-services:v1.0.0
```

### Deploy to Server

```bash
# On production server
git pull origin main
make prod-build
make prod-up
```

## 📚 Additional Resources

- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)
- [Prisma Documentation](https://www.prisma.io/docs)

## 🤝 Contributing

When adding new services:
1. Create both `Dockerfile` and `Dockerfile.dev`
2. Update all three docker-compose files
3. Add appropriate volume mounts for dev
4. Update this README