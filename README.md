# BlocRA: Stellar Hacks Full Orbit submission

Teams on Stellar raise grants, close investors and sign partners on their numbers, and today those numbers are screenshots nobody can check. **BlocRA turns them into evidence.** It reads every closed mainnet ledger, matches it against a team's own records (contracts, assets, APIs, databases and app events), and produces a **Proof Report**: figures anyone can re-check against the ledger, signed by BlocRA and anchored on Stellar.

**Who it is for:**
- **Stellar projects** proving traction to grant committees, investors and users.
- **Payment apps and merchants** reconciling every recorded payment against the ledger, so failed, missing and underpaid payments show up early.
- **Grant programs and investors** checking a team's claims in minutes, trusting only a public key.
- **Developers and analysts** querying the network in SQL without running a node or an indexer.

The two ways in are a **contract scan** (paste any Soroban contract id, no account needed) and the **SDK** (`npm install @blocra/sdk`, five lines to send events and verify reports).

## Live

| | |
|---|---|
| App | https://blocra-app.vercel.app |
| API | https://blocra-backend.onrender.com (health: `/api/health`, OpenAPI: `/api/openapi.json`) |
| Book (docs) | https://blocra-app.vercel.app/book |
| Design and security | [DESIGN.md](DESIGN.md) · [SECURITY.md](SECURITY.md) · [THREAT_MODEL.md](THREAT_MODEL.md) |

The API runs on Render's free plan. The first request after a quiet spell can take about a minute while it wakes up, and its stored data starts again after each restart (no paid disk).

## How to run (one command)

Needs Docker with Compose v2.

```sh
./run.sh
```

