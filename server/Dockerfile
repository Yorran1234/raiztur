FROM node:20-alpine AS builder

WORKDIR /app

# Instalar dependências necessárias para o Prisma em Alpine
RUN apk add --no-cache openssl

COPY package*.json ./
COPY prisma ./prisma/

RUN npm ci

COPY tsconfig.json ./
COPY src ./src

RUN npx prisma generate
RUN npm run build
# Compila o seed para JS, para rodar em produção sem o tsx
RUN npx tsc prisma/seed.ts --outDir dist-seed --module commonjs --target es2022 --esModuleInterop --skipLibCheck

# Stage de Produção
FROM node:20-alpine AS runner

WORKDIR /app

RUN apk add --no-cache openssl

ENV NODE_ENV=production
ENV PORT=3000

COPY package*.json ./
COPY prisma ./prisma/

RUN npm ci --omit=dev

COPY --from=builder /app/dist ./dist
COPY --from=builder /app/dist-seed ./dist-seed
COPY --from=builder /app/node_modules/.prisma ./node_modules/.prisma

EXPOSE 3000

# 1) espera o banco e aplica as migrações  2) popula o banco (RUN_SEED=true)  3) inicia a API
CMD ["sh", "-c", "until npx prisma migrate deploy; do echo 'Aguardando o PostgreSQL...'; sleep 3; done && if [ \"$RUN_SEED\" = \"true\" ]; then node dist-seed/seed.js; fi && npm start"]
