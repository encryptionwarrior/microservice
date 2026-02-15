#!/bin/sh
set -e

echo "🚀 Starting Notes Service..."

# Wait for database to be ready
echo "⏳ Waiting for database..."
until pg_isready -h postgres -U microservices; do
  echo "Database is unavailable - sleeping"
  sleep 2
done

echo "✅ Database is ready!"

# Run Prisma migrations
echo "🔄 Running database migrations..."
npx prisma migrate deploy

# Start the application
echo "✨ Starting application..."
if [ "$NODE_ENV" = "production" ]; then
  exec node dist/index.js
else
  exec npm run dev
fi