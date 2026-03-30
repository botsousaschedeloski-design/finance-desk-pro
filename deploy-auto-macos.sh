#!/bin/bash

set -e

echo "💻 Finance Desk Pro — Deploy Automático (macOS)"
echo "=================================================="

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. Verificar OPENAI_API_KEY
echo ""
echo "🔑 Verificando OPENAI_API_KEY..."
if [ -z "$OPENAI_API_KEY" ]; then
  if [ -f "artifacts/api-server/.env" ]; then
    source artifacts/api-server/.env 2>/dev/null || true
  fi
fi

if [ -z "$OPENAI_API_KEY" ]; then
  echo -e "${YELLOW}⚠️  OPENAI_API_KEY não definida${NC}"
  read -p "Cole sua OPENAI_API_KEY: " api_key
  mkdir -p artifacts/api-server
  echo "DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk" > artifacts/api-server/.env
  echo "OPENAI_API_KEY=$api_key" >> artifacts/api-server/.env
  echo "FRONTEND_URL=http://localhost:5173" >> artifacts/api-server/.env
  echo -e "${GREEN}✅ .env configurado${NC}"
else
  echo -e "${GREEN}✅ API Key encontrada${NC}"
fi

# 2. Verificar Node.js
echo ""
echo "📦 Verificando Node.js..."
if ! command -v node &> /dev/null; then
  echo -e "${RED}❌ Node.js não encontrado. Instale Node.js 18+${NC}"
  exit 1
fi
echo -e "${GREEN}✅ Node.js $(node --version)${NC}"

# 3. Instalar/Verificar PostgreSQL (macOS)
echo ""
echo "🐘 Verificando PostgreSQL..."

if command -v psql &> /dev/null; then
  echo -e "${GREEN}✅ PostgreSQL já instalado${NC}"
else
  echo -e "${YELLOW}⚠️  PostgreSQL não encontrado. Instalando via Homebrew...${NC}"
  
  if ! command -v brew &> /dev/null; then
    echo -e "${RED}❌ Homebrew não encontrado. Instale primeiro: https://brew.sh${NC}"
    exit 1
  fi
  
  brew install postgresql
  brew services start postgresql
  
  # Aguardar iniciar
  sleep 3
  
  # Configurar banco
  echo "   Configurando banco de dados..."
  createdb finance_desk 2>/dev/null || true
  createuser -s finance_user 2>/dev/null || true
  psql -c "ALTER USER finance_user WITH PASSWORD 'finance_pass';" 2>/dev/null || true
  psql -c "GRANT ALL PRIVILEGES ON DATABASE finance_desk TO finance_user;" 2>/dev/null || true
  
  echo -e "${GREEN}✅ PostgreSQL instalado e configurado${NC}"
fi

# 4. Instalar dependências
echo ""
echo "📦 Instalando dependências..."
if [ ! -d "node_modules" ]; then
  npm install
fi
if [ ! -d "artifacts/api-server/node_modules" ]; then
  (cd artifacts/api-server && npm install)
fi
if [ ! -d "artifacts/cambio-chat-web/node_modules" ]; then
  (cd artifacts/cambio-chat-web && npm install)
fi

# 5. Aplicar migrations
echo ""
echo "🗄️  Aplicando migrations..."
npm run db:push

# 6. Build
echo ""
echo "🔨 Buildando aplicação..."
( cd artifacts/api-server && npm run build )
( cd artifacts/cambio-chat-web && npm run build )
echo -e "${GREEN}✅ Build concluído${NC}"

# 7. Iniciar serviços
echo ""
echo "🚀 Iniciando serviços..."

mkdir -p logs

# API
echo "   • API na porta 8080..."
cd artifacts/api-server
nohup node --enable-source-maps dist/index.mjs > ../../logs/api.log 2>&1 &
API_PID=$!
cd ../..
echo $API_PID > logs/api.pid

# Frontend
echo "   • Frontend na porta 5173..."
cd artifacts/cambio-chat-web
if command -v npx &> /dev/null; then
  nohup npx serve -s dist -l 5173 > ../../logs/web.log 2>&1 &
  WEB_PID=$!
else
  if command -v python3 &> /dev/null; then
    cd dist
    nohup python3 -m http.server 5173 > ../../logs/web.log 2>&1 &
    WEB_PID=$!
    cd ../..
  else
    echo -e "${RED}❌ Nenhum servidor HTTP disponível${NC}"
    exit 1
  fi
fi
cd ../..
echo $WEB_PID > logs/web.pid

# 8. Health check
echo ""
echo "⏳ Aguardando serviços..."
sleep 5

API_OK=false
WEB_OK=false

if curl -s http://localhost:8080/api/healthz > /dev/null 2>&1; then
  echo -e "${GREEN}✅ API rodando em http://localhost:8080${NC}"
  API_OK=true
else
  echo -e "${YELLOW}⚠️  API ainda não responde${NC}"
fi

if curl -s http://localhost:5173 > /dev/null 2>&1; then
  echo -e "${GREEN}✅ Frontend rodando em http://localhost:5173${NC}"
  WEB_OK=true
else
  echo -e "${YELLOW}⚠️  Frontend ainda não responde${NC}"
fi

# 9. Finalizar
echo ""
echo "========================================"
if $API_OK && $WEB_OK; then
  echo -e "${GREEN}✅ SISTEMA RODANDO COM SUCESSO!${NC}"
else
  echo -e "${YELLOW}⚠️  SISTEMA PARCIALMENTE RODANDO${NC}"
fi
echo "========================================"
echo ""
echo "📍 URLs:"
echo "   • Frontend: http://localhost:5173"
echo "   • API:      http://localhost:8080"
echo ""
echo "🔐 Login: operador1 / 1234"
echo ""
echo "📊 Logs:"
echo "   API:   tail -f logs/api.log"
echo "   Web:   tail -f logs/web.log"
echo ""
echo "🛑 Parar:"
echo "   kill \$(cat logs/api.pid) \$(cat logs/web.pid)"
echo ""
echo "🔄 Reiniciar:"
echo "   bash deploy-simple.sh"