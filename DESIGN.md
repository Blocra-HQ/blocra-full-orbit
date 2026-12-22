# BlocRA design system

**Positioning:** *Stellar data you can verify.*

Inside the app, BlocRA is a precise instrument: calm, dense, exact, keyboard-first. On the public landing page it tells one story as you scroll. Every rule below exists to make a figure trustworthy at a glance: where it came from, how much of the period it covers, and whether it is proven on-chain.

This file is the source of truth. The code follows it:
- `src/index.css` holds the tokens;
- `tailwind.config.ts` maps them;
- `src/components/brand/*` holds the signature components.

---

## 1. Principles

1. **One accent, used for action.** Indigo means "do this" or "you are here". Nothing else is indigo.
2. **Colour is meaning, not decoration.** Every colour answers a question:
   - teal: verified on-chain;
   - red: failed or error;
   - amber: partial or warning;
   - slate: everything else.
   If a colour answers no question, it goes.
3. **Every number carries its unit and its source.** A figure without a unit, or a missing figure shown as `0`, is a bug. Missing is a dash (—), and the reason sits next to it.
4. **Density without noise.** Crisp 1 px borders, no stacked shadows, generous line-height, tabular figures.
5. **Motion explains change.** It never decorates. In the app, it runs 150–250 ms on transform and opacity only, and everything respects reduced motion.
6. **Dark mode first; light mode equal.** Both themes are designed on purpose, not inverted.

Taken from the references (the principle, not the look):
- **Apple:** the landing page only. One idea per screen, large type, a scroll story.
- **Stripe:** exact number formatting, dashboard clarity, docs with navigation on the left and examples alongside.
- **Linear:** keyboard-first, calm density, a dark mode that feels expensive.
- **Vercel:** monochrome restraint, a single accent, and clear status states (we use them for verification).

---

## 2. Colour

All colours are HSL CSS variables in `src/index.css` and fit the existing shadcn tokens (`--background`, `--primary`, …). Contrast ratios were measured with the WCAG 2.x formula.

### Brand (from the logo)

| Token | Value | Use |
|---|---|---|
| `--ink` | `#0B1220` `hsl(222 49% 8%)` | Dark background |
| `--paper` | `#F8FAFC` `hsl(210 40% 98%)` | Light background; text in dark mode. Paper on ink: 17.9:1 |
| `--indigo-500` | `#5C6DEA` `hsl(233 77% 64%)` | Logo indigo. Single-series charts and focus rings. **Not for white text** (white on it: 4.35:1) |
| `--indigo-600` | `hsl(233 77% 56%)` | **Primary buttons** (white text, about 6:1) and the active nav item |
| `--indigo-300` | `hsl(233 77% 74%)` | Accent text and links on ink (6.9:1) |
| `--indigo-700` | `hsl(233 77% 46%)` | Accent text and links on paper (8.4:1) |
| `--blue-500` | `#3C8FCC` `hsl(205 59% 52%)` | **Second chart series only** |
| `--teal-500` | `#1BB0AC` `hsl(178 73% 40%)` | **Verified on-chain, only.** On ink: 7.0:1 |
| `--teal-700` | `hsl(178 74% 26%)` | Verified text on paper (at least 4.5:1) |

### Semantic

| Token | Dark | Light | Means |
|---|---|---|---|
| `--verified` | teal-500 | teal-700 | proven on Stellar |
| `--danger` | `hsl(0 84% 66%)` | `hsl(0 72% 45%)` | failed, error, mismatch |
| `--warning` | `hsl(38 92% 60%)` | `hsl(32 95% 36%)` | partial coverage, stale, possible |
| `--info` | indigo-300 | indigo-700 | neutral notice (rare) |

### Neutrals: one slate scale

| Token | Dark | Light |
|---|---|---|
| `--background` | ink | paper |
| `--card` | `hsl(222 40% 11%)` | `#FFFFFF` |
| `--muted` | `hsl(222 30% 16%)` | `hsl(214 32% 94%)` |
| `--border` | `hsl(222 25% 20%)` | `hsl(214 25% 87%)` |
| `--muted-foreground` | `hsl(215 20% 68%)` (AA on card) | `hsl(215 19% 38%)` |
| `--foreground` | paper | `hsl(222 47% 11%)` |

