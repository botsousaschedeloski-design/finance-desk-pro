#!/usr/bin/env bash

set -e

# ============================================
# 🌟 DEPLOY CLOUD AUTOMÁTICO — Finance Desk Pro
# Escolha: Railway (100% grátis) ou Render (90 dias)
# ============================================

PROJECT_DIR="/Users/botss/lobsterai/project/finance-desk-pro"
cd "$PROJECT_DIR"

echo "🌟 DEPLOY CLOUD AUTOMÁTICO"
echo "============================"
echo ""
echo "Escolha a plataforma de deploy:"
echo ""
echo "  1) 🚂 Railway (100% gratuito, PostgreSQL incluso)"
echo "  2) 🎨 Render (90 dias grátis, depois ~\$7/mês)"
echo ""
read -p "Opção [1-2]: " platform

case $platform in
  1)
    SCRIPT="deploy-railway-auto.sh"
    ;;
  2)
    SCRIPT="deploy-render-auto.sh"
    ;;
  *)
    echo -e "${RED}❌ Opção inválida${NC}"
    exit 1
    ;;
esac

# Verificar se script existe
if [ ! -f "$SCRIPT" ]; then
  echo -e "${RED}❌ Script $SCRIPT não encontrado${NC}"
  exit 1
fi

echo ""
echo "🚀 Iniciando deploy via $SCRIPT..."
echo ""
echo "⚠️  Pré-requisitos:"
echo "   - Você precisa ter tokens configurados em .deploy.env:"
echo "     * GITHUB_TOKEN (https://github.com/settings/tokens)"
echo "     * RAILWAY_TOKEN ou RENDER_API_KEY"
echo "     * OPENAI_API_KEY"
echo ""
read -p "Pressione ENTER para continuar ou Ctrl+C para cancelar..."

# Executar script
bash "$SCRIPT"