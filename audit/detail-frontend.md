# BlocRA frontend audit (blocra-frontend @ main, clean tree, 153 commits)

Read-only audit, 2026-12-22. Repo: /home/ndii/Blocra-HQ/blocra-frontend. Every claim below was checked with grep, tsc, eslint, a production build (output went to the scratchpad, not to the repo's dist), or the running dev server.

## Routes & pages

Route table (src/App.tsx:62-111). Only `/auth` uses ProtectedRoute, and it uses `requireAuth={false}`, which sends signed-in users away from the page. **No route requires sign-in.**

| Path | Page | Sign-in required? |
|---|---|---|
| `/auth` | Auth (eager) | No (ProtectedRoute requireAuth=false, redirects signed-in users to `/`) |
| `/auth/google/callback` | GoogleCallback (lazy) | No |
| `/docs` | Docs | No |
| `/` | Index (eager, network dashboard) | No |
| `/profile` | Profile | No (in-page SignInPrompt) |
| `/data-explorer` | DataExplorerPage | No |
| `/query`, `/queries/new` | QueryEditor (same page twice) | No |
| `/library`, `/library/:type` | LibraryPage | No |
| `/admin` | AdminDashboard | No (in-page password form) |
| `/contract-events-eda` | ContractEventsEDA | No |
| `/settings` | Settings | No (in-page SignInPrompt, Settings.tsx:165) |
| `/verify-report` | VerifyReport | No |
| `/reports` | Reports | No |
| `/builder` | DashboardBuilder | No |
| `*` | NotFound | No |

- [blocker] (missing) Routes: no project, data-source, or "projects" routes. The brief's core flow (create or import a project, connect sources, reconcile) has no pages at all — src/App.tsx:62-111 — Fix: add /projects, /projects/:id, /projects/:id/sources and a report route under a real ProtectedRoute.
- [blocker] (missing) Routes: no marketing landing page. `/` is the live network dashboard (Index.tsx), so a judge gets no 10-second explanation of the product — src/App.tsx:76 — Fix: add a landing page at `/` and move the dashboard to /network.
- [major] (missing) Routes: no route ever sets `requireAuth` to true. ProtectedRoute is used once, and only inverted — grep finds ProtectedRoute in 2 places, App.tsx:63 and its own file — Fix: wrap the account and project routes in `<ProtectedRoute>` and keep the in-page prompts only for public pages.
- [major] (missing) Routes: no public listing of published reports. The registry client only exports publishReport and findReport (get_report_by_hash), and nothing calls get_reports or get_author_reports — src/integrations/report-registry.ts:50,88 — Fix: add get_reports/get_author_reports wrappers and a /reports/published page (also needed for public share links).
- [major] (shouldnt) Routes: `/admin` is a public route guarded only by an in-page password, while src/components/AdminRoute.tsx exists and is unused — App.tsx:98, AdminDashboard.tsx:55-71 — Fix: drop the shared-password admin or gate it with role-based AdminRoute on top of user auth.
- [minor] (shouldnt) Routes: `/query` and `/queries/new` render the same component with no difference between them — App.tsx:86-91 — Fix: keep one path and redirect the other.
- [minor] (shouldnt) Routes: the `/auth/google/callback` redirect flow is legacy. Auth.tsx now uses Google Identity Services ID tokens (Auth.tsx:112-151), while the callback posts an OAuth `code` as `token` to auth/google, which expects an ID token, and it does not check `state` — GoogleCallback.tsx:12-21 — Fix: delete the route and GoogleCallback.tsx, or rebuild it as a proper redirect flow with PKCE and state.
- [minor] (shouldnt) Routes: AppLayout hides the sidebar for `/admin/dashboard`, a route that does not exist — src/components/layout/AppLayout.tsx:25 — Fix: remove the dead path.
- [major] (missing) Sign-in: no GitHub sign-in. Auth.tsx offers email/password (sign-in and sign-up tabs), Google (only when the backend returns a GOOGLE_CLIENT_ID from /auth/oauth/config, Auth.tsx:116) and Stellar wallet / Freighter (Auth.tsx:56-70). apiClient.githubAuth exists but nothing calls it — src/lib/api.ts:89 — Fix: add a GitHub OAuth button and callback (PKCE and state) plus account linking in Settings.
- [minor] (shouldnt) Sign-in: unused auth client methods googleAuth, twitterAuth, githubAuth, getOAuthConfig, getGoogleConfig and signUp (0 callers outside api.ts) — src/lib/api.ts:82-95 — Fix: delete them, or wire up GitHub only.
- [minor] (shouldnt) Sign-in: the Google button renders only when the backend has a client ID, so locally the page silently shows no Google option — Auth.tsx:116-122 — Fix: show a disabled "Google not configured" state in dev.
- [minor] (missing) Docs: Docs.tsx has 14 sections (start, map, dashboard, contracts, reports, verify, build, account, settings, data, cli, api, shortcuts, faq), and none covers an SDK, `track()`, projects or data sources — src/pages/Docs.tsx:33-46 — Fix: add SDK, Projects/Sources and Reconciliation sections.

## Components & duplicates

- [major] (shouldnt) Duplicates: there are 3 separate report-export paths plus a print view. ContractEventsEDA uses PDFReportService (jsPDF) and DocumentService (docx), while Reports uses lib/tractionReportPdf (jsPDF, different layout), and Reports also prints TractionReportDocument via window.print() — ContractEventsEDA.tsx:19-20,657-660; Reports.tsx:17,36,568 — Fix: keep one report model plus one renderer (tractionReportPdf + TractionReportDocument) and delete PDFReportService.ts and DocumentService.ts (and the docx dependency).
- [major] (shouldnt) Duplicates: two pages both publish report hashes to the registry, each from its own report format (EDA ad-hoc PDF/DOCX and the Reports traction report) — ContractEventsEDA.tsx:14, Reports.tsx:32 — Fix: publish only the canonical Proof Report from one place.
- [minor] (shouldnt) Duplicates: two toast systems are mounted together (shadcn Toaster and Sonner) — App.tsx:2-3,49-50 — Fix: keep Sonner only.
- [minor] (shouldnt) Duplicates: two use-toast files — src/hooks/use-toast.ts and src/components/ui/use-toast.ts — Fix: keep one.
- [minor] (shouldnt) Duplicates: two sidebar implementations. AuthenticatedSidebar is used, while layout/Sidebar.tsx and ui/sidebar.tsx (761 lines) are unused — grep shows 0 imports — Fix: delete both unused files.
- [minor] (shouldnt) Duplicates: three event/transaction fetchers. UniversalEventFetcher (855 lines) wraps AlchemyTransactionFetcher, and TransactionFetcher.ts is unreferenced — src/services/* — Fix: keep a Stellar-only fetcher and delete the other two.
- [major] (shouldnt) Unused component: src/components/AdminRoute.tsx (0 imports) — grep — Fix: delete it or use it for /admin.
- [minor] (shouldnt) Unused component: src/components/auth/SocialLoginButtons.tsx (0 imports, legacy Google redirect) — grep — Fix: delete it.
- [minor] (shouldnt) Unused component: src/components/dashboard/SaveDashboardDialog.tsx (0 imports) — grep — Fix: delete it.
- [minor] (shouldnt) Unused components: src/components/query/SavedQueries.tsx and QueryResults.tsx (0 imports) — grep — Fix: delete them.
- [minor] (shouldnt) Unused component: src/components/ui/RpcStatus.tsx, BackToHomeButton.tsx and loading-spinner.tsx (custom, 0 imports) — grep — Fix: delete them.
- [minor] (shouldnt) Unused shadcn primitives (19, 0 imports each): hover-card, aspect-ratio, input-otp, carousel, form, menubar, context-menu, progress, toggle-group, radio-group, pagination, breadcrumb, avatar, drawer, collapsible, slider, checkbox, calendar, popover, navigation-menu, resizable — src/components/ui/* — Fix: delete them and re-add with the shadcn CLI when needed.
- [minor] (shouldnt) Unused hooks: src/hooks/useQuerySaver.ts and useLayout.ts (0 imports) — grep — Fix: delete them.
- [minor] (shouldnt) Unused utils: src/utils/queryLimits.ts, validation.ts, mobile.ts and src/types/common.types.ts (0 imports) — grep — Fix: delete them.
- [minor] (shouldnt) Unused services: ActivityTrackingService.ts and ProfileService.ts (0 imports; ProfileService fakes latency, "Simulate API latency" at line 28) — grep — Fix: delete them.
- [minor] (shouldnt) Server code in the client: src/middleware/rateLimiter.ts, an in-memory rate limiter with 0 imports that is meaningless in a browser — grep — Fix: delete it (rate limiting belongs in the backend).
- [minor] (shouldnt) Mismatched theming: sonner.tsx reads its theme from next-themes useTheme, but the app uses its own ThemeContext, so toasts don't follow dark mode — src/components/ui/sonner.tsx:1,6 — Fix: read the theme from ThemeContext and remove next-themes.
- [minor] (missing) Shared primitives: StatCard, Skeleton and ChartCard are written inline over and over in Index.tsx (stat cards at 242-276 and 708-743) — Fix: extract StatCard/ChartCard components that use design tokens.

## Dead code & unused dependencies

- [major] (shouldnt) Dead code: AlchemyTransactionFetcher (227 lines) is an EVM-only Alchemy client, reachable only through UniversalEventFetcher's EVM branch — src/services/AlchemyTransactionFetcher.ts, UniversalEventFetcher.ts:8,351-388 — Fix: delete it, along with the EVM branch.
- [major] (shouldnt) Dead code: UniversalEventFetcher carries Starknet, EVM and Solana fetch and decode paths (fetchStarknetEvents :206, fetchEVMEvents :323, decode* :757-775, dynamic `import('starknet')` :213,:811) — Fix: move non-Stellar fetchers behind a chain plugin that is off by default, or delete them.
- [major] (shouldnt) Dead code: src/utils/debug.ts is side-effect-imported in every build. It puts 5 functions on `window`, calls console.log on load, and dumps the JWT payload and user from localStorage — App.tsx:17, debug.ts:8-40,183-195 — Fix: remove the import, or load it only when `import.meta.env.DEV`.
- [minor] (shouldnt) Dead code: Starknet, EVM, Solana and Cosmos branches in UI code (Index.tsx:263, Settings.tsx:613, dashboardFormat.ts:174, AddressValidationService.ts, useRpcEndpoint.ts) — grep 'starknet' gives 7 files — Fix: collapse them to Stellar, or isolate them behind a chain registry flag.
- [minor] (shouldnt) Dead code: the "heatmap" and "gauge" chart types render "Advanced visualization - Coming soon" — src/components/query/ChartBuilder.tsx:282-289 — Fix: remove both types from the picker.
- [minor] (keep) DataExplorer (src/components/data-explorer/DataExplorer.tsx) is live: routed at /data-explorer and backed by POST /api/query/run with no fake data — Fix: none (consider merging it into the Query page).
- [minor] (shouldnt) DependencyGraph and DependencyGraphService are used only in ContractEventsEDA (lines 25, 614, 1434); the graph uses hard-coded hex colours and does not apply to the Proof Report flow — Fix: cut, or keep only if it supports the contract story.
- [major] (shouldnt) Dependency: `starknet` ^6.0.0 is used only by dynamic imports and produces a 388 kB chunk (index-BAbyZzAQ.js holds RpcProvider and 78 "starknet" hits) — UniversalEventFetcher.ts:213 — Fix: remove it.
- [major] (shouldnt) Dependency: `express` ^5.1.0 has 0 imports in src (server framework in a SPA) — grep — Fix: remove it.
- [major] (shouldnt) Dependency: `@duneanalytics/client-sdk` has 0 imports — grep — Fix: remove it.
- [minor] (shouldnt) Dependencies with 0 imports: axios, zod, @hookform/resolvers, react-grid-layout, react-resizable, react-markdown, @tailwindcss/typography (not in tailwind.config plugins: only tailwindcss-animate at :128) — grep — Fix: remove them.
- [minor] (shouldnt) Dependencies used only by unused UI files: embla-carousel-react (carousel), input-otp, react-day-picker (calendar), vaul (drawer), react-hook-form (form), react-resizable-panels (resizable), date-fns (SavedQueries only), next-themes (sonner only), cmdk is used (CommandPalette), plus the Radix packages aspect-ratio, avatar, checkbox, collapsible, context-menu, hover-card, menubar, navigation-menu, popover, progress, radio-group, slider, toggle-group — Fix: remove them together with the files.
- [minor] (shouldnt) Dependency: `docx` is used only by DocumentService (duplicate export path) — Fix: remove it along with DocumentService.
- [minor] (shouldnt) Dev dependency: `lovable-tagger` is injected into the dev build (scaffold leftover) — vite.config.ts:4,51-53 — Fix: remove it.
- [minor] (shouldnt) Scripts: `backend` and `start:full` run `cd backend` but there is no backend/ directory; `concurrently` exists only for these — package.json:12,14 — Fix: delete the scripts and the concurrently dependency.
- [minor] (missing) Scripts: no `typecheck` or `test` script. Tests run through `npx --yes tsx`, which downloads at test time — package.json test:reports — Fix: add tsx/vitest as a dev dependency and add `typecheck` and `test` scripts.

## Hard-coded colours & design tokens

- [major] (shouldnt) Colours: 336 hard-coded Tailwind palette classes (323 without white/black) across src. Worst files: ContractEventsEDA.tsx 108, TractionReportDocument.tsx 62, Index.tsx 51, Auth.tsx 20, AdminDashboard.tsx 16, Reports.tsx 14, Settings.tsx 12, VerifyReport.tsx 8 — grep regex over text|bg|border|from|to|via|ring|fill|stroke-<palette>-NNN — Fix: map them to semantic tokens (success, warning, danger, info, chart-1..n) in index.css and tailwind.config.
- [major] (shouldnt) Colours: 125 hex, rgb or hsl literals in .ts/.tsx. Worst files: ChartBuilder.tsx 36, ContractEventsEDA.tsx 22, Index.tsx 17, DashboardBuilder.tsx 12, dashboardFormat.ts 11, DependencyGraph.tsx 9, TractionReportDocument.tsx 6 — e.g. Index.tsx:318 `stroke="#3b82f6"`, :339 `#8b5cf6`, :508 `#eab308`, :605 `#f59e0b` — Fix: use one chart palette (`hsl(var(--chart-N))`) shared across charts.
- [major] (shouldnt) Colours: each dashboard stat card has a different coloured left stripe (blue, green, purple, orange, pink) — Index.tsx:242,250,258,268,276 and 708,719,730,743 — Fix: one neutral card style; use colour only for meaning.
- [minor] (shouldnt) Colours: skeletons use `bg-gray-200 dark:bg-gray-700` instead of the Skeleton component or `bg-muted` (4 occurrences) — Index.tsx:228-230 — Fix: use `<Skeleton/>`.
- [minor] (shouldnt) Colours: PageTip uses a sky/indigo/teal gradient, `bg-gradient-to-r from-sky-500/10 via-indigo-500/10 to-teal-500/10` (confirmed) — src/components/layout/Page.tsx:46 — Fix: use the `bg-accent` or `bg-muted` token.
- [minor] (shouldnt) Colours: the Auth hero hard-codes zinc-950, indigo-600 and teal-500 blobs — Auth.tsx:229-231 — Fix: use tokens so the hero follows the theme.
- [major] (shouldnt) Theming: ThemeController sets --primary and --ring per chain for starknet, ethereum, solana, avalanche, polygon, bnb, arbitrum, optimism and base, but has **no Stellar entry**, so Stellar (the default chain) falls back to removing the overrides — confirmed — src/components/ThemeController.tsx:5-56,74-85 — Fix: delete ThemeController and define the Stellar brand once in index.css.
- [minor] (missing) Charts: no shared chart theme for axis, grid and tooltip colours; lib/chartDefaults.ts is imported (main.tsx:4) but the charts still pass literal colours — Fix: put the palette and the axis/tooltip styling in chartDefaults and use it everywhere.
- [minor] (shouldnt) Charts: line charts show heavy dots. The Addresses and Avg fee lines use `dot={{ r: 4 }}` on every point (Index.tsx:488,508), and ChartBuilder uses r 5 (ChartBuilder.tsx:109); other Index lines (318, 605, 677-678, 699) keep the Recharts default of a dot on every point — Fix: `dot={false}` with activeDot only, as DashboardBuilder.tsx:610 already does for more than 30 points.
- [minor] (shouldnt) Charts: time-axis labels are long. historyPoint uses clockTime with seconds ("10:42:15 PM", plus " UTC" when UTC is on) for up to 60 points (HISTORY_LIMIT=60), and every `<XAxis dataKey="time" />` has no tickFormatter, interval or minTickGap — dashboardFormat.ts:358,429; displaySettings.ts:22-29; Index.tsx:314,335,359,461,485,505,556,602,622,673,695 — Fix: short HH:mm ticks with `minTickGap`, full time only in the tooltip.

## Types/lint/build

- [minor] (keep) tsc: `npx tsc --noEmit -p tsconfig.app.json` passes with 0 errors, but only because strict checking is off — tsconfig.app.json: "strict": false, "noImplicitAny": false, "noUnusedLocals": false — Fix: turn on strict and noUnused*, then fix the fallout (much of it is the any usage below).
- [major] (shouldnt) eslint: 152 errors and 20 warnings. By rule: @typescript-eslint/no-explicit-any 148 (E), react-refresh/only-export-components 18 (W), no-empty-object-type 2 (E), react-hooks/exhaustive-deps 2 (W), no-case-declarations 1 (E), no-irregular-whitespace 1 (E) — npx eslint src -f json — Fix: type the API responses, then make lint a CI gate.
- [minor] (shouldnt) eslint top files: ContractEventsEDA.tsx 31, Index.tsx 15, DashboardBuilder.tsx 11, AuthContext.tsx 9, UniversalEventFetcher.ts 9, logger.ts 9, api.ts 5, LibraryPage.tsx 5, debug.ts 5 — Fix: start with AuthContext and api.ts (auth typing matters for the security tests).
- [minor] (missing) eslint: the `compact` formatter named in the task is not installed ("no longer part of core ESLint") — Fix: use `-f stylish` or json in scripts.
- [minor] (shouldnt) Build: the build passes (1m21s) but warns that chunks are over 500 kB; manualChunks only splits react, react-dom and react-router — vite.config.ts:38-43 — Fix: lazy-load Index, and split recharts, stellar-sdk and jspdf/html2canvas.
- [minor] (shouldnt) Large files: ContractEventsEDA.tsx 1574 lines, DashboardBuilder.tsx 1053, Settings.tsx 860, UniversalEventFetcher.ts 855, QueryEditor.tsx 768, Index.tsx 764 — wc -l — Fix: split them into feature folders.
- [minor] (missing) Tests: only 2 test files in src (reportPeriod.test.ts, tractionReport.test.ts), with no component or auth tests — Fix: add vitest and testing-library tests for auth flows and the report render.

## Console & runtime

- [major] (shouldnt) Console: 152 `console.*` calls in src (debug.ts 68, ContractEventsEDA.tsx 23, UniversalEventFetcher.ts 22, TransactionFetcher.ts 8, AlchemyTransactionFetcher.ts 6), even though utils/logger.ts exists — grep — Fix: route them through logger, which is silent in production.
- [major] (shouldnt) Console: debug.ts runs `console.log('🔧 Debug utilities loaded!...')` and 5 more lines on every page load in production — debug.ts:189-194 — Fix: same as the dead-code fix (load in DEV only).
- [minor] (shouldnt) Console: 2 React Router v7 future-flag warnings (v7_startTransition, v7_relativeSplatPath) on every load, seen on / and /reports in Chrome against localhost:8080 — App.tsx:51 BrowserRouter — Fix: `<BrowserRouter future={{ v7_startTransition: true, v7_relativeSplatPath: true }}>`.
- [major] (missing) Runtime: /manifest.json does not exist. index.html links to it (index.html:9), and the SPA fallback serves it as text/html (200 text/html from the dev server), which gives a "Manifest: syntax error" in DevTools — Fix: add public/manifest.json (and track it) or remove the link.
- [minor] (missing) Runtime: no runtime check across every route was done here beyond / and /reports — Fix: run the console sweep over all 16 routes, in both themes, at phone width.

## Bundle size

- [major] (shouldnt) Bundle: the entry chunk index-OnqKC3HR.js is 793 kB (226 kB gzip). It contains recharts (101 hits) because Index (the dashboard) is eagerly imported — App.tsx:20 — Fix: a lazy-loaded landing page and lazy-loaded dashboard.
- [major] (shouldnt) Bundle: the report-registry chunk is 736 kB (@stellar/stellar-sdk), loaded by Reports, VerifyReport, Settings (only for REGISTRY_EXPLORER_URL, Settings.tsx:46) and ContractEventsEDA — Fix: move constants out of report-registry.ts so Settings doesn't pull the SDK, and import from `@stellar/stellar-sdk/minimal` or use per-module imports.
- [minor] (shouldnt) Bundle: ContractEventsEDA is 425 kB, jspdf 415 kB, the starknet chunk 388 kB, html2canvas 201 kB, index.es (docx and others) 151 kB, vendor-core 163 kB — build output — Fix: removing starknet, docx and the duplicate PDF path cuts about 550 kB or more.
- [minor] (keep) Bundle total: 47 JS files, 3.63 MB minified / 1.02 MB gzip; CSS 98 kB — Fix: target under 1.5 MB JS total after the cleanup.

## Security (client side)

- [blocker] (shouldnt) Secret: a hard-coded Alchemy API key, `private apiKey = '<redacted>'`, is committed to git history and shipped in the bundle — src/services/AlchemyTransactionFetcher.ts:28 (last touched in commit d08ab02) — Fix: revoke the key in Alchemy now (the owner has to do this), delete the file, and note the exposure in SECURITY.md (history keeps it).
- [major] (shouldnt) Auth token: the user JWT is stored in `localStorage['auth_token']` (XSS-readable) — src/lib/api.ts:11,21,30; GoogleCallback.tsx:27; AuthContext.tsx:100,108,112,187; Settings.tsx:198; LibraryPage.tsx:37; DashboardBuilder.tsx:248 — Fix: httpOnly SameSite session cookie from the backend, or list it as a known gap in SECURITY.md.
- [major] (shouldnt) Admin token: the admin token is stored in `localStorage['admin_token']` after a shared-password login — AdminDashboard.tsx:71,120,171 — Fix: role-based admin on the user session with no separate shared password.
- [major] (shouldnt) Token exposure: debug.ts puts `window.debugAuth()` on every production page, which decodes and logs the JWT payload and the stored user — debug.ts:8-40,183 — Fix: DEV only.
- [minor] (shouldnt) Legacy key: `demo_user` is still read and removed in several places — AuthContext.tsx:89,101,188; debug.ts:32 — Fix: remove it once the migration window has passed.
- [minor] (missing) OAuth: the Google redirect callback has no `state` (CSRF) check — GoogleCallback.tsx:11-21 — Fix: delete it (GIS is used) or add state plus PKCE.
- [minor] (keep) XSS: no `dangerouslySetInnerHTML`, `innerHTML`, `eval` or `new Function` in src (grep found 0) — Fix: none.
- [minor] (missing) Headers: vercel.json sets nosniff, Referrer-Policy, X-Frame-Options and Permissions-Policy, but no Content-Security-Policy and no HSTS — vercel.json:12-19 — Fix: add a CSP that allows the backend, the Soroban RPC, accounts.google.com and stellar.expert.
- [minor] (keep) Env: .env.production is tracked but holds only empty placeholders (VITE_BACKEND_URL=, VITE_STELLAR_NETWORK=, VITE_STELLAR_RPC_URL=), so it contains no secret — Fix: rename it to .env.example (which, oddly, .gitignore excludes at line 15) and stop committing .env.production.
- [minor] (shouldnt) .gitignore ignores `.env.example` — .gitignore:15 — Fix: remove that line so the example env can be committed.
- [major] (shouldnt) CNAME: it contains `starklytics.buidl.ndii.io` (old Starknet project domain) — CNAME:1 — Fix: delete it, or set the BlocRA domain (ask the owner, since it touches hosting).
- [minor] (keep) Registry default: the testnet registry contract ID is hard-coded as a fallback (CD7UABTK…5CPW) and can be overridden with VITE_REPORT_REGISTRY_CONTRACT_ID; the network defaults to testnet — report-registry.ts:11-13, stellar-network.ts:7 — Fix: none, but document it in .env.example.

## Other

- [blocker] (shouldnt) Git: `public` is gitignored (.gitignore:89), so a clean clone misses files the code references: public/logo.svg (used in index.html:6, Header.tsx:85, AuthenticatedSidebar.tsx:94, OnboardingTour.tsx:199, TractionReportDocument.tsx:139, Auth.tsx:235,279) and public/apple-touch-icon.png (index.html:8). Tracked: only blocra-logo.png, env.example.js and favicon.ico (force-added) — `git ls-files public` vs `ls public` — Fix: remove `public` from .gitignore and commit logo.svg and apple-touch-icon.png (plus a new manifest.json).
- [major] (shouldnt) Chains: src/config/chains.ts lists 37 chains (1 stellar, 1 starknet, 31 evm, 1 solana, 3 cosmos), with no enabled or hidden flag and no env switch. ChainSelector (sidebar, AuthenticatedSidebar.tsx:104) and Settings (Settings.tsx:549,680) show all of them — chains.ts:20-414 — Fix: add `enabled` per chain plus `VITE_ENABLED_CHAINS=stellar` (one setting brings the others back), and hide ChainSelector when only one chain is enabled.
- [major] (shouldnt) Branding: index.html title and meta say "Blockchain Research Analysis Platform … multi-chain data visualization", with relative og:image and twitter `@blocra` — index.html:10-21 — Fix: Stellar-first copy that matches the one-liner, an absolute og:image, and a real handle or none.
- [minor] (shouldnt) Chain persistence: ChainContext restores the saved chain from localStorage, so a user who once picked an EVM chain keeps seeing it — ChainContext.tsx:16 — Fix: ignore saved chains that are not enabled.
- [minor] (shouldnt) Placeholder: logger has TODOs for error tracking (Sentry and similar) — src/utils/logger.ts:60,119 — Fix: wire up error tracking or remove the TODOs.
- [minor] (shouldnt) Placeholder: ProfileService fakes API latency (unused but shipped in src) — ProfileService.ts:28 — Fix: delete it.
- [minor] (shouldnt) Random UI: ui/sidebar.tsx uses Math.random widths for skeletons (unused file) — ui/sidebar.tsx:653 — Fix: delete it with the file.
- [minor] (keep) Fake data: no hard-coded "real" metrics found. The Auth hero shows live ledger figures or the message "Live figures appear when the backend is reachable" (Auth.tsx ~250-270), and DataExplorer says it generates nothing client-side — Fix: none.
- [minor] (missing) Server config: the Vite dev server binds to `host: "::"` (all interfaces), which exposes the dev server on the LAN — vite.config.ts:29 — Fix: use localhost unless phone testing needs it, and then do it explicitly.
- [minor] (missing) Products: no SDK (`track()`, `verify()`), no projects or sources UI, no reconciliation view, and no share-link or public report page anywhere in src — grep finds no matches for `track(` or `project` routes — Fix: build them as the core of the rebuild.

## Numbers

- Routes: 16 `<Route>` entries (15 paths plus the `*` catch-all) over 15 page components; 0 require sign-in (1 uses ProtectedRoute with requireAuth=false).
- Components: 76 .tsx files under src/components (50 in ui/). 43 source files have 0 importers (21 shadcn ui primitives, 3 custom ui, 19 other files: components, hooks, utils, services, middleware, types).
- Colour classes: 336 hard-coded Tailwind palette classes (323 excluding white/black); 125 hex, rgb or hsl literals.
- Chains: 37 in config, with no enable/disable mechanism.
- Bundle: 47 JS chunks, 3.63 MB minified / 1.02 MB gzip total JS; largest chunks: entry 793 kB (226 kB gz), report-registry/stellar-sdk 736 kB, ContractEventsEDA 425 kB, jspdf 415 kB, starknet 388 kB, html2canvas 201 kB, vendor-core 163 kB; CSS 98 kB.
- tsc: 0 errors (strict: false, noImplicitAny: false).
- eslint: 152 errors and 20 warnings (148 no-explicit-any).
- console.* calls: 152.
- Unused deps: 10 with no import at all (express, @duneanalytics/client-sdk, axios, zod, @hookform/resolvers, react-grid-layout, react-resizable, react-markdown, @tailwindcss/typography, concurrently); about 20 more used only by unused files; starknet, docx and lovable-tagger can be removed.
- Docs sections: 14.
