# BlocRA audit: Step 1 of the Full Orbit rebuild

Date: 22 December 2026.

| Repo | Audited at |
|---|---|
| `blocra-frontend` | `22d573e` |
| `blocra-backend` | `870d854` |
| `blocra-cli` | `924aedb` |
| `blocra-contracts` | `ae32b4c` |
| `blocra-research` | `186096c` |
| `.github` | `1a9e3cd` |

**Method**
- **Screens:** every route in headless Chrome at 390, 768 and 1440 px in dark mode, plus 1440 px in light mode. Results are in `audit/screens.md` and `audit/before/`.
- **Code:** three parallel code audits (frontend, backend, wiring), with every claim checked by grep, a build, a test or a live request. The full detail is in `audit/detail-frontend.md`, `audit/detail-backend.md` and `audit/detail-wiring.md`.

**Severity:**
- **blocker:** a judge would see it, or it is a security hole.
- **major:** fix during the rebuild.
- **minor:** clean-up.

**Status** marks what is already done on the `full-orbit` branches.

---

## Fixed during the audit

These were too dangerous to leave until Step 3.

| Severity | Finding | Fix | Commit |
|---|---|---|---|
| blocker | **Login accepted any password for accounts without one.** That covers Google and wallet sign-ins and the `admin@blocra.com` account that admin login creates. The backend audit confirmed it on a throwaway instance: a wrong password returned an admin token. | Refuse such sign-ins. Regression tests added. | backend `8ed1456` |
| blocker | **`.env.production` was committed with a 50-character placeholder `JWT_SECRET`** that passed the length check. A deploy that copied it would sign sessions with a public key. | Placeholder secrets are now refused. The file became `.env.example` with the secret blank. | backend `8ed1456`, `e6e5458` |

---

## Should be there but isn't

### Product (the brief's core flow)

| Sev | Finding | Fix |
|---|---|---|
| blocker | No public landing page. `/` is the network dashboard, so a judge gets no explanation in 10 seconds | Build the four-chapter scroll story at `/` and move the app to `/app` (Step 2) |
| blocker | No projects, data sources, event ingestion, reconciliation, share links or Proof Report. No backend route or frontend page exists for any of them | Steps 4 and 5 |
| blocker | No quarters: `range=2026-Q4` returns 400 | Add `Q1`–`Q4` to `time_range` with tests (Step 5) |
| blocker | No seed data, so a fresh host collects about 30 ledgers and can't produce a weekly or quarterly report for weeks | A labelled seed database of real mainnet ledgers, used by the one-command demo (Step 7) |
| blocker | No one-command demo (`docker compose up`) | Step 7 |
| major | No Verified Reports page. The registry supports `get_reports` and `get_author_reports`, but the frontend only publishes and looks up by hash | Step 5 |
| major | No Agent Payments report (x402 and MPP) | Step 5 |
| major | No SDK, API keys or OpenAPI spec | Step 4 |
| major | The Docs page is 14 short sections, with no Book, search, progress or "Try it" | Step 6 |

### Sign-in and security

| Sev | Finding | Fix |
|---|---|---|
| blocker | **Account pre-hijacking.** Email sign-up has no verification, and Google sign-in merges into an existing account by email. An attacker can register a victim's email and later receive their Google sign-in. Changing the email in a profile is also unverified | Google and GitHub sign-in only, linking only verified emails (Step 3) |
| major | No GitHub sign-in. The frontend calls `/auth/github`, `/auth/twitter` and `/auth/google/config`, and all three return 404 | GitHub OAuth with PKCE and `state` (Step 3) |
| major | No route requires sign-in. `/profile` and `/settings` show placeholders, and `/admin` is a shared password | Route guards with a return path; admin as a server-side role (Step 3) |
| major | Logout does nothing, tokens can't be revoked, and refresh renews an access token forever | Server sessions in `HttpOnly` cookies with CSRF protection, revocable (Step 3) |
| major | No security headers on the API (CSP, HSTS, frame-ancestors, nosniff, Referrer-Policy). The frontend has no CSP or HSTS | Default headers middleware plus a CSP in `vercel.json` (Step 3) |
| major | No per-route rate limits. Sign-in, AI and wallet challenges share the global 1000 requests per 15 minutes | Tight buckets per route (Step 3) |
| major | No developer API keys, no account linking, no audit log of sign-ins, keys or publishing | Steps 3 and 4 |
| major | No `cargo audit`, `clippy`, `fmt`, `npm audit` or secret scanning in CI | Step 3. Today: 29 advisories, 9 clippy errors, 152 ESLint errors |
| minor | No `THREAT_MODEL.md` or `SECURITY.md` | Step 3 |

