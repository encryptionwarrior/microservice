#!/bin/bash
# Docker Compose Aliases for Microservices Project
# Add this to your ~/.bashrc or ~/.zshrc:
# source /path/to/this/file/docker-aliases.sh

# Development aliases
alias dc-dev='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml'
alias dc-dev-up='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up'
alias dc-dev-up-d='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml up -d'
alias dc-dev-down='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down'
alias dc-dev-build='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml build'
alias dc-dev-logs='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml logs -f'
alias dc-dev-restart='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml restart'
alias dc-dev-ps='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml ps'

# Production aliases
alias dc-prod='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml'
alias dc-prod-up='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml up -d'
alias dc-prod-down='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml down'
alias dc-prod-build='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml build'
alias dc-prod-logs='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml logs -f'
alias dc-prod-restart='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml restart'
alias dc-prod-ps='docker-compose -f docker-compose.yaml -f docker-compose.prod.yaml ps'

# Utility aliases
alias dc-clean='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml down -v --remove-orphans'
alias dc-prune='docker system prune -af --volumes'

# Service-specific shell access
alias dc-shell-notes='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services sh'
alias dc-shell-auth='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec auth-services sh'
alias dc-shell-db='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec postgres psql -U microservices -d postgres'

# Database operations
alias dc-migrate='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma migrate dev'
alias dc-studio='docker-compose -f docker-compose.yaml -f docker-compose.dev.yaml exec notes-services npx prisma studio'

echo "Docker Compose aliases loaded!"
echo "Usage examples:"
echo "  dc-dev-up          - Start development environment"
echo "  dc-dev-logs        - View development logs"
echo "  dc-prod-up         - Start production environment"
echo "  dc-shell-notes     - Open shell in notes service"
echo ""
echo "Type 'alias | grep dc-' to see all available aliases"