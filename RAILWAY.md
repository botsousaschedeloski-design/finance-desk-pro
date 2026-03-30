# 🚂 DEPLOY NO RAILWAY — Finance Desk Pro

## Por que Railway?

- ✅ Deploy automático a partir do GitHub
- ✅ PostgreSQL gratuito (512 MB)
- ✅ Domínio `.railway.app` grátis
- ✅ Suporte nativo a Docker
- ✅ 5 projetos gratuitos
- ✅ Fácil de usar

---

## 📋 Pré-requisitos

1. **Conta no GitHub** (para hospedar o código)
2. **Conta no Railway** (https://railway.app)
3. **OPENAI_API_KEY** (sua chave da OpenAI)

---

## 🚀 Passo a Passo

### 1. Prepare seu repositório local

```bash
cd /Users/botss/lobsterai/project/finance-desk-pro

# Execute o script de preparação
bash prepare-cloud.sh
```

Isso vai:
- Verificar arquivos críticos
- Garantir que está tudo commitado
- Dar instruções

### 2. Push para o GitHub

```bash
# Se ainda não tem repositório no GitHub:
git remote add origin https://github.com/SEU_USUARIO/finance-desk-pro.git
git branch -M main
git push -u origin main
```

### 3. Criar projeto no Railway

1. Acesse https://railway.app
2. Clique **"New Project"**
3. Selecione **"Deploy from GitHub repo"**
4. Escolha seu repositório `finance-desk-pro`
5. Clique **"Continue"**

### 4. Railway detecta automaticamente

O Railway vai:
- Detectar `Dockerfile.api` e `Dockerfile.web`
- Sugerir deploy de múltiplos serviços
- Mostrar um preview do `docker-compose.yml`

**Importante:** O Railway vai usar o `docker-compose.cloud.yml` que criamos.

### 5. Adicionar PostgreSQL

1. No dashboard do seu projeto Railway
2. Clique **"New"** → **"Database"**
3. Escolha **"PostgreSQL"**
4. Nome: `finance-desk-db` (opcional)
5. Aguarde provisionamento (~1 minuto)

### 6. Configurar variáveis de ambiente

Vá em seu projeto → **"Variables"** → adicione:

```
OPENAI_API_KEY = sk-sua-chave-openai-aqui
NODE_ENV = production
POSTGRES_DB = finance_desk
POSTGRES_USER = finance_user
POSTGRES_PASSWORD = finance_pass
FRONTEND_URL = https://seu-projeto.up.railway.app
```

**A DATABASE_URL** é adicionada automaticamente quando você conecta o serviço API ao banco.

### 7. Conectar API ao PostgreSQL

1. No serviço **API** no Railway
2. Clique **"Connect"** → selecione seu PostgreSQL
3. Railway adiciona a variável `DATABASE_URL` automaticamente

### 8. Deploy

- O deploy inicia automaticamente após as variáveis estarem prontas
- Veja o progresso em **"Logs"**
- Aguarde ~5-10 minutos (primeiro build pode demorar)

### 9. Health check

Após deploy, verifique:

```
https://seu-projeto.up.railway.app/api/healthz
```

Deve retornar `{"status":"ok"}`

### 10. Acessar o frontend

```
https://seu-projeto.up.railway.app
```

Login:
- Usuário: `operador1`
- Senha: `1234`

---

## 🔧 Troubleshooting

### Erro "OPENAI_API_KEY not set"
- Vá em Variables e adicione a chave

### Erro "Cannot connect to database"
- Verifique se PostgreSQL está provisionado
- Verifique se a variável `DATABASE_URL` existe no serviço API
- As credenciais no `DATABASE_URL` devem corresponder às do PostgreSQL

### Erro de build (Docker)
- Railway usa o `docker-compose.cloud.yml`
- Verifique logs em "Logs" do projeto
- Pode ser necessário ajustar Dockerfiles

### Domínio customizado
1. Vá em seu projeto Railway
2. Clique no domínio atual (ex: `your-project.up.railway.app`)
3. Cole seu domínio personalizado
4. Configure DNS conforme instruções

---

## 📊 Monitoramento

- **Logs em tempo real:** Dashboard → Logs
- **Metrics:** Dashboard → Metrics (uso de CPU, memória)
- **Domínio:** Dashboard → Settings → Domain

---

## 💡 Dicas

- **Free tier:** 512 MB RAM, 1 GB disco, 5 projetos
- **Sleep:** Após 30 dias sem uso (acorda com primeiro request)
- **Renovação:** A cada mês, basta fazer login para manter ativo

---

## 🆘 Suporte

- Documentação Railway: https://docs.railway.app
- Comunitário: https://community.railway.app/

---

**Após deploy bem-sucedido, me envie a URL para testarmos juntos!** 🚀
