#!/bin/bash

set -e

echo "🚀 Finance Desk Pro - Deploy"
echo "=============================="

# Check Docker
if ! command -v docker &> /dev/null; then
  echo "❌ Docker não encontrado. Instale Docker primeiro."
  exit 1
fi

if ! command -v docker-compose &> /dev/null; then
  echo "❌ Docker Compose não encontrado."
  exit 1
fi

# Check OpenAI key
if [ -z "$OPENAI_API_KEY" ]; then
  echo "⚠️  OPENAI_API_KEY não definida no ambiente"
  echo "   Defina com: export OPENAI_API_KEY=sk-..."
fi

# Build and start
echo ""
echo "🔨 Buildando imagens..."
docker-compose -f docker-compose.prod.yml build

echo ""
echo "🌊 Subindo containers..."
docker-compose -f docker-compose.prod.yml up -d

echo ""
echo "⏳ Aguardando saúde dos serviços..."
sleep 10

# Check health
echo ""
echo "🔍 Verificando saúde..."
docker-compose -f docker-compose.prod.yml ps

echo ""
echo "✅ Deploy concluído!"
echo ""
echo "📍 Acesse:"
echo "   • Frontend: http://localhost"
echo "   • API: http://localhost:8080"
echo "   • Health: http://localhost:8080/api/healthz"
echo ""
echo "📊 Logs:"
echo "   docker-compose -f docker-compose.prod.yml logs -f"
echo ""
echo "🛑 Para parar:"
echo "   docker-compose -f docker-compose.prod.yml down"