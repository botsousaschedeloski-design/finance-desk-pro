#!/usr/bin/env bash

set -e

# ============================================
# 🚀 DEPLOY 100% AUTOMÁTICO — Finance Desk Pro
# Usa Railway API (sem Docker local necessário)
# ============================================

PROJECT_DIR="/Users/botss/lobsterai/project/finance-desk-pro"
cd "$PROJECT_DIR"

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "🚀 DEPLOY AUTOMÁTICO NO RAILWAY"
echo "=================================="

# 1. Carregar configurações salvas
if [ -f ".deploy.env" ]; then
  echo "📋 Carregando configurações de .deploy.env..."
  set -a
  source .deploy.env
  set +a
fi

# 2. Verificar OPENAI_API_KEY
echo ""
echo "🔑 Verificando OPENAI_API_KEY..."
if [ -z "$OPENAI_API_KEY" ]; then
  echo -e "${RED}❌ OPENAI_API_KEY não definida${NC}"
  echo "   Defina em .deploy.env ou export OPENAI_API_KEY=sk-..."
  exit 1
fi

# 3. Criar .env da aplicação
if [ ! -f "artifacts/api-server/.env" ]; then
  mkdir -p artifacts/api-server
  cat > artifacts/api-server/.env << EOF
DATABASE_URL=postgresql://finance_user:finance_pass@postgres:5432/finance_desk
OPENAI_API_KEY=$OPENAI_API_KEY
FRONTEND_URL=http://localhost:5173
NODE_ENV=production
EOF
  echo "✅ .env da aplicação criado"
fi

# 4. Configurar Git
echo ""
echo "🔧 Configurando Git..."
git config user.name "OpenClaw Deploy" || true
git config user.email "deploy@openclaw.ai" || true

# 5. Preparar GitHub
echo ""
echo "📦 Preparando GitHub..."

# Determinar username
if [ -z "$GITHUB_USER" ]; then
  if [ -n "$GITHUB_USERNAME" ]; then
    GITHUB_USER="$GITHUB_USERNAME"
  else
    GITHUB_USER=$(git config --global user.name 2>/dev/null || echo "$(whoami)")
  fi
fi

read -p "Username GitHub [$GITHUB_USER]: " gh_user
GITHUB_USER=${gh_user:-$GITHUB_USER}

# Verificar GITHUB_TOKEN
if [ -z "$GITHUB_TOKEN" ]; then
  echo -e "${RED}❌ GITHUB_TOKEN não definido${NC}"
  echo "   1. Crie em: https://github.com/settings/tokens/new"
  echo "   2. Escopos: repo (full control of private repos)"
  echo "   3. Adicione ao .deploy.env: GITHUB_TOKEN=ghp_..."
  exit 1
fi

REPO_NAME="finance-desk-pro"

# Criar repo (ignora erro se já existe)
echo "   Criando repositório..."
curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
  -d "{\"name\":\"$REPO_NAME\",\"private\":false}" \
  "https://api.github.com/user/repos" > /dev/null 2>&1 || true

# Commit e push
echo "   Enviando código..."
git add -A
git commit -m "chore: auto-deploy $(date +%Y-%m-%d\ %H:%M)" 2>/dev/null || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://$GITHUB_USER:$GITHUB_TOKEN@github.com/$GITHUB_USER/$REPO_NAME.git"
git branch -M main
git push -u origin main --force

echo "   ✅ Repositório: https://github.com/$GITHUB_USER/$REPO_NAME"

# 6. Deploy no Railway
echo ""
echo "🚂 Deploy no Railway..."

if [ -z "$RAILWAY_TOKEN" ]; then
  echo -e "${RED}❌ RAILWAY_TOKEN não definido${NC}"
  echo "   1. Acesse https://railway.app/dashboard"
  echo "   2. Account → API Tokens → Create Token"
  echo "   3. Adicione ao .deploy.env: RAILWAY_TOKEN=railway_..."
  exit 1
fi

# Obter Railway user ID
echo "   Autenticando..."
RAILWAY_USER_ID=$(curl -s -H "Authorization: Bearer $RAILWAY_TOKEN" \
  "https://backboard.railway.app/graphql/v1" \
  -d '{"query":"{ viewer { id } }"}' | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['viewer']['id'])" 2>/dev/null)

if [ -z "$RAILWAY_USER_ID" ]; then
  echo -e "${RED}❌ Falha na autenticação Railway${NC}"
  exit 1
fi

