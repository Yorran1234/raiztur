# Contexto de build: pasta ./raiztur

# Stage 1: Build do Flutter Web
FROM ghcr.io/cirruslabs/flutter:stable AS build

# URL pública da API, embutida no app na hora do build
ARG API_URL=https://api.raiztur.com

WORKDIR /app

# Copiar arquivos de dependências
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Copiar o restante do código fonte
COPY . .

# Compilar para Web (PWA)
RUN flutter build web --release --dart-define=API_URL=${API_URL}

# Stage 2: Servir com Nginx Alpine
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
