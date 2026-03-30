# DEPLOY RÁPIDO - Finance Desk Pro

## Pré-requisitos

- Node.js 18+
- Docker & Docker Compose
- OpenAI API key

## Passos

### 1. Configurar variáveis

```bash
export OPENAI_API_KEY="sk-sua-chave-aqui"
```

### 2. Instalar dependências (se ainda não instalou)

```bash
cd /Users/botss/lobsterai/project/finance-desk-pro
bash install-deps.sh
```

### 3. Build

```bash
bash build.sh
```

### 4. Deploy

```bash
bash deploy.sh
```

### 5. Acessar

- **Frontend:** http://localhost
- **API:** http://localhost:8080/api/healthz
- **Login:** operador1 / 1234

## Credenciais Demo

| Usuário | Senha | Role |
|---------|-------|------|
| operador1 | 1234 | operador |
| supervisor | 1234 | supervisor |
| admin | 1234 | admin |

## Comandos Úteis

```bash
# Logs
docker-compose -f docker-compose.prod.yml logs -f

# Parar
docker-compose -f docker-compose.prod.yml down

# Reiniciar
docker-compose -f docker-compose.prod.yml restart

# Banco de dados
docker-compose -f docker-compose.prod.yml exec postgres psql -U finance_user -d finance_desk
```

## Estrutura de Containers

- `finance-desk-db` — PostgreSQL 16
- `finance-desk-api` — Node.js + Express (porta 8080)
- `finance-desk-web` — Nginx servindo React (porta 80)

## Troubleshooting

**Erro "DATABASE_URL não definida":**
```bash
# Edite artifacts/api-server/.env
DATABASE_URL=postgresql://finance_user:finance_pass@localhost:5432/finance_desk
```

**Erro "OPENAI_API_KEY não configurada":**
```bash
export OPENAI_API_KEY="sk-..."
```

**Porta 80 em uso:**
```bash
# Edite docker-compose.prod.yml, mudando "80:80" para "8081:80"
```

---

**Após deploy bem-sucedido, me envie o link para testar!** 🚀