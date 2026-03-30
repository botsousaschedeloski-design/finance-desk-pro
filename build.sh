#!/bin/bash

set -e

echo "🔨 Finance Desk Pro - Build"
echo "============================"

# Build API
echo ""
echo "📦 Buildando API..."
cd artifacts/api-server
npm run build
cd ../..

# Build Web
echo ""
echo "🎨 Buildando Frontend..."
cd artifacts/cambio-chat-web
npm run build
cd ../..

echo ""
echo "✅ Build concluído!"
echo ""
echo "Arquivos gerados:"
echo "  • API: artifacts/api-server/dist/"
echo "  • Web: artifacts/cambio-chat-web/dist/"
echo ""
echo "Próximo passo:"
echo "  ./deploy.sh"