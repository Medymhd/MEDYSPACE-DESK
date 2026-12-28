# Deploying MEDYSPACE Desk

## 1. API — Render

Service: `medyspace-desk-api` (defined in `render.yaml` in this repository).

- Repository: `Medymhd/MEDYSPACE-DESK`, branch `main`
- Build: `pnpm install --frozen-lockfile --prod=false && pnpm --filter @app/medydesk-api db:generate && pnpm --filter @app/medydesk-api... build`
- Start: `node apps/medydesk-api/dist/deskServer.js`
- Health check: `/v1/health`
- Custom domain: `api.medyspace.co.ke`

Set these secrets in Render (`sync: false`): `DATABASE_URL` (dedicated Desk database), `JWT_SECRET`, `RELAY_HMAC_SECRET`, `SECRET_MASTER_KEY`, `BOOTSTRAP_TOKEN`, `RESEND_API_KEY`, `RESEND_WEBHOOK_SECRET`, `CRON_SECRET`, `INTAKE_SECRET`, `INTAKE_WORKSPACE_ID`, `GROQ_API_KEY`, `GEMINI_API_KEY`, `OPENROUTER_API_KEY`, and optional social/Google OAuth credentials (`META_APP_ID`, `META_APP_SECRET`, `META_WEBHOOK_VERIFY_TOKEN`, `TIKTOK_CLIENT_KEY`, `TIKTOK_CLIENT_SECRET`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`).

Run migrations before or during release (the service start does not mutate the schema automatically):

```powershell
$env:DATABASE_URL="<dedicated Neon connection string>"
pnpm --filter @app/medydesk-api db:migrate
```

## 2. PWA — Cloudflare Pages

Project: `medyspace-desk` — domain `desk.medyspace.co.ke`.

Build with the production API URL:

```powershell
$env:VITE_API_URL="https://api.medyspace.co.ke"
pnpm --filter @app/desk build
pnpm exec wrangler pages deploy apps/desk/dist --project-name medyspace-desk --branch main
```

The Pages project is deployed by direct upload from this repository. The old GitHub link to the `MEDYSPACE` repo was disconnected; reconnect it to `Medymhd/MEDYSPACE-DESK` in Cloudflare Pages settings if you want automatic Git builds, with root directory `apps/desk`, build command `cd ../.. && corepack enable && corepack prepare pnpm@10.17.1 --activate && pnpm install --frozen-lockfile && pnpm --filter @app/desk... build` (or root directory left blank and `pnpm install --frozen-lockfile && pnpm --filter @app/desk... build`), output directory `apps/desk/dist`, and `VITE_API_URL=https://api.medyspace.co.ke`.

Manual/direct-upload deploy:

```powershell
$env:VITE_API_URL="https://api.medyspace.co.ke"
pnpm --filter @app/desk build
pnpm exec wrangler pages deploy apps/desk/dist --project-name medyspace-desk --branch main
```

## 3. Scheduler — Cloudflare Worker

`workers/keepalive/wrangler.toml` defines the cron worker that pings the API health endpoint and invokes:

- `POST /v1/social/publish-due`
- `POST /v1/agents/cron-run`
- `POST /v1/recon/discovery/tick`
- `POST /v1/model-intelligence/cron`

Set `CRON_SECRET` as a Worker secret and deploy:

```powershell
pnpm exec wrangler deploy --config workers/keepalive/wrangler.toml
```

## 4. Post-deploy checks

```powershell
curl.exe -s https://api.medyspace.co.ke/v1/health
# => {"ok":true,"service":"desk-api"}

curl.exe -s -o NUL -w "%{http_code}" https://desk.medyspace.co.ke/sw.js
# => 200
```

Then open `https://desk.medyspace.co.ke`, sign in, and confirm Today, Growth OS, Pipeline, Concept Studio, Media Studio, Social Studio and Front Desk load.
