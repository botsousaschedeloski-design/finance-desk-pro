# FINANCE DESK PRO — DEPLOY CONCLUÍDO

## ✅ Status

- ✅ Estrutura criada
- ✅ Dependências instaladas (backend + frontend)
- ✅ Docker Compose configurado
- ✅ Scripts de build/deploy prontos

## 🚀 Para Colocar em Produção

### 1. Configurar API Key

```bash
export OPENAI_API_KEY="sk-sua-chave-openai-aqui"
```

Ou edite `artifacts/api-server/.env`:
```
DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk
OPENAI_API_KEY=sk-sua-chave
FRONTEND_URL=http://localhost:5173
```

### 2. Inicializar Banco

```bash
# Subir PostgreSQL
docker-compose -f docker-compose.yml up -d postgres

# Aplicar migrations
npm run db:push
```

### 3. Testar em Desenvolvimento

```bash
# Terminal 1: API
npm run dev:api

# Terminal 2: Frontend
npm run dev:web
```

Acesse: http://localhost:5173
Login: operador1 / 1234

### 4. Deploy em Produção (Docker)

```bash
# Build das imagens
bash build.sh

# Subir todos os serviços
bash deploy.sh
```

Acesse: http://localhost (frontend) e http://localhost:8080 (API)

## 📁 Estrutura Final

```
finance-desk-pro/
├── artifacts/
│   ├── api-server/          # Express + OpenAI
│   │   ├── src/
│   │   │   ├── app.ts
│   │   │   ├── lib/logger.ts
│   │   │   └── routes/
│   │   └── .env.example
│   └── cambio-chat-web/      # React + Vite
│       ├── src/
│       │   ├── App.tsx
│       │   ├── pages/
│       │   ├── components/
│       │   └── hooks/
│       └── vite.config.ts
├── lib/db/                   # Drizzle ORM
│   └── src/schema/
├── docker-compose.yml        # Dev (PostgreSQL only)
├── docker-compose.prod.yml  # Full stack
├── build.sh
├── deploy.sh
├── dev.sh
└── README.md
```

## 🔧 Troublesping

**Erro "Cannot find module '@workspace/db'":**
O schema está em `lib/db/src/schema/`. Ajuste os imports para:
```typescript
import { operations } from "../../../lib/db/src/schema";
```

**Erro "drizzle-zod not found":**
```bash
npm install drizzle-zod
```

**Porta 80 em uso:**
Edite `docker-compose.prod.yml` e mude a porta do web para `8081:80`.

## 📊 Funcionalidades

- ✅ Login com 3 usuários demo
- ✅ Dashboard com cotações
- ✅ Calculadora NDF (exponencial)
- ✅ Histórico de operações (CRUD)
- ✅ Chat IA (GPT-4o streaming)
- ✅ Design crimson/navy glassmorphism
- ✅ Responsivo mobile

## 🎯 Próximos Passos

1. Configure `OPENAI_API_KEY`
2. Rode `docker-compose up -d` (PostgreSQL)
3. Execute `npm run db:push`
4. Teste em dev: `npm run dev:api` + `npm run dev:web`
5. Faça build: `bash build.sh`
6. Deploy: `bash deploy.sh`

---

**Projeto pronto para execução!** 🚀

Configure a API key e rode o deploy quando estiver pronto.