# 🚀 Deploy RaizTur (Portainer em modo Swarm + Traefik existente)

- Site (landing page): **https://raiztur.com** e **https://www.raiztur.com**
- App (PWA): **https://app.raiztur.com**
- API: **https://api.raiztur.com**

O Portainer da VPS implanta stacks em **modo Swarm**, que **não compila imagens**. Por isso:

1. A cada push na `main`, o **GitHub Actions** compila a API, o PWA e a landing page e publica as imagens no **GitHub Container Registry** (`ghcr.io/yorran1234/raiztur-api`, `raiztur-pwa` e `raiztur-landing`).
2. A stack no Portainer só **baixa** essas imagens e sobe PostgreSQL + API + PWA + landing.
3. O **Traefik que já roda na VPS** (v2.11, certresolver `letsencrypt`) publica os domínios com SSL, pela rede overlay **`traefik_public`**, na qual ele já está conectado.

```text
 git push ──► GitHub Actions ──► ghcr.io (imagens)
                                     │
                                     ▼ Portainer baixa
        Traefik existente (rede "traefik_public")
             │                  │
    app.raiztur.com      api.raiztur.com
             ▼                  ▼
       [ raiztur_pwa ]   [ raiztur_api ] ──► [ raiztur_postgres ]
                              (rede interna, sem porta pública)
```

---

## 1. DNS

No painel do domínio `raiztur.com`, registros **Tipo A** apontando para o IP da VPS:

| Nome  | Para quê             |
|-------|----------------------|
| `@`   | landing page (raiztur.com) |
| `www` | landing page (www.raiztur.com) |
| `app` | app (PWA)            |
| `api` | API                  |

Sem os registros `@` e `www`, o Traefik não consegue emitir o certificado e a landing não abre.

## 2. Conferir as imagens no GitHub

No repositório, aba **Actions** ➔ workflow **Docker images** deve estar verde ✅. Se o Actions estiver desativado, ative em **Settings ➔ Actions**. Dá para rodar manualmente em **Run workflow**.

## 3. Dar acesso do Portainer às imagens (repositório privado)

As imagens herdam a privacidade do repositório, então o Portainer precisa de um token:

1. GitHub ➔ **Settings ➔ Developer settings ➔ Personal access tokens ➔ Tokens (classic)** ➔ **Generate new token**, marque só **`read:packages`**.
2. Portainer ➔ **Registries** ➔ **+ Add registry** ➔ **Custom registry**:
   - Name: `ghcr`
   - Registry URL: `ghcr.io`
   - Authentication: ligado ➔ usuário do GitHub dono do token + o token gerado.

## 4. Criar a stack

**Stacks** ➔ **+ Add stack** ➔ nome `raiztur`. Agora dá para usar qualquer método:
- **Web editor**: cole o conteúdo de `docker-compose.yml`; ou
- **Repository**: `https://github.com/Yorran1234/raiztur`, ref `refs/heads/main`, compose path `docker-compose.yml` (com autenticação, pois o repo é privado).

**Environment variables:**

| Variável            | Valor                                     |
|---------------------|-------------------------------------------|
| `POSTGRES_PASSWORD` | senha forte **(obrigatória)**             |
| `JWT_SECRET`        | chave longa e aleatória **(obrigatória)** |
| `GEMINI_API_KEY`    | chave da API do Gemini                    |
| `RUN_SEED`          | `true` (dados de demonstração)            |

Para gerar a senha e o `JWT_SECRET`:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

**Deploy the stack.**

## 5. O que acontece na subida

- A API espera o PostgreSQL, roda `prisma migrate deploy` (cria as tabelas), o seed se `RUN_SEED=true`, e inicia na porta 3000.
- O Traefik detecta os dois domínios pelas labels e emite o SSL.

O seed usa `upsert`: ele **restaura** as ofertas, vídeos e o usuário demo (`contato@pousadarecantoverde.com.br` / `raiztur123`) a cada subida. Depois da primeira, troque `RUN_SEED` para `false` se quiser preservar alterações.

## 6. Conferir

- `https://api.raiztur.com/health` ➔ `{"status":"ok", ...}`
- `https://app.raiztur.com` ➔ abre o app
- `https://raiztur.com` ➔ abre a landing page
- Problemas: Portainer ➔ **Services** ➔ `raiztur_raiztur_api` ➔ **Logs**.

## 7. Atualizar

O Swarm **não baixa sozinho** uma imagem `:latest` nova: sem um dos passos abaixo, o `git push` gera a imagem, mas o Portainer continua rodando a antiga.

**Manual (sempre funciona):**

1. `git push` na `main` e espere o workflow **Docker images** ficar verde.
2. Portainer ➔ **Stacks** ➔ `raiztur` ➔ **Update the stack** com **Re-pull image** ligado.

**Automático (recomendado), com webhook de serviço:**

1. Portainer ➔ **Services** ➔ `raiztur_raiztur_pwa` ➔ ligue **Service webhook** e copie a URL. Repita para `raiztur_raiztur_api` e `raiztur_raiztur_landing`.
2. GitHub ➔ **Settings ➔ Secrets and variables ➔ Actions** ➔ **New repository secret**, um para cada URL:
   - `PORTAINER_WEBHOOK_PWA`
   - `PORTAINER_WEBHOOK_API`
   - `PORTAINER_WEBHOOK_LANDING`
3. A partir daí, cada push na `main` compila a imagem e avisa o Portainer, que baixa a nova e reinicia o serviço. Sem o secret, o passo é pulado e vale o modo manual.

> Se a stack foi criada pelo método **Repository**, mudanças no `docker-compose.yml` (como um serviço novo) só entram com **Pull and redeploy** na stack.

> ⚠️ A senha do Postgres é gravada no volume na **primeira** subida. Trocar `POSTGRES_PASSWORD` depois não altera a senha do banco existente.
