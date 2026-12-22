# BlocRA backend audit (blocra-backend @ main, clean tree)

Scope: `/home/ndii/Blocra-HQ/blocra-backend`, cross-referenced against `/home/ndii/Blocra-HQ/blocra-frontend/src`. Read-only: nothing in either repo was edited. Live probes went to the running instance on :5055 (GET requests and `POST /api/query/run` only). Probes that write data or could hurt the server (login bypass, runaway query, delete-account, XFF spoofing) ran against two throwaway instances I started from `target/debug` with scratch databases on :5077 and :5078. I stopped both afterwards.

Severity: blocker = must fix before judging or launch; major = fix this week; minor = cleanup.

## Route inventory

All paths are under the `/api` scope (`src/routes.rs:17`), except `/uploads`. Middleware order (`src/main.rs:162-173`) is RateLimit (outermost), then Logger, then CORS. "Auth" means the handler calls `jwt::extract_user_id`; "admin" means it also checks `users.role = 'admin'` in the database.

| # | Method | Path | Handler | Auth | Frontend caller(s) |
|---|---|---|---|---|---|
| 1 | GET | /api/health | routes::health::health_check | no | src/utils/debug.ts, src/utils/mobile.ts, src/pages/Settings.tsx |
| 2 | GET | /api/ | routes::health::root | no | none |
| 3 | POST | /api/auth/register | routes::auth::register → handlers::auth::register | no | src/contexts/AuthContext.tsx, src/lib/api.ts |
| 4 | POST | /api/auth/login | routes::auth::login → handlers::auth::login | no | src/contexts/AuthContext.tsx, src/lib/api.ts |
| 5 | POST | /api/auth/google | routes::auth::google_auth → handlers::auth::google_authenticate | no | src/contexts/AuthContext.tsx (via src/pages/Auth.tsx GIS button), src/lib/api.ts, src/pages/auth/GoogleCallback.tsx (broken: sends a `code`) |
| 6 | POST | /api/auth/wallet | routes::auth::wallet_auth_removed (always 410) | no | none |
| 7 | POST | /api/auth/stellar/challenge | routes::auth::stellar_challenge → auth::stellar_wallet::create_challenge | no | src/contexts/StellarWalletContext.tsx |
| 8 | POST | /api/auth/stellar/verify | routes::auth::stellar_verify → stellar_wallet::verify_challenge + handlers::auth::stellar_sign_in | no | src/contexts/StellarWalletContext.tsx |
| 9 | POST | /api/auth/refresh | routes::auth::refresh_token | token in body | none |
| 10 | GET | /api/auth/me | routes::auth::get_current_user | yes | none |
| 11 | GET | /api/auth/profile | routes::auth::get_profile (same as /me) | yes | src/contexts/AuthContext.tsx, src/lib/api.ts |
| 12 | PUT | /api/auth/profile | routes::auth::update_profile | yes | src/contexts/AuthContext.tsx (used by src/pages/Settings.tsx) |
| 13 | POST | /api/auth/upload-profile-image | routes::auth::upload_profile_image | yes | src/pages/Settings.tsx |
| 14 | POST | /api/auth/logout | routes::auth::logout (does nothing) | no | none |
| 15 | PUT | /api/auth/password | routes::auth::change_password | yes | src/pages/Settings.tsx |
| 16 | DELETE | /api/auth/account | routes::auth::delete_account | yes | src/pages/Settings.tsx |
| 17 | GET | /api/auth/oauth/config | routes::auth::get_oauth_config | no | src/pages/Auth.tsx, src/lib/api.ts |
| 18 | POST | /api/admin/login | routes::admin::admin_login | ADMIN_PASSWORD | src/pages/AdminDashboard.tsx |
| 19 | GET | /api/admin/dashboard | handlers::admin::get_admin_dashboard | admin | src/pages/AdminDashboard.tsx |
| 20 | GET | /api/admin/users | handlers::admin::get_all_users | admin | src/pages/AdminDashboard.tsx |
| 21 | GET | /api/admin/users/{user_id} | handlers::admin::get_user_activity | admin | none |
| 22 | GET | /api/admin/query-logs | handlers::admin::get_query_logs | admin | none |
| 23 | GET | /api/admin/feedback | routes::admin::get_feedback | admin | src/pages/AdminDashboard.tsx |
| 24 | POST | /api/contracts/query | handlers::contract::query_contract | yes | none |
| 25 | GET | /api/contracts/queries | handlers::contract::list_queries | yes | none |
| 26 | GET | /api/contracts/queries/{id} | handlers::contract::get_query | yes | none |
| 27 | POST | /api/contracts/save-query | handlers::contract::save_contract_query | yes | src/pages/ContractEventsEDA.tsx |
| 28 | GET | /api/contracts/saved-queries | handlers::contract::get_saved_queries | yes | none |
| 29 | GET | /api/contracts/{id}/interface | routes::contract_data::interface | no | none (mentioned in src/pages/Docs.tsx only) |
| 30 | GET | /api/contracts/{id}/calls | routes::contract_data::calls | no | src/pages/ContractEventsEDA.tsx |
| 31 | GET | /api/contracts/{id}/events | routes::contract_data::events | no | none (mentioned in src/pages/Docs.tsx only) |
| 32 | GET | /api/contracts/{id}/activity | routes::contract_data::activity | no | src/pages/ContractEventsEDA.tsx |
| 33 | POST | /api/contract/transactions | routes::contract_transactions::fetch_transactions (EVM via Alchemy) | no | src/services/UniversalEventFetcher.ts |
| 34 | GET | /api/dashboards | handlers::dashboard::get_dashboard_data | yes | none |
| 35 | GET | /api/dashboards/analytics | handlers::dashboard::get_analytics | no | none |
| 36 | GET | /api/dashboards/stats | routes::dashboard::get_blockchain_stats | no | src/pages/Index.tsx, src/pages/Auth.tsx |
| 37 | GET | /api/dashboards/history | routes::dashboard::get_history | no | src/pages/Index.tsx |
| 38 | GET | /api/queries | handlers::query::list_saved_queries | yes | none |
| 39 | POST | /api/queries | handlers::query::save_query | yes | none |
| 40 | GET | /api/queries/{id} | handlers::query::get_saved_query | yes | none |
| 41 | DELETE | /api/queries/{id} | handlers::query::delete_query | yes | none |
| 42 | POST | /api/feedback/submit | handlers::feedback::submit_feedback | optional | src/pages/Settings.tsx |
| 43 | POST | /api/dashboard-builder | create_dashboard | yes | src/pages/DashboardBuilder.tsx |
| 44 | GET | /api/dashboard-builder | get_dashboards | yes | src/pages/DashboardBuilder.tsx, src/pages/LibraryPage.tsx, src/pages/Profile.tsx |
| 45 | GET | /api/dashboard-builder/{id} | get_dashboard | yes | src/pages/DashboardBuilder.tsx |
| 46 | PUT | /api/dashboard-builder/{id} | replace_dashboard | yes | src/pages/DashboardBuilder.tsx |
| 47 | DELETE | /api/dashboard-builder/{id} | delete_dashboard | yes | src/pages/LibraryPage.tsx |
| 48 | POST | /api/dashboard-builder/{id}/widgets | add_widget | yes | none |
| 49 | PUT | /api/dashboard-builder/widgets/{id} | update_widget | yes | none |
| 50 | DELETE | /api/dashboard-builder/widgets/{id} | delete_widget | yes | none |
| 51 | GET | /api/dashboard-builder/suggest/{query_id} | suggest_chart | yes | none |
| 52 | GET | /api/ai/status | routes::ai::status | no | src/services/AIService.ts |
| 53 | POST | /api/ai/chat | routes::ai::chat | no | src/services/AIService.ts |
| 54 | POST | /api/ai/report | routes::ai::report | no | src/services/AIService.ts |
| 55 | POST | /api/ai/sql | routes::ai::sql | no | src/services/AIService.ts |
| 56 | GET | /api/query/schema | routes::sql::schema | no | src/lib/queryEngine.ts |
| 57 | POST | /api/query/run | routes::sql::run → Analytics::run_query | no | src/lib/queryEngine.ts, src/components/data-explorer/DataExplorer.tsx |
| 58 | GET | /api/reports/subjects | routes::reports::subjects | no | src/services/TractionReportService.ts |
| 59 | GET | /api/reports/traction | routes::reports::traction (`signed=true` for an Ed25519 envelope) | no | src/services/TractionReportService.ts |
| 60 | GET | /api/attestation/key | routes::reports::signing_key | no | src/services/TractionReportService.ts |
| 61 | GET | /uploads/{file} | actix_files::Files (`src/main.rs:172`) | no | profile pictures via `user.profile_picture` |

