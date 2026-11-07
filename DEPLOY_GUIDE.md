# 🚀 Deploy RaizTur no Portainer (Traefik + PostgreSQL + API + PWA)

- App (PWA): **https://app.raiztur.com**
- API: **https://api.raiztur.com**

Tudo roda numa única stack: Traefik (SSL automático), PostgreSQL 16, API Node/Prisma e o PWA Flutter.

```text
            Internet (80 / 443)
                    │
                    ▼
        ┌──────────────────────┐
        │  Traefik v3 (SSL)    │
        └─────┬──────────┬─────┘
 app.raiztur.com     api.raiztur.com
              │          │
              ▼          ▼
          [ pwa ]     [ api ] ──► [ postgres ]  (rede interna, sem porta pública)
```

---

## 1. DNS

No painel do domínio `raiztur.com`, crie dois registros **Tipo A** apontando para o IP da VPS:

| Nome  | Tipo | Valor       |
|-------|------|-------------|
| `app` | A    | IP da VPS   |
| `api` | A    | IP da VPS   |

Se usar Cloudflare, deixe a nuvem **cinza (DNS only)** até o certificado ser emitido.

## 2. Criar a stack no Portainer

A stack **compila as imagens** (`build:`), então ela precisa ser criada a partir do **repositório Git** — colar o YAML no Web editor não funciona porque o Portainer não teria o código.

1. **Stacks** ➔ **+ Add stack** ➔ nome `raiztur`.
2. Build method: **Repository**.
   - Repository URL: `https://github.com/Yorran1234/raiztur`
   - Repository reference: `refs/heads/main`
   - Compose path: `docker-compose.yml`
   - Repositório privado? Ative **Authentication** e use um token do GitHub.
3. **Environment variables** (veja `.env.example`):

   | Variável            | Valor                                   |
   |---------------------|-----------------------------------------|
   | `APP_DOMAIN`        | `app.raiztur.com`                       |
   | `API_DOMAIN`        | `api.raiztur.com`                       |
   | `ACME_EMAIL`        | seu e-mail (aviso do Let's Encrypt)     |
   | `POSTGRES_PASSWORD` | senha forte **(obrigatória)**           |
   | `JWT_SECRET`        | chave longa e aleatória **(obrigatória)** |
   | `GEMINI_API_KEY`    | chave da API do Gemini                  |
   | `RUN_SEED`          | `true` (dados de demonstração)          |

   `POSTGRES_DB` e `POSTGRES_USER` são opcionais (padrão `raiztur_db` / `raiztur_user`).
4. **Deploy the stack**. O primeiro build do PWA (Flutter) leva alguns minutos.

## 3. O que acontece na subida

- O PostgreSQL sobe e fica saudável; o volume `postgres_data` guarda os dados.
- A API roda `prisma migrate deploy` (cria as tabelas), depois o seed se `RUN_SEED=true`, e inicia na porta 3000.
- O PWA é compilado com `API_URL=https://api.raiztur.com` embutido.
- O Traefik emite os certificados SSL e redireciona HTTP ➔ HTTPS.

O seed usa `upsert`: pode rodar a cada subida, mas ele **restaura** as ofertas, vídeos e o usuário demo (`contato@pousadarecantoverde.com.br` / `raiztur123`). Depois da primeira subida, troque `RUN_SEED` para `false` se quiser preservar alterações.

## 4. Conferir

- `https://api.raiztur.com/health` ➔ `{"status":"ok", ...}`
- `https://app.raiztur.com` ➔ abre o app

Problemas: **Containers** ➔ `raiztur_api` / `raiztur_traefik` ➔ **Logs**.

## 5. Atualizar

Depois de dar push no GitHub: **Stacks** ➔ `raiztur` ➔ **Pull and redeploy** (marque **Re-pull image and redeploy**).

> ⚠️ A senha do Postgres é gravada no volume na **primeira** subida. Trocar `POSTGRES_PASSWORD` depois não altera a senha do banco existente.

> ⚠️ As portas 80 e 443 precisam estar livres na VPS. Se já existir outro Traefik/Nginx Proxy Manager rodando, remova o serviço `traefik` desta stack e conecte `api` e `pwa` à rede do proxy existente.
