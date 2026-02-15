
# FROM node:20-alpine AS base
# RUN apk add --no-cache dumb-init
# WORKDIR /app


# # ---------- SHARED BUILD ----------
# FROM base AS shared-builder
# COPY shared/package*.json ./shared/
# COPY shared ./shared
# WORKDIR /app/shared
# RUN npm install
# RUN npm run build


# # ---------- NOTES BUILD ----------
# FROM base AS builder
# WORKDIR /app

# # Copy shared into node_modules
# COPY --from=shared-builder /app/shared ./node_modules/@microservices-practice/shared

# # Install notes dependencies
# COPY services/notes-services/package*.json ./services/notes-services/
# WORKDIR /app/services/notes-services

# # Remove shared dependency (we copy it manually)
# RUN sed -i '/"@microservices-practice\/shared":/d' package.json
# RUN npm install

# # Copy source
# COPY services/notes-services/src ./src
# COPY services/notes-services/prisma ./prisma
# COPY services/notes-services/tsconfig.json ./
# COPY services/notes-services/prisma.config.ts ./

# # Generate Prisma client
# RUN npx prisma generate

# # Compile TypeScript
# RUN npx tsc


# # ---------- PRODUCTION ----------
# FROM node:20-alpine AS production
# RUN apk add --no-cache dumb-init postgresql-client wget

# RUN addgroup -g 1001 -S nodejs
# RUN adduser -S appuser -u 1001 -G nodejs

# WORKDIR /app/services/notes-services

# # Copy built service
# COPY --from=builder --chown=appuser:nodejs /app/services/notes-services ./

# # Copy shared module
# COPY --from=builder \
#   --chown=appuser:nodejs \
#   /app/node_modules/@microservices-practice/shared \
#   ./node_modules/@microservices-practice/shared

# # Entrypoint
# COPY services/notes-services/docker-entrypoint.sh ./docker-entrypoint.sh
# RUN chmod +x ./docker-entrypoint.sh

# USER appuser
# EXPOSE 3003

# ENTRYPOINT ["dumb-init", "--"]
# CMD ["./docker-entrypoint.sh"]


# ---------- BASE ----------
FROM node:20-alpine AS base
RUN apk add --no-cache dumb-init
WORKDIR /app


# ---------- INSTALL DEPENDENCIES ----------
FROM base AS deps

# Copy root workspace files
COPY package.json yarn.lock ./

# Copy workspace package.json files
COPY shared/package.json ./shared/
COPY services/notes-services/package.json ./services/notes-services/

# Install all workspace deps
RUN yarn install --frozen-lockfile


# ---------- BUILD ----------
FROM deps AS build

COPY . .

# Build shared first
RUN npm run build -w shared

# Generate Prisma client
RUN npx prisma generate --workspace=services/notes-services

# Build notes service
RUN npm run build -w services/notes-services


# ---------- DEVELOPMENT ----------
FROM deps AS development

COPY . .

WORKDIR /app/services/notes-services

EXPOSE 3003

CMD ["npm", "run", "dev"]


# ---------- PRODUCTION ----------
FROM node:20-alpine AS production
RUN apk add --no-cache dumb-init postgresql-client wget

RUN addgroup -S nodejs && adduser -S appuser -G nodejs

WORKDIR /app

COPY --from=build /app ./

WORKDIR /app/services/notes-services

USER appuser

EXPOSE 3003

ENTRYPOINT ["dumb-init", "--"]
CMD ["./docker-entrypoint.sh"]