## Routes without a frontend caller

There are 24 API routes with no caller in the frontend. In addition, the frontend has 3 calls to routes that don't exist, and 1 call that always fails.

- [minor] (shouldnt) routes: `GET /api/` welcome JSON has no caller — src/routes/health.rs:10 — Fix: delete it, or redirect it to the docs.
- [minor] (shouldnt) routes: `POST /api/auth/wallet` is a 410 stub for the removed insecure wallet login — src/routes/auth.rs:12,66-73; no caller in the frontend — Fix: delete the route and `WalletAuthPayload` (src/handlers/auth.rs:31-36).
- [minor] (shouldnt) routes: `POST /api/auth/refresh` is unused, and it refreshes with the access token itself — src/routes/auth.rs:15 — Fix: replace it with a real rotating refresh token, or remove it.
- [minor] (shouldnt) routes: `GET /api/auth/me` duplicates `GET /api/auth/profile` (same handler) and has no caller — src/routes/auth.rs:16-17,122-152 — Fix: keep one of the two.
- [minor] (shouldnt) routes: `POST /api/auth/logout` has no caller and does nothing — src/routes/auth.rs:195-200 — Fix: implement server-side revocation (see Auth), or remove it.
- [major] (shouldnt) routes: the whole `contract_queries` CRUD layer is duplicated. `/api/contracts/query`, `/api/contracts/queries`, `/api/contracts/queries/{id}`, `/api/contracts/saved-queries` and `/api/queries` (GET, POST, GET {id}, DELETE {id}) all read or write the same table, and only `/api/contracts/save-query` has a caller — src/routes/contract.rs:8-12, src/routes/query.rs:6-10 — Fix: collapse them into one `/api/queries` resource (or the coming `/api/projects/...`) and delete the rest.
- [minor] (missing) frontend: `GET /api/contracts/{id}/interface` and `/events` are documented in Docs.tsx, but no page uses them — src/pages/Docs.tsx:387-388 — Fix: use them in the contract view (a named-events table), or keep them as public API only.
- [minor] (shouldnt) routes: `GET /api/dashboards` (per-user counts) has no caller — src/routes/dashboard.rs:32 — Fix: delete it.
- [minor] (shouldnt) routes: `GET /api/dashboards/analytics` is public and has no caller. It reveals total users, queries and dashboards (live: `{"total_dashboards":0,"total_queries":0,"total_users":0}`) — src/handlers/dashboard.rs:22-31 — Fix: delete it, or move it under admin.
- [minor] (shouldnt) routes: the widget sub-API (`POST /{id}/widgets`, `PUT/DELETE /widgets/{id}`, `GET /suggest/{query_id}`) is unused, because the frontend saves whole dashboards with PUT — src/routes/dashboard_builder.rs:12-15 — Fix: delete these routes along with `widget_preferences`.
- [minor] (shouldnt) routes: `GET /api/admin/users/{user_id}` and `/api/admin/query-logs` have no UI, and `query_logs` is never written — src/routes/admin.rs:11-12 — Fix: delete them, or build the admin view.
- [major] (missing) backend: the frontend calls `POST /auth/twitter`, `POST /auth/github` and `GET /auth/google/config`, and none of these routes exist (live: both GitHub and Google config return 404) — blocra-frontend/src/lib/api.ts:82-102 — Fix: implement GitHub OAuth (the brief requires it), and delete the Twitter and google/config client methods.
- [major] (shouldnt) frontend: `GoogleCallback.tsx` posts an OAuth authorization `code` as `token` to `/auth/google`. The backend validates it as an ID token, so this path always fails — blocra-frontend/src/pages/auth/GoogleCallback.tsx:17-20 vs src/handlers/auth.rs:202-243 — Fix: delete the callback route, or move both sides to a code+PKCE flow.
- [minor] (shouldnt) frontend/backend mismatch: sign-up sends `{firstName}`, but the backend reads `username`, so the name is dropped — blocra-frontend/src/pages/Auth.tsx:206 vs src/handlers/auth.rs:13-17 — Fix: send `username`, or accept `name`.

## Dead code & leftovers

