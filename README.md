# 💱 Finance Desk Pro

Sistema profissional de operações de câmbio com IA integrada.

- **Frontend:** React + Vite + Tailwind CSS
- **Backend:** Express.js + OpenAI GPT-4o + Drizzle ORM
- **Database:** PostgreSQL
- **Design:** Glassmorphism crimson/navy

---

## 🚀 Deploy Rápido (Cloud Gratuita)

Escolha uma plataforma:

### 🚂 Railway (100% gratuito)

```bash
# 1. Commit e push no GitHub
git add .
git commit -m "Deploy to Railway"
git push

# 2. Acesse https://railway.app
#    New Project → Deploy from GitHub

# 3. Adicione variáveis:
#    OPENAI_API_KEY = sua-chave
#    NODE_ENV = production

# 4. Adicione PostgreSQL (gratuito)

# 5. Conecte API ao banco (DATABASE_URL automática)

# 6. Aguarde deploy e acesse:
#    https://seu-projeto.up.railway.app
```

**Guia completo:** `RAILWAY.md`

---

### 🎨 Render.com (90 dias grátis)

```bash
git add .
git commit -m "Deploy to Render"
git push
```

1. Acesse https://render.com → New Web Service
2. Conecte GitHub, selecione repo
3. Environment: Docker
4. Adicione PostgreSQL (90 dias grátis)
5. Configure variáveis:
   ```
   OPENAI_API_KEY = sk-...
   DATABASE_URL = postgresql://...
   FRONTEND_URL = https://seu-projeto.onrender.com
   ```
6. Health check path: `/api/healthz`

**Guia completo:** `RENDER.md`

---

## 📦 Estrutura do Projeto

```
finance-desk-pro/
├── artifacts/
│   ├── api-server/          # Express.js API
│   │   ├── src/
│   │   │   ├── routes/      # API endpoints
│   │   │   ├── lib/logger.ts
│   │   │   └── app.ts       # Entry point
│   │   └── .env.example
│   └── cambio-chat-web/      # React Frontend
│       ├── src/
│       │   ├── pages/       # Dashboard, Login, Chat, Operations
│       │   ├── components/
│       │   └── App.tsx
│       └── vite.config.ts
├── lib/db/                   # Drizzle ORM schema
├── docker-compose.cloud.yml # Docker compose para cloud
├── Dockerfile.api           # Multi-stage build API
├── Dockerfile.web           # Multi-stage build Frontend + Nginx
├── nginx.conf               # Config Nginx (SPA fallback)
└── Scripts:
    ├── deploy-all.sh        # Deploy Docker completo
    ├── deploy-simple.sh     # Deploy Node.js local
    └── prepare-cloud.sh     # Preparação para GitHub
```

---

## 🔧 Desenvolvimento Local

### Pré-requisitos

- Node.js 18+
- PostgreSQL (ou Docker)

### Setup

```bash
# 1. Instalar dependências
npm install
cd artifacts/api-server && npm install && cd ../..
cd artifacts/cambio-chat-web && npm install && cd ../..

# 2. Configurar .env
cp artifacts/api-server/.env.example artifacts/api-server/.env
# Edite com:
# DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk
# OPENAI_API_KEY=sk-...
# FRONTEND_URL=http://localhost:5173

# 3. Iniciar PostgreSQL
# macOS: brew services start postgresql
# Ubuntu: sudo systemctl start postgresql

# 4. Criar banco
createdb finance_desk 2>/dev/null || true
createuser finance_user 2>/dev/null || true
psql -c "ALTER USER finance_user WITH PASSWORD 'finance_pass';"
psql -c "GRANT ALL PRIVILEGES ON DATABASE finance_desk TO finance_user;"

# 5. Aplicar migrations
npm run db:push

# 6. Rodar em desenvolvimento
npm run dev:api   # API: http://localhost:8080
npm run dev:web   # Frontend: http://localhost:5173
```

---

## 🔐 Credenciais Demo

| Usuário   | Senha  | Permissões              |
|-----------|--------|-------------------------|
| operador1 | 1234   | Operador (básico)       |
| supervisor| 1234   | Supervisor (aprovações) |
| admin     | 1234   | Admin (total)           |

---

## 📚 Documentação

- `DEPLOY_CLOUD.md` — Guia geral de deploy em cloud
- `RAILWAY.md` — Deploy no Railway (gratuito)
- `RENDER.md` — Deploy no Render (90 dias grátis)
- `DEPLOY_STATUS.md` — Status e troubleshooting
- `PROJECT_SUMMARY.md` — Sumário executivo

---

## ⚙️ Variáveis de Ambiente

| Variável         | Obrigatório | Descrição                          |
|------------------|-------------|------------------------------------|
| `OPENAI_API_KEY` | ✅          | Chave da API OpenAI               |
| `DATABASE_URL`   | ✅          | Conexão PostgreSQL                |
| `FRONTEND_URL`   | ⚠️         | URL do frontend (para CORS)       |
| `NODE_ENV`       | ✅          | `production` ou `development`    |

---

## 🐛 Troubleshooting

### "Cannot find module drizzle-zod"
```bash
npm install drizzle-zod
```

### "Port 80 already in use"
No Docker Compose, altere `"80:80"` para `"8081:80"` no serviço `web`.

### Build falha (TypeScript)
Usamos `tsx` para transpilação em tempo real. Não é necessário build completo.
```bash
npm run dev:api  # usa tsx watch
```

### PostgreSQL connection refused
Verifique se PostgreSQL está rodando:
```bash
brew services start postgresql  # macOS
sudo systemctl start postgresql # Linux
```

---

## 🎯 Funcionalidades

### 👤 Sistema de Login
- Autenticação por sessão
- 3 níveis de acesso
- Proteção de rotas no frontend

### 📊 Dashboard
- Cotações de moedas em tempo real (simuladas)
- Gráficos interativos
- Resumo de posições

### 🧮 Calculadora NDF
- Cálculo de operações NDF
- Juros exponenciais
- Preview em tempo real

### 📝 Histórico de Operações
- CRUD completo
- Filtros por data, moeda, tipo
- Status: Pendente, Confirmada, Cancelada

### 🤖 Chat IA
- GPT-4o integrado
- Streaming de respostas
- Contexto de operações

---

## 📄 Licença

Proprietário — Uso interno.

---

**Pronto para deploy em minutos!** Escolha Railway ou Render e siga o guia. 🚀
