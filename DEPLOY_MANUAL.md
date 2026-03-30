# 🖱️ DEPLOY 100% MANUAL (SEM TOKENS) — Finance Desk Pro

## 📋 Visão Geral

Este guia mostra como fazer deploy **usando apenas a interface web** (clicando botões), sem precisar de tokens de API, linha de comando, ou configurações complexas.

**Tempo estimado:** 15-20 minutos

---

## 🎯 Pré-requisitos

### Contas Gratuitas

1. **GitHub** — https://github.com
   - Se já tiver, ótimo
   - Se não, crie uma conta (gratuita)

2. **Railway** — https://railway.app **OU**
   **Render** — https://render.com

**Escolha apenas uma plataforma!** Railway é mais simples e 100% gratuito.

---

## 🚂 OPÇÃO A: DEPLOY NO RAILWAY (100% GRATUITO)

### Passo 1: Criar Repositório no GitHub

1. Acesse https://github.com e faça login
2. Clique **"+"** no canto superior direito → **"New repository"**
3. Nome do repositório: `finance-desk-pro`
4. **Importante:** Deixe **Public** (público)
5. **NÃO** marque "Initialize this repository with a README"
6. Clique **"Create repository"**

### Passo 2: Fazer Upload dos Arquivos

Agora você precisa enviar os arquivos do projeto para esse repositório.

**Método 1: Upload via Web (Mais fácil)**

1. No seu novo repositório, clique na aba **"upload an existing file"**
   - Ou acesse: `https://github.com/SEU_USER/finance-desk-pro/upload`
2. Arraste **toda a pasta** `finance-desk-pro` para a janela
   - Se não aparecer a pasta, talvez precise compactar primeiro (.zip)
3. Clique **"Commit changes"**

**Método 2: Se você tem o código no seu computador**

```bash
# Se você tem git instalado (raro em Windows sem configurar)
cd /caminho/para/finance-desk-pro
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/SEU_USER/finance-desk-pro.git
git push -u origin main
```

**Se não tem git instalado**, use o Método 1 (upload web) ou instale o GitHub Desktop:
- Baixe: https://desktop.github.com
- Instale, faça login, clone o repositório, copie os arquivos, commit & push

---

### Passo 3: Criar Projeto no Railway

1. Acesse https://railway.app
2. Faça login (use "Continue with GitHub")
3. Clique **"New Project"**
4. Selecione **"Deploy from GitHub repo"**
5. Autorize o Railway a acessar seus repositórios
6. Selecione o repositório `finance-desk-pro`
7. Clique **"Continue"**

---

### Passo 4: Railway Detecta Automaticamente

O Railway vai:
- Ler os `Dockerfile` e `docker-compose.cloud.yml`
- Sugerir **Multiple Services** (postgres, api, web)
- Mostrar um preview

Clique **"Deploy"** ou **"Create Project"**

---

### Passo 5: Adicionar Variáveis de Ambiente

**IMPORTANTE:** Você precisa da sua `OPENAI_API_KEY`!

Se você já tem uma chave OpenAI:
1. No projeto Railway, clique na aba **"Variables"**
2. Clique **"Add Variable"** e adicione:

```
OPENAI_API_KEY = sk-sua-chave-aqui
NODE_ENV = production
POSTGRES_DB = finance_desk
POSTGRES_USER = finance_user
POSTGRES_PASSWORD = finance_pass
FRONTEND_URL = https://seu-projeto.up.railway.app
```

**Se NÃO tem OpenAI API key:**
- Acesse https://platform.openai.com/api-keys
- Faça login
- Clique **"Create new secret key"**
- Copie a chave (começa com `sk-`)
- Cole no Railway como acima

---

### Passo 6: Adicionar PostgreSQL

1. No dashboard do seu projeto Railway
2. Clique **"New"** → **"Database"**
3. Selecione **"PostgreSQL"**
4. Clique **"Create"**

Aguarde ~1 minuto.

---

### Passo 7: Conectar API ao PostgreSQL

1. No serviço **API** no Railway dashboard
2. Clique no botão **"Connect"**
3. Selecione seu PostgreSQL (`finance-desk-db`)
4. Railway adiciona automaticamente a variável `DATABASE_URL`

**Verifique:**
- Vá em **Variables** do serviço API
- Deve aparecer `DATABASE_URL` com uma string longa `postgresql://...`

---

### Passo 8: Aguardar Deploy

- O deploy começa automaticamente
- Veja o progresso em **"Logs"**
- **Primeiro deploy:** 5-10 minutos (baixa as imagens Docker, build)
- Deploys seguintes: 1-2 minutos

---

### Passo 9: Verificar se Funcionou

Após alguns minutos, o status deve mudar para **"Live"** (verde).

**Teste:**
1. Acesse: `https://finance-desk-pro.up.railway.app`
2. Deve aparecer a tela de login
3. Login: `operador1`
4. Senha: `1234`

**Health check:**
- `https://finance-desk-pro.up.railway.app/api/healthz`
- Deve retornar `{"status":"ok"}`

---

### Passo 10: (Opcional) Domínio Customizado

Se quiser um domínio próprio:
1. No projeto Railway, clique no domínio atual
2. Cole seu domínio (ex: `cambio.seusite.com`)
3. Configure DNS (CNAME) conforme instruções

---

## 🎨 OPÇÃO B: DEPLOY NO RENDER (90 DIAS GRÁTIS)

Render funciona de forma similar mas tem free tier por tempo limitado (90 dias).

### Passos similares ao Railway:

