# 🎨 DEPLOY NO RENDER — Finance Desk Pro

## Por que Render?

- ✅ Deploy automático do GitHub
- ✅ PostgreSQL gratuito (90 dias grátis, depois ~$7/mês)
- ✅ Domínio `.onrender.com` grátis
- ✅ Suporte a Docker
- ✅ Bom para projetos longer-running

---

## 📋 Pré-requisitos

1. **Conta no GitHub**
2. **Conta no Render** (https://render.com)
3. **OPENAI_API_KEY**

---

## 🚀 Passo a Passo

### 1. Prepare o repositório

```bash
cd /Users/botss/lobsterai/project/finance-desk-pro
bash prepare-cloud.sh
```

### 2. Push para GitHub

```bash
git push -u origin main
```

### 3. Criar Web Service no Render

1. Acesse https://render.com
2. Clique **"New +"** → **"Web Service"**
3. Conecte sua conta GitHub
4. Selecione o repositório `finance-desk-pro`
5. Clique **"Continue"**

### 4. Configurar Web Service

- **Name:** `finance-desk-pro` (ou seu nome)
- **Environment:** `Docker`
- **Branch:** `main` (ou master)
- **Root Directory:** (deixe vazio)
- **Build Command:** (deixe vazio — Render usa Docker)
- **Start Command:** (deixe vazio — Render usa Docker)

**Plano:** Free (se disponível na sua região)

Clique **"Create Web Service"**

### 5. Adicionar PostgreSQL

1. No dashboard da sua conta Render
2. Clique **"New +"** → **"PostgreSQL"**
3. **Name:** `finance-desk-db`
4. **Database:** `finance_desk`
5. **User:** `finance_user`
6. **Password:** `finance_pass` (ou outro)
7. **Plan:** Free (90 dias) ou pago

Clique **"Create Database"**

Aguarde ~2 minutos. Anote a `DATABASE_URL` que aparece.

### 6. Configurar variáveis de ambiente no Web Service

No seu Web Service `finance-desk-pro`:

1. Clique em **"Environment"**
2. Adicione:

```
OPENAI_API_KEY = sk-sua-chave-openai-aqui
DATABASE_URL = postgresql://finance_user:finance_pass@seu-db.onrender.com:5432/finance_desk
NODE_ENV = production
FRONTEND_URL = https://finance-desk-pro.onrender.com
```

**Como obter DATABASE_URL:**
- Vá no seu PostgreSQL no Render dashboard
- Copie a string de conexão
- Substitua a senha se configurou diferente

### 7. Health Check (importante)

No Web Service → **"Settings"**:

- **Health Check Path:** `/api/healthz`
- **Health Check Protocol:** HTTP

Render vai verificar se a API está saudável.

### 8. Deploy

- O build inicia automaticamente após salvar as variáveis
- Veja logs em **"Logs"**
- Primeiro deploy: ~10-15 minutos
- Deploys seguintes: mais rápidos (cache)

### 9. Acessar

Após deploy concluído (status "Live"):

```
https://finance-desk-pro.onrender.com
```

Login:
- Usuário: `operador1`
- Senha: `1234`

---

## 🔧 Troubleshooting

### "Build failed" ou "Cannot find module"

- Verifique logs em "Logs"
- Pode ser falta de dependência. Rode local `npm install` antes do push
- Se o frontend falhar, tente build manual: `cd artifacts/cambio-chat-web && npm run build`

### Database connection error

- Verifique `DATABASE_URL` (usuário, senha, host, porta)
- O PostgreSQL no Render pode estar em `*.postgres.render.com` na porta `5432`
- Aguarde 1-2 minutos após criar o banco antes de fazer primeiro deploy

### App doesn't start / "No open ports"

- O Dockerfile expõe porta 80 (frontend) e 8080 (API)
- Render espera a porta 10000 por padrão
- Mas usamos Docker, então o Dockerfile já mapeia corretamente

### API retorna 502

- A API pode não ter iniciado
- Verifique logs do serviço API (se for separado)
- No nosso setup, API e Web são no mesmo serviço (Docker multi-container)
- Railway é melhor para multi-container

---

## 💡 Dicas Render

- **Free tier:** 90 dias grátis, depois $7/mês para PostgreSQL
- **Web Service Free:** 750h/mês (sempre gratuito)
- **Sleep:** Após 15min inativo (acorda com request)
- **Builds:** Usa cache, então deploys são mais rápidos após primeiro

---

## 📊 Monitoramento

- **Logs:** Dashboard do Web Service → Logs
- **Metrics:** Dashboard → Metrics
- **Domínio customizado:**
  - Settings → Custom Domain
  - Adicione seu domínio e configure DNS (CNAME para `onrender.com`)

---

## 🆘 Suporte

- Docs Render: https://render.com/docs
- Issues: https://github.com/renderinc/docs/issues

---

**Render é ótimo para projetos que precisam de mais de 30 dias de uptime contínuo (Railway free dorme).**

**Escolha Railway para testes rápidos e grátis, Render para projetos longer-running (após 90 dias, paga).** 🚀
