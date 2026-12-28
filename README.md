# MEDYSPACE Desk

**Growth OS for local businesses** — one Business Truth feeding a Growth Score, next best actions, presence, visibility, attribution, a unified inbox, bookings, concepts, media and social publishing.

This is the standalone **MEDYSPACE Desk** repository. It is separate from the Velari platform repository (`Medymhd/VELARI`) and owns its own:

- PWA frontend (`apps/desk`)
- API service (`apps/medydesk-api`)
- PostgreSQL database schema and migrations (`apps/medydesk-api/prisma`)
- shared Desk packages (`packages/*`)
- contracts/document templates (`contracts/`)
- hosted operations (`workers/keepalive`, `tools/recon`)

Public product hosts:

- Desk PWA: `https://desk.medyspace.co.ke`
- API: `https://api.medyspace.co.ke`

## Repository layout

```text
apps/
  desk/                 React + Vite PWA (service worker, manifest, Growth OS UI)
  medydesk-api/         Fastify + Prisma API (own schema, migrations and auth)
packages/
  ai-runtime/           Image optimisation, OCR and offer-card rendering
  brand/                Product identity constants
  observability/        Structured logging
  security/             Secret envelope encryption, redaction, policy helpers
  ui/                   Shared CSS primitives
contracts/              Quotation / service-agreement HTML templates and assets
workers/
  keepalive/            Cloudflare Worker cron (health, social due posts, agent run, discovery tick, model intel)
tools/
  recon/                Recon Card screening worker and import scripts
  prospect/             Lead screening/import helpers
  concepts/             Concept Studio benchmark
  models/               Model Intelligence weight crawl
  benchmark/            Model Intelligence benchmark lab and daily runner
  telegram/             Telegram bot setup notes
```

## Requirements

- Node.js 22
- pnpm 10 (`corepack enable`)
- PostgreSQL 16 (pgvector image works; local development uses port **5433**)

## Local setup

```powershell
pnpm install
Copy-Item .env.example .env
# Start local Postgres if needed (Docker, port 5433):
docker compose up -d postgres
pnpm db:migrate
pnpm build
pnpm test
```

Run locally:

```powershell
pnpm dev:api     # http://localhost:8787 (health: /v1/health)
pnpm dev:desk    # http://localhost:5174
```

Set `VITE_API_URL=http://localhost:8787` when building the PWA locally.

For a quick local login in development, set `DEV_AUTH=true` in `.env` and use `POST /v1/auth/session` with an email. Production uses `/v1/auth/login` and `/v1/auth/bootstrap` with `BOOTSTRAP_TOKEN`.

### Database

The Desk API owns its Prisma schema at `apps/medydesk-api/prisma/schema.prisma` and migrations under `apps/medydesk-api/prisma/migrations/`.

```powershell
pnpm db:generate    # prisma generate
pnpm db:migrate     # prisma migrate deploy (apply migrations)
pnpm db:push        # fast local sync without a migration
```

Use a dedicated database for Desk — do **not** point `DATABASE_URL` at Velari's database. See [docs/DATABASE_MIGRATION.md](docs/DATABASE_MIGRATION.md) for moving an existing shared-database Desk workspace across.

## Tests

```powershell
pnpm build
pnpm test
node --test tools/recon/recon-worker.test.mjs
```

The API test suite runs with Node's built-in test runner and uses `node:assert/strict`; the CI workflow also provisions a fresh PostgreSQL service, applies the Desk migrations, generates the Prisma client, builds everything and runs the tests.

## Deployment

- **API:** Render service `medyspace-desk-api` (`render.yaml`), health check `/v1/health`, canonical host `api.medyspace.co.ke`. Set `DATABASE_URL` to the dedicated Desk database and provide the secrets marked `sync: false` in `render.yaml`.
- **PWA:** Cloudflare Pages project `medyspace-desk`, production domain `desk.medyspace.co.ke`, built with `VITE_API_URL=https://api.medyspace.co.ke`. Deployment uses direct upload from this repository (the Pages project is not linked to the old Velari repo):
  ```powershell
  $env:VITE_API_URL="https://api.medyspace.co.ke"
  pnpm --filter @app/desk build
  pnpm exec wrangler pages deploy apps/desk/dist --project-name medyspace-desk --branch main
  ```
- **Keepalive / scheduler Worker:** `workers/keepalive` (Cloudflare Worker cron, authenticates to the API with `CRON_SECRET`, calls `https://api.medyspace.co.ke`).
- **Optional Google OAuth (Google Business Profile + Search Console):** set `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` on Render. Without them the visibility checklist and manual monthly numbers work as normal.

See [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) for the full cutover checklist.

## Product safety rules

- Nothing is sent automatically unless the workspace policy allows it.
- BYOK provider keys are encrypted server-side and never returned or logged.
- No invented claims, prices, reviews or proof: generated copy and concepts use owner-supplied facts only.
- Reach limits and sending windows: `30 new / 20 follow-ups / 50 replies per day`, every day `08:00–20:00 EAT`, monitored bounce rate with automatic pause at ≥5% over ≥20 sends (where outreach is enabled).
- Closing uses bank transfer / M-PESA only (50% deposit, 50% balance); no card or payment gateway in the product.

## Licensing

See [LICENSE.md](LICENSE.md), [LICENSE-APPL.md](LICENSE-APPL.md), [LICENSE-CLIENT.md](LICENSE-CLIENT.md) and [CLA.md](CLA.md).
