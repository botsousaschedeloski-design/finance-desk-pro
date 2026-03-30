#!/bin/bash

set -e

echo "💻 Finance Desk Pro — Deploy Simples (Apenas Node.js)"
echo "=========================================================="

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

# 3. Verificar/Instalar dependências
echo ""
echo "📦 Verificando dependências..."
if [ ! -d "node_modules" ]; then
  echo "   Instalando dependências da raiz..."
  npm install
fi

if [ ! -d "artifacts/api-server/node_modules" ]; then
  echo "   Instalando dependências da API..."
  cd artifacts/api-server && npm install && cd ../..
fi

if [ ! -d "artifacts/cambio-chat-web/node_modules" ]; then
  echo "   Instalando dependências do Frontend..."
  cd artifacts/cambio-chat-web && npm install && cd ../..
fi

# 4. Verificar PostgreSQL
echo ""
echo "🐘 Verificando PostgreSQL..."
if command -v psql &> /dev/null; then
  echo -e "${GREEN}✅ PostgreSQL instalado${NC}"
  
  # Verificar se banco existe
  if ! psql -U finance_user -d finance_desk -c "SELECT 1" &>/dev/null; then
    echo -e "${YELLOW}⚠️  Banco finance_desk não encontrado. Criando...${NC}"
    # Tentar criar usuário e banco (pode precisar de sudo)
    if sudo -u postgres psql -c "CREATE USER finance_user WITH PASSWORD 'finance_pass';" 2>/dev/null; then
      echo "   ✅ Usuário finance_user criado"
    fi
    if sudo -u postgres psql -c "CREATE DATABASE finance_desk OWNER finance_user;" 2>/dev/null; then
      echo "   ✅ Banco finance_desk criado"
    fi
  fi
else
  echo -e "${YELLOW}⚠️  PostgreSQL não encontrado.${NC}"
  echo "   Para usar este sistema, instale PostgreSQL:"
  echo "   • macOS: brew install postgresql"
  echo "   • Ubuntu: sudo apt-get install postgresql"
  echo "   • Windows: baixe em https://www.postgresql.org/download/windows/"
  echo ""
  read -p "Deseja continuar mesmo assim? (O banco será necessário) (s/n): " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    exit 1
  fi
fi

# 5. Aplicar migrations
echo ""
echo "🗄️  Aplicando migrations..."
cd artifacts/api-server
if [ -d "dist" ]; then
  # Se já tem build, usar o built
  node dist/index.mjs &
  API_PID=$!
  sleep 3
  kill $API_PID 2>/dev/null || true
  wait $API_PID 2>/dev/null || true
fi
cd ../..

npm run db:push || {
  echo -e "${YELLOW}⚠️  Migrations podem ter falhado. Verifique logs.${NC}"
}

# 6. Build
echo ""
echo "🔨 Buildando aplicação..."
cd artifacts/api-server
npm run build
cd ../..

cd artifacts/cambio-chat-web
npm run build
cd ../..

echo -e "${GREEN}✅ Build concluído${NC}"

# 7. Iniciar serviços
echo ""
echo "🚀 Iniciando serviços..."

# Criar diretório de logs
mkdir -p logs

# Iniciar API
echo "   • API na porta 8080..."
cd artifacts/api-server
nohup node --enable-source-maps dist/index.mjs > ../../logs/api.log 2>&1 &
API_PID=$!
cd ../..
echo $API_PID > logs/api.pid

# Iniciar Frontend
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
    echo -e "${RED}❌ Nenhum servidor HTTP disponível (npx ou python3)${NC}"
    exit 1
  fi
fi
cd ../..
echo $WEB_PID > logs/web.pid

# 8. Health check
echo ""
echo "⏳ Aguardando serviços..."
sleep 5

# Test API
if curl -s http://localhost:8080/api/healthz > /dev/null 2>&1; then
  echo -e "${GREEN}✅ API rodando em http://localhost:8080${NC}"
else
  echo -e "${YELLOW}⚠️  API ainda não responde. Verifique:${NC}"
  echo "   tail -f logs/api.log"
fi

# Test Web
if curl -s http://localhost:5173 > /dev/null 2>&1; then
  echo -e "${GREEN}✅ Frontend rodando em http://localhost:5173${NC}"
else
  echo -e "${YELLOW}⚠️  Frontend ainda não responde. Verifique:${NC}"
  echo "   tail -f logs/web.log"
fi

# 9. Finalizar
echo ""
echo "========================================"
echo -e "${GREEN}✅ SISTEMA RODANDO!${NC}"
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
echo "   ./deploy-simple.sh  (este mesmo script)"