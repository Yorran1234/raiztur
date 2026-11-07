# 🚀 Deploy RaizTur (Portainer em modo Swarm + Traefik existente)

- App (PWA): **https://app.raiztur.com**
- API: **https://api.raiztur.com**

O Portainer da VPS implanta stacks em **modo Swarm**, que **não compila imagens**. Por isso:

1. A cada push na `main`, o **GitHub Actions** compila a API e o PWA e publica as imagens no **GitHub Container Registry** (`ghcr.io/yorran1234/raiztur-api` e `ghcr.io/yorran1234/raiztur-pwa`).
2. A stack no Portainer só **baixa** essas imagens e sobe PostgreSQL + API + PWA.
3. O **Traefik que já roda na VPS** (certresolver `letsencrypt`) publica os domínios com SSL. Como a rede `web` dele é local e o Swarm só usa redes overlay, a stack cria a rede **`raiztur_public`** (overlay, attachable) e o container do Traefik é conectado a ela.

```text
 git push ──► GitHub Actions ──► ghcr.io (imagens)
                                     │
                                     ▼ Portainer baixa
        Traefik existente (+ rede "raiztur_public")
             │                  │
    app.raiztur.com      api.raiztur.com
             ▼                  ▼
       [ raiztur_pwa ]   [ raiztur_api ] ──► [ raiztur_postgres ]
                              (rede interna, sem porta pública)
```

---

## 1. DNS

No painel do domínio `raiztur.com`, dois registros **Tipo A** apontando para o IP da VPS: `app` e `api`.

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

## 4.1 Conectar o Traefik à rede da stack (uma vez)

O deploy cria a rede `raiztur_public`. O Traefik precisa entrar nela para enxergar a API e o PWA:

1. Portainer ➔ **Containers** ➔ clique no container do **Traefik**.
2. Role até **Connected networks** ➔ escolha **`raiztur_public`** ➔ **Join network**.

> ⚠️ Se o container do Traefik for recriado, ele perde essa conexão. Para deixar permanente, adicione no compose do Traefik:
>
> ```yaml
> services:
>   traefik:
>     networks:
>       - web
>       - raiztur_public
> networks:
>   raiztur_public:
>     external: true
> ```

## 5. O que acontece na subida

- A API espera o PostgreSQL, roda `prisma migrate deploy` (cria as tabelas), o seed se `RUN_SEED=true`, e inicia na porta 3000.
- O Traefik detecta os dois domínios pelas labels e emite o SSL.

O seed usa `upsert`: ele **restaura** as ofertas, vídeos e o usuário demo (`contato@pousadarecantoverde.com.br` / `raiztur123`) a cada subida. Depois da primeira, troque `RUN_SEED` para `false` se quiser preservar alterações.

## 6. Conferir

- `https://api.raiztur.com/health` ➔ `{"status":"ok", ...}`
- `https://app.raiztur.com` ➔ abre o app
- Problemas: Portainer ➔ **Services** ➔ `raiztur_raiztur_api` ➔ **Logs**.

## 7. Atualizar

1. `git push` na `main` e espere o workflow **Docker images** ficar verde.
2. Portainer ➔ **Stacks** ➔ `raiztur` ➔ **Update the stack** com **Re-pull image** ligado.

> ⚠️ A senha do Postgres é gravada no volume na **primeira** subida. Trocar `POSTGRES_PASSWORD` depois não altera a senha do banco existente.
