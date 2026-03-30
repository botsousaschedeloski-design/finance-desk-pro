#!/bin/bash

echo "📦 Finance Desk Pro - Instalação de Dependências"
echo "================================================"

# Instalar dependências do backend (raiz)
echo ""
echo "🔧 Instalando backend (API Server)..."
npm install --save drizzle-orm postgres express cors openai pino body-parser
npm install --save-dev drizzle-kit typescript tsx @types/express @types/cors @types/node

# Instalar dependências do frontend
echo ""
echo "🎨 Instalando frontend (React + Vite)..."
cd artifacts/cambio-chat-web
npm install react react-dom wouter @tanstack/react-query framer-motion lucide-react date-fns react-hook-form zod clsx class-variance-authority tailwind-merge @radix-ui/react-tooltip @radix-ui/react-toast recharts sonner react-markdown remark-gfm
npm install -D vite @vitejs/plugin-react typescript tsx @types/react @types/react-dom

cd ../..

echo ""
echo "✅ Instalação concluída!"
echo ""
echo "Próximos passos:"
echo "  1. Configure artifacts/api-server/.env"
echo "  2. Rode: docker-compose up -d"
echo "  3. Rode: pnpm db:push  (ou npm run db:push)"
echo "  4. Rode: npm run dev:api"
echo "  5. Em outro terminal: npm run dev:web"