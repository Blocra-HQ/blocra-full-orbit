# Full Orbit progress

Deadline: 29 December 2026, 20:00 UTC (21:00 WAT). Submit by 14:00 UTC. The last 36 hours are kept for Step 7.

Branches: since 23 Dec (owner decision) frontend and backend push to `main`, and the deployed branch `full-orbit` is fast-forwarded to it on every push. Steps 4–7 run in parallel workstreams; see `WORKPLAN.md`.

## Steps

- [x] **1. Scan everything** (22 Dec)
  - [x] Browser scan: 14 routes at 390, 768 and 1440 px (dark) and 1440 px (light). See `audit/screens.md` and `audit/before/`
  - [x] Frontend audit (`audit/detail-frontend.md`)
  - [x] Backend audit (`audit/detail-backend.md`)
  - [x] Wiring audit (`audit/detail-wiring.md`)
  - [x] `AUDIT.md` final
- [x] **2. Design direction and design system** (22 Dec)
  - [x] `DESIGN.md`: principles, tokens with measured contrast, type, motion, the 7 signature components, chart rules, navigation, landing page, banned list
  - [x] Tokens and Tailwind mapping; ThemeController removed
  - [x] `src/components/brand/*`: ProofChip, CoverageBar, StatTile, DataTable, EmptyState, LiveLedger, ReportCover
  - [x] Landing page at `/`, Overview at `/app`, new sidebar, old routes redirect
  - [x] Network dashboard on StatTiles and the chart rules
  - [ ] Remaining pages move to tokens (336 hard-coded colours) as each is rebuilt in Steps 3–6
  - Screenshots: `audit/step2/`
- [x] **3. Foundations and clean-up** (22–23 Dec)
  - [x] Stellar only by config: backend `ENABLED_CHAINS` + cargo feature `multichain`; frontend `VITE_ENABLED_CHAINS`, other chains lazily loaded
  - [x] Sign-in with Google and GitHub only (PKCE, one-time state); Varial becomes "connect a wallet"
  - [x] Cookie sessions (HttpOnly, hashed, revocable), CSRF tokens, Origin check, CORS limited to own origins
  - [x] Connected accounts panel; protected routes return to the exact page
  - [x] "How did you hear about BlocRA?" plus first-touch referrer/utm, shown on the admin page
  - [x] Admin from `ADMIN_EMAILS` only; admin item removed from the sidebar (reached at `/app/admin`)
  - [x] Read-only SQL enforced by the database, plus interrupt on timeout
  - [x] Security headers (API and site CSP, HSTS), rate limits, generic errors
  - [x] Clean-up: CNAME removed, logo in git, ~50 orphan files and 33 npm packages removed, 7 crates removed, sqlx 0.9, 0 cargo advisories
  - [x] Backend CI: clippy and tests in both feature sets, sign-in E2E against a mock OAuth server, cargo audit, gitleaks, Docker
  - [x] SECURITY.md and THREAT_MODEL.md
  - [x] Sign-in page backdrop animation; landing page hero and icon cards; all screens scanned (3 widths × 2 themes, signed out and in)
  - [x] OpenAPI 3.1 at `/api/openapi.json` (utoipa, 14 paths, committed copy checked by a test); frontend types generated with openapi-typescript (`npm run gen:api`)
  - [x] Frontend CI on `full-orbit`: eslint, tsc, build, npm audit (0 high/critical, from 2 critical + 14 high), gitleaks; API page without Bearer tokens; ~120 off-system colours moved to tokens; no chain name in the UI with one chain
  - [x] Health uptime counts from start; backend CI green; raw database/provider error text no longer sent to clients (16 handlers)
  - Screenshots: `audit/step3/`
