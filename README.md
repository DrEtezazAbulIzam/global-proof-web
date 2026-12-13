# Global-Proof — Web

Everything the public domain serves, in one Docker container (Nginx):

| Path | What |
|---|---|
| `/`, `/en/`, `/tr/` | public site (Arabic, English, Turkish), privacy, terms, sitemap, robots |
| `/app/` | the web version of the app (installable from the browser) |
| `/models/v1/` | model files, downloaded once by each browser and by the Android / iPhone apps |

`/api/` and `/verify/` are served by **global-proof-api**; the server's Nginx routes them there.

## Layout
```
landing/   public site generator (node build.mjs -> landing/dist)
app/       global-proof-app as a git submodule: the web app is built from the same code as the phone apps
models/    model bundle (checked against SHA256SUMS during the build)
docker/    Nginx settings inside the container
```

## Keeping the web and the apps in step
The `app/` folder points at one commit of **global-proof-app**. To publish the latest app code on the web:
```bash
git submodule update --remote app
git commit -am "Web: app updated" && git push
```
then update the server (see DEPLOY.md).

## Development
```bash
node landing/build.mjs                    # site -> landing/dist
cd app && npm install && npm run dev -w @global-proof/web
```
