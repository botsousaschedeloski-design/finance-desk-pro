#!/bin/bash
set -e

echo "📦 Installing dependencies..."
npm install --save drizzle-orm postgres express cors openai pino body-parser
npm install --save-dev drizzle-kit typescript tsx @types/express @types/cors @types/node

echo "📁 Creating directories..."
mkdir -p artifacts/api-server/dist artifacts/cambio-chat-web/dist logs

echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Configure .env files"
echo "2. Run: pnpm db:push"
echo "3. Run: pnpm dev"