- [x] **4. Projects, sources and developer tools** (23–24 Dec, run in parallel)
  - [x] Tables + AES-256-GCM credentials (backend `2af3e44`)
  - [x] Projects, sources, owner verification, hashed scoped API keys, public `/api/v1` events/metrics (backend `c2b73a8`, 84 tests)
  - [x] SSRF guard, REST/Postgres (read-only, writable roles refused, tested live)/file connectors, AI profiling that never sees rows, recipes (backend `5073b6f`, `1b25e41`)
  - [x] Projects pages: sources, ownership, keys, metrics, settings (frontend `72408d9`, `b0c6d73`, `8d91196`)
  - [x] `@blocra/sdk` + `@blocra/react` (Blocra-HQ/blocra-sdk, 63 unit tests, integration 5/5 against backend main); not on npm yet
  - [ ] Contract ownership by deployer (only stored admin today); GitHub private members/collaborators not visible without a token
- [x] **5. Proof Reports, Verified Reports, Agent Payments, demo projects** (owner items left: email)
  - [x] Proof Report engine: quarters/months/years/custom, chart grammar with rules, reconciliation with drill-down, share links, signing, `/api/v1/reports` (backend `654a077`..`5d14c8f`, 144 tests)
  - [x] Reconciliation per order with an underpaid bucket and a "reporting began" boundary (backend `2ebf482`); Demo Merchant: 3 matched, 1 failed, 1 missing, 1 underpaid, 1 unrecorded
  - [x] Proof Report, Verified Reports and Agent Payments pages (frontend `9e7d8e4`, `9a5e49b`, `3f18b32`, `e413b22`)
  - [x] Agent Payments: facilitator registry with evidence, x402/MPP detection with confidence, daily signed snapshots (backend `c162bda`..`b286f43`); first testnet snapshot tx `e59e0ba7f4b110ec9ed812028b77d999beb2484eb2b76ec8b27f94abf354883b` (test key, 30 ledgers); 0 agent payments found over 352 mainnet ledgers
  - [x] Demo Merchant (Blocra-HQ/blocra-demo-merchant): real testnet USDC, Postgres, SDK, deliberate cases
  - [x] Final Proof Report screenshots (December, corrected figures) in `audit/step5/`
  - [ ] Email: needs `RESEND_API_KEY` + `EMAIL_FROM` from the owner
- [x] **6. The Book** (24 Dec): 20 chapters at `/book`, search, progress, Try it, API reference from OpenAPI, `check:book` in CI, all SQL examples tested live (frontend `ab0e9a1`..`8806f92`)
- [x] **7. Quality gate and submission** (25 Dec; final counts and the public repo at submission)
  - [x] `check:layout` in CI: every page uses `<Page>` and fills the width (frontend `73c2de3`)
  - [x] Security E2E in backend CI: 81 checks, plus a fixed cross-user widget-delete bug (backend `4fdc5a4`..`acb923b`)
  - [x] Browser checks, all green on frontend `042b7e1`: auth 30/30, axe 0 serious/critical, UI audit 0 problems (7 widths × 2 themes), crawler 0 problems over 60 pages and 93 buttons (frontend `af41c5d`..`98cf04e`)
  - [x] Submission README, AGENTS.md, one-command docker demo with a real mainnet seed, contact sheet (`2483dff`, `28310f9`)
  - [x] Live: new backend deployed on Render (46 API paths); Google sign-in configured and published; Privacy and Terms pages (frontend `e0a9e9f`)
  - [x] Developer tools: SDK 63 unit tests + lockfile fix (CI was red, `6be0aea`); the CLI verifies a report downloaded from the live app and rejects a copy with one number changed (25 Dec)
  - [x] Overview figures checked against Horizon: the last 12 ledgers match exactly (4,370 transactions, 3,268 succeeded); Average fee now over the same 60 ledgers (frontend `8da4f84`)
  - [x] Reports: Download PDF first; Email PDF to up to 3 addresses for signed-in users (backend `ed05971`, frontend `8da4f84`); needs an email provider on Render
  - [x] Published report #3 on the testnet registry (tx `eade4691…`); README lists every contract id and tx hash (all resolve on testnet)
  - [x] `DEMO_VIDEO.md`: 2-minute script
  - [ ] One-command demo shows the Demo Merchant Proof Report (W12, in progress)
  - [ ] Owner: real sign-in with Google and GitHub on the live site; phone check

