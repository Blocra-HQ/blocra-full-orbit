# Parallel work plan: Steps 4–7 (started 23 Dec 2026)

The owner asked for all of Steps 4, 5, 6 and 7 to run at the same time, testing as they go.
Each workstream (W1–W10) has its own git worktree, its own files, its own ports and its own tests.
This file is the contract between them. Change it only from the coordinator.

## Rules for every workstream

- **Worktree:** never edit the shared checkouts in `~/Blocra-HQ/<repo>`. Create your own:
  `git -C ~/Blocra-HQ/<repo> worktree add ~/Blocra-HQ/wt/<id>-<repo> -b <id> origin/main`.
- **Frontend worktrees:** reuse dependencies: `ln -s ~/Blocra-HQ/blocra-frontend/node_modules node_modules`.
  If you must add an npm package, say so in your report; the coordinator installs it in the shared checkout.
- **Backend worktrees:** share one build directory so cargo doesn't rebuild everything per worktree:
  `export CARGO_TARGET_DIR=~/Blocra-HQ/.cargo-target-<id>` is NOT allowed (disk); use
  `export CARGO_TARGET_DIR=~/Blocra-HQ/.cargo-target` (cargo locks it, builds queue).
- **Own files only.** Shared files (`src/routes.rs`, `src/services.rs`, `Cargo.toml`, `src/routes/openapi.rs`,
  `openapi.json`, frontend `src/App.tsx`, `AuthenticatedSidebar.tsx`, `package.json`) get the smallest possible
  edit (one line to register a module or route). Expect to rebase over others' one-line edits.
- **Commits:** small, clear messages, author Ndifreke000 (the repo git config), footer
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Never force-push, squash, rewrite or backdate.
- **Landing on main:** when a coherent piece passes its tests: `git fetch origin && git rebase origin/main`,
  rerun the tests, then `git push origin HEAD:main`. If the push is rejected, fetch, rebase, retest, retry.
  Backend: `cargo test` and `cargo clippy --all-targets` clean (default features; also `--features multichain`
  if you touched shared code). Frontend: `npx tsc --noEmit -p tsconfig.app.json`, `npx eslint <your files>`, `npx vite build`.
- **Test as you go:** unit tests next to the code, plus a live check against a local backend on your port.
- **Honesty:** real data only, testnet only for writes, label demo data, never invent figures.
- **Secrets:** never print, log or commit one. `.env.example` only. Stellar identities via `stellar keys`.
- **Ask, don't do** (report it back instead): creating a GitHub repo, publishing to npm, anything paid,
  any mainnet transaction, sending email to anyone but the owner, deleting a repo or real user data.
- **Design:** follow `DESIGN.md` (Power BI-style charts via `src/lib/chartTheme.ts` and
  `src/components/charts/Visual.tsx`; Apple system colours; no "Stellar" in UI text; glass panels).
- **Report:** finish with what landed on main (commit hashes), test results, and anything blocked.

## Ports (local backend / vite)

| ID | Workstream | Backend | Vite |
|---|---|---|---|
| W1 | Backend core: projects, sources CRUD, API keys, v1 events/metrics, owner verification, GitHub link | 5101 | – |
| W2 | Backend connectors: SSRF guard, REST, Postgres (read-only), files, AI profiling + recipes | 5102 | – |
| W3 | Frontend: Projects, sources, keys, recipes UI | 5103 | 8103 |
| W4 | SDK + React embeds (`~/Blocra-HQ/blocra-sdk`, local only) | 5104 | – |
| W5 | Backend: Proof Report engine, quarters, chart grammar, reconciliation, share links, email | 5105 | – |
| W6 | Backend: Agent Payments (x402/MPP), facilitator registry, daily signed snapshots | 5106 | – |
| W7 | Frontend: Proof Report page, Verified Reports page, Agent Payments page | 5107 | 8107 |
| W8 | Demo Merchant (`~/Blocra-HQ/blocra-demo-merchant`, local only), testnet | 5108 | 8108 |
| W9 | The Book (Step 6) | 5109 | 8109 |
| W10 | Quality gate + submission repo (Step 7) | 5110 | 8110 |

Run a local backend with `DATABASE_URL=sqlite:/tmp/claude-1000/s/876681710005/scratchpad/<id>/db.sqlite?mode=rwc`,
`ANALYTICS_DATABASE_URL` alongside it, `PORT=<port>`, `JWT_SECRET` and `BLOCRA_CREDENTIALS_KEY` random test values,
and the mock OAuth server (`/tmp/claude-1000/s/876681710005/scratchpad/e2e/`) for signed-in tests.

## Shared data model (migration `015_projects_sources_keys.sql`, on main)

Tables: `projects`, `project_sources`, `source_challenges`, `api_keys`, `app_events`, `source_rows`, `metric_recipes`.
Read the migration for columns. Credentials: `crate::services::credentials::{seal, open, source_aad, configured}`
(AES-256-GCM, key from `BLOCRA_CREDENTIALS_KEY`, source id bound as associated data).

## API contract (Step 4)

All `/api/projects/*` routes need a session (cookie + CSRF) and check that the caller owns the project
(404 for someone else's project, never 403, so ids don't leak). JSON envelope `{ "success": true, ... }`
as in the rest of the API; errors via `AppError` (generic messages for internal errors).

