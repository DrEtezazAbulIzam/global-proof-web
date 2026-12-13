# Deploying Global-Proof Web (for the server admin)

One container: public site, web app and model files. No database, no secrets.

## First time
```bash
git clone --recurse-submodules https://github.com/DrEtezazAbulIzam/global-proof-web.git /opt/global-proof-web
cd /opt/global-proof-web
docker compose up -d --build          # listens on 127.0.0.1:8081
```
`--recurse-submodules` also fetches `app/` (the global-proof-app repository); the same GitHub access is used.

Check:
```bash
curl http://127.0.0.1:8081/healthz          # -> ok
curl -I http://127.0.0.1:8081/app/           # -> 200, with Cross-Origin-Opener-Policy / Embedder-Policy headers
curl -I http://127.0.0.1:8081/models/v1/gector-roberta-base-5k/model.int8.onnx   # -> 200, ~129 MB
```

## Domain (server Nginx)
Set up once from **global-proof-api**: `deploy/nginx/global-proof.conf` (steps 1–2 of its `DEPLOY.md`).
The main domain sends `/api/` and `/verify/` to the API and everything else to this container (port 8081).

## Updating
```bash
cd /opt/global-proof-web
git pull --recurse-submodules && git submodule update --init
docker compose up -d --build
```

## Notes
- The build checks the model files against `SHA256SUMS`; a damaged file stops the build.
- The GECToR weights in the model bundle are for **non-commercial use only** (see NOTICE.txt in the bundle).
