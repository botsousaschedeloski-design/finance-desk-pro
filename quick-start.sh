#!/bin/bash

set -e

echo "🚀 Finance Desk Pro - Inicialização Rápida"
echo "============================================"

# Check .env
if [ ! -f "artifacts/api-server/.env" ]; then
  echo "📝 Configurando .env da API..."
  cp artifacts/api-server/.env.example artifacts/api-server/.env
  echo "⚠️  Edite artifacts/api-server/.env com:"
  echo "   - DATABASE_URL"
  echo "   - OPENAI_API_KEY"
  echo ""
fi

# Start PostgreSQL
echo ""
echo "🐘 Iniciando PostgreSQL..."
docker-compose -f docker-compose.yml up -d postgres

# Wait for DB
echo "⏳ Aguardando banco..."
sleep 5

# Run migrations
echo ""
echo "🗄️  Aplicando migrations..."
npm run db:push

echo ""
echo "✅ Pronto para desenvolvimento!"
echo ""
echo "Para rodar:"
echo "  API:   npm run dev:api"
echo "  Web:   npm run dev:web"
echo ""
echo "Ou use o script:"
echo "  bash dev.sh"