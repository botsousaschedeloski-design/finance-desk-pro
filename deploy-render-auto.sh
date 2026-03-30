#!/usr/bin/env bash

set -e

# ============================================
# 🎨 DEPLOY AUTOMÁTICO NO RENDER — Finance Desk Pro
# ============================================

PROJECT_DIR="/Users/botss/lobsterai/project/finance-desk-pro"
cd "$PROJECT_DIR"

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "🎨 DEPLOY AUTOMÁTICO NO RENDER"
echo "================================"

# 1. Carregar configurações
if [ -f ".deploy.env" ]; then
  set -a
  source .deploy.env
  set +a
fi

# 2. Verificar OPENAI_API_KEY
if [ -z "$OPENAI_API_KEY" ]; then
  echo -e "${RED}❌ OPENAI_API_KEY não definida${NC}"
  exit 1
fi

# 3. Criar .env da aplicação
if [ ! -f "artifacts/api-server/.env" ]; then
  mkdir -p artifacts/api-server
  cat > artifacts/api-server/.env << EOF
DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk
OPENAI_API_KEY=$OPENAI_API_KEY
FRONTEND_URL=http://localhost:5173
NODE_ENV=production
EOF
fi

# 4. Configurar Git
git config user.name "OpenClaw Deploy" || true
git config user.email "deploy@openclaw.ai" || true

# 5. GitHub
if [ -z "$GITHUB_USER" ]; then
  GITHUB_USER=$(git config --global user.name 2>/dev/null || echo "$(whoami)")
fi
read -p "Username GitHub [$GITHUB_USER]: " gh_user
GITHUB_USER=${gh_user:-$GITHUB_USER}

if [ -z "$GITHUB_TOKEN" ]; then
  echo -e "${RED}❌ GITHUB_TOKEN necessário${NC}"
  exit 1
fi

REPO_NAME="finance-desk-pro"

echo ""
echo "📦 Criando repositório GitHub..."
curl -s -X POST -H "Authorization: token $GITHUB_TOKEN" \
  -d "{\"name\":\"$REPO_NAME\",\"private\":false}" \
  "https://api.github.com/user/repos" > /dev/null 2>&1 || true

git add -A
git commit -m "chore: auto-deploy $(date +%Y-%m-%d\ %H:%M)" 2>/dev/null || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://$GITHUB_USER:$GITHUB_TOKEN@github.com/$GITHUB_USER/$REPO_NAME.git"
git branch -M main
git push -u origin main --force

echo "✅ Repositório: https://github.com/$GITHUB_USER/$REPO_NAME"

# 6. Verificar Render token
echo ""
echo "🎨 Verificando Render token..."
if [ -z "$RENDER_API_KEY" ]; then
  echo -e "${RED}❌ RENDER_API_KEY não definido${NC}"
  echo "   1. Acesse https://render.com"
  echo "   2. Account → API Keys → Create API Key"
  echo "   3. Adicione ao .deploy.env: RENDER_API_KEY=xxxx"
  exit 1
fi

# 7. Criar Web Service no Render
echo "   Criando Web Service..."

# Obter owner ID
OWNER_ID=$(curl -s -H "Authorization: Bearer $RENDER_API_KEY" \
  "https://api.render.com/v1/owners" | python3 -c "import sys, json; print(json.load(sys.stdin)[0]['id'])" 2>/dev/null)

if [ -z "$OWNER_ID" ]; then
  echo -e "${RED}❌ Falha obter Render owner${NC}"
  exit 1
fi

# Criar serviço
SERVICE_DATA=$(cat <<EOF
{
  "autoDeploy": "yes",
  "envVars": [
    {"key": "OPENAI_API_KEY", "value": "$OPENAI_API_KEY"},
    {"key": "NODE_ENV", "value": "production"},
    {"key": "FRONTEND_URL", "value": "https://$REPO_NAME.onrender.com"}
  ],
  "healthCheckPath": "/api/healthz",
  "name": "$REPO_NAME",
  "ownerId": "$OWNER_ID",
  "plan": "free",
  "repo": "$GITHUB_USER/$REPO_NAME",
  "type": "web",
  "env": "docker",
  "branch": "main"
}
EOF
)

SERVICE_RESPONSE=$(curl -s -X POST -H "Authorization: Bearer $RENDER_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$SERVICE_DATA" \
  "https://api.render.com/v1/services")

SERVICE_ID=$(echo "$SERVICE_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin).get('id', ''))" 2>/dev/null)

if [ -z "$SERVICE_ID" ]; then
  echo -e "${RED}❌ Falha criar Web Service${NC}"
  echo "   Response: $SERVICE_RESPONSE"
  exit 1
fi

echo "   ✅ Web Service criado (ID: $SERVICE_ID)"

# 8. Criar PostgreSQL
echo ""
echo "🐘 Criando PostgreSQL..."

PG_DATA=$(cat <<EOF
{
  "database": "finance_desk",
  "ownerId": "$OWNER_ID",
  "plan": "free",
  "name": "${REPO_NAME}-db"
}
EOF
)

PG_RESPONSE=$(curl -s -X POST -H "Authorization: Bearer $RENDER_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$PG_DATA" \
  "https://api.render.com/v1/databases")

PG_ID=$(echo "$PG_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin).get('id', ''))" 2>/dev/null)

if [ -z "$PG_ID" ]; then
  echo "   ⚠️  PostgreSQL pode já existir"
else
  echo "   ✅ PostgreSQL criado (ID: $PG_ID)"
  
  # Aguardar e obter connection string
  echo "   Aguardando provisionamento (30s)..."
  sleep 30
  
  DB_URI=$(curl -s -H "Authorization: Bearer $RENDER_API_KEY" \
    "https://api.render.com/v1/databases/$PG_ID" | \
    python3 -c "import sys, json; data = json.load(sys.stdin); print(data.get('connectionString', ''))" 2>/dev/null || echo "")
  
  if [ -n "$DB_URI" ]; then
    # Adicionar DATABASE_URL ao serviço
    curl -s -X PATCH -H "Authorization: Bearer $RENDER_API_KEY" \
      -H "Content-Type: application/json" \
      -d "{\"envVars\": [{\"key\": \"DATABASE_URL\", \"value\": \"$DB_URI\"}]}" \
      "https://api.render.com/v1/services/$SERVICE_ID" > /dev/null
    echo "   ✅ DATABASE_URL configurado"
  fi
fi

# 9. Resultado
echo ""
echo "⏳ Aguardando deploy inicial (10-15 minutos)..."
sleep 20

SERVICE_URL="https://$REPO_NAME.onrender.com"

echo ""
echo "========================================"
echo -e "${GREEN}✅ DEPLOY INICIADO NO RENDER!${NC}"
echo "========================================"
echo ""
echo "📍 URL: $SERVICE_URL"
echo ""
echo "🔍 Health: $SERVICE_URL/api/healthz"
echo ""
echo "🔐 Login: operador1 / 1234"
echo ""
echo "📊 Dashboard:"
echo "   https://dashboard.render.com/services/$SERVICE_ID"
echo ""
echo "⏱️  Primeiro deploy: 10-15 min (build + provisionamento)"
echo "   Verifique logs no dashboard."
echo ""
echo "💾 PostgreSQL: Free tier (90 dias), depois ~$7/mês"
echo ""
echo "🔄 Futuros deploys: git push origin main"