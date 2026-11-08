# Landing page (raiztur.com): site estático servido pelo Nginx.
# Contexto de build: pasta ./landing
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/
COPY assets /usr/share/nginx/html/assets
COPY img /usr/share/nginx/html/img
COPY video /usr/share/nginx/html/video
COPY link /usr/share/nginx/html/link
COPY download /usr/share/nginx/html/download

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
