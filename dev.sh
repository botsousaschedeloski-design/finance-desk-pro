#!/bin/bash

set -e

echo "🎯 Finance Desk Pro - Development"
echo "==================================="

# Check .env
if [ ! -f "artifacts/api-server/.env" ]; then
  echo "⚠️  Criando .env da API..."
  cp artifacts/api-server/.env.example artifacts/api-server/.env
  echo "⚠️  IMPORTANTE: Edite artifacts/api-server/.env com sua DATABASE_URL e OPENAI_API_KEY"
fi

# Start PostgreSQL with Docker
echo ""
echo "🐘 Iniciando PostgreSQL..."
docker-compose -f docker-compose.yml up -d postgres

# Wait for DB
echo ""
echo "⏳ Aguardando PostgreSQL..."
sleep 5

# Run migrations
echo ""
echo "🗄️  Aplicando migrations..."
npm run db:push

# Start API in background
echo ""
echo "🚀 Iniciando API..."
npm run dev:api &
API_PID=$!

# Start Web in background
echo ""
echo "🌐 Iniciando Frontend..."
npm run dev:web &
WEB_PID=$!

# Wait
echo ""
echo "✅ Sistema rodando em desenvolvimento!"
echo ""
echo "📍 URLs:"
echo "   • Frontend: http://localhost:5173"
echo "   • API: http://localhost:8080"
echo ""
echo "📋 Logs:"
echo "   API:   tail -f logs/api.log"
echo "   Web:   (no terminal do npm run dev:web)"
echo ""
echo "🛑 Para parar:"
echo "   kill $API_PID $WEB_PID"
echo "   docker-compose -f docker-compose.yml down"

# Wait for Ctrl+C
trap "kill $API_PID $WEB_PID 2>/dev/null; docker-compose -f docker-compose.yml down; exit 0" INT TERM
wait