The first run writes `.env` with fresh random secrets, pulls the ready-built images from `ghcr.io/blocra-hq` and starts them. On a fresh machine it reaches the printed report link in about **30 seconds** ([measured in CI](https://github.com/Blocra-HQ/blocra-full-orbit/actions/workflows/one-command-demo.yml) on every push). `./run.sh --build` compiles from the public repositories instead (Rust and npm, 10 to 20 minutes). The analytics store starts from **real mainnet data** in `seed/` (100 ledgers, see [seed/README.md](seed/README.md)).

It then prints a link like this:

```
Demo Merchant Proof Report: http://localhost:8080/r/<token>
```

That is the **DEMO** Merchant: a small shop on Stellar **testnet** ([blocra-demo-merchant](https://github.com/Blocra-HQ/blocra-demo-merchant)). Compose starts its Postgres with the orders from its real 24 Dec 2026 testnet run (`seed/demo-merchant/`). The backend seeds a labelled DEMO user and the project "Demo Merchant (testnet)", builds the 2026-12 Proof Report from testnet Horizon, and shares it. The reconciliation shows 3 matched, 1 failed, 1 missing, 1 underpaid and 1 unrecorded payment; the transaction hashes are in [Contracts and transactions](#contracts-and-transactions-stellar-testnet) below. Skip the demo with `BLOCRA_DEMO_SEED=0 ./run.sh`.

Stop it with `docker compose down`. Add `-v` to delete the data volumes as well.

### Without Docker

Each repository runs on its own:

```sh
# backend (Rust 1.96+)
git clone https://github.com/Blocra-HQ/blocra-backend && cd blocra-backend
cp .env.example .env    # set JWT_SECRET and BLOCRA_CREDENTIALS_KEY to long random values
cargo run               # http://127.0.0.1:5000, starts collecting mainnet ledgers

# frontend (Node 22)
git clone https://github.com/Blocra-HQ/blocra-frontend && cd blocra-frontend
npm ci && BACKEND_PROXY_TARGET=http://127.0.0.1:5000 npm run dev   # http://localhost:8080
```

## Environment

Set in `.env` (see `.env.example`). Only the first two are required.

| Variable | What it does |
|---|---|
| `JWT_SECRET` | Pepper for session and API-key hashes. Required. |
| `BLOCRA_CREDENTIALS_KEY` | Key that encrypts data-source credentials (AES-256-GCM). Required. |
| `ANALYTICS_COLLECT` | `true` keeps collecting mainnet ledgers on top of the seed. Default `false` in compose. |
| `GOOGLE_CLIENT_ID` / `_SECRET`, `GITHUB_CLIENT_ID` / `_SECRET` | Sign-in. Without them, public pages still work and sign-in shows "not set up". |
| `ADMIN_EMAILS` | Comma-separated verified emails that may open `/app/admin`. |
| `AI_BASE_URL`, `AI_MODEL`, `AI_API_KEY` | Any OpenAI-compatible endpoint for the AI analyst. Empty means the AI routes answer 503. |
| `RESEND_API_KEY`, `EMAIL_FROM` | Email a report as a PDF. Empty means the email button explains it isn't set up; download still works. |
| `BLOCRA_SIGNING_SECRET` | Stellar secret seed used to sign reports. Empty means signed reports answer 503. **Testnet identity only.** |
| `BLOCRA_REF` | Branch or tag of the repositories to build (default `main`). |
| `BLOCRA_WEB_PORT`, `BLOCRA_API_PORT` | Host ports (default 8080 and 5000). |

## Repositories

| Repository | What it holds |
|---|---|
| [blocra-frontend](https://github.com/Blocra-HQ/blocra-frontend) | React + Vite app, the Book |
| [blocra-backend](https://github.com/Blocra-HQ/blocra-backend) | Rust (Actix, sqlx) API, ledger collector, analytics store |
| [blocra-contracts](https://github.com/Blocra-HQ/blocra-contracts) | Soroban report registry |
| [blocra-cli](https://github.com/Blocra-HQ/blocra-cli) | `blocra` CLI and GitHub Action to verify reports |
| [blocra-sdk](https://github.com/Blocra-HQ/blocra-sdk) | `@blocra/sdk` and `@blocra/react`: send app events, read metrics, verify signed reports (new in Full Orbit; on npm: `npm install @blocra/sdk`) |
| [blocra-demo-merchant](https://github.com/Blocra-HQ/blocra-demo-merchant) | The DEMO testnet shop whose payments the one-command demo reconciles (new in Full Orbit) |
| [blocra-research](https://github.com/Blocra-HQ/blocra-research) | Methodology notes |

## Contracts and transactions (Stellar testnet)

| What | Id / hash | Status |
|---|---|---|
| Report registry | [`CD7UABTKAOO2EZ2A543GIIHQED6PPMIPK2NU47W5GKCRDJ26UPZ45CPW`](https://stellar.expert/explorer/testnet/contract/CD7UABTKAOO2EZ2A543GIIHQED6PPMIPK2NU47W5GKCRDJ26UPZ45CPW) | Deployed before Full Orbit |
| Report signing key | `GB5HEBP2MFNHUPV6RM3GZRLWMUAPMAJ7CL63WHFW65RKYKZMYKTZMCKT` (also served at `/api/attestation/key`) | Live |
| Published report #3: today's 7-day Traction Report for contract `CDL74R…IGWA`, file sha256 `e4ef9d5f…09fe` | [`eade4691b0…`](https://stellar.expert/explorer/testnet/tx/eade4691b0eb2104ca46d11bd9f93e4716c36e5ef4379adab43c31f187783f8b) | Published 25 Dec 2026; drop the `.json` on [Verify](https://blocra-app.vercel.app/verify) to see it found |
| First daily Agent Payments snapshot (test key, 30 ledgers) | [`e59e0ba7f4…`](https://stellar.expert/explorer/testnet/tx/e59e0ba7f4b110ec9ed812028b77d999beb2484eb2b76ec8b27f94abf354883b) | 24 Dec 2026 |
| Demo merchant payments (testnet USDC) | settled [`dffe1e9c37…`](https://stellar.expert/explorer/testnet/tx/dffe1e9c37530b2109b3eb3bba3476d265bb01b37065c20cf2e547d68c47784a), [`831144cf68…`](https://stellar.expert/explorer/testnet/tx/831144cf687fd633647de6f7b197e3bb34ac93eac606aacff6d112435dc9ddc1), [`b87b5e76a0…`](https://stellar.expert/explorer/testnet/tx/b87b5e76a04521ef88f0b7692e280d4aecbe5f410062bdd2a6fcef618af4ac4d); unrecorded [`0141de8dc9…`](https://stellar.expert/explorer/testnet/tx/0141de8dc9c653c58b089e74c30d1e89a4ab0d2800020fc530be81cfc78811df); failed on purpose [`68eb9e52c0…`](https://stellar.expert/explorer/testnet/tx/68eb9e52c060298ab78da6847fe12990dc4d1d7577573f7e9b26d730ee97911f); underpaid (10 of 12) [`d4fa79ed8a…`](https://stellar.expert/explorer/testnet/tx/d4fa79ed8aeefc2b5e4254b9b783dc9e75e3f906dcfd80a7049ffa9d915b063a) | 24 Dec 2026; the full list with each case is in [blocra-demo-merchant](https://github.com/Blocra-HQ/blocra-demo-merchant#readme) |

## Check it yourself (about 2 minutes)

1. `./run.sh` and open the printed report link: 7 testnet payments reconciled against your own backend's records, each with its transaction hash.
2. Verify the published report #3 ([`examples/report-3.json`](examples/report-3.json), sha256 `e4ef9d5f…09fe`, anchored in the testnet transaction above) trusting only the public signing key:
   ```sh
   cargo install --git https://github.com/Blocra-HQ/blocra-cli --locked
   blocra verify examples/report-3.json --key GB5HEBP2MFNHUPV6RM3GZRLWMUAPMAJ7CL63WHFW65RKYKZMYKTZMCKT   # ✓ VALID
   ```
   Or with the SDK from npm: in `examples/`, run `npm install @blocra/sdk` then `node verify-sdk.mjs report-3.json` ([`verify-sdk.mjs`](examples/verify-sdk.mjs) prints VALID, then FAIL for a copy with one figure changed). You can also drop the file on [Verify](https://blocra-app.vercel.app/verify).
3. Open [Network](https://blocra-app.vercel.app/app/network) or [Query Editor](https://blocra-app.vercel.app/app/query) on the live site: real mainnet ledgers, no account needed.

## Methodology

- **Collection.** The backend reads every closed mainnet ledger from Horizon and Stellar RPC and stores ledgers, transactions, operations, contract events and token transfers in an SQLite analytics store. It records which ledgers it holds, so every page can say exactly what it covers.
- **Coverage first.** A number is shown with the ledger range it was computed from. Gaps are shown as gaps and are never filled by estimation.
- **Querying.** User and AI SQL runs on a read-only connection with a time limit and a row cap.
- **Proof Reports.** A report lists its inputs (ledger range, sources, queries). BlocRA signs it with its published key and anchors its hash in the testnet registry, so anyone can re-run the numbers and check the signature with the CLI.
- **Ownership.** Contracts are verified by a signature from the admin stored in the contract itself, assets by their issuer, and GitHub repositories by the owner or a public organisation member.

## What is real, mocked or unfinished

| | |
|---|---|
| **Real** | Mainnet ledgers and every chart built from them; sign-in with GitHub and Google (both live); projects, sources, API keys and owner verification; the SQL editor; the testnet registry contract. |
| **Testnet / demo** | Report signing and anchoring, the demo merchant and its payments. These are labelled as testnet in the app. |
| **Mocked in tests only** | OAuth providers (`scripts/mock_oauth.py`) and the AI model (prompt-injection test). Nothing mocked is shipped. |
| **Unfinished** | Emailing a report as a PDF needs a Resend key on the server; the AI analyst needs an AI provider on the server (off on the live site until set); project ownership is checked against the stored contract admin, not the deployer; the free hosting plan has no disk, so accounts reset when the server restarts. |

## Built before Full Orbit

From git history (author dates, before submissions opened on 14 Dec 2026; there are no commits between 6 and 21 Dec):

| Repository | Commits | Dates |
|---|---|---|
| blocra-frontend | 153 | 30 Oct 2025 to 6 Dec 2026 |
| blocra-backend | 207 | 25 Dec 2025 to 3 Dec 2026 |
| blocra-contracts | 28 | 30 Oct 2025 to 6 Nov 2026 |
| blocra-cli | 8 | 6 to 18 Nov 2026 |
| blocra-research | 10 | 30 Oct 2025 to 25 Nov 2026 |

This includes the ledger collector and analytics store, the network, contract and explorer pages, the SQL editor, dashboards, the report registry contract and the CLI.

## Built during Full Orbit

From 14 Dec 2026, when submissions opened (commit counts as of 26 Dec 2026, 03:40 WAT; updated again at submission):

| Repository | Commits |
|---|---|
| blocra-frontend | 85 |
| blocra-backend | 53 |
| blocra-cli | 2 |
| blocra-sdk (new) | 4 |
| blocra-demo-merchant (new) | 4 |

- Stellar-only build; sign-in with Google and GitHub (PKCE), cookie sessions, CSRF protection and security headers
- A new design system and Power BI-style charts across the app
- Projects, data sources, API keys, owner verification and the public `/api/v1` API
- Proof Reports, Verified Reports, Agent Payments, the demo merchant, the SDK and the Book
- The quality gate: security end-to-end tests, browser crawler, UI audit at seven widths in both themes, accessibility and sign-in tests

## Quality gate

- Backend: `cargo test`, `cargo clippy`, `scripts/e2e_auth.py` and `scripts/e2e_security.py` (cross-user isolation, CSRF, SQL writes, SSRF, API keys, AI prompt injection), `cargo audit` and gitleaks, all in CI.
- Frontend: eslint, tsc, build, `npm audit` and gitleaks in CI. Browser checks are in `e2e/` (Playwright): sign-in flows, link and button crawler, UI audit and accessibility. The crawler and accessibility checks also run against the live site after every push ([Live site checks](https://github.com/Blocra-HQ/blocra-frontend/actions/workflows/live-checks.yml)).
- SDK: typecheck, build and 63 unit tests on Node 20, 22 and 24. CLI: tests on Linux, macOS and Windows.
- This repository: [One-command demo](https://github.com/Blocra-HQ/blocra-full-orbit/actions/workflows/one-command-demo.yml) runs `./run.sh` on a fresh machine on every push and fails if the report link doesn't open.
- Results and dates are in each repository's `SECURITY.md`.

## Licence

MIT for the frontend, backend, contracts, CLI and SDK (see each repository's `LICENSE`). blocra-research and blocra-demo-merchant have no licence file yet.