**W1 owns:**
- `GET /api/projects` → `{ projects: [Project] }`; `POST /api/projects` `{name, description?, logo_url?, github_repo?}` → `{ project }`
- `GET|PATCH|DELETE /api/projects/{id}` (DELETE removes everything: sources, rows, events, keys, recipes)
- `GET /api/projects/{id}/sources` → `{ sources: [Source] }` (never includes secrets; `has_secret: bool`)
- `POST /api/projects/{id}/sources` `{kind, name, config, secret?}`; kinds: `stellar_contract {contract_id}`,
  `stellar_asset {code, issuer?}`, `rest {url, openapi_url?, auth: none|api_key_header|bearer, header_name?}` +
  secret `{token}`, `postgres {host, port, database, user, sslmode}` + secret `{password}`, `events {}`,
  `file {filename}` (rows uploaded via W2's route), `github {repo}`. Validation of shapes is W1's; connecting/testing is W2's.
- `DELETE /api/projects/{id}/sources/{sid}` → deletes the source and all its data (rows, events, recipes)
- Owner verification: `POST /api/projects/{id}/sources/{sid}/verify/challenge` → `{ account, message, challenge_id }`
  (the contract's admin/deployer or asset issuer); `POST .../verify` `{challenge_id, signature}` (Ed25519 over the
  message by that account, base64) → source with `verified_at`. GitHub source: verified when the signed-in user's
  GitHub identity can read the repo (GitHub API with the user's identity is not stored, so use the public API +
  the linked GitHub login as owner/collaborator check; say what is checked).
- API keys: `GET /api/projects/{id}/keys`; `POST /api/projects/{id}/keys` `{name, kind: secret|publishable, scopes[], expires_in_days?}`
  → `{ key: {...}, token: "blc_sk_..." }` (token shown once); `DELETE /api/projects/{id}/keys/{kid}` revokes.
  Token format `blc_sk_` / `blc_pk_` + 40 base32 chars. Stored: `sha256(pepper || token)`. Publishable keys may only hold
  read scopes. Helper for others: `crate::services::api_keys::authenticate(req, pool, scope) -> Result<ProjectKey, AppError>`
  reading `Authorization: Bearer <token>`; updates `last_used_at`; 401 for missing/unknown/revoked/expired, 403 for scope.
- Public API (API-key auth, no cookies, no CSRF; CORS `*` only for GET with publishable keys):
  - `POST /api/v1/events` (scope `events:write`) `{ events: [{name, idempotency_key, occurred_at?, account?, tx_hash?, amount?, asset?, properties?}] }`
    max 500 per call → `{ accepted, duplicates, rejected: [{index, message}] }`; duplicates by `(project_id, idempotency_key)` are not errors.
  - `GET /api/v1/metrics?from=&to=&name=` (scope `metrics:read`) → event counts by name and by day, amount sums by asset,
    plus each saved recipe's latest value where cheap.
  - `GET /api/v1/project` (any valid key) → the key's project summary.

**W2 owns** (files `src/services/ssrf.rs`, `src/services/connectors/*`, `src/services/profiling.rs`, `src/routes/connectors.rs`):
- `POST /api/projects/{id}/sources/{sid}/test` → `{ ok, detail }` (REST: fetch through the SSRF guard; Postgres: connect,
  refuse roles that can write, list tables; file/events: row counts)
- `POST /api/projects/{id}/sources/{sid}/upload` (multipart, CSV or JSON, ≤ 5 MB, ≤ 50 000 rows) → rows into `source_rows`
- `GET /api/projects/{id}/sources/{sid}/schema` → columns with types and statistics (no raw rows)
- `POST /api/projects/{id}/sources/{sid}/profile` → AI-proposed recipes (users, payments, revenue, retention, failures, funnels,
  plus on-chain matching by tx hash / memo / account); the model sees schema + statistics + aggregates only. Without
  `AI_BASE_URL`, a deterministic rule-based proposer is used and labelled as such.
- `GET|POST /api/projects/{id}/recipes`, `PATCH|DELETE /api/projects/{id}/recipes/{rid}`, `POST .../recipes/{rid}/run` → `{ value, series?, sql_or_path }`
- SSRF guard: https only; resolve and refuse private, loopback, link-local, CGNAT, multicast, unspecified, ULA, IPv4-mapped
  private and metadata addresses; pin the resolved address for the request; no redirects; 10 s timeout; 2 MB cap.
- Postgres: refuse superuser/createrole/createdb and any table with INSERT/UPDATE/DELETE/TRUNCATE or schema CREATE privilege;
  every query in `BEGIN READ ONLY` with `SET LOCAL statement_timeout` and a row limit; SSRF checks on the host too.

## Contract between Step 5 workstreams

- W5 serves `GET /api/proof-reports/{id}` and `POST /api/proof-reports` (project, period) returning a `ProofReport` JSON with
  `cover`, `sections[]` where each section has `chart: ChartSpec` (the chart grammar, validated server-side), `narrative`
  (from computed figures), `reconciliation` (waterfall buckets + record lists with tx links), `methodology`, `coverage`,
  and the signed attestation. W5 writes the TypeScript type for it in the frontend at `src/types/proofReport.ts`
  (W7 consumes it). Share links: `POST /api/proof-reports/{id}/share` `{expires_in_days?}` → `{url}`, revoke with DELETE.
  Email: `POST /api/proof-reports/{id}/email` via a transactional provider configured by env (disabled with a clear
  message when unset; the owner provides the key).
- W6 serves `GET /api/agent-payments/summary|daily|facilitators|snapshots` and the signed daily snapshot; W7 builds the page.
- W8's Demo Merchant uses W4's SDK (`file:` dependency on the local package until it is published).
