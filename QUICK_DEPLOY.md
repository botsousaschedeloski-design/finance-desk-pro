# 🎯 GUIA RÁPIDO — Deploy em 5 Minutos

## Escolha: Railway (100% grátis) ou Render (90 dias grátis)

### Opção A: Railway (Recomendado)

1. **Prepare o código**
```bash
cd /Users/botss/lobsterai/project/finance-desk-pro
bash prepare-cloud.sh
```

2. **Faça push no GitHub**
```bash
git remote add origin https://github.com/SEU_USER/finance-desk-pro.git
git branch -M main
git push -u origin main
```

3. **Deploy no Railway**
   - Acesse: https://railway.app
   - New Project → Deploy from GitHub
   - Selecione `finance-desk-pro`
   - Adicione variáveis:
     ```
     OPENAI_API_KEY = sk-sua-chave-aqui
     NODE_ENV = production
     ```
   - New → Database → PostgreSQL
   - Conecte API ao banco
   - Aguarde deploy (~5 min)

4. **Acesse**
```
https://finance-desk-pro.up.railway.app
```
Login: `operador1` / `1234`

---

### Opção B: Render

1. **Push no GitHub** (mesmo passo acima)

2. **Crie Web Service**
   - Acesse: https://render.com
   - New → Web Service
   - Conecte GitHub → selecione repo
   - Environment: Docker
   - Clique "Create"

3. **Adicione PostgreSQL**
   - New → PostgreSQL
   - Anote a `DATABASE_URL`

4. **Configure variáveis** no Web Service:
   ```
   OPENAI_API_KEY = sk-...
   DATABASE_URL = postgresql://finance_user:finance_pass@host:5432/finance_desk
   FRONTEND_URL = https://finance-desk-pro.onrender.com
   NODE_ENV = production
   ```

5. **Health check path:** `/api/healthz`

6. **Acesse**
```
https://finance-desk-pro.onrender.com
```

---

## 📝 Arquivos Importantes

- `README.md` — Documentação completa
- `RAILWAY.md` — Guia detalhado Railway
- `RENDER.md` — Guia detalhado Render
- `DEPLOY_CLOUD.md` — Todas as opções de cloud
- `prepare-cloud.sh` — Script de preparação
- `docker-compose.cloud.yml` — Config Docker para cloud

---

## ⚠️ Antes de Começar

- ✅ Tenha sua `OPENAI_API_KEY` (da OpenAI)
- ✅ Crie repositório no GitHub
- ✅ Certifique-se que o código está funcional localmente (opcional mas recomendado)

---

## 🆘 Problemas Comuns

| Problema                  | Solução                                   |
|---------------------------|-------------------------------------------|
| Build falha               | Verifique logs, instale dependências     |
| Banco não conecta         | Verifique DATABASE_URL e credenciais     |
| OPENAI_API_KEY missing    | Adicione variável no dashboard           |
| Porta 80 em uso           | Em cloud não é problema (elas gerenciam) |

---

**Em 5 minutos seu sistema estará no ar!** 🚀
