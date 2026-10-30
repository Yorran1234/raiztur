# 🚀 Guia de Deploy RaizTur: Traefik + Docker + Portainer + Hostinger VPS + PostgreSQL + Prisma

Este guia descreve como colocar em produção a stack completa do **RaizTur** usando **Traefik v3** com SSL automático (Let's Encrypt).

---

## 🏗️ Como o Traefik atua na Arquitetura

```text
                  Internet (Portas 80 e 443)
                             │
                             ▼
     ┌──────────────────────────────────────────────────┐
     │              Traefik v3 (Reverse Proxy)          │
     │  - Gerencia SSL automático (Let's Encrypt)       │
     │  - Redireciona HTTP ➔ HTTPS                      │
     │  - Lê as labels dos containers Docker            │
     └───────────────┬──────────────────┬───────────────┘
                     │                  │
        Host: app.seudominio.com.br     Host: api.seudominio.com.br
                     │                  │
                     ▼                  ▼
             [ Container PWA ]    [ Container API ]
             (Flutter Web PWA)    (Node.js + Prisma)
                                        │
                                        ▼
                               [ Container Postgres ]
                               (Banco PostgreSQL 16)
```

---

## 🛠️ Passo a Passo no Portainer da Hostinger

### 1. Apontar o seu Domínio (DNS)
No painel onde você comprou o domínio (Hostinger, Cloudflare, Registro.br):
- Crie um apontamento **Tipo A**: `app.seudominio.com.br` ➔ IP da sua VPS Hostinger.
- Crie um apontamento **Tipo A**: `api.seudominio.com.br` ➔ IP da sua VPS Hostinger.

### 2. Criar a Stack no Portainer
1. No Portainer, vá em **Stacks** ➔ clique em **+ Add stack**.
2. Dê o nome de `raiztur`.
3. Cole o conteúdo de [docker-compose.yml](file:///c:/Users/user/OneDrive/Área de Trabalho/hackatur/docker-compose.yml).
4. Na seção **Environment variables**, adicione:
   - `APP_DOMAIN`: `app.seudominio.com.br`
   - `API_DOMAIN`: `api.seudominio.com.br`
   - `ACME_EMAIL`: seu e-mail (para emissão e renovação automática do certificado SSL)
   - `POSTGRES_DB`: `raiztur_db`
   - `POSTGRES_USER`: `raiztur_user`
   - `POSTGRES_PASSWORD`: defina uma senha forte

### 3. Deploy
Clique em **Deploy the stack**. O Traefik irá:
1. Detectar os dois subdomínios automaticamente via Docker socket.
2. Solicitar o certificado SSL grátis para o Let's Encrypt.
3. Forçar todo tráfego HTTP da porta 80 para HTTPS (443).
4. Entregar o PWA e a API prontos e seguros para a internet!

### 4. Popular o Banco de Dados (Seed)
1. Vá em **Containers** ➔ selecione `raiztur_api`.
2. Clique na aba **Console** ➔ Conecte em `/bin/sh`.
3. Rode:
   ```bash
   npm run prisma:seed
   ```
