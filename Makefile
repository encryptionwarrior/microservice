.PHONY: help dev-build dev-up dev-down dev-logs dev-restart prod-build prod-up prod-down prod-logs clean

# Default target
help:
	@echo "Available commands:"
	@echo "  make dev-build      - Build development containers"
	@echo "  make dev-up         - Start development environment"
	@echo "  make dev-down       - Stop development environment"
	@echo "  make dev-logs       - View development logs"
	@echo "  make dev-restart    - Restart development environment"
	@echo ""
	@echo "  make prod-build     - Build production containers"
	@echo "  make prod-up        - Start production environment"
	@echo "  make prod-down      - Stop production environment"
	@echo "  make prod-logs      - View production logs"
	@echo ""
	@echo "  make clean          - Remove all containers, volumes, and images"
	@echo "  make db-migrate     - Run database migrations (dev)"
	@echo "  make db-seed        - Seed database (dev)"

# Development commands
dev-build:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml build

dev-up:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up

dev-up-d:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up -d

dev-down:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down

dev-logs:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs -f

dev-restart:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml restart

dev-shell-notes:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services sh

dev-shell-auth:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec auth-services sh

# Production commands
prod-build:
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml build

prod-up:
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up -d

prod-down:
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml down

prod-logs:
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml logs -f

prod-restart:
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml restart

# Database commands
db-migrate:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma migrate dev
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec auth-services npx prisma migrate dev

db-seed:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma db seed
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec auth-services npx prisma db seed

db-studio-notes:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma studio

db-studio-auth:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec auth-services npx prisma studio

# Cleanup commands
clean:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down -v --remove-orphans
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml down -v --remove-orphans
	docker system prune -f

clean-all:
	docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down -v --remove-orphans --rmi all
	docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml down -v --remove-orphans --rmi all
	docker system prune -af --volumes