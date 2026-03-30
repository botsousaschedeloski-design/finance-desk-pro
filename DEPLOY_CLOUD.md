# 🚀 DEPLOY EM CLOUD GRATUITA — Finance Desk Pro

## Opção 1: Railway.app (Recomendado)

**Vantagens:** PostgreSQL gratuito, deploy automático do Docker, domínio `.railway.app`

### Passos

1. **Crie conta grátis** em https://railway.app
   - Login com GitHub (mais fácil)

2. **Conecte seu repositório**
   - Clique "New Project"
   - Selecione seu repositório (ou faça push do código primeiro)
   - Ou use "Deploy from GitHub repo"

3. **Configure as variáveis de ambiente**
   Na aba "Variables", adicione:
   ```
   OPENAI_API_KEY = sk-sua-chave-openai-aqui
   FRONTEND_URL = https://seu-projeto.up.railway.app
   NODE_ENV = production
   ```

4. **Adicione PostgreSQL**
   - Clique "New" → "Database" → "PostgreSQL"
   - Railway fornece a `DATABASE_URL` automaticamente

5. **Deploy**
   - Railway detecta Docker automaticamente
   - O deploy inicia sozinho
   - Aguarde ~5 minutos

6. **Acesso**
   - Frontend: `https://seu-projeto.up.railway.app` (porta 80)
   - API: `https://seu-projeto.up.railway.app/api/healthz` (porta 8080 internamente)
   - Railway redireciona automaticamente a porta 80

7. **Logs**
   - Na página do projeto, aba "Logs"

**Custo:** Gratuito (com limites: 5 projects, 512 MB RAM, 1 GB disco)

---

## Opção 2: Render.com

**Vantagens:** PostgreSQL gratuito, deploy Docker, domínio `.onrender.com`

### Passos

1. **Crie conta** em https://render.com
   - Login com GitHub

2. **Crie Web Service**
   - "New +" → "Web Service"
   - Conecte seu repositório
   - Nome: `finance-desk-pro`
   - Environment: `Docker`
   - Branch: `main`

3. **Configure variáveis de ambiente**
   No dashboard do serviço → "Environment":
   ```
   OPENAI_API_KEY = sk-sua-chave-openai-aqui
   FRONTEND_URL = https://finance-desk-pro.onrender.com
   NODE_ENV = production
   ```

4. **Adicione PostgreSQL**
   - "New +" → "PostgreSQL"
   - Nome: `finance-desk-db`
   - Anote a `DATABASE_URL` fornecida

5. **Conectar API ao banco**
   - No serviço Web, adicione variável:
   ```
   DATABASE_URL = postgresql://... (sua URL do Render)
   ```

6. **Deploy**
   - Clique "Create Web Service"
   - Aguarde build (~10 min)

7. **Acesso**
   - Frontend: `https://finance-desk-pro.onrender.com`
   - API: `https://finance-desk-pro.onrender.com/api/healthz`

**Custo:** Gratuito (com limitações: 750h/mês, sleep após 15min inativo)

---

## Opção 3: Docker + VPS (mais controle)

Se você tem uma VPS (DigitalOcean, Linode, AWS Lightsail):

```bash
# Na sua VPS (Ubuntu/Debian):
git clone <seu-repo>
cd finance-desk-pro

# Instalar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Instalar Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Configurar .env
echo "OPENAI_API_KEY=sk-sua-chave" > artifacts/api-server/.env
echo "DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk" >> artifacts/api-server/.env
echo "FRONTEND_URL=http://localhost:80" >> artifacts/api-server/.env

# Build e deploy
bash deploy-all.sh

# Configurar Nginx (opcional) para domínio
```

---

## ⚙️ Preparação Necessária (ANTES do deploy)

### 1. Commit do código

```bash
cd /Users/botss/lobsterai/project/finance-desk-pro

# Inicializar git se ainda não fez
git init
git add .
git commit -m "feat: initial commit - Finance Desk Pro"

# Criar repositório no GitHub
# Vá para https://github.com/new, crie o repo, e depois:
git remote add origin https://github.com/SEU_USER/finance-desk-pro.git
git push -u origin main
```

### 2. Corrigir Dockerfiles (se necessário)

Os Dockerfiles atuais estão corretos. Railway/Render detectam automaticamente.

### 3. Configurar domínio customizado (opcional)

No Railway/Render dashboard:
- Adicione seu domínio (ex: `cambio.seusite.com`)
- Configure DNS conforme instruções

---

## 🔧 Ajustes Específicos

### Railway: Forçar rebuild

Se o deploy falhar:
1. Vá em seu projeto
2. Clique "Settings" → "Force Rebuild"

### Render: Health check

O Render espera a porta 10000 por padrão. Como usamos porta 80, configure:
- Settings → "Health Check Path" = `/api/healthz`

### Ambos: Logs de erro

Verifique logs se o deploy falhar:
- Procure por "Error: Cannot find module" → falta de dependência
- "Database connection error" → DATABASE_URL errado
- "OPENAI_API_KEY not set" → variável ausente

---

## 📝 Script de Deploy Automático (Railway CLI)

Se usar Railway CLI:

```bash
# Instalar Railway CLI
npm i -g @railway/cli

# Login
railway login

# Inicializar projeto
cd finance-desk-pro
railway init

# Adicionar variáveis
railway variables:set OPENAI_API_KEY=sk-sua-chave
railway variables:set NODE_ENV=production

# Adicionar PostgreSQL
railway add

# Deploy
railway up
```

---

## 🎯 Resumo Rápido

**Mais fácil:** Railway.app
1. Push no GitHub
2. Conecta no Railway
3. Adiciona OPENAI_API_KEY
4. Adiciona PostgreSQL
5. Deploy automático

**Alternativa:** Render.com (similar)

**Para测试ar agora:** Use `deploy-simple.sh` local se tiver Node.js + PostgreSQL instalados

---

**Escolha sua opção e me avise se precisar de ajuda com algum passo!** 🚀