### Design

| Sev | Finding | Fix |
|---|---|---|
| blocker | No brand colour. The primary is pure white or black, and `ThemeController` themes 9 other chains but not Stellar | Logo-derived tokens in `DESIGN.md` (Step 2) |
| major | No shared `StatTile`, `ChartCard`, `DataTable`, `ProofChip`, `CoverageBar` or `LiveLedger`. Stat cards are written inline twice in `Index.tsx` | Signature components (Step 2) |
| major | `/manifest.json` is linked from `index.html` but doesn't exist, causing a console error on every page | Add a real manifest |
| minor | No `typecheck` or `test` scripts. Tests download `tsx` at run time | Add dev dependencies and scripts |

---

## Is there but shouldn't be

### Security and secrets

| Sev | Finding | Fix |
|---|---|---|
| blocker | **A live Alchemy API key is hard-coded** in `src/services/AlchemyTransactionFetcher.ts:28`. It is in git history and in every shipped bundle | **The owner must revoke it.** Delete the EVM fetcher (Step 3) and record the exposure in `SECURITY.md` |
| blocker | The SQL query timeout doesn't stop the query. Five runaway recursive queries pinned the CPU, and then even `SELECT 1` timed out. One anonymous user can take the SQL and report readers down | SQLite progress handler or interrupt on timeout, plus a per-IP concurrency cap (Step 3) |
| major | Login and admin tokens are stored in `localStorage` (`auth_token`, `admin_token`) | Cookies (Step 3) |
| major | `utils/debug.ts` loads on every production page. It puts 5 functions on `window`, including one that decodes and logs the JWT and the stored user | Development only, or delete (Step 3) |
| major | CORS defaults to `*` when unset. With `TRUST_PROXY=1` the rate limit trusts the leftmost `X-Forwarded-For`, so it can be bypassed (confirmed) | Explicit origins required; use the rightmost hop (Step 3) |
| major | The AI endpoints are anonymous, so anyone can spend the AI budget | Require sign-in or a key, plus a per-user quota (Step 3) |
| major | Deleting an account leaves feedback rows (with email), profile images and wallet challenges | Delete them all (Step 3) |
| major | The Alchemy URL, with the key in its path, can come back to clients inside error text | Removed with the EVM code |
| minor | Database errors and file paths reach clients (`Database error: …`, `pragma_database_list`) | Generic errors; details in logs only |
| minor | The Vite dev server binds to all interfaces | Bind to localhost |

### Dead code, duplicates and leftovers

