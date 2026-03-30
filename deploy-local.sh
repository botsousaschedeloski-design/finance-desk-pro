#!/bin/bash

set -e

echo "💻 Finance Desk Pro — Deploy Local (Sem Docker)"
echo "=================================================="

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "⚠️  Este modo usa PostgreSQL local ou em memória."
echo "   Para produção, use Docker ou serviço de cloud."

# 1. Verificar OPENAI_API_KEY
echo ""
echo "🔑 Verificando API Key..."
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
NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
  echo -e "${RED}❌ Node.js 18+ necessário (atual: $(node --version))${NC}"
  exit 1
fi
echo -e "${GREEN}✅ Node.js $(node --version)${NC}"

# 3. Verificar PostgreSQL
echo ""
echo "🐘 Verificando PostgreSQL..."
if command -v psql &> /dev/null; then
  echo -e "${GREEN}✅ PostgreSQL instalado${NC}"
  # Verificar se banco existe
  if ! psql -U finance_user -d finance_desk -c "SELECT 1" &>/dev/null; then
    echo -e "${YELLOW}⚠️  Banco finance_desk não encontrado. Criando...${NC}"
    # Tentar criar usuário e banco
    sudo -u postgres psql -c "CREATE USER finance_user WITH PASSWORD 'finance_pass';" 2>/dev/null || true
    sudo -u postgres psql -c "CREATE DATABASE finance_desk OWNER finance_user;" 2>/dev/null || true
    echo -e "${GREEN}✅ Banco criado${NC}"
  fi
else
  echo -e "${YELLOW}⚠️  PostgreSQL não encontrado.${NC}"
  echo "   Instale PostgreSQL ou use Docker:"
  echo "   brew install postgresql (macOS)"
  echo "   sudo apt-get install postgresql (Ubuntu)"
  echo ""
  read -p "Deseja tentar criar o banco mesmo assim? (s/n): " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    exit 1
  fi
fi

# 4. Aplicar migrations
echo ""
echo "🗄️  Aplicando migrations..."
npm run db:push

# 5. Build
echo ""
echo "🔨 Verificando build..."
if [ ! -d "artifacts/api-server/dist" ]; then
  echo "📦 Buildando API..."
  cd artifacts/api-server && npm run build && cd ../..
fi

if [ ! -d "artifacts/cambio-chat-web/dist" ]; then
  echo "🎨 Buildando Frontend..."
  cd artifacts/cambio-chat-web && npm run build && cd ../..
fi

# 6. Iniciar serviços
echo ""
echo "🚀 Iniciando serviços..."

# Iniciar API em background
echo "   • API na porta 8080..."
cd artifacts/api-server
if [ -d "dist" ]; then
  nohup node --enable-source-maps dist/index.mjs > ../../logs/api.log 2>&1 &
  API_PID=$!
else
  echo -e "${RED}❌ Build da API não encontrado. Rode: npm run build${NC}"
  exit 1
fi
cd ../..

# Servir frontend com nginx ou serve
echo "   • Frontend na porta 5173..."
cd artifacts/cambio-chat-web
if command -v npx &> /dev/null; then
  nohup npx serve -s dist -l 5173 > ../../logs/web.log 2>&1 &
  WEB_PID=$!
else
  # Fallback: usar Python simples
  if command -v python3 &> /dev/null; then
    cd dist
    nohup python3 -m http.server 5173 > ../../logs/web.log 2>&1 &
    WEB_PID=$!
    cd ../..
  else
    echo -e "${YELLOW}⚠️  Nenhum servidor HTTP encontrado. Use:${NC}"
    echo "   cd artifacts/cambio-chat-web/dist && npx serve -l 5173"
  fi
fi
cd ../..

# Salvar PIDs para parar depois
echo $API_PID > logs/api.pid
echo $WEB_PID > logs/web.pid

# 7. Health check
echo ""
echo "⏳ Aguardando serviços..."
sleep 3

# Test API
if curl -s http://localhost:8080/api/healthz > /dev/null; then
  echo -e "${GREEN}✅ API rodando em http://localhost:8080${NC}"
else
  echo -e "${YELLOW}⚠️  API ainda não respondeu. Logs:${NC}"
  echo "   tail -f logs/api.log"
fi

# Test Web
if curl -s http://localhost:5173 > /dev/null; then
  echo -e "${GREEN}✅ Frontend rodando em http://localhost:5173${NC}"
else
  echo -e "${YELLOW}⚠️  Frontend ainda não respondeu. Logs:${NC}"
  echo "   tail -f logs/web.log"
fi

echo ""
echo "========================================"
echo -e "${GREEN}✅ DEPLOY LOCAL CONCLUÍDO!${NC}"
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
echo "   ou: pkill -f 'node.*api-server' && pkill -f 'serve\\|http.server'"