- [major] (shouldnt) migrations: 002 (bounties), 003 (bounty_participants), 004 (submissions) and 005 (rewards) create 4 tables that no code reads or writes. A grep for `bount|submissions|rewards` in src/ finds only a JSON flag `"rewards": false`. Their `user_id` is also TEXT while `users.id` is INTEGER — migrations/002-005 — Fix: add a migration 014 that drops these tables. Don't delete the old files: sqlx checks applied migration checksums.
- [minor] (shouldnt) migrations: `007_create_subscriptions.sql.disabled` is a dead USDT payment and subscription schema (EVM chains). It shares version 007 with `007_add_password_hash.sql` — migrations/007_create_subscriptions.sql.disabled — Fix: delete the file. It was never applied, so this is safe.
- [major] (shouldnt) dead module: `src/middleware/activity_logger.rs` (102 lines) is never compiled. `src/middleware.rs` declares only `rate_limit`. As a result, `activity_logs` is written only by admin login (src/routes/admin.rs:96) and the admin dashboard is always empty — src/middleware.rs:1 — Fix: wire the module in (with IP minimisation), or delete it along with the admin stats that depend on it.
- [minor] (shouldnt) dead functions: `log_query_execution` and `log_report_generation` are `#[allow(dead_code)]` and never called, so `query_logs` and `report_logs` stay empty forever — src/handlers/admin.rs:354-412 — Fix: delete them, or call them from /query/run and /reports.
- [minor] (shouldnt) dead functions: `time_range::day` and `time_range::day_start` are unused (these are the only 2 `cargo build` warnings, and they fail clippy `-D warnings`) — src/services/time_range.rs:174,179 — Fix: delete them.
- [minor] (shouldnt) dead structs and fields: `#[allow(dead_code)]` hides unused items in 9 places: the `Config` fields jwt_secret, jwt_expiration, google_client_secret, rate_limit_max and rate_limit_window; `CreateUser`; `WalletAuthPayload`; `ActivityQuery`; an `AppError` variant; and `models/contract_query.rs:18` and `models/activity_log.rs:31` — src/config.rs:4, src/models/user.rs:20, src/handlers/admin.rs:6, src/errors.rs:5 — Fix: remove the allows and delete whatever the compiler then flags.
- [minor] (shouldnt) stub files: `src/auth.rs`, `src/middleware.rs` and `src/utils.rs` are one-line module files, and `handlers.rs`, `services.rs` and `models.rs` are also just module lists. This is fine, but it is inconsistent with `mod.rs`-free layout elsewhere — src/*.rs — Fix: optional.
- [major] (shouldnt) non-Stellar chain code: `src/services/starknet.rs` (166 lines), `src/services/alchemy.rs` (311, EVM), `src/services/chains.rs` (174) plus `src/config/chains.json` (37 chains: Starknet, 31 EVM, Solana, CometBFT), and the EVM, Solana and CometBFT stat builders in `src/handlers/dashboard.rs:38-985`. All are reachable publicly: live, `GET /api/dashboards/stats?chain=foo` lists 37 chains — src/routes/dashboard.rs:51-66 — Fix: put them behind an `ENABLED_CHAINS=stellar` setting (default stellar only) or a cargo feature `multichain`, so "other chains come back with one setting".
- [major] (shouldnt) route: `POST /api/contract/transactions` is EVM-only (Alchemy), outside the brief's Stellar scope — src/routes/contract_transactions.rs — Fix: put it behind the multichain feature, or delete it along with alchemy.rs.
- [minor] (shouldnt) dashboard: `routes::dashboard` builds a `StarknetRpc` for every worker even when only Stellar is used — src/routes/dashboard.rs:29 — Fix: build it only when the chain is enabled.
- [major] (shouldnt) unused dependencies: `google-oauth` (0 uses, and it pulls in `rsa` with RUSTSEC-2023-0071), `actix-ws` (0), `actix-governor` (0), `validator` (0) and the optional `lettre`/`email` feature (0 uses, 11 advisories in the lockfile) — Cargo.toml:15,26,38-39,59-63; `grep -rn google_oauth\|actix_ws\|actix_governor\|validator\|lettre src` returns 0 — Fix: remove them from Cargo.toml and run `cargo update -w`.
- [minor] (shouldnt) duplicate auth path: `/auth/me` and `/auth/profile` GET (see above), and `UserResponse` is exposed twice — src/routes/auth.rs:122-152 — Fix: merge them.
- [minor] (shouldnt) leftover references: the startup warning points to `RENDER_DEPLOYMENT.md`, and build.sh copies `.env.example`. Neither file exists — src/main.rs:94, build.sh:15 — Fix: add `.env.example` and fix the message.
- [minor] (shouldnt) `scripts/setup-production.sh` tells users to set `DATABASE_URL=sqlite:/tmp/blocra.db` (ephemeral) and prints a generated JWT secret to the terminal — scripts/setup-production.sh:29-31 — Fix: delete the script, or point it at /app/data and don't echo the secret.
- [minor] (shouldnt) `blocra-backend.service` (systemd) sets `ProtectSystem=strict` with `ReadWritePaths=/opt/blocra-backend/data`, but the server writes `./uploads` — blocra-backend.service:14-17, src/main.rs:124 — Fix: add uploads to ReadWritePaths, or delete the unit (Docker and Render are the documented paths).
- [minor] (shouldnt) health: the `uptime` field is the current unix time, not uptime — src/routes/health.rs:6-10 (live `"uptime":1797966191`) — Fix: record the start time once and report the difference, or rename the field.

## Configuration & env vars

Every `std::env::var` read (`grep -rn 'env::var\|env_i64(' src`):

| Var | Default | Where |
|---|---|---|
| HOST | 0.0.0.0 | src/config.rs:21 |
| PORT | 5000 (panics if non-numeric) | src/config.rs:22 |
| DATABASE_URL | `sqlite:/tmp/blocra.db` | src/config.rs:26 |
| JWT_SECRET | none: refuses to start if unset or under 32 chars | src/utils/jwt.rs:19, src/config.rs:33 |
| JWT_EXPIRATION | 86400 s | src/utils/jwt.rs:28, src/config.rs:34 |
| CORS_ORIGIN | `*` | src/main.rs:134, src/config.rs:38 |
| GOOGLE_CLIENT_ID | "" (Google sign-in disabled) | src/handlers/auth.rs:204, src/routes/auth.rs:207, src/config.rs:40 |
| GOOGLE_CLIENT_SECRET | "" (read, never used) | src/config.rs:42 |
| RATE_LIMIT_MAX_REQUESTS | 1000 (middleware) / 100 (Config, unused) | src/middleware/rate_limit.rs:69, src/config.rs:44 |
| RATE_LIMIT_WINDOW_SECS | 900 | src/middleware/rate_limit.rs:70, src/config.rs:48 |
| TRUST_PROXY | false | src/middleware/rate_limit.rs:76 |
| ADMIN_PASSWORD | unset = admin disabled; minimum 12 chars | src/routes/admin.rs:64 |
| ALCHEMY_API_KEY | "" | src/main.rs:81 |
| AI_BASE_URL / AI_MODEL / AI_API_KEY / AI_REASONING_EFFORT / AI_TIMEOUT_SECS | "" / gpt-oss default / none / low / 120 | src/services/ai.rs:68-89 |
| BLOCRA_SIGNING_SECRET | none (signed reports return 503) | src/services/attestation.rs:29 |
| STELLAR_NETWORK | mainnet (anything but `testnet`) | src/services/stellar.rs:190 |
| STELLAR_HORIZON_URL | SDF public Horizon list | src/services/stellar.rs:195 |
| STELLAR_HORIZON_TIMEOUT_SECS | 60 | src/services/stellar.rs:205 |
| RPC_URL_<CHAIN> (e.g. RPC_URL_STELLAR) | registry endpoints | src/services/chains.rs:44-51 |
| STARKNET_RPC_URL | public list | src/services/starknet.rs:23 |
| ANALYTICS_DATABASE_URL | `<dir of DATABASE_URL>/analytics.db` | src/services/analytics.rs:374 |
| ANALYTICS_COLLECT / ANALYTICS_EVENTS | true / true | src/services/collector.rs:33,37 |
| ANALYTICS_STELLAR_BACKFILL | 30 ledgers | src/services/collector.rs:46 |
| ANALYTICS_TX_RETENTION_HOURS / _BLOCK_RETENTION_DAYS / _EVENT_RETENTION_HOURS | 24 / 30 / 72 | src/services/analytics.rs:794,1029-1031 |
| KEEP_ALIVE / KEEP_ALIVE_URL / KEEP_ALIVE_MINUTES / RENDER_EXTERNAL_URL | on / – / 10 / set by Render | src/services/keep_alive.rs:15-31 |
| RENDER, DYNO | detection only | src/main.rs:43,90 |
| RUST_LOG | (env_logger) | src/main.rs:22 |

- [blocker] (shouldnt) secrets: `.env.production` is committed to git (`git ls-files` lists it; it has been in 3+ commits, e.g. d003b40), and it sets a 50-character placeholder `JWT_SECRET`. That passes the server's 32-character minimum, so anyone who deploys with this file runs with a publicly known signing key and anyone can mint tokens. The file also sets `CORS_ORIGIN=*` and `DATABASE_URL=sqlite:/tmp/...` — .env.production:19,34 — Fix: `git rm --cached .env.production`, add `.env.*` (except `.env.example`) to .gitignore, ship `.env.example` with empty values, and reject known placeholder secrets at startup.
- [major] (shouldnt) insecure default: when `CORS_ORIGIN` is unset it defaults to `*` (any origin; verified on :5077: `access-control-allow-origin: https://evil.example`) — src/main.rs:134-144 — Fix: default to no cross-origin access (or localhost only in dev), and require it to be set in production.
- [major] (shouldnt) insecure default: `DATABASE_URL` defaults to `/tmp/blocra.db`, which is lost on restart. The code only warns on Render/Heroku — src/config.rs:26-31, src/main.rs:90-95 — Fix: default to `./data/blocra.db`, and refuse /tmp when `RENDER` is set.
- [minor] (shouldnt) inconsistent default: `RATE_LIMIT_MAX_REQUESTS` is 100 in Config (unused) but 1000 in the middleware — src/config.rs:44 vs src/middleware/rate_limit.rs:69 — Fix: read it in one place.
- [minor] (shouldnt) unused config: `GOOGLE_CLIENT_SECRET` is read but never used (the ID-token flow needs no secret) — src/config.rs:42 — Fix: remove it, or use it when moving to code+PKCE.
- [minor] (missing) config: there is no `.env.example` documenting the ~35 variables. The README is the only place they are listed — repo root — Fix: add `.env.example` generated from the table above.
- [minor] (shouldnt) default: `STELLAR_NETWORK` treats anything other than `testnet` (typos included) as mainnet — src/services/stellar.rs:190-193 — Fix: accept only `mainnet` or `testnet`, and error on anything else.
- [minor] (missing) config: there is no `ENABLED_CHAINS` (or equivalent) switch, so non-Stellar chains can't be hidden or restored with one setting — src/services/chains.rs — Fix: add the setting (default `stellar`).
- [minor] (shouldnt) config: `Attestor::from_env()` and `StellarService::from_env()` run once per worker, so the "BLOCRA_SIGNING_SECRET not set" warning appears N times in the logs (seen 4 times in my instance's server.log) — src/routes/reports.rs:68 — Fix: build them once in main and share with `web::Data`.

## Auth & sessions

How it works today:
- **JWTs.** HS256 via `jsonwebtoken`. Claims are only `{sub: user_id, exp}`: no iat, iss, aud or jti. Tokens are created in `utils::jwt::create_token` (src/utils/jwt.rs:26-40) and checked with `Validation::default()` (exp is enforced, with 60 s leeway). Expiry is `JWT_EXPIRATION`, default 24 h. Tokens travel as `Authorization: Bearer`, and the frontend keeps them in `localStorage['auth_token']` (blocra-frontend/src/lib/api.ts:11-30). No cookies are used.
- **Admin.** `POST /api/admin/login` compares `ADMIN_PASSWORD` in constant time (sha256 + XOR fold). It then upserts `admin@blocra.com` with role `admin` and **no password_hash**, and issues an ordinary user JWT. Admin routes look up `users.role` on every request (`require_admin`, src/handlers/admin.rs:415).
- **Passwords.** bcrypt with DEFAULT_COST (12). Register enforces 8–72 characters (src/handlers/auth.rs:97-106).
- **Google.** The frontend uses Google Identity Services (`google.accounts.id`, ID-token "credential" popup; blocra-frontend/src/pages/Auth.tsx:126-137). The backend calls `oauth2.googleapis.com/tokeninfo` and checks `aud`, `exp` and `email_verified` (src/handlers/auth.rs:202-243). This is neither the implicit flow nor code+PKCE: it is an ID-token flow, verified remotely rather than against Google's JWKS.
- **Stellar wallet.** The backend issues a custom text challenge with a 244-bit nonce, a 5-minute TTL, stored in `wallet_challenges`, usable once. The wallet signs it (raw or SEP-53 `signMessage`), and the backend checks the Ed25519 signature against the G-address. This is not SEP-10 (no transaction, no home-domain binding) (src/auth/stellar_wallet.rs).
- **GitHub OAuth:** none. **Developer API keys:** none (no table, route or middleware).

Findings:

- [blocker] (shouldnt) login bypass: `/api/auth/login` signs in **any account without a password hash, whatever password is sent** ("Allow login without password for OAuth-only accounts"). This covers every Google user (attacker needs only their email) and the admin account. Verified on :5077: after one admin login, `POST /api/auth/login {"email":"admin@blocra.com","password":"definitely-wrong"}` returned a token, and that token read `GET /api/admin/users`. Log: `User 1 has no password set, allowing login` — src/handlers/auth.rs:143-153 — Fix: return 401 "Invalid credentials" when `password_hash` is NULL (and still run a dummy bcrypt verify for timing).
- [blocker] (shouldnt) account pre-hijacking: registration has no email verification, and Google sign-in merges into an existing account by email (`ON CONFLICT(email) DO UPDATE SET google_id`). An attacker can register `victim@gmail.com` with their own password. When the victim later uses "Sign in with Google", they land in the attacker's account, and the attacker keeps password access — src/handlers/auth.rs:76-128,181-190 — Fix: verify email ownership before linking. Link Google only into accounts whose email is verified, or make the user confirm the link while signed in.
- [major] (shouldnt) unverified email change: `PUT /api/auth/profile` lets a user set any unused email with no verification (verified on :5077: changed to `someone-else@gmail.com`). That account then captures that person's future Google sign-in (same merge as above) — src/handlers/auth.rs:495-505 — Fix: require verification of the new address, and never auto-link Google into an unverified email.
- [major] (missing) logout/revocation: `POST /api/auth/logout` is a no-op. Tokens stay valid until expiry after logout, password change or admin demotion (verified: `/auth/me` still works after logout) — src/routes/auth.rs:195-200 — Fix: add a `sessions` table (jti, user_id, expires_at, revoked_at) checked in `extract_user_id`, or a per-user `token_version` claim that is bumped on logout and password change.
- [major] (shouldnt) refresh design: `/api/auth/refresh` accepts the access token itself and issues a fresh 24 h token, so a stolen token can be renewed forever. The manual `claims.exp < now` check repeats what Validation already does — src/handlers/auth.rs:342-374 — Fix: issue a separate rotating, hashed refresh token stored server-side, or drop refresh.
- [major] (shouldnt) token storage: JWTs live in localStorage, so any XSS steals the session, and there is no CSP (see CORS & headers) — blocra-frontend/src/lib/api.ts:21 — Fix: move to an `HttpOnly; Secure; SameSite=Lax` session cookie with CSRF protection, or at least short-lived tokens plus a CSP.
- [major] (missing) GitHub OAuth: the brief requires Google **or GitHub** sign-in. There is no backend route, and the frontend calls `/auth/github`, which returns 404 — src/routes/auth.rs:7-24 — Fix: add `GET /api/auth/github/start` (state + PKCE) and `/callback` with a server-side code exchange, linking by verified GitHub email only with consent.
- [major] (missing) account linking: wallet, Google and email accounts are separate users. Signing in with a wallet from Settings creates or switches to a different account instead of linking — src/handlers/auth.rs:323-340, blocra-frontend/src/pages/Settings.tsx:453 — Fix: add `user_identities(user_id, provider, subject)` with explicit link and unlink endpoints that require an active session.
- [major] (missing) developer API keys: there are no API keys or scopes for the SDK, REST API or CLI that the brief promises — n/a — Fix: add an `api_keys` table (hashed key, prefix, scopes, project_id, last_used, revoked_at) and `Authorization: Bearer blk_...` middleware.
- [major] (shouldnt) unauthenticated cost endpoints: `/api/ai/chat`, `/api/ai/report` and `/api/ai/sql` need no sign-in, so anyone can spend the AI provider budget, limited only by the global 1000 requests per 15 min per IP — src/routes/ai.rs:8-16 — Fix: require auth (or an API key) and add a per-user AI quota.
- [minor] (shouldnt) Google verification: the backend makes a remote `tokeninfo` call on every sign-in. Google documents that endpoint for debugging, not production. The code also doesn't check `iss`, and creates a fresh `reqwest::Client` for every call — src/handlers/auth.rs:208-221 — Fix: verify the ID token locally against Google JWKS (cached), checking iss, aud and exp; or switch to code+PKCE.
- [minor] (shouldnt) Stellar challenge: it is not SEP-10. There is no domain binding, and only the master key's Ed25519 signature is checked, so an account whose master key has weight 0 (disabled or compromised) can still sign in — src/auth/stellar_wallet.rs:136-176 — Fix: put the web domain in the challenge, and optionally check signer weights via Horizon (or adopt SEP-10).
- [minor] (shouldnt) user enumeration: register answers "An account with this email already exists", and login returns early without bcrypt for unknown emails (a timing difference) — src/handlers/auth.rs:92-94,134-140 — Fix: use a generic message and do a dummy verify.
- [minor] (shouldnt) password policy: `change_password` doesn't enforce the 72-byte bcrypt maximum that register enforces — src/handlers/auth.rs:266-270 — Fix: share one `validate_password()`.
- [minor] (shouldnt) status codes: non-admins get 401 rather than 403 on admin routes, and every admin route maps every error (including database errors) to 401 — src/routes/admin.rs:135-212 — Fix: return 403 for the role check and 500 for database errors.
- [minor] (shouldnt) admin model: admin is a shared password that mints a synthetic `admin@blocra.com` user with no per-person identity or audit trail — src/routes/admin.rs:80-87 — Fix: grant `role=admin` to real accounts (an env allowlist of emails or IDs) and drop the shared password.
- [minor] (missing) tests: there are no tests for login, register, Google, refresh, delete-account or the admin gate. Only the admin password comparison and the wallet challenge are tested (61 tests in total) — src/handlers/auth.rs — Fix: add actix `test::init_service` integration tests for each auth route, including the passwordless-login regression.

## CORS & headers

- [major] (shouldnt) CORS default: an unset `CORS_ORIGIN` means `allow_any_origin` (verified on :5077). With an explicit list, `supports_credentials()` is on, even though no cookies are used — src/main.rs:134-160 — Fix: require an explicit origin list in production, and drop `supports_credentials` unless you move to cookies.
- [minor] (shouldnt) CORS on errors: the rate limiter wraps outside CORS, so 429 responses carry no `Access-Control-Allow-Origin`, and browsers report a CORS error instead of "too many requests" (verified on :5078) — src/main.rs:168-170 — Fix: register `.wrap(RateLimitMiddleware)` before `.wrap(cors)` so CORS is outermost.
- [major] (missing) security headers: no response sets `Content-Security-Policy`, `Strict-Transport-Security`, `X-Frame-Options`/`frame-ancestors`, `X-Content-Type-Options: nosniff` or `Referrer-Policy` (verified on :5055 and :5077) — src/main.rs:162-173 — Fix: add `actix_web::middleware::DefaultHeaders` with these headers (HSTS only behind TLS). Set the frontend CSP in vercel.json.
- [minor] (missing) uploads: user-uploaded images are served without `nosniff` or `Content-Disposition`. Magic-byte checks limit the risk — src/main.rs:172 — Fix: add nosniff, and serve uploads from a separate origin or bucket.
- [minor] (shouldnt) error bodies: Actix's default JSON extractor errors come back as plain text (`Json deserialize error: expected ident at line 1 column 2` from :5055), unlike the JSON error envelope elsewhere — src/routes/sql.rs:11 (and every other `web::Json`) — Fix: set a global `JsonConfig::error_handler` that returns `{success:false,message}`.
- [major] (shouldnt) rate limiting: there is one global fixed window per IP (1000 requests per 15 min, in memory, reset on restart) for all routes, so login, register, the wallet challenge and AI get the same allowance as `/health` — src/middleware/rate_limit.rs:1-80 — Fix: add tight per-route buckets (for example login and register at 10/min per IP and per email, AI per user).
- [major] (shouldnt) rate-limit bypass: with `TRUST_PROXY=1` (set in render.yaml:36), the key is `realip_remote_addr()`, which takes the **leftmost** `X-Forwarded-For` value, and the client controls that. Verified on :5078 (limit 2): plain requests gave `200 200 429 429`, and requests with a different `X-Forwarded-For` each time gave `200 200 200 200` — src/middleware/rate_limit.rs:75-80 — Fix: when trusting Render, use the **rightmost** XFF hop (the one Render appends), or `peer_addr` combined with a trusted proxy list.

## SQL safety

The public endpoint `POST /api/query/run` (src/routes/sql.rs:41 → `Analytics::run_query`, src/services/analytics.rs:1046-1064):
- **Enforced by the database:** yes. Queries run on a separate read-only pool (`read_only(true)`, i.e. `mode=ro`, plus `PRAGMA query_only=ON`, 4 connections; src/services/analytics.rs:426-427). The unit test `read_only_pool_rejects_writes` passes.
- **Defence in depth:** the query must start with SELECT or WITH. It is limited to one statement, after string literals and comments are stripped. A keyword denylist rejects attach, detach, pragma, vacuum, insert, update, delete, drop, create and alter. The query is then wrapped as `SELECT * FROM (<sql>) LIMIT 1001`, which by itself makes any non-SELECT a syntax error.
- **Only the analytics database is exposed** (live `pragma_database_list` shows only `analytics.db`). `users` lives in a different file (`blocra.db`).
- **Limits:** at most 1000 rows (the 1001st sets `truncated`), a 64 KB JSON body (src/routes/sql.rs:11), 20,000 characters of SQL, and a 10 s `tokio::time::timeout`.

Live write attempts against :5055:

| SQL | Result |
|---|---|
| `PRAGMA writable_schema=1` | 400 "Only SELECT queries are allowed" |
| `ATTACH DATABASE '/tmp/x.db' AS x` | 400 "Only SELECT queries are allowed" |
| `SELECT load_extension('x')` | 400 "SQL error: not authorized" (blocked by SQLite) |
| `CREATE TEMP TABLE t(x)` | 400 "Only SELECT queries are allowed" |
| `WITH a AS (SELECT 1) INSERT INTO blocks SELECT * FROM a` | 400 "'INSERT' is not allowed" |
| `VACUUM` | 400 "Only SELECT queries are allowed" |
| `PRAGMA query_only=0` | 400 "Only SELECT queries are allowed" |
| `REPLACE INTO blocks VALUES(1)` | 400 "Only SELECT queries are allowed" |
| `select 1; select 2` | 400 "Only one statement per query" |
| `SELECT readfile('/etc/passwd')` | 400 "no such function: readfile" |
| `SELECT * FROM (SELECT 1) WHERE 1=1) UNION SELECT name FROM sqlite_master --` (wrapper breakout) | 400 syntax error |
| `SELECT * FROM pragma_table_info('blocks')`, `sqlite_master`, `pragma_database_list` | 200 (readable; reveals the server file path) |
| `SELECT 1 FROM blocks LIMIT 2000` | 200, capped by the wrapper |

- [blocker] (shouldnt) query timeout doesn't stop the query: `tokio::time::timeout` drops the future, but SQLite keeps running the statement on sqlx's worker thread. On :5077, `WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM c) SELECT count(*) FROM c` returned "Query took longer than 10s", but the process stayed at about 90% CPU. After 4 more such requests it was at 354% CPU, and then even `SELECT 1` timed out. One anonymous user can disable SQL, reports and every other reader of the 4-connection read-only pool — src/services/analytics.rs:1050-1053 — Fix: install a SQLite progress handler or call `sqlite3_interrupt` on timeout (sqlx `LockedSqliteHandle::set_progress_handler`), and cap concurrent queries per IP. Running queries in a disposable process is an alternative.
- [minor] (shouldnt) keyword list gaps: `replace` is missing from the denylist. This is harmless today because of the wrapper and the read-only pool, but the error message is misleading — src/services/analytics.rs:1222 — Fix: add `replace` and `reindex`, or rely on the read-only pool with a clear error.
- [minor] (shouldnt) information leak: `pragma_database_list` reveals the absolute database path (live: `/tmp/claude-1000/.../analytics.db`) — src/services/analytics.rs:1046 — Fix: block `pragma_` table-valued functions other than `pragma_table_info`, or accept the leak and document it.
- [minor] (missing) auth: the SQL endpoint is anonymous, with no per-user quota or logging (`query_logs` is never written) — src/routes/sql.rs:13 — Fix: allow anonymous use at a low rate, give signed-in users or API keys more, and log to query_logs.
- [minor] (shouldnt) dynamic SQL elsewhere: `delete_account` builds `DELETE FROM {table}` with `format!`, and `Analytics::open` builds `ALTER TABLE ... ADD COLUMN {col}` the same way. Both use constant lists, so they are safe, but they are worth a comment — src/handlers/auth.rs:310-315, src/services/analytics.rs:414-421 — Fix: keep the inputs constant, and turn the ALTERs into real migrations for the analytics database.
- [minor] (missing) migrations: the analytics schema is managed by `CREATE TABLE IF NOT EXISTS` plus `ALTER ... ADD COLUMN` with errors ignored (`let _ =`), so there is no versioning — src/services/analytics.rs:411-424 — Fix: give it a `sqlx::migrate!("./migrations/analytics")` set.

## Data & privacy

Personal data stored:
- `users`: email, username, password_hash, google_id, wallet_address, profile_picture, timestamps (migrations/001, 007).
- `feedback`: name, email, message, page, user_id (migrations/013).
- `activity_logs`: has ip_address and user_agent columns, currently written only for admin login.
- `wallet_challenges`: account, nonce.
- Profile images on disk under `uploads/profiles/profile_<user_id>_<ts>.<ext>`, publicly readable.
- Actix `Logger::default()` writes client IP, path and User-Agent to stdout for every request (src/main.rs:169).
- The analytics database holds only public Stellar data, but at per-account level (`activity_daily.account`).

- [major] (shouldnt) incomplete deletion: `DELETE /api/auth/account` leaves `feedback` rows, including name and email. Verified on :5077: after deletion, `feedback where user_id=2` still had 1 row. It also leaves uploaded profile image files on disk (still public at `/uploads/...`) and any pending `wallet_challenges` — src/handlers/auth.rs:299-318 — Fix: delete or anonymise feedback, `remove_file` every `uploads/profiles/profile_<id>_*`, and delete the account's wallet_challenges.
- [minor] (shouldnt) wrong comment: delete_account says "SQLite foreign keys are not enforced here". sqlx turns `foreign_keys` on by default, and `ON DELETE CASCADE` exists on most tables. The mismatch is in types (TEXT user_id in contract_queries, and widget_preferences.query_id INTEGER referencing a TEXT id) — src/handlers/auth.rs:299-300, migrations/006,009 — Fix: normalise `user_id` to INTEGER with a migration and lean on cascades.
- [major] (shouldnt) secret in an error response: the Alchemy URL embeds the API key in its path (`.../v2/{api_key}`). When the request fails (`.send().await?`), reqwest's error message includes the URL, and it is returned to the client as `"Failed to fetch transactions: {e}"` and logged at error level — src/services/alchemy.rs:198,246-251, src/routes/contract_transactions.rs:79-85 — Fix: call `e.without_url()`, send the key as a header, and return a generic 502.
- [minor] (shouldnt) logging: the full `DATABASE_URL` is logged 3 times at startup, which leaks credentials once you move to Postgres (the brief mentions Postgres). The Starknet RPC URL is logged per attempt and may contain a key — src/main.rs:37,62, src/db.rs:13, src/services/starknet.rs:88 — Fix: log host and database name only, with secrets redacted.
- [minor] (shouldnt) logging: `Logger::default()` logs full client IPs and User-Agents with no retention policy — src/main.rs:169 — Fix: use a custom format without UA, truncate IPs, and document this in the privacy notes.
- [minor] (shouldnt) database errors leak: `AppError::DatabaseError` returns `"Database error: <sqlx message>"` to clients, and many handlers wrap any error as `e.to_string()` — src/errors.rs:20-26, e.g. src/routes/dashboard.rs:49-52 — Fix: log the detail and return "Internal error" with a request ID.
- [minor] (shouldnt) public files: profile picture names are guessable (`profile_<user_id>_<unix_ts>`), old pictures are never deleted when replaced, and there is no per-user quota — src/handlers/auth.rs:460-470 — Fix: use random filenames, delete the previous file on update, and keep the stored path only.
- [minor] (missing) privacy: there is no data export endpoint and no privacy or retention documentation for the IP, UA and feedback data — n/a — Fix: add `GET /api/auth/account/export`, and document retention in SECURITY.md.
- [minor] (shouldnt) feedback abuse: `/api/feedback/submit` is anonymous, stores a caller-supplied email unverified, and is limited only by the global rate limit — src/handlers/feedback.rs:44-62 — Fix: add a per-IP cap and use the account email when signed in.

## Tests/clippy/audit

- [minor] (missing) `cargo build`: it succeeds with 2 warnings (`day` and `day_start` never used, src/services/time_range.rs:174,179) — Fix: delete them.
- [minor] (missing) `cargo test`: 61 passed, 0 failed, 1 ignored (`contract_spec::live::reads_mainnet_interfaces`, which needs the network), in 0.91 s. There are no HTTP-level route tests, and auth has none (see Auth) — Fix: add actix integration tests for auth, the admin gate, query/run (timeouts) and reports.
- [major] (shouldnt) `cargo clippy --all-targets -- -D warnings` fails with 9 errors (bin) and 8 (test): dead_code ×2 (time_range.rs:174,179), type_complexity ×1 (handlers/admin.rs:105), too_many_arguments ×2 (handlers/admin.rs:355, services/alchemy.rs:188), map_flatten ×2 (handlers/admin.rs:395,396), items_after_test_module ×1 (handlers/auth.rs:415), needless_borrow ×1 (services/alchemy.rs:165), map_identity ×1 (services/analytics.rs:876) — Fix: most go away when you delete the dead admin logging and alchemy code. Fix the rest, then add `cargo clippy -- -D warnings` and `cargo fmt --check` to CI.
- [major] (shouldnt) `cargo audit` (v0.22.2, run with `--no-fetch` against the local advisory database because fetching timed out) reports **29 vulnerabilities and 16 warnings**:
  - actix-http 3.20.0 ×6 (request smuggling RUSTSEC-2026-0446, chunk/trailer parsing 0552/0553, decompression 0448/0455, header timeout 0554)
  - actix-web 4.18.1 (RUSTSEC-2026-0447)
  - actix-files 0.6.10 (RUSTSEC-2026-0443, Windows only)
  - h2 0.3.27 (RUSTSEC-2026-0258)
  - libsqlite3-sys 0.30.1 (RUSTSEC-2026-0459, a C SQLite CVE)
  - serde_json 1.0.154 ×3 (RUSTSEC-2026-0649/0650/0659; 0650 is a stack overflow parsing untrusted Value, which matters because `/api/ai/report` and `/api/queries` take `serde_json::Value`)
  - url 2.5.8, idna 0.5.0, cookie 0.16.2, curve25519-dalek 5.0.0 (AVX-512)
  - rsa 0.9.10 (Marvin, via unused google-oauth)
  - lettre ×11 (unused optional feature), heapless ×9 (unsound, via stellar-strkey)
  - unmaintained: chrono, dotenv, proc-macro-error

  Lockfile evidence: Cargo.lock — Fix: `cargo update` (actix-http ≥3.21.3, actix-web ≥4.18.2, serde_json, url, h2), remove google-oauth, lettre, actix-ws, actix-governor and validator, replace dotenv with dotenvy, re-run `cargo audit` with a fresh database, and add `cargo audit` to CI.
- [minor] (missing) CI: `.github/workflows/ci.yml` runs only build, test and docker build. There is no clippy, fmt, audit or deny step — .github/workflows/ci.yml:26-35 — Fix: add those 4 steps.

## Deployment

- [blocker] (shouldnt) the hosting plan needs money: render.yaml sets `plan: starter` plus a 10 GB persistent `disk`, both paid. The free plan has no disk and sleeps, and SQLite data (users, signed-report history, collected ledgers) is lost on every redeploy or restart — render.yaml:5-18 — Fix: ask the owner before changing hosting (the brief says so). Options: a paid Starter with a 1 GB disk, or the free plan with a hosted Postgres/Turso plus a seed analytics database baked into the image for the demo.
- [minor] (shouldnt) keep-alive: `services::keep_alive` pings `RENDER_EXTERNAL_URL/api/health` every 10 minutes to keep a **free** instance awake. render.yaml uses Starter, which never sleeps, so this only wastes requests there, while on free it burns the 750 instance-hours per month — src/services/keep_alive.rs:1-60, src/main.rs:121 — Fix: enable it only when `KEEP_ALIVE=true` is set explicitly, or drop it on paid plans.
- [major] (shouldnt) fresh host has no data: the collector backfills only `ANALYTICS_STELLAR_BACKFILL=30` ledgers (about 2.5 minutes) and then collects forward. Raw transactions and operations are pruned after 24 h, events after 72 h and blocks after 30–90 days. A fresh deploy therefore can't produce a 7-day, let alone quarterly, report for weeks. Live :5055 holds 19 ledgers — src/services/collector.rs:46-50, src/services/analytics.rs:1027-1042, render.yaml:39-44 — Fix: ship the brief's labelled seed database (ledger range and capture date), or a backfill job from a Stellar data lake or Hubble, and keep `activity_daily` indefinitely.
- [major] (shouldnt) committed production env file: `.env.production` is tracked (see Configuration), and `.dockerignore` excludes it, so it is only a trap for manual deploys — .env.production — Fix: remove it from git.
- [minor] (shouldnt) broken helper: build.sh copies a non-existent `.env.example` and fails under `set -e` on a fresh clone without `.env` — build.sh:13-17 — Fix: add `.env.example`, or delete build.sh in favour of `cargo run` and the README.
- [minor] (shouldnt) CORS on Render: `CORS_ORIGIN` is `sync: false`. If it is left blank, the server gets `""`, which is not `*`, so no origins are allowed and the frontend fails silently — render.yaml:29-30, src/main.rs:136-151 — Fix: fail at startup when CORS_ORIGIN is empty in production.
- [minor] (shouldnt) mainnet default: render.yaml and code default to `STELLAR_NETWORK=mainnet`. Reading mainnet is fine, but the hackathon flow (sign and publish on testnet) needs a matching testnet Horizon, RPC and contract configuration documented side by side — render.yaml:38 — Fix: document both, and put testnet contract IDs in `.env.example`.
- [minor] (shouldnt) Docker: the image is fine (multi-stage, non-root via setpriv, data volume, `--locked`). The entrypoint, though, runs `chown -R` on the whole data volume on every start, which is slow on a large analytics.db — docker-entrypoint.sh:9-11 — Fix: chown only when the owner is wrong (`[ "$(stat -c %u $DATA_DIR)" != 10001 ]`).
- [minor] (missing) Docker: there is no `HEALTHCHECK` in the Dockerfile (Render uses healthCheckPath, but `docker run` users get none) — Dockerfile — Fix: add `HEALTHCHECK CMD curl -f http://localhost:$PORT/api/health` (or a tiny wget).
- [minor] (missing) one-command demo: there is no docker-compose for backend, frontend and Postgres, and no seed — repo root — Fix: add `docker-compose.yml` with a seeded analytics database volume (this is a brief requirement).

## Other

- [blocker] (missing) quarterly reports: there is no Q1–Q4 support. `time_range::parse` accepts `all`, `today`, `yesterday` and `<n><h|d|w|m|y>`, plus `from`/`to`. Live: `range=2026-Q4` and `range=q4` both return 400 "Unknown range" — src/services/time_range.rs:1-12,60-120, src/routes/reports.rs:105-139 — Fix: accept `range=2026-Q4` (and `quarter=2026-Q4`) and map it to `from=2026-10-01&to=2026-12-31`, with the label `2026-Q4`; add tests.
- [blocker] (missing) core-flow backend: there are no projects, no data-source connectors (backend API, Postgres, files), no event ingestion endpoint for the SDK's `track()`, no reconciliation, no share links or published reports, and no verify endpoint. A grep for `project|track|ingest|reconcil` in src/routes finds nothing — src/routes.rs:16-30 — Fix: add `/api/projects`, `/api/projects/{id}/sources`, `POST /api/events` (API-key auth), `/api/reports/{id}` (publish, share) and `POST /api/verify`.
- [major] (missing) verification: reports are signed by a server key served from the same server (`/api/attestation/key`). There is no on-chain anchor in the backend; the frontend has `integrations/report-registry.ts`, but the backend never writes or reads the registry — src/routes/reports.rs:82-93 — Fix: anchor the report hash on testnet (Soroban report_registry) from the backend or CLI, and return the transaction hash in the envelope.
- [minor] (shouldnt) performance: the admin dashboard runs 2 extra queries per top user (an N+1 pattern), and `get_all_users` does the same per user — src/handlers/admin.rs:124-149 — Fix: use window functions or a single join.
- [minor] (shouldnt) performance: `GET /api/dashboards/stats?chain=<any of 37>` lets anonymous callers make the server call third-party RPCs and store the results in the analytics database — src/routes/dashboard.rs:51-80 — Fix: allow Stellar only by default (see the chain switch), and add per-chain caching.
- [minor] (shouldnt) unbounded refresh: `GET /api/contracts/{id}/interface?refresh=true` lets anyone force a Soroban RPC fetch and a database write for any contract ID — src/routes/contract_data.rs:60-80 — Fix: rate-limit refresh, or require auth.
- [minor] (shouldnt) structure: route handlers repeat the same `match ... { Err(e) => HttpResponse::X().json(json!({success:false,message})) }` block about 40 times, with inconsistent status codes (register maps database errors to 400, list routes map auth errors to 500) — src/routes/*.rs — Fix: return `Result<HttpResponse, AppError>` everywhere and let `ResponseError` map the status.
- [minor] (missing) API docs: there is no OpenAPI spec for the REST API that the SDK will wrap — n/a — Fix: generate one with `utoipa` and publish it with the SDK.

## Numbers

- Routes: 61 (60 under `/api` plus static `/uploads`). 24 have no frontend caller. The frontend makes 3 calls to routes that don't exist (`/auth/github`, `/auth/twitter`, `/auth/google/config`) and 1 call that can never work (GoogleCallback sends a code).
- Auth on the 60 API routes: 30 public (27 fully open, plus admin/login by password, refresh by token in the body, and feedback/submit where a token is optional), 25 require a user, 5 require admin.
- Findings: 101 bullets in total: 7 blocker, 29 major, 65 minor; 23 missing, 78 shouldnt.
- Source: about 11,000 lines of Rust across 60 files, of which about 1,400 are non-Stellar chain code (starknet, alchemy, chains, and the EVM, Solana and CometBFT parts of handlers/dashboard.rs). 1 module file is never compiled (activity_logger.rs, 102 lines).
- Migrations: 13 active, of which 4 create unused tables (002–005), plus 1 `.disabled` file.
- Env vars read: about 35 (table above). 3 have insecure defaults: CORS_ORIGIN `*`, DATABASE_URL in /tmp, and the committed placeholder JWT_SECRET.
- `cargo build`: 2 warnings. `cargo test`: 61 passed, 0 failed, 1 ignored. `cargo clippy -D warnings`: 9 errors. `cargo audit`: 29 vulnerabilities and 16 warnings (offline advisory database).
- Unused dependencies: 5 (google-oauth, actix-ws, actix-governor, validator, lettre).
- Live SQL write attempts: 11 of 11 rejected (the filter caught 10; SQLite itself blocked load_extension). The 10 s timeout does not stop the query: 5 runaway queries starved the pool on a test instance.