| Sev | Finding | Fix |
|---|---|---|
| blocker | `public` is git-ignored, so `logo.svg` (used in 7 places) and `apple-touch-icon.png` are missing from a fresh clone | Track `public/` (Step 3) |
| major | 37 chains are visible, with no way to switch them off. About 1,400 lines of non-Stellar backend code are reachable publicly. `starknet` is a 388 kB frontend chunk | An `enabled` flag, `SUPPORTED_CHAINS` and `VITE_ENABLED_CHAINS`, and a `multichain` cargo feature (Step 3) |
| major | Three report-export paths (`PDFReportService`, `DocumentService`, `tractionReportPdf`) and two pages that publish different formats | One Proof Report renderer (Steps 3 and 5) |
| major | Bounty-platform leftovers: migrations 002–005 (unused tables), `007_create_subscriptions.sql.disabled`, the `wallet_auth_removed` route, and a never-compiled `activity_logger.rs` | A new migration that drops the tables; delete the rest (Step 3) |
| major | Unused dependencies. Frontend: `express`, `@duneanalytics/client-sdk`, `axios`, `zod`, `react-grid-layout`, `react-markdown` and about 20 used only by dead files. Backend: `google-oauth` (brings `rsa` RUSTSEC-2023-0071), `lettre`, `actix-ws`, `actix-governor`, `validator` | Remove them (Step 3) |
| major | 43 frontend files have no importers (21 shadcn primitives, `AdminRoute`, `SocialLoginButtons`, `SavedQueries`, `ProfileService` with fake latency, a browser "rate limiter", and others). 24 backend routes have no caller, including a duplicated query CRUD layer | Delete them (Step 3) |
| major | 336 hard-coded Tailwind colour classes and 125 hex literals, plus rainbow stat-card stripes, a gradient `PageTip`, blurred blobs on the sign-in page and a purple area chart | Tokens only (Step 2) |
| major | Line charts dot every point, the time axis shows `07:52:40 PM` for 60 points, and single-series charts have legends | The chart rules in `DESIGN.md` (Step 2) |
| major | `CNAME` is `starklytics.buidl.ndii.io` | Delete it. Hosting domain to be decided by the owner |
| major | Bundle: a 793 kB entry chunk (recharts loads eagerly), a 736 kB `stellar-sdk` chunk pulled into Settings for one constant, and 3.63 MB of JavaScript in total | Lazy routes and split chunks; target under 1.5 MB |
| minor | Two toast systems, two `use-toast` files, three sidebars, three event fetchers, and `/query` and `/queries/new` rendering the same page | Keep one of each |
| minor | The Google redirect callback (`/auth/google/callback`) sends a `code` to an endpoint that expects an ID token, so it can never work | Delete it; the new OAuth flow replaces it |
| minor | 152 `console.*` calls, and two React Router future-flag warnings on every load | Use the logger; set the future flags |
| minor | Sign-up sends `firstName`, but the backend reads `username`, so the name is dropped | Fixed by the sign-in rework (Step 3) |
| minor | `render.yaml` needs the paid Starter plan with a disk. On the free plan SQLite is wiped on restart, and the keep-alive spends free hours | **Owner decision** (hosting) |

---

## Wiring

Full detail: `audit/detail-wiring.md` (53 findings: 5 blocker, 15 major, 33 minor).

| Sev | Kind | Finding | Fix |
|---|---|---|---|
| blocker | shouldn't | **The live site is not this code.** `blocrahq.vercel.app` (and `bloc-ra-hq` and `blodi` on Vercel) serve the October Starklytics/Starknet build of the old repo `Ndifreke000/BlocRA-HQ` @ `d253935`. Its API address is the placeholder `your-backend-name.onrender.com`, deep links return 404, and the security headers are missing | Deploy `Blocra-HQ/blocra-frontend` (**owner approval: hosting**). Retire the old Vercel projects |
| blocker | missing | No backend is deployed: `blocra-api.onrender.com` returns 404, `blocra.vercel.app` has no deployment, and `blocra.app` doesn't resolve | **Owner decision** on hosting |
| blocker | shouldn't | The Google redirect flow sends a `code` where the backend expects an ID token, so it can never succeed | Replaced by the new OAuth flow (Step 3) |
| blocker | missing | There's no `/auth/github` route, though the frontend calls it | Step 3 |
| major | shouldn't | Contract Analysis "save query" reads `localStorage['token']`, not `auth_token`, so it never sends sign-in and always fails | Removed with the duplicated query layer (Step 3) |
| major | missing | The frontend uses 2 of the registry's 14 functions (publish, find by hash): no revoke, no list, and `uri` is always empty | Verified Reports page and revoke (Step 5) |
| major | shouldn't | `blocra-cli` `defaults.json` has no API or official keys, there are no GitHub releases, and report footers still say `npx blocra verify` | Set them after the backend is deployed (Step 4) |
| major | shouldn't | Locally, `GET /api/dashboards/stats` can hang over 90 s when Horizon is slow | Time out quicker; the dashboard already falls back to stored ledgers |
| minor | ok | Every other frontend call matches its route and response shape. The CLI's endpoints and period parameters match the API (24/24 tests; key, report and verify worked end to end). The chain lists are in sync (37 in research, backend and frontend). There are no dead internal links, and external links resolve | Keep |

