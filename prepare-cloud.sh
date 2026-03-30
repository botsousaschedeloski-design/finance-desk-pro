#!/bin/bash

set -e

echo "☁️  Finance Desk Pro — Preparação para Deploy em Cloud"
echo "========================================================="

# Verificar se está no diretório correto
if [ ! -f "package.json" ]; then
  echo "❌ Execute na raiz do projeto finance-desk-pro"
  exit 1
fi

# 1. Verificar git
echo ""
echo "🔧 Verificando git..."
if ! command -v git &> /dev/null; then
  echo "❌ Git não encontrado. Instale: https://git-scm.com"
  exit 1
fi

# 2. Verificar se já é um repositório
if [ ! -d ".git" ]; then
  echo "📦 Inicializando repositório git..."
  git init
  git add .
  git commit -m "chore: initial commit for cloud deployment"
else
  echo "✅ Repositório git já existe"
fi

# 3. Verificar arquivos críticos
echo ""
echo "📁 Verificando arquivos de deploy..."

CRITICAL_FILES=(
  "Dockerfile.api"
  "Dockerfile.web"
  "docker-compose.prod.yml"
  "nginx.conf"
  "artifacts/api-server/package.json"
  "artifacts/cambio-chat-web/package.json"
)

for file in "${CRITICAL_FILES[@]}"; do
  if [ ! -f "$file" ]; then
    echo "❌ Faltando: $file"
    exit 1
  fi
done

echo "✅ Todos os arquivos de deploy presentes"

# 4. Verificar .env.example
echo ""
echo "🔑 Verificando configuração OPENAI_API_KEY..."
if [ ! -f "artifacts/api-server/.env.example" ]; then
  echo "❌ .env.example não encontrado. Crie primeiro."
  exit 1
fi

# 5. Build local (opcional, mas recomendado testar primeiro)
echo ""
read -p "Deseja fazer um build local de teste? (s/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
  echo "🔨 Buildando..."
  bash build.sh || {
    echo "⚠️  Build falhou. Verifique os erros acima."
    echo "   Você pode continuar mesmo assim (cloud pode compilar)."
    read -p "Continuar? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
      exit 1
    fi
  }
fi

# 6. Instruções para GitHub
echo ""
echo "========================================"
echo "✅ PRONTO PARA DEPLOY EM CLOUD!"
echo "========================================"
echo ""
echo "📦 Passo a passo:"
echo ""
echo "1. Crie um repositório no GitHub:"
echo "   https://github.com/new"
echo "   Nome: finance-desk-pro (ou outro)"
echo ""
echo "2. Envie o código:"
echo "   git remote add origin https://github.com/SEU_USER/finance-desk-pro.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "3. Escolha a plataforma de deploy:"
echo ""
echo "   🚂 Railway (recomendado):"
echo "   • Acesse: https://railway.app"
echo "   • New Project → Deploy from GitHub repo"
echo "   • Selecione seu repositório"
echo "   • Adicione variáveis (veja DEPLOY_CLOUD.md)"
echo ""
echo "   🎨 Render:"
echo "   • Acesse: https://render.com"
echo "   • New Web Service → Conecte GitHub"
echo "   • Config conforme DEPLOY_CLOUD.md"
echo ""
echo "4. Após deploy, você receberá uma URL como:"
echo "   • https://finance-desk-pro.up.railway.app"
echo "   • https://finance-desk-pro.onrender.com"
echo ""
echo "5. Acesse a URL e faça login:"
echo "   • Usuário: operador1"
echo "   • Senha: 1234"
echo ""
echo "📚 Documentação completa:"
echo "   cat DEPLOY_CLOUD.md"
echo ""
echo "🆘 Problemas? Verifique:"
echo "   • Logs no dashboard da plataforma"
echo "   • OPENAI_API_KEY configurada"
echo "   • PostgreSQL provisionado"
echo ""
echo "Boa sorte! 🚀"