Exactly one card style: `--card` background with a 1 px `--border`. No coloured stripes, no gradients and no per-card colours.

### Chart palette

Colour-blind safe: the series differ in **lightness** as well as hue, so they still read in grayscale and for deuteranopia and protanopia.

| Order | Token | Dark | Light |
|---|---|---|---|
| 1 | `--chart-1` | indigo-500 | indigo-600 |
| 2 | `--chart-2` | blue-500 | `hsl(205 59% 40%)` |
| 3 | `--chart-3` | `hsl(215 20% 72%)` (light slate) | `hsl(215 16% 47%)` |
| 4 | `--chart-4` | `hsl(233 60% 82%)` (pale indigo) | `hsl(233 60% 30%)` (deep indigo) |
| 5 | `--chart-5` | `hsl(205 50% 78%)` (pale blue) | `hsl(205 55% 25%)` |

Rules:
- **Single series:** `--chart-1` only, with no legend.
- **Status charts** (succeeded and failed, verified and unverified) use the semantic tokens, never the palette.
- **More than 5 categories:** the top 4 plus "Other" (in `--chart-3`).

---

## 3. Typography

**Two families:**
- **Outfit** for UI and display. Kept: it is geometric with rounded terminals, which echoes the logo's rounded blocks, it reads well at 13–14 px, and it is already loaded.
- **JetBrains Mono** for every number, hash, address, ledger, ID and code. Its tabular figures line up columns, and it is unmistakable for identifiers.

Both come from Google Fonts with `display=swap`. The CSP allows `fonts.googleapis.com` and `fonts.gstatic.com`.

**Scale** (rem, at a 16 px root). Nothing outside it.

| Token | Size / line-height | Weight | Use |
|---|---|---|---|
| `text-display` | 3.5 / 1.05 (mobile 2.5) | 600 | Landing page chapter titles only |
| `text-h1` | 1.75 / 1.2 | 600 | Page title (in the header) |
| `text-h2` | 1.25 / 1.3 | 600 | Section titles |
| `text-h3` | 1 / 1.4 | 600 | Card titles |
| `text-body` | 0.875 / 1.55 | 400 | Default UI text |
| `text-small` | 0.75 / 1.45 | 500 | Labels, captions, table headers (uppercase tracking only on overlines) |
| `text-figure` | 1.75 / 1.1 | 600, mono, `tnum` | Stat tile values |

**Numbers:** use the `.num` utility (`font-mono tabular-nums`) everywhere a figure appears, including tables, tooltips and tiles.

---

## 4. Space, shape and depth

- **Spacing:** a 4 px base. Rhythm uses 8, 12, 16, 24 and 32. Page gutters are 16 px (mobile), 24 px (tablet) and 32 px (desktop). Content is at most 1440 px wide.
- **Radius:**
  - `--radius` 10 px for cards;
  - 8 px for inputs and buttons;
  - 6 px for chips;
  - fully round only for avatars and status dots.
- **Depth:** borders, not shadows. One shadow token, `--shadow-pop`, only for floating layers (menus, dialogs, tooltips).
- **Focus:** a 2 px `--indigo-500` ring with a 2 px offset, on every interactive element.

---

## 5. Motion

| Where | What | Duration |
|---|---|---|
| App, page entry | fade and rise 8 px (existing `fade-up`), staggered children | 250 ms |
| App, hover and press | colour or border change; buttons scale to 0.97 | 150 ms |
| App, data | numbers count up (`AnimatedNumber`); charts draw in once | 400–600 ms |
| App, `LiveLedger` | a quiet pulse when a new ledger arrives | 600 ms |
| Landing page | scroll-driven chapter transitions (transform and opacity only) | on scroll |

Everything is off under `prefers-reduced-motion` or the Settings "Reduced" option. The content stays the same.

---

## 6. Signature components

All live in `src/components/brand/`, are built once and are used everywhere.