**Registry on testnet (finding 18): live.**
- **Contract:** `CD7UABTKAOO2EZ2A543GIIHQED6PPMIPK2NU47W5GKCRDJ26UPZ45CPW` returns version 0.1.0 and admin `GBHIYPPIBKVKSLPSQKIUHL3YLCAVYDM2WSHVAEQ3XB4BZM7HS2QM5NF7`. It is not paused and holds 1 report.
- **Ledger checked:** testnet ledger 6388492.
- **Admin account:** exists on Horizon.

**History for the "Built before Full Orbit" section.** No repo has commits after 14 December 2026 16:00 UTC. The last commit before the cutoff in each repo:

| Repo | Last commit before the cutoff |
|---|---|
| `blocra-frontend` | `22d573e` (6 December) |
| `blocra-backend` | `870d854` (3 December) |
| `blocra-contracts` | `ae32b4c` (6 November); a Dependabot branch `7cb3fef` is dated 3 December |
| `blocra-cli` | `924aedb` (18 November) |
| `blocra-research` | `186096c` (25 November) |
| `.github` | `1a9e3cd` (2 December) |
| `Ndifreke000/BlocRA-HQ` (old) | `d253935` (27 October) |

---

## Section 3 findings from the brief: checked

| # | Claim | Verdict |
|---|---|---|
| 1 | `public` git-ignored, `logo.svg` missing | **Confirmed**, and `apple-touch-icon.png` is missing too |
| 2 | `CNAME` is Starklytics | **Confirmed** |
| 3 | No Stellar theme | **Confirmed** |
| 4 | About 200 hard-coded colours, stripes, `bg-gray-200` skeletons, gradient `PageTip` | **Confirmed and worse:** 336 classes plus 125 literals |
| 5 | Dots on every point, long time labels | **Confirmed** |
| 6 | 37 chains with no switch | **Confirmed** |
| 7 | Duplicates and dead code (PDF paths, Alchemy, DataExplorer, DependencyGraph, debug, `starknet`, `express`, Dune) | **Confirmed**, except `DataExplorer`, which is live and routed (merge it into Query) |
| 8 | No GitHub sign-in | **Confirmed** |
| 9 | The Docs page has 14 sections | **Confirmed** |
| 10 | No page lists published reports | **Confirmed** |
| 11 | `.env.production` leaves `VITE_BACKEND_URL` empty | **Confirmed.** Intentional; the build warns and the app shows a banner |
| 12 | Bounty leftovers and `starknet.rs` | **Confirmed** |
| 13 | No quarters | **Confirmed** (400) |
| 14 | `render.yaml` needs a paid plan | **Confirmed.** Nothing from Blocra-HQ is deployed: the backend returns 404, and `blocrahq.vercel.app` serves the old Starklytics build from `Ndifreke000/BlocRA-HQ` |
| 15 | SQL truly read-only? | **Yes:** a separate `mode=ro` pool with `query_only`, and 11 of 11 writes refused. But the timeout doesn't stop runaway queries (see above) |
| 16 | Tokens in `localStorage` | **Confirmed** |
| 17 | No CSP, secure cookies or developer API keys | **Confirmed** |
| 18 | Registry still on testnet | **Yes.** Live: v0.1.0, not paused, 1 report |
| 19 | The old personal repo `Ndifreke000/BlocRA-HQ` | **Stale and still deployed.** Three Vercel projects build from it. Recommendation: archive it with a README pointer to Blocra-HQ, and remove its Vercel projects (owner action) |

## Keep (confirmed good)

- **App features:** `AnimatedNumber`, staggered fade-up, shimmer skeletons, the sliding nav highlight, reduced-motion support, the Ctrl K palette, the onboarding tour, dismissible tips, the mobile drawer, dashes for missing data, coverage lines, themed tooltips, print styles, and signed reports with the registry.
- **Backend:** SQL read-only enforcement in the database, the Ed25519 report signing and its CLI parity, the wallet challenge, and the decoder that credits the account that authorized each call.
