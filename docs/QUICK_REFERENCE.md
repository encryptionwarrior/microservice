# 🚀 Docker Compose Quick Reference Card

## 📋 Most Common Commands

### Development (Daily Use)

```bash
make dev-up          # Start all services (see logs)
make dev-up-d        # Start all services (background)
make dev-logs        # View live logs
make dev-down        # Stop all services
make dev-restart     # Restart all services
```

### Production

```bash
make prod-build      # Build production images
make prod-up         # Start production (background)
make prod-logs       # View production logs
make prod-down       # Stop production
```

### Database Operations

```bash
make db-migrate      # Run database migrations
make db-studio-notes # Open Prisma Studio
dc-shell-db         # Access PostgreSQL shell
```

### Debugging

```bash
make dev-shell-notes    # Open shell in notes service
make dev-shell-auth     # Open shell in auth service
docker ps               # List running containers
docker stats            # View resource usage
```

### Cleanup

```bash
make clean           # Remove containers & volumes
make clean-all       # Remove everything (nuclear option)
```

## 🔥 Hot Reloading

### What Gets Auto-Reloaded?
✅ TypeScript/JavaScript files in `src/`
✅ Changes to shared module
✅ JSON configuration files

### What Requires Rebuild?
❌ `package.json` (new dependencies)
❌ `Dockerfile` or `Dockerfile.dev`
❌ `prisma/schema.prisma`

**To rebuild after these changes:**
```bash
make dev-build
make dev-up
```

## 🆘 Troubleshooting

### Service Won't Start
```bash
make dev-logs              # Check error messages
docker ps -a               # See container status
make clean && make dev-up  # Fresh start
```

### Port Already in Use
```bash
lsof -i :3003              # Find what's using the port
kill -9 <PID>              # Kill the process
# Or change port in docker-compose.yaml
```

### Changes Not Reflecting
```bash
make dev-logs              # Verify nodemon is watching
make dev-restart           # Restart containers
make dev-build && make dev-up  # Full rebuild
```

### Database Connection Failed
```bash
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml ps
# Check if postgres is "healthy"

make dev-logs              # Check postgres logs
```

### Permission Denied (Linux)
```bash
sudo chown -R $USER:$USER .
```

## 📝 Environment Files

```bash
# Development
cp .env.development.template .env.development
# Edit .env.development with your values

# Production
cp .env.production.template .env.production
# Edit .env.production with STRONG secrets!
```

## 🔧 Advanced Usage

### Run Single Service
```bash
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up notes-services
```

### Execute Command in Container
```bash
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npm install
```

### View Specific Service Logs
```bash
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs -f notes-services
```

### Rebuild Single Service
```bash
docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml build notes-services
```

## 🎯 Development Workflow

### Starting Your Day
```bash
make dev-up-d        # Start in background
make dev-logs        # Check everything is running
# Start coding! Changes auto-reload
```

### Adding New Package
```bash
cd services/notes-services
npm install <package>
make dev-build       # Rebuild with new dependency
make dev-up
```

### Database Changes
```bash
# Edit prisma/schema.prisma
make dev-build       # Rebuild to generate new client
make db-migrate      # Apply migration
```

### Ending Your Day
```bash
make dev-down        # Stop all services
# Or leave running - they use minimal resources when idle
```

## 🚢 Production Deployment

```bash
# On your server
git pull origin main
make prod-build
make prod-up
make prod-logs       # Verify services started
```

## 📊 Monitoring

```bash
# View resource usage
docker stats

# View container details
docker inspect microservice-notes-services

# View networks
docker network ls

# View volumes
docker volume ls
```

## 🔐 Security Checklist (Production)

- [ ] Change default database passwords
- [ ] Generate strong JWT secrets
- [ ] Update CORS origins to your domain
- [ ] Review exposed ports
- [ ] Set resource limits
- [ ] Enable health checks
- [ ] Configure restart policies
- [ ] Set up logging/monitoring

## 💡 Pro Tips

1. **Use Makefile**: Shorter commands, less typing
2. **Keep dev running**: No need to stop/start daily
3. **Watch logs in split terminal**: See changes happen live
4. **Use aliases**: Even shorter commands (see docker-aliases.sh)
5. **Commit often**: Easy to rollback if something breaks

## 🆘 Emergency Commands

```bash
# Everything is broken, start fresh
make clean-all
make dev-build
make dev-up

# Database is corrupted
make dev-down
docker volume rm microservices-practice_postgres_data
make dev-up

# Can't stop containers
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)
```

## 📞 Getting Help

```bash
make help            # Show all available commands
docker --help        # Docker commands
docker-compose --help  # Compose commands
```

## 🔗 Quick Links

- Full Documentation: `README.docker.md`
- Migration Guide: `MIGRATION_GUIDE.md`
- Environment Templates: `.env.*.template`

---

**Remember:** 
- Development = `make dev-*` 
- Production = `make prod-*`
- Database = `make db-*`

**Most used command:** `make dev-up` 🎉