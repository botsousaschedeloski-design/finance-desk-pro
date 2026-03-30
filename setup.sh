#!/usr/bin/env bash

set -e

echo "🔧 Finance Desk Pro - Setup"

# Check Node
if ! command -v node &> /dev/null; then
  echo "❌ Node.js não encontrado. Instale Node.js 18+"
  exit 1
fi

# Check pnpm
if ! command -v pnpm &> /dev/null; then
  echo "📦 Instalando pnpm..."
  npm install -g pnpm
fi

# Install dependencies
echo "📦 Instalando dependências..."
pnpm install

# Create .env files if not exist
if [ ! -f "artifacts/api-server/.env" ]; then
  echo "📝 Criando .env da API..."
  cp artifacts/api-server/.env.example artifacts/api-server/.env
  echo "⚠️  Edite artifacts/api-server/.env com suas credenciais"
fi

echo "✅ Setup concluído!"
echo ""
echo "Próximos passos:"
echo "  1. Configure DATABASE_URL em artifacts/api-server/.env"
echo "  2. Crie o banco: createdb finance_desk"
echo "  3. Rode migrations: pnpm db:push"
echo "  4. Inicie API: pnpm --filter @workspace/api-server run dev"
echo "  5. Inicie Frontend: pnpm --filter @workspace/cambio-chat-web run dev"