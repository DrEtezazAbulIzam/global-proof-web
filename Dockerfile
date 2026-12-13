# Global-Proof web container: public site, web version of the app and model files, served by Nginx.
#   git clone --recurse-submodules ...  &&  docker compose up -d --build   ->  http://127.0.0.1:8081
#
# app/ is the global-proof-app repository (git submodule): the browser version is built from the
# same code as the Android and iPhone apps, so the two never drift apart.

# ---- 1. web app (from the App repository)
FROM node:22-slim AS app
WORKDIR /src
COPY app/package.json app/package-lock.json app/tsconfig.base.json ./
COPY app/packages ./packages
COPY app/apps/web ./apps/web
# --ignore-scripts: native add-ons pulled in by libraries are not needed for the web build
RUN npm ci --ignore-scripts --no-audit --no-fund
RUN npm run build

# ---- 2. public site
FROM node:22-slim AS site
WORKDIR /site
COPY landing ./
RUN node build.mjs

# ---- 3. model bundle, checked against its SHA256SUMS
FROM alpine:3.20 AS models
WORKDIR /m
COPY models/global-proof-models-v1.tar.gz .
RUN tar -xzf global-proof-models-v1.tar.gz && cd global-proof-models-v1 && sha256sum -c SHA256SUMS

# ---- 4. serve
FROM nginx:1.27-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=site /site/dist /usr/share/nginx/html
COPY --from=app /src/apps/web/dist /usr/share/nginx/html/app
COPY --from=models /m/global-proof-models-v1/ /usr/share/nginx/html/models/v1/
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1/healthz || exit 1