## Decisions

Each with a one-line reason.

- **Public vs signed-in pages** (changed 24 Dec, owner): the landing page is the way in and the app is explorable without an account: Overview, Network, Contracts, Query, Explorer, Reports, Builder, Library, Agent Payments, Verified Reports, the Book and Verify. Only personal pages (Projects, your Proof Reports, Settings, Profile, Admin) need sign-in, and they explain that in the app instead of redirecting (frontend `fc8a865`).
- **Varial is link-only.** A wallet proves ownership of an address, not who a person is. Sign-in stays with Google and GitHub, and the wallet is connected afterwards.
- **Same-origin API** (Vite proxy locally, Vercel rewrite in production). It makes the session cookie first-party, so `SameSite` and `__Host-` cookies work without third-party cookie problems.
- **Attribution stores the referrer origin only**, not the full URL, so no paths or query strings from other sites are kept.
- **`connect-src https:` in the site CSP.** The browser reads public and user-chosen RPC endpoints directly. Scripts stay `'self'`.
- **sqlx 0.9 and Actix with default features off.** This cleared all 29 cargo advisories. Every dynamic SQL string is wrapped in `AssertSqlSafe` and was reviewed by hand.
- **`/api/auth/me` answers `data: null` when signed out**, not 401. Being signed out is a normal state, and the 401 logged a console error on every visit.
- **The Alchemy key is kept unchanged** (owner's instruction). It is loaded only when other chains are switched on, and recorded in SECURITY.md.
- **Signing key for local tests** is generated with the repo's own script into the scratch env file and never printed.

- **Local Playwright substitute.** Screens are captured with headless Chrome driven over CDP from Python. The Chrome extension opens pages but can't screenshot or click them here, and npm was too slow to fetch Playwright.
- **Commit identity.** All repos commit as `Ndifreke000 <ndifrekemkpanam@gmail.com>` (repo-local config). The machine's global identity is a placeholder (`you@example.com`).
- **Outfit kept** as the UI typeface: geometric with rounded ends like the logo blocks, already loaded. JetBrains Mono added for figures.
- **Placeholders for unbuilt pages** (Projects, Agent Payments, Verified Reports) say plainly what is being built, rather than showing invented data.
- **Freighter → Varial:** `freighter.app` now redirects to `varialwallet.com`, so links point there.
- **Two security holes fixed during Step 1** instead of waiting for Step 3. Both would be exploitable the moment the backend is deployed:
  - the passwordless-login bypass;
  - the public JWT placeholder.

## Log

- **24 Dec:** Steps 4–7 run as ten parallel workstreams (`WORKPLAN.md`). Owner approved creating `Blocra-HQ/blocra-sdk` and `Blocra-HQ/blocra-demo-merchant` (public, pushed after a secret scan). Org profile README cut to the essentials with screenshots from the live app (`.github` `54bf042`). Owner feedback on wasted space: pages fill the width, Book text beside its navigation, guarded in CI (`73c2de3`). Owner feedback on sign-in: explore without an account (`fc8a865`).

- **23 Dec, owner decision:** `full-orbit` merged into `main` in blocra-frontend (`22d573e..0b45d07`) and blocra-backend (`870d854..28056b2`) as fast-forwards; no merge commits, nothing rewritten. From now on both repos push to `main` only; the `full-orbit` branches stay as they are. The Render service was created on `full-orbit` and needs its branch switched to `main`.
- **23 Dec, design pass (owner feedback):** Power BI-style charts across the app, quieter panels and controls, bundled fonts.
  - Frontend: `4f55fe4` charts and panels, `1a8cf1d` Reports/Contracts/builders, `0b45d07` Contracts analysis as a report and fonts. Full scan: 52 pages (13 routes, 1440 and 390, dark and light) with 0 console errors and 0 overflow.
  - Backend `28056b2`: the stats route served live Horizon reads (60 s+) whenever the collector fell over 60 s behind; it now serves the newest stored ledger while the collector is storing, and caps live reads at 12 s. Stats went from 64 s (or a timeout) to a few ms.
  - Open: on a slow link the local collector runs several minutes behind; the Network status bar says so ("Behind"). Recheck on Render in Step 7.
- **23 Dec:** Step 3 done. Backend and frontend finished in parallel:
  - Backend: `e9df82a` uptime, `5aea480` OpenAPI, `44f3ffd` errors, `f22ee83`/`85cd105` security docs. CI run 51276204167 green.
  - Frontend: `d85d7bf`, `c95fb33` API page; `25c3893` theme; `10985bb` eslint; `e7ad2a8` dependency upgrades (jspdf 4, react-router 7, axios override); `9e08135` CI; `4f0f290` generated types; `9fe65be` security docs. CI run 51282225498 green.
  - Left as warnings: 115 old `any` types (eslint `no-explicit-any` is a warning).
- **22 Dec:** Step 3:
  - Backend `full-orbit`: `c8f148a` through `a90aa4e` (sign-in, sessions, headers, rate limits, SQL interrupt, multichain feature, dependencies, CI, admin sign-ups, `/auth/me` null when signed out).
  - Frontend `full-orbit`: `f659b93` through `3a65013`.
  - **Note on `f659b93`:** that commit ("Same-site API…") also contains the deletion of ~46 orphan source files and CNAME that had been staged separately. The commit after it (`8d1af0d`) refers to it as "0f…" by mistake; the correct hash is `f659b93`. Both were left as they are, because history is never rewritten.

- **22 Dec:** Step 2: DESIGN.md, tokens, brand components, landing page, `/app` routes. Frontend `full-orbit` pushed (6 commits). Report page design is applied in Step 5 with ReportCover.

- **22 Dec:** Step 1 started. Local servers are running from `main`. The live frontend is at `blocrahq.vercel.app`; the backend is not deployed. The backend `full-orbit` branch has the two auth fixes (`8ed1456`, `e6e5458`).

## Needs the owner

Done on 23 Dec: backend live on Render free (`https://blocra-backend.onrender.com`), frontend live on Vercel (`https://blocra-app.vercel.app`, `/api` rewritten to Render), GitHub sign-in on (client `Ov23livLyIRr7Gwq9gkT`), `full-orbit` merged into `main`.

Still open:
- **Render branch:** the service still builds `full-orbit`; switch it to `main` (Settings → Build & Deploy). Agent Payments coverage only starts once it runs `main`.
- **Render env:** `BLOCRA_CREDENTIALS_KEY` (Generate; keep stable). For email: `RESEND_API_KEY` and `EMAIL_FROM` (a sender on a domain verified with Resend).
- **npm:** create the `blocra` organisation on npmjs.com and `npm login` on this machine before `@blocra/sdk` / `@blocra/react` are published (after Step 7).
- **Google sign-in:** OAuth client in Google Cloud with redirect `https://blocra-app.vercel.app/api/auth/google/callback`, then `GOOGLE_CLIENT_ID`/`GOOGLE_CLIENT_SECRET` on Render.
- **Secrets shown in chat on 23 Dec:** the report signing secret and the GitHub client secret. Rotate both before submission if they must stay private (a new signing key stops older reports from verifying, so rotate before any report is shared). The CLI's `official_keys` stays empty until the key is final.
- **Rotate the old admin password** if it is reused anywhere. It is in the frontend's git history (deleted `AdminRoute.tsx`).
- **Revoke the Alchemy API key** hard-coded in the frontend (owner chose to keep it in code; it is in git history and the bundle).
- **Global git email** on this machine is `you@example.com`. Two earlier commits (backend `870d854`, frontend `22d573e`) used it.
- **Old repo and site:** `blocrahq.vercel.app` still serves the old Starklytics build from `Ndifreke000/BlocRA-HQ`. Archive that repo and remove its Vercel projects.
- **Ask in the hackathon Telegram** whether an existing project is allowed with disclosure.