| Component | Purpose | Anatomy |
|---|---|---|
| `ProofChip` | Where a figure comes from | `On-chain` (teal, links to Stellar Expert) · `Your backend` (slate, links to the source) · `Computed` (slate, links to the recipe or method) |
| `CoverageBar` | How much of the period BlocRA holds | A thin bar showing the share held, with gaps marked, and a "62% of ledgers · 26 Nov–2 Dec" caption; amber below 90% |
| `StatTile` | One figure | Label (small) · figure (mono, `text-figure`, with its unit) · change vs the previous period (▲▼ with sign, semantic colour only for good or bad) · optional sparkline (indigo, no axes) · optional `ProofChip` |
| `DataTable` | Lists | Sticky header, mono numbers aligned right, row hover; at 640 px or narrower it becomes stacked cards (label: value) |
| `EmptyState` | Nothing here yet | Icon · what will appear here · the next action (one primary button) |
| `LiveLedger` | In the header | `● 61,234,567` in mono; the dot pulses on each new ledger; a tooltip gives the close time and source; it turns amber when the data is more than 30 s old |
| `ReportCover` | Page 1 of a Proof Report | Project · period · three headline `StatTile`s · verification badge (teal "Verified on Stellar" with tx link, or slate "Signed, not published") · owner-verified badge · coverage |

---

## 7. Charts

- **Single series:** `--chart-1` and no legend. **Multi-series:** a legend above the plot, left-aligned.
- **Line charts:** no dots; dots appear only on hover (`activeDot`). Monotone curve, 2 px stroke. Area fill only at 12% opacity.
- **Bars:** 4 px top radius, at most 48 px wide, with faint gaps.
- **Axes and grid:** horizontal gridlines only, at `--border` 50% opacity. No axis lines.
- **Time axis:** short labels (`14:05`, `Mon 2`, `Q3`) and `minTickGap` 32. The full timestamp appears in the tooltip only.
- **Tooltips:** the themed popover (existing), with mono tabular values, the unit always shown, and `Label: value`.
- **Missing data:** a gap in the line and a dash in tooltips, never zero.
- **Banned:** more than 5 pie slices, dual axes, 3D, gradients and stacked shadows.

---

## 8. Navigation

Sidebar, always labelled. The sections and their routes:

- **Overview:** Overview (`/app`)
- **Projects:** each project has Reports, Sources and Settings (`/app/projects/:id/...`)
- **Network:** Dashboard (`/app/network`) and Agent Payments (`/app/agent-payments`)
- **Contracts:** Contract Analysis (`/app/contracts`)
- **Verify:** Verified Reports (`/verified`, public) and Verify a file (`/verify`, public)
- **Build:** Query Editor (`/app/query`), Dashboard Builder (`/app/builder`) and Library (`/app/library`)
- **Learn:** the Book (`/book`, public) and API (`/book/api`)
- **Settings:** `/app/settings`

The header holds the page title (h1), Ctrl K search, `LiveLedger`, the Varial wallet and the account menu. There is no chain selector while only Stellar is enabled.

**Public routes:**
- `/`
- `/book/*`
- `/verified`
- `/verify`
- `/r/:shareId`

Everything under `/app` requires sign-in and returns you to where you were afterwards.

---

## 9. Landing page (`/`)

A four-chapter scroll story with sticky sections, one idea per screen. The copy:

1. **"Every Stellar ledger, as it closes."** Ledgers stream in as rows of mono figures.
2. **"Turned into charts you can read."** The rows fold into a clean indigo chart.
3. **"Laid beside what your backend says."** A second series slides in; mismatches light up red with a count.
4. **"Sealed with a fingerprint on Stellar."** The report closes; a teal seal stamps it with a transaction hash.

The page then explains who it's for and what's included, and ends with the call to action **"Sign in with Google or GitHub"**.

Built with CSS scroll-driven animations, with an IntersectionObserver fallback. Under reduced motion, all four chapters show as static panels.

---

## 10. Banned

These make an interface look AI-made:
- rainbow or purple-to-pink gradients;
- glowing blobs;
- glassmorphism everywhere;
- a different colour on every card;
- emoji used as icons;
- big centred heroes inside the app;
- stacked shadows;
- dots on every chart point;
- legends on single-series charts;
- walls of centred text;
- lorem ipsum;
- any number without a unit or source.

---

## 11. Accessibility

- Text contrast meets AA (4.5:1 body, 3:1 large text and UI parts), in both themes.
- Every interactive element is reachable by keyboard and has a visible focus ring.
- Touch targets are at least 44 px on touch screens.
- Charts have an accessible summary (title plus a one-line description, e.g. "Calls rose 12% vs Q3"), and their data is available as a table.
- axe-core shows zero serious or critical issues (Step 7 gate).
