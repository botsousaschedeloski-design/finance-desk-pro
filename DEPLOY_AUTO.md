# 🚀 DEPLOY 100% AUTOMÁTICO — Guia Definitivo

## Visão Geral

Este sistema faz deploy **completamente automático** do Finance Desk Pro em cloud gratuita, **sem intervenção manual após configuração inicial**.

### Funcionamento

1. **Uma única configuração**: Você fornece tokens de API uma vez
2. **Automática**: O script faz tudo sozinho:
   - Commit e push no GitHub
   - Cria projeto no Railway/Render
   - Provisiona PostgreSQL gratuito
   - Configura variáveis de ambiente
   - Conecta tudo
   - Inicia deploy
3. **Resultado**: URL pública em 5-10 minutos

---

## 🎯 Opções de Cloud

### 🚂 Railway (Recomendado)
- ✅ 100% gratuito (512 MB RAM, 1 GB disco)
- ✅ PostgreSQL incluso
- ✅ Domínio `*.up.railway.app`
- ✅ Suporte Docker nativo
- ❌ Dorme após 30 dias sem uso (acorda com primeiro request)

### 🎨 Render
- ✅ 90 dias grátis (depois ~$7/mês)
- ✅ PostgreSQL incluído
- ✅ Domínio `*.onrender.com`
- ✅ Não dorme no free tier
- ⚠️  Após 90 dias, requer cartão

---

## 📋 Pré-requisitos

### Contas Necessárias

1. **GitHub** — https://github.com (gratuito)
2. **Railway** — https://railway.app (gratuito) **OU**
   **Render** — https://render.com (cartão após 90 dias)

### Tokens de API

#### GitHub Token
1. Acesse https://github.com/settings/tokens/new
2. Marque: `repo` (Full control of private repositories)
3. Clique "Generate token"
4. Copie o token (começa com `ghp_`)

#### Railway Token
1. Acesse https://railway.app/dashboard
2. Clique no seu perfil → "Account"
3. "API Tokens" → "Create Token"
4. Copie o token (começa com `railway_`)

#### Render API Key
1. Acesse https://render.com
2. Account → "API Keys"
3. "Create API Key"
4. Copie a key

#### OpenAI API Key
- Já deve ter: `sk-sua-chave-openai-aqui`

---

## 🔧 Configuração Inicial (Uma Vez Só)

### Passo 1: Edite `.deploy.env`

No diretório `finance-desk-pro/`, edite o arquivo `.deploy.env`:

```bash
cd /Users/botss/lobsterai/project/finance-desk-pro
nano .deploy.env  # ou vim, code, etc.
```

Preencha:

```ini
# Obrigatórios
OPENAI_API_KEY=sk-sua-chave-openai-aqui
GITHUB_TOKEN=ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
RAILWAY_TOKEN=railway_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx  # OU RENDER_API_KEY

# Opcionais
GITHUB_USERNAME=seu_user_github  # se vazio, usa git config
```

Salve e feche.

### Passo 2: Verifique Git

```bash
git config --global user.name "Seu Nome"
git config --global user.email "seu@email.com"
```

---

## 🚀 Executando o Deploy

### Modo Interativo (Escolher plataforma)

```bash
bash deploy-cloud-auto.sh
```

1. Escolha: `1` para Railway, `2` para Render
2. Pressione ENTER para confirmar
3. Aguarde 5-15 minutos

### Modo Direto (sem interação)

```bash
# Railway
bash deploy-railway-auto.sh

# Render
bash deploy-render-auto.sh
```

---

## 📊 O que o Script Faz (Passo a Passo)

### 1. Preparação
- ✅ Carrega tokens de `.deploy.env`
- ✅ Verifica `OPENAI_API_KEY`
- ✅ Cria `.env` da aplicação
- ✅ Configura Git local

### 2. GitHub
- ✅ Cria repositório `finance-desk-pro` (se não existir)
- ✅ Faz commit com todas as mudanças
- ✅ Push para `origin main`

### 3. Railway (ou Render)
- ✅ Autentica via API
- ✅ Cria projeto
- ✅ Adiciona variáveis de ambiente:
   - `OPENAI_API_KEY`
   - `NODE_ENV=production`
   - `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`
   - `FRONTEND_URL`
- ✅ Provisiona PostgreSQL gratuito
- ✅ Obtém `DATABASE_URL` do banco e configura automaticamente
- ✅ Conecta ao GitHub (automático)

### 4. Deploy
- ✅ Railway/Render detecta Dockerfile
- ✅ Build das imagens
- ✅ Deploy automático
- ✅ Health check em `/api/healthz`

---

## 🎯 Resultado Esperado

Após ~5-10 minutos, você terá:

