#!/bin/bash

set -e

echo "🌐 Finance Desk Pro — Deploy Web"
echo "===================================="

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Verificar se está no diretório correto
if [ ! -f "package.json" ]; then
  echo -e "${RED}❌ Execute este script na raiz do projeto finance-desk-pro${NC}"
  exit 1
fi

# 1. Verificar OpenAI API Key
echo ""
echo "🔑 Verificando API Key..."
if [ -z "$OPENAI_API_KEY" ]; then
  if [ -f "artifacts/api-server/.env" ]; then
    source artifacts/api-server/.env 2>/dev/null || true
  fi
fi

if [ -z "$OPENAI_API_KEY" ]; then
  echo -e "${YELLOW}⚠️  OPENAI_API_KEY não definida${NC}"
  echo "   Defina com:"
  echo "   export OPENAI_API_KEY='sk-sua-chave-openai'"
  echo ""
  read -p "Deseja configurar agora? (s/n): " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Ss]$ ]]; then
    read -p "Cole sua OPENAI_API_KEY: " api_key
    echo "OPENAI_API_KEY=$api_key" > artifacts/api-server/.env
    echo "DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk" >> artifacts/api-server/.env
    echo "FRONTEND_URL=http://localhost:5173" >> artifacts/api-server/.env
    echo -e "${GREEN}✅ .env configurado${NC}"
  else
    echo -e "${RED}❌ A API key é obrigatória para o chat${NC}"
    exit 1
  fi
fi

echo -e "${GREEN}✅ API Key configurada${NC}"

# 2. Verificar Docker
echo ""
echo "🐘 Verificando Docker..."
if ! command -v docker &> /dev/null; then
  echo -e "${RED}❌ Docker não encontrado. Instale Docker primeiro.${NC}"
  exit 1
fi

if ! command -v docker-compose &> /dev/null; then
  echo -e "${RED}❌ Docker Compose não encontrado.${NC}"
  exit 1
fi

echo -e "${GREEN}✅ Docker disponível${NC}"

# 3. Subir PostgreSQL
echo ""
echo "🐘 Subindo PostgreSQL..."
docker-compose -f docker-compose.yml up -d postgres
sleep 3

# 4. Aplicar migrations
echo ""
echo "🗄️  Aplicando migrations..."
npm run db:push

# 5. Build (se necessário)
echo ""
echo "🔨 Verificando build..."
if [ ! -d "artifacts/api-server/dist" ] || [ ! -d "artifacts/cambio-chat-web/dist" ]; then
  echo "📦 Buildando aplicação..."
  bash build.sh
fi

# 6. Deploy completo
echo ""
echo "🚀 Iniciando deploy completo..."
docker-compose -f docker-compose.prod.yml down 2>/dev/null || true
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d

# 7. Health check
echo ""
echo "⏳ Aguardando serviços..."
sleep 10

# Test API
if curl -s http://localhost:8080/api/healthz > /dev/null; then
  echo -e "${GREEN}✅ API respondendo em http://localhost:8080${NC}"
else
  echo -e "${YELLOW}⚠️  API ainda não respondeu. Verifique logs:${NC}"
  echo "   docker-compose -f docker-compose.prod.yml logs -f api"
fi

# Test Web
if curl -s http://localhost > /dev/null; then
  echo -e "${GREEN}✅ Frontend respondendo em http://localhost${NC}"
else
  echo -e "${YELLOW}⚠️  Frontend ainda não respondeu. Verifique logs:${NC}"
  echo "   docker-compose -f docker-compose.prod.yml logs -f web"
fi

echo ""
echo "========================================"
echo -e "${GREEN}✅ DEPLOY CONCLUÍDO!${NC}"
echo "========================================"
echo ""
echo "📍 URLs:"
echo "   • Frontend: http://localhost"
echo "   • API:      http://localhost:8080"
echo "   • Health:   http://localhost:8080/api/healthz"
echo ""
echo "🔐 Login:"
echo "   • Usuário: operador1"
echo "   • Senha:   1234"
echo ""
echo "📊 Logs:"
echo "   docker-compose -f docker-compose.prod.yml logs -f"
echo ""
echo "🛑 Parar:"
echo "   docker-compose -f docker-compose.prod.yml down"
echo ""
echo "🔄 Reiniciar:"
echo "   docker-compose -f docker-compose.prod.yml restart"