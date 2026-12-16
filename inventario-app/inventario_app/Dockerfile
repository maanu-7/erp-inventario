# Etapa 1: compilación de Flutter Web
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./

RUN flutter pub get

COPY lib ./lib
COPY web ./web

ARG API_BASE_URL=http://localhost:8082/api

RUN flutter build web --release --no-pub \
    --dart-define=API_BASE_URL=${API_BASE_URL}

# Etapa 2: servidor web Nginx
FROM nginx:alpine

COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80