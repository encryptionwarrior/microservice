# Migration Guide: Single to Multi-Environment Docker Compose

## 📋 Overview

This guide helps you migrate from your single `docker-compose.yaml` to the new multi-environment setup.

## 🔄 What Changed?

### Before (Single File)
```
docker-compose.yaml  ← Everything in one file
```

### After (Multi-Environment)
```
docker-compose.yaml           ← Base config (shared)
docker-compose.dev.yaml       ← Development overrides
docker-compose.prod.yaml      ← Production overrides
services/*/Dockerfile         ← Production builds
services/*/Dockerfile.dev     ← Development builds with hot reload
```

## 📊 Key Improvements

| Feature | Old Setup | New Setup |
|---------|-----------|-----------|
| Hot Reloading | ❌ No | ✅ Yes (dev only) |
| Environment Separation | ❌ No | ✅ Yes |
| Build Optimization | ❌ Single build | ✅ Separate dev/prod |
| Development Speed | ❌ Rebuild for changes | ✅ Instant reload |
| Production Optimization | ❌ No | ✅ Small images, no devDeps |
| Resource Limits | ❌ No | ✅ Yes (prod only) |

## 🚀 Migration Steps

### Step 1: Backup Your Current Setup
```bash
cp docker-compose.yaml docker-compose.yaml.backup
```

### Step 2: Stop Existing Containers
```bash
docker-compose down
```

### Step 3: Replace Configuration Files

Replace your `docker-compose.yaml` with the new three-file structure:
- `docker-compose.yaml` (base)
- `docker-compose.dev.yaml` (development)
- `docker-compose.prod.yaml` (production)

### Step 4: Create Development Dockerfiles

For each service, create a `Dockerfile.dev`:

**services/notes-services/Dockerfile.dev**
**services/auth-services/Dockerfile.dev**

(These are already provided in the migration)

### Step 5: Update Your Workflow

#### Old Way:
```bash
docker-compose up
docker-compose build
```

#### New Way - Development:
```bash
# Use Makefile (recommended)
make dev-up
make dev-build

# Or full command
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up
```

#### New Way - Production:
```bash
# Use Makefile (recommended)
make prod-up
make prod-build

# Or full command
docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up -d
```

### Step 6: Set Up Aliases (Optional but Recommended)

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
source /path/to/your/project/docker-aliases.sh
```

Then reload:
```bash
source ~/.bashrc  # or source ~/.zshrc
```

Now you can use:
```bash
dc-dev-up        # Start development
dc-dev-logs      # View logs
dc-prod-up       # Start production
```

### Step 7: Test Development Environment

```bash
# Start development environment
make dev-up

# Make a change to your source code
# The service should automatically reload!

# Check logs to confirm hot reload
make dev-logs
```

### Step 8: Verify Hot Reloading Works

1. Start development environment: `make dev-up`
2. Edit a file in `services/notes-services/src/`
3. Watch the logs - you should see nodemon restart
4. Test the endpoint - changes should be live immediately

### Step 9: Update Your CI/CD Pipeline

#### Old CI/CD:
```yaml
- docker-compose build
- docker-compose up -d
```

#### New CI/CD:
```yaml
# For production deployment
- docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml build
- docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up -d
```

## 🔧 Common Migration Issues

### Issue 1: Volume Mount Permissions

**Problem:** Permission denied errors in development

**Solution:**
```bash
# Linux/Mac: Fix ownership
sudo chown -R $USER:$USER ./services

# Or adjust Dockerfile.dev to use your user ID
```

### Issue 2: Port Conflicts

**Problem:** Ports already in use

**Solution:**
```bash
# Find process using port
lsof -i :3003
kill -9 <PID>

# Or change port in docker-compose.yaml
```

### Issue 3: Hot Reload Not Working

**Problem:** Changes not reflecting

**Solution:**
1. Check volume mounts in docker-compose.dev.yaml
2. Verify nodemon is running: `make dev-logs`
3. Check NODE_ENV is 'development'
4. Restart containers: `make dev-restart`

### Issue 4: Database Data Loss

**Problem:** Lost database data after migration

**Solution:**
```bash
# Volumes are preserved by default
# To backup before migration:
docker exec microservice-postgres pg_dump -U microservices postgres > backup.sql

# To restore:
docker exec -i microservice-postgres psql -U microservices postgres < backup.sql
```

## 📝 Updated Development Workflow

### Daily Development Routine

```bash
# Morning: Start services
make dev-up-d

# Work on your code - changes reload automatically!
# No need to rebuild or restart

# View logs if needed
make dev-logs

# End of day: Stop services (optional)
make dev-down
```

### When You Need to Rebuild

Only rebuild when you change:
- `package.json` (add/remove dependencies)
- `Dockerfile` or `Dockerfile.dev`
- `prisma/schema.prisma` (Prisma schema)

```bash
make dev-build
make dev-up
```

### Testing Production Build Locally

```bash
# Build and run production locally
make prod-build
make prod-up

# Test your endpoints
curl http://localhost:3003/health

# Stop when done
make prod-down
```

## 🎯 Rollback Plan

If you need to rollback to the old setup:

```bash
# Stop new setup
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down

# Restore backup
cp docker-compose.yaml.backup docker-compose.yaml

# Start old way
docker-compose up
```

## ✅ Verification Checklist

After migration, verify:

- [ ] Development environment starts: `make dev-up`
- [ ] Hot reloading works (edit a file, see it reload)
- [ ] Production environment builds: `make prod-build`
- [ ] Database data is preserved
- [ ] All services are healthy: `docker ps`
- [ ] Can access services at expected ports
- [ ] Logs are accessible: `make dev-logs`
- [ ] Can execute commands in containers: `make dev-shell-notes`

## 🤔 Questions?

### Q: Do I need to learn all the new commands?

**A:** No! Just use the Makefile:
- `make dev-up` for development
- `make prod-up` for production
- `make help` to see all commands

### Q: Will this affect my existing data?

**A:** No, Docker volumes persist across different compose files. Your postgres_data volume is safe.

### Q: Can I still use `docker-compose up`?

**A:** No, you need to specify which environment:
- Dev: `docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up`
- Prod: `docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up`

Or just use `make dev-up` / `make prod-up`

### Q: What if I want to customize my local setup?

**A:** Create a `docker-compose.override.yaml` (git-ignored by default) and it will be automatically merged.

## 📚 Next Steps

1. ✅ Complete the migration
2. ✅ Test hot reloading in development
3. ✅ Set up bash aliases for convenience
4. ✅ Update your team documentation
5. ✅ Update CI/CD pipelines
6. ✅ Create environment-specific .env files
7. ✅ Test production build locally before deploying

## 🎉 Benefits You'll Notice

- **Faster Development:** Edit code and see changes instantly
- **Cleaner Separation:** Development and production configs don't interfere
- **Smaller Production Images:** No development dependencies
- **Better Resource Management:** Production has limits, dev doesn't
- **Easier Onboarding:** New developers just run `make dev-up`
- **Professional Setup:** Matches industry best practices

Happy coding! 🚀