1. **Crie repositório no GitHub** (como acima)
2. **Upload dos arquivos** (como acima)
3. **Acesse** https://render.com e faça login com GitHub
4. **New → Web Service**
5. **Conecte** sua conta GitHub
6. **Selecione** o repositório `finance-desk-pro`
7. **Configurações:**
   - Name: `finance-desk-pro`
   - Environment: `Docker`
   - Branch: `main`
   - Plan: `Free`
8. **Add PostgreSQL:**
   - New → PostgreSQL
   - Name: `finance-desk-db`
   - Database: `finance_desk`
   - User: `finance_user`
   - Password: `finance_pass`
   - Plan: `Free`
9. **Configure variáveis** no Web Service:
   ```
   OPENAI_API_KEY = sk-...
   NODE_ENV = production
   FRONTEND_URL = https://finance-desk-pro.onrender.com
   DATABASE_URL = postgresql://finance_user:finance_pass@seu-db.onrender.com:5432/finance_desk
   ```
   (Copie a DATABASE_URL do seu PostgreSQL no Render dashboard)
10. **Health Check Path:** `/api/healthz`
11. **Create Web Service**
12. Aguarde 10-15 minutos
13. Acesse: `https://finance-desk-pro.onrender.com`

---

## ⚠️ Problemas Comuns (Solução Sem Tokens)

### "Build failed" ou "Cannot find module"

**Causa:** Alguma dependência faltando no `package.json`.

**Solução:**
1. No Railway/Render logs, veja o erro exato
2. Faça alteração local no `package.json`
3. Faça commit e push:
   ```bash
   git add package.json
   git commit -m "fix: add missing dependency"
   git push origin main
   ```
4. Railway/Render faz novo deploy automaticamente

---

### "Database connection error"

**Causa:** `DATABASE_URL` errada ou banco não pronto.

**Solução Railway:**
1. Verifique se PostgreSQL está "Healthy"
2. No serviço API, vá em **Variables**
3. A `DATABASE_URL` deve existir (adicionada automaticamente ao conectar)
4. Se não existir, adicione manualmente:
   - Vá no PostgreSQL → Connections
   - Copie a `Connection URI`
   - Cole como variável `DATABASE_URL` no serviço API

**Solução Render:**
- Adicione manualmente a `DATABASE_URL` (obtida do PostgreSQL)
- Pode demorar 2-3 minutos após criar o banco para a connection string ficar pronta

---

### "OPENAI_API_KEY not set"

**Solução:** Adicione a variável no dashboard:
- Railway: Projeto → Variables → Add
- Render: Service → Environment → Add Variable

---

### "No open ports" ou "App crashed"

**Causa:** A aplicação não iniciou corretamente.

**Solução:**
1. Veja logs no dashboard
2. Se erro de memória/CPU: Railway free tem limites (512 MB)
3. Se erro de TypeScript/build: Talvez precise ajustar `Dockerfile` ou `tsconfig.json`
4. Simplifique: remover `tsconfig.json` se houver problemas (usar `tsx` default)

---

### Porto 80 em uso (localmente)

**Ignorar** — em cloud, as plataformas gerenciam portas automaticamente.

---

## 📞 Não Consigo Fazer Upload dos Arquivos?

Se você não consegue mover os arquivos para o repositório GitHub (ex: não tem git instalado, não sabe como upload):

### Alternativa 1: GitHub Desktop (Recomendado)

1. Baixe https://desktop.github.com
2. Instale e faça login
3. Clique **"Clone a repository"**
4. No seu repositório `finance-desk-pro`, clique **"Clone"**
5. Escolha uma pasta local (ex: Desktop)
6. Copie **todos os arquivos** da pasta `finance-desk-pro` para essa pasta clonada
7. Abra o GitHub Desktop
8. Veja os arquivos新增ados
9. Escreva mensagem: "Initial commit"
10. Clique **"Commit to main"**
11. Clique **"Push origin"**

Pronto! Os arquivos estão no GitHub.

---

### Alternativa 2: Pedir para alguém com acesso fazer

Se você não tem acesso físico à máquina onde os arquivos estão:
1. Peça para quem tem acesso fazer:
   ```bash
   cd /Users/botss/lobsterai/project/finance-desk-pro
   git init
   git remote add origin https://github.com/SEU_USER/finance-desk-pro.git
   git add .
   git commit -m "Initial"
   git push -u origin main
   ```
2. Depois continue no Railway/Render

---

## ✅ Checklist de Sucesso

- [ ] Repositório criado no GitHub com todos os arquivos
- [ ] Railway ou Render project criado
- [ ] PostgreSQL adicionado e Healthy
- [ ] Variáveis de ambiente configuradas (OPENAI_API_KEY, etc)
- [ ] DATABASE_URL configurada (verifique!)
- [ ] Deploy iniciado (veja logs)
- [ ] Status: Live (verde)
- [ ] URL acessível
- [ ] Login funciona (operador1 / 1234)

---

## 📚 Arquivos de Referência

- `README.md` — Documentação do projeto
- `DEPLOY_AUTO.md` — Deploy automatizado (com tokens)
- `QUICK_DEPLOY.md` — Guia rápido
- **Este arquivo** (`DEPLOY_MANUAL.md`) — Deploy 100% manual (sem tokens)

---

## 🆘 Ajuda

Se travar em algum passo, me envie:
- Em que passo está
- Qual erro apareceu
- Screenshot se possível

**Posso guiar passo a passo!** 🚀

---

**Resumo final:** Faça upload no GitHub → Conecte no Railway → Adicione variáveis e PostgreSQL → Espere deploy → Acesse!