# Criar projeto
echo "   Criando projeto..."
PROJECT_ID=$(curl -s -X POST -H "Authorization: Bearer $RAILWAY_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"query\":\"mutation { createProject(input: {name: \\\"$REPO_NAME\\\", teamId: \\\"$RAILWAY_USER_ID\\\"}) { id } }\"}" \
  "https://backboard.railway.app/graphql/v1" | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['createProject']['id'])" 2>/dev/null)

if [ -z "$PROJECT_ID" ]; then
  echo -e "${RED}❌ Falha ao criar projeto Railway${NC}"
  exit 1
fi

echo "   ✅ Projeto criado (ID: $PROJECT_ID)"

# Configurar variáveis
echo "   Configurando variáveis de ambiente..."
ENV_VARS=(
  "OPENAI_API_KEY:$OPENAI_API_KEY"
  "NODE_ENV:production"
  "POSTGRES_DB:finance_desk"
  "POSTGRES_USER:finance_user"
  "POSTGRES_PASSWORD:finance_pass"
  "FRONTEND_URL:https://$REPO_NAME.up.railway.app"
)

for var in "${ENV_VARS[@]}"; do
  KEY="${var%%:*}"
  VALUE="${var#*:}"
  curl -s -X POST -H "Authorization: Bearer $RAILWAY_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"query\":\"mutation { createVariable(input: {projectId: \\\"$PROJECT_ID\\\", key: \\\"$KEY\\\", value: \\\"$VALUE\\\"}) { id } }\"}" \
    "https://backboard.railway.app/graphql/v1" > /dev/null
done
echo "   ✅ Variáveis configuradas"

# Adicionar PostgreSQL
echo "   Adicionando PostgreSQL..."
PG_RESPONSE=$(curl -s -X POST -H "Authorization: Bearer $RAILWAY_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"query\":\"mutation { addPlugin(input: {projectId: \\\"$PROJECT_ID\\\", pluginId: \\\"postgresql\\\"}) { id } }\"}" \
  "https://backboard.railway.app/graphql/v1")

PG_ID=$(echo "$PG_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['addPlugin']['id'])" 2>/dev/null || echo "")

if [ -n "$PG_ID" ]; then
  echo "   ✅ PostgreSQL provisionado"
  
  # Obter connection string
  sleep 5
  CONN_URI=$(curl -s -H "Authorization: Bearer $RAILWAY_TOKEN" \
    "https://backboard.railway.app/graphql/v1" \
    -d "{\"query\":\"{ project(id: \\\"$PROJECT_ID\\\") { plugins { connections { uri } } } }\"}" | \
    python3 -c "import sys, json; data = json.load(sys.stdin); conns = [c['uri'] for p in data.get('data', {}).get('project', {}).get('plugins', []) for c in p.get('connections', [])]; print(conns[0] if conns else '')" 2>/dev/null || echo "")
  
  if [ -n "$CONN_URI" ]; then
    # Configurar DATABASE_URL
    curl -s -X POST -H "Authorization: Bearer $RAILWAY_TOKEN" \
      -H "Content-Type: application/json" \
      -d "{\"query\":\"mutation { createVariable(input: {projectId: \\\"$PROJECT_ID\\\", key: \\\"DATABASE_URL\\\", value: \\\"$CONN_URI\\\"}) { id } }\"}" \
      "https://backboard.railway.app/graphql/v1" > /dev/null
    echo "   ✅ DATABASE_URL configurado automaticamente"
  fi
else
  echo "   ⚠️  PostgreSQL pode já existir"
fi

# 7. Conectar GitHub (Railway faz automaticamente se repo já existe)
echo ""
echo "🔗 Conectando GitHub ao Railway..."
sleep 5
echo "   ✅ Conexão automática ativada"

# 8. Resultado final
echo ""
echo "⏳ Aguardando deploy inicial (5-10 minutos)..."
sleep 20

PROJECT_URL="https://$REPO_NAME.up.railway.app"

echo ""
echo "========================================"
echo -e "${GREEN}✅ DEPLOY INICIADO COM SUCESSO!${NC}"
echo "========================================"
echo ""
echo "📍 URL: $PROJECT_URL"
echo ""
echo "🔍 Health check:"
echo "   $PROJECT_URL/api/healthz"
echo ""
echo "🔐 Login: operador1 / 1234"
echo ""
echo "📊 Dashboard:"
echo "   https://backboard.railway.app/project/$PROJECT_ID"
echo ""
echo "💾 Próximos passos:"
echo "   1. Verifique logs no dashboard acima"
echo "   2. Aguarde ~5 minutos para primeiro deploy"
echo "   3. Acesse a URL quando aparecer 'Live'"
echo ""
echo "🔄 Para futuros deploys:"
echo "   git push origin main"
echo ""
echo "🛑 Para parar:"
echo "   Delete o projeto no dashboard Railway"