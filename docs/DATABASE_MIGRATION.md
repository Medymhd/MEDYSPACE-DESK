# Moving Desk data to its own database

MEDYSPACE Desk now has its own Prisma schema and migration history. The schema keeps the existing table names so a shared-database workspace can be copied across without changing IDs, tokens, or public URLs.

## What moves

The Desk schema owns these tables:

- Identity: `users`, `workspaces`, `workspace_members`, `provider_connections`
- Desk / Reach: `desk_leads`, `desk_threads`, `desk_messages`, `desk_drafts`, `desk_closings`, `desk_campaigns`, `desk_autopilot_policies`, `email_suppressions`, `agent_runs`
- Workspace truth and memory: `workspace_facts`, `workspace_notes`, `workspace_profiles`, `workspace_playbooks`, `audit_events`
- Recon: `recon_cards`, `recon_queue_states`
- Social: `social_accounts`, `social_posts`
- Concept Studio: `concept_assets`, `concept_projects`, `concept_revisions`, `concept_model_scores`
- Model Intelligence: `ai_providers`, `ai_model_endpoints`, `ai_provider_health_checks`, `model_benchmark_runs`, `model_rankings`

All newer feature state (Business Truth, growth events/history, visibility, Front Desk bookings/services/customers, media jobs/arrivals, social plans/inbox/reviews/ads, sending and onboarding settings) lives inside `workspaces.policy_json`, so copying `workspaces` moves it too.

## Cutover steps

Do this in a maintenance window with writes paused. Verify against a fresh database first.

1. **Create a dedicated Desk database** (separate Neon project or separate database on a dedicated server; never Velari's database).
   - Set `DATABASE_URL` to that database in `.env` and in the Render service `medyspace-desk-api`.
2. **Apply the Desk schema migrations** from this repo:
   ```powershell
   pnpm install
   pnpm db:migrate
   ```
3. **Copy data from the old shared database** (source = old `DATABASE_URL`, target = new Desk `DATABASE_URL`). Copy only the tables listed above, using `pg_dump --data-only` / `psql` or a data migration script. Preserve IDs and `workspace_members` so existing users keep access.
4. **Start the API** and verify:
   - `GET /v1/health` returns `{ "ok": true, "service": "desk-api" }`
   - `/v1/health/ready` reports database ok
   - Existing booking links, live concept sites, arrival pages and public share links still resolve
   - Sign-in works for existing users (password hashes move with `users`)
5. **Rotate Desk secrets** if you want session/secret isolation from the old platform:
   - `JWT_SECRET` (forces re-login)
   - `SECRET_MASTER_KEY` only **after** re-sealing provider connections, since existing encrypted tokens depend on it. Keep the same master key if you are moving tokens as-is.
6. **Keep the old shared database read-only** until you have confirmed Desk data and backups, then Velari can drop its copied Desk tables separately.

The local development database `medydesk` can be created with:

```powershell
docker exec medyspace-desk-postgres createdb -U app medydesk
$env:DATABASE_URL="postgresql://app:app@127.0.0.1:5433/medydesk"
pnpm db:migrate
```
