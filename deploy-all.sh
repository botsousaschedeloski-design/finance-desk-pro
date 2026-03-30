#!/bin/bash

set -e

echo "🚀 Finance Desk Pro — Deploy Completo (Docker)"
echo "================================================"

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Verificar Docker
echo ""
echo "🐘 Verificando Docker..."
if ! command -v docker &> /dev/null; then
  echo -e "${RED}❌ Docker não encontrado.${NC}"
  echo "   Instale Docker Desktop: https://www.docker.com/products/docker-desktop"
  exit 1
fi

if ! command -v docker-compose &> /dev/null; then
  echo -e "${RED}❌ Docker Compose não encontrado.${NC}"
  exit 1
fi

echo -e "${GREEN}✅ Docker disponível${NC}"

# Verificar OPENAI_API_KEY
echo ""
echo "🔑 Verificando OPENAI_API_KEY..."
if [ -z "$OPENAI_API_KEY" ]; then
  echo -e "${YELLOW}⚠️  OPENAI_API_KEY não definida no ambiente${NC}"
  echo "   Defina com: export OPENAI_API_KEY='sk-sua-chave-openai'"
  echo ""
  read -p "Deseja definir agora? (s/n): " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Ss]$ ]]; then
    read -p "Cole sua OPENAI_API_KEY: " api_key
    export OPENAI_API_KEY="$api_key"
    echo ""
  else
    echo -e "${RED}❌ OPENAI_API_KEY é obrigatória para o chat${NC}"
    exit 1
  fi
fi

# 1. Build das imagens
echo ""
echo "🔨 Buildando imagens Docker..."
docker-compose -f docker-compose.prod.yml build

# 2. Subir serviços
echo ""
echo "🌊 Subindo containers..."
docker-compose -f docker-compose.prod.yml up -d

# 3. Aguardar saúde
echo ""
echo "⏳ Aguardando serviços ficarem saudáveis..."
sleep 5

# Verificar PostgreSQL
echo ""
echo "🐘 Verificando PostgreSQL..."
if docker-compose -f docker-compose.prod.yml ps | grep -q "finance-desk-db.*healthy"; then
  echo -e "${GREEN}✅ Banco de dados saudável${NC}"
else
  echo -e "${YELLOW}⚠️  Banco ainda não está healthy. Aguarde alguns segundos...${NC}"
  sleep 5
fi

# 4. Aplicar migrations (via container da API)
echo ""
echo "🗄️  Aplicando migrations..."
docker-compose -f docker-compose.prod.yml exec -T api npm run db:push || {
  echo -e "${YELLOW}⚠️  Migrations podem ter falhado. Verifique logs.${NC}"
}

# 5. Health check
echo ""
echo "🔍 Verificando saúde dos serviços..."

# API
if curl -s http://localhost:8080/api/healthz > /dev/null 2>&1; then
  echo -e "${GREEN}✅ API respondendo em http://localhost:8080${NC}"
else
  echo -e "${YELLOW}⚠️  API ainda não responde. Logs:${NC}"
  docker-compose -f docker-compose.prod.yml logs --tail=20 api
fi

# Web
if curl -s http://localhost > /dev/null 2>&1; then
  echo -e "${GREEN}✅ Frontend respondendo em http://localhost${NC}"
else
  echo -e "${YELLOW}⚠️  Frontend ainda não responde. Logs:${NC}"
  docker-compose -f docker-compose.prod.yml logs --tail=20 web
fi

# 6. Finalizar
echo ""
echo "========================================"
echo -e "${GREEN}✅ DEPLOY CONCLUÍDO!${NC}"
echo "========================================"
echo ""
echo "📍 URLs:"
echo "   • Frontend: http://localhost (ou http://localhost:80)"
echo "   • API:      http://localhost:8080"
echo "   • Health:   http://localhost:8080/api/healthz"
echo ""
echo "🔐 Login:"
echo "   • Usuário: operador1"
echo "   • Senha:   1234"
echo ""
echo "📊 Logs (em tempo real):"
echo "   docker-compose -f docker-compose.prod.yml logs -f"
echo ""
echo "🛑 Parar:"
echo "   docker-compose -f docker-compose.prod.yml down"
echo ""
echo "🔄 Reiniciar:"
echo "   docker-compose -f docker-compose.prod.yml restart"
echo ""
echo "🗄️  Banco de dados:"
echo "   docker-compose -f docker-compose.prod.yml exec postgres psql -U finance_user -d finance_desk"