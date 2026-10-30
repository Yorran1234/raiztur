# Stage 1: Build do Flutter Web
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

# Copiar arquivos de dependências
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Copiar o restante do código fonte
COPY . .

# Compilar para Web (PWA com canvaskit/html e otimizações)
RUN flutter build web --release

# Stage 2: Servir com Nginx Alpine de alta performance
FROM nginx:alpine

COPY raiztur/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

