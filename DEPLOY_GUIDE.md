# 🚀 Deploy RaizTur (Docker Compose + Traefik existente)

- App (PWA): **https://app.raiztur.com**
- API: **https://api.raiztur.com**

A stack usa o **Traefik que já roda na VPS** (rede externa `web`, certresolver `letsencrypt`, entrypoint `websecure`) — o mesmo das suas outras stacks. Ela sobe três containers: PostgreSQL 16, API Node/Prisma e o PWA Flutter.

```text
        Traefik existente (80 / 443, rede "web")
                 │                  │
     app.raiztur.com         api.raiztur.com
                 ▼                  ▼
          [ raiztur_pwa ]    [ raiztur_api ] ──► [ raiztur_postgres ]
                                 (rede interna "raiztur_internal", sem porta pública)
```

---

## 1. DNS

No painel do domínio `raiztur.com`, crie dois registros **Tipo A** apontando para o IP da VPS:

| Nome  | Tipo | Valor     |
|-------|------|-----------|
| `app` | A    | IP da VPS |
| `api` | A    | IP da VPS |

## 2. Variáveis

| Variável            | Valor                                          |
|---------------------|------------------------------------------------|
| `POSTGRES_PASSWORD` | senha forte **(obrigatória)**                  |
| `JWT_SECRET`        | chave longa e aleatória **(obrigatória)**      |
| `GEMINI_API_KEY`    | chave da API do Gemini                         |
| `RUN_SEED`          | `true` (dados de demonstração)                 |

Para gerar a senha e o `JWT_SECRET`:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

## 3. Deploy

Faça do mesmo jeito que você implantou as suas outras stacks com `build:`.

### Pelo terminal da VPS (SSH)

```bash
git clone https://github.com/Yorran1234/raiztur.git
cd raiztur
cp .env.example .env   # edite e preencha as variáveis
docker compose up -d --build
```

Para atualizar depois de um push:

```bash
cd raiztur && git pull && docker compose up -d --build
```

### Pelo Portainer

**Stacks** ➔ **+ Add stack** ➔ **Repository**:
- Repository URL: `https://github.com/Yorran1234/raiztur`
- Repository reference: `refs/heads/main`
- Compose path: `docker-compose.yml`
- Preencha as variáveis em **Environment variables**.

> Se o Portainer responder com erro de **Swarm** ("build" ignorado, "networks scoped to the swarm"), ele está tratando o ambiente como Swarm, que não compila imagens. Use o caminho pelo terminal acima.

## 4. O que acontece na subida

- A API espera o PostgreSQL, roda `prisma migrate deploy` (cria as tabelas), depois o seed se `RUN_SEED=true`, e inicia na porta 3000.
- O PWA é compilado com `API_URL=https://api.raiztur.com` embutido (o primeiro build do Flutter leva alguns minutos).
- O Traefik existente detecta os dois domínios pelas labels e emite o SSL.

O seed usa `upsert`: ele **restaura** as ofertas, vídeos e o usuário demo (`contato@pousadarecantoverde.com.br` / `raiztur123`) a cada subida. Depois da primeira, troque `RUN_SEED` para `false` se quiser preservar alterações.

## 5. Conferir

- `https://api.raiztur.com/health` ➔ `{"status":"ok", ...}`
- `https://app.raiztur.com` ➔ abre o app
- Problemas: `docker logs raiztur_api` (ou Portainer ➔ Containers ➔ Logs).

> ⚠️ A senha do Postgres é gravada no volume na **primeira** subida. Trocar `POSTGRES_PASSWORD` depois não altera a senha do banco existente.
