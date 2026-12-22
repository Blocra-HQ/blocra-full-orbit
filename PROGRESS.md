# Full Orbit progress

Deadline: 29 December 2026, 20:00 UTC (21:00 WAT). Submit by 14:00 UTC. The last 36 hours are kept for Step 7.

Branches: `full-orbit` in every repo changed. `main` is not touched without the owner's approval.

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
- [ ] 3. Foundations and clean-up (Stellar-only config, Google and GitHub sign-in, cookies, headers, clean-up, OpenAPI)
- [ ] 4. Projects, sources and developer tools (SDK, API keys)
- [ ] 5. Proof Reports, Verified Reports, Agent Payments, demo projects
- [ ] 6. The Book
- [ ] 7. Quality gate and submission

## Decisions

Each with a one-line reason.

- **Local Playwright substitute.** Screens are captured with headless Chrome driven over CDP from Python. The Chrome extension opens pages but can't screenshot or click them here, and npm was too slow to fetch Playwright.
- **Commit identity.** All repos commit as `Ndifreke000 <ndifrekemkpanam@gmail.com>` (repo-local config). The machine's global identity is a placeholder (`you@example.com`).
- **Outfit kept** as the UI typeface: geometric with rounded ends like the logo blocks, already loaded. JetBrains Mono added for figures.
- **Placeholders for unbuilt pages** (Projects, Agent Payments, Verified Reports) say plainly what is being built, rather than showing invented data.
- **Freighter → Varial:** `freighter.app` now redirects to `varialwallet.com`, so links point there.
- **Two security holes fixed during Step 1** instead of waiting for Step 3. Both would be exploitable the moment the backend is deployed:
  - the passwordless-login bypass;
  - the public JWT placeholder.

## Log

- **22 Dec:** Step 2: DESIGN.md, tokens, brand components, landing page, `/app` routes. Frontend `full-orbit` pushed (6 commits). Report page design is applied in Step 5 with ReportCover.

- **22 Dec:** Step 1 started. Local servers are running from `main`. The live frontend is at `blocrahq.vercel.app`; the backend is not deployed. The backend `full-orbit` branch has the two auth fixes (`8ed1456`, `e6e5458`).

## Needs the owner

- **Revoke the Alchemy API key** hard-coded in the frontend (it is in git history and the live bundle).
- **Global git email** on this machine is `you@example.com`. Two earlier commits (backend `870d854`, frontend `22d573e`) used it.
- **Hosting:** Render free (data wiped on restart) or Starter (paid). Undecided. Also, `blocrahq.vercel.app` serves the old Starklytics build from `Ndifreke000/BlocRA-HQ`; it needs pointing at `Blocra-HQ/blocra-frontend`, or a new Vercel project.
- **Old repo** `Ndifreke000/BlocRA-HQ`: archive it and remove its 3 Vercel projects.
- **Ask in the hackathon Telegram** whether an existing project is allowed with disclosure. No repo has commits after 14 December yet.