```
📍 URL Pública: https://finance-desk-pro.up.railway.app

🔗 API Health: https://finance-desk-pro.up.railway.app/api/healthz

🔐 Login:
   Usuário: operador1
   Senha: 1234

📊 Dashboard: https://backboard.railway.app/project/[ID]
```

**Status no dashboard:** `Live` (verde)

---

## 🐛 Troubleshooting

### Erro: "OPENAI_API_KEY não definida"
- Verifique se `.deploy.env` tem a chave correta
- Ou exporte: `export OPENAI_API_KEY=sk-...`

### Erro: "GITHUB_TOKEN não definido"
- Crie o token em https://github.com/settings/tokens/new
- Adicione escopo `repo`
- Cole em `.deploy.env`

### Erro: "RAILWAY_TOKEN não definido"
- Acesse https://railway.app/dashboard
- Account → API Tokens → Create
- Cole em `.deploy.env`

### Erro: "Falha ao criar projeto Railway"
- Verifique se o token tem permissões
- Tente gerar um novo token
- Verifique sua conta Railway (precisa ser verificada por email)

### Deploy demora muito (>20 min)
- Primeiro deploy sempre mais lento (cache build)
- Verifique logs no dashboard Railway/Render
- Pode ser problema de quota (free tier limitado)

### App mostra erro 502/504
- A API pode não ter iniciado
- Verifique logs:
  - Railway: Dashboard → Logs
  - Render: Dashboard → Logs
- Comum se `OPENAI_API_KEY` errada ou banco não conectou

### PostgreSQL connection refused
- Railway: A variável `DATABASE_URL` deve estar configurada
- O script já configura automaticamente, mas pode falhar
- Solução: No Railway dashboard, adicione manualmente:
  ```
  DATABASE_URL=postgresql://finance_user:finance_pass@... (connection string do banco)
  ```

### Porta 80 em uso (erro no build)
- Cloud platforms gerenciam portas automaticamente
- Não há conflito em cloud
- Se for local, use `docker-compose.override.yml` para mudar porta

---

## 🔄 Futuros Deploys

Após o primeiro deploy, atualizações são **instantâneas**:

```bash
git add .
git commit -m "feat: nova funcionalidade"
git push origin main
```

Railway/Render detecta o push e faz deploy automático.

---

## 📝 Arquivos Importantes

| Arquivo | Descrição |
|---------|-----------|
| `.deploy.env` | Tokens de configuração (NÃO comite no Git!) |
| `deploy-cloud-auto.sh` | Script mestre (escolhe plataforma) |
| `deploy-railway-auto.sh` | Deploy Railway específico |
| `deploy-render-auto.sh` | Deploy Render específico |
| `docker-compose.cloud.yml` | Config Docker para cloud |
| `Dockerfile.api` | Build multi-stage da API |
| `Dockerfile.web` | Build multi-stage do frontend + Nginx |

---

## 🎯 Checklist de Sucesso

- [ ] Tokens configurados em `.deploy.env`
- [ ] Git configurado (user.name, user.email)
- [ ] Repositório GitHub criado (ou será criado)
- [ ] Railway ou Render account criada
- [ ] Script executado: `bash deploy-cloud-auto.sh`
- [ ] Aguardado 5-10 minutos
- [ ] URL acessível
- [ ] Login funciona (`operador1` / `1234`)

---

## 💡 Dicas

### Se Railway não funcionar
- Tente Render (mais lento mas mais estável)
- Render tem free tier por 90 dias, depois pago

### Se você errar os tokens
1. Apague o projeto no Railway/Render
2. Corrija `.deploy.env`
3. Rode o script novamente

### Para customizar domínio
- Railway: Dashboard → Project → Settings → Domain
- Render: Dashboard → Service → Settings → Custom Domain
- Configure DNS conforme instruções

### Monitoramento
- Railway: Dashboard → Metrics (grátis)
- Render: Dashboard → Metrics (grátis)
- Logs em tempo real no dashboard

---

## 🆘 Suporte

**Documentação:**
- Railway: https://docs.railway.app
- Render: https://render.com/docs

**Problemas com o script?**
Verifique:
1. `curl` instalado? (`curl --version`)
2. `python3` instalado? (`python3 --version`)
3. Tokens corretos?
4. `.deploy.env` na raiz do projeto?

---

## ✅ Resumo Rápido

```bash
# 1. Configure .deploy.env (uma vez)
nano .deploy.env

# 2. Execute
bash deploy-cloud-auto.sh
# Escolha 1 (Railway) ou 2 (Render)

# 3. Aguarde 5-10 min
# 4. Acesse a URL fornecida
```

**Pronto!** Sistema 100% automatizado. 🚀
