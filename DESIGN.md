# BlocRA design system

**Positioning:** *Data you can verify.*

BlocRA should feel like an Apple app: dark first, clean, vivid system colours, glass-like materials and quiet, springy motion. It is for anyone. **The interface never names a specific blockchain:** it says "network", "ledger", "on-chain" and "smart contract". Chain-specific names stay in code and in data fields only, never in UI text.

This file is the source of truth. The code follows it:
- `src/index.css` holds the tokens;
- `tailwind.config.ts` maps them;
- `src/components/brand/*` holds the signature components.

*Revised 22 December at the owner's request, replacing the first ink, indigo and teal direction: Apple colours and effects, no chain name in the UI, and separate Book and API pages.*

---

## 1. Principles

1. **Apple's system colours, used with meaning.** Each kind of figure has its own colour, as in Apple Health:
   - Transactions: blue
   - Accounts: green
   - Operations: purple
   - Fees: orange
   - Success: mint
   - Failures: red

   The same colour is used for that figure's tile, chart and icon everywhere.
2. **Blue means action.** Buttons and links are Apple blue. Green also means verified on-chain, and red means failed or a mismatch.
3. **Every number carries its unit and its source.** Missing data is a dash (—), never `0`.
4. **Materials, not boxes.** Use a true black background, `#1C1C1E` grouped cards with hairline borders, and frosted translucent bars and sidebar.
5. **Motion explains change.** Use spring-like 150–300 ms transitions on transform and opacity, with a gentle lift on hover and a squeeze on press. Everything respects reduced motion.
6. **Dark mode first; light mode equal,** using Apple's light system colours (darker variants for text contrast).

---

## 2. Colour

These are Apple's system colours, defined as HSL variables in `src/index.css`. Contrast ratios below were measured with the WCAG 2.x formula.

### System colours

| Token | Dark | Light (text-safe) | Contrast, dark, on card |
|---|---|---|---|
| `--red` | `#FF453A` | `#D70015` | 5.0:1 |
| `--orange` | `#FF9F0A` | `#C93400` | 8.3:1 |
| `--yellow` | `#FFD60A` | `#B25000` | 12.1:1 |
| `--green` | `#30D158` | `#248A3D` | 8.4:1 |
| `--mint` | `#63E6E2` | `#0C817B` | 11.3:1 |
| `--teal` | `#40CBE0` | `#008299` | 8.8:1 |
| `--cyan` | `#64D2FF` | `#0071A4` | 9.9:1 |
| `--blue` | `#0A84FF` | `#0071E3` | 4.7:1 |
| `--indigo` | `#5E5CE6` | `#3634A3` | 3.4:1 (icons and large text only) |
| `--purple` | `#BF5AF2` | `#8944AB` | 4.8:1 |
| `--pink` | `#FF375F` | `#D30F45` | 4.8:1 |

Tailwind exposes these as `text-sys-blue`, `bg-sys-green/15` and so on.

### Surfaces

| Token | Dark | Light |
|---|---|---|
| `--background` | `#000000` | `#F2F2F7` |
| `--card` | `#1C1C1E` | `#FFFFFF` |
| `--muted` | `#2C2C2E` | `#E5E5EA` |
| `--border` | `#38383A` (used at 60%) | `#DCDCE0` |
| `--muted-foreground` | `#98989F` (5.9:1 on card) | `#6E6E73` (5.1:1 on white) |
| `--primary` (buttons) | `#0071E3`, white text 4.7:1 | same |
| `--link` | `#2997FF` | `#0066CC` |

### Meaning

- `--verified`: green.
- `--danger`: red.
- `--warning`: orange.

### Charts

- **Each chart takes the colour of its figure** (see Principles).
- **Category slices:** blue, purple, orange, pink, then "Other" in grey.
- **Status charts:** succeeded is green; failed is red.

---

## 3. Typography

**Families:**
- **The system font:** SF Pro on Apple devices (`-apple-system`), with Inter loaded as the fallback elsewhere.
- **Codes and identifiers:** SF Mono (JetBrains Mono as the fallback) for hashes, addresses, ledgers, IDs and code.
- **Figures:** shown in the system font with tabular digits, as Apple does.

**Scale** (rem, at a 16 px root). Tighter tracking on large sizes, as Apple does.

| Token | Size / line-height | Weight | Tracking | Use |
|---|---|---|---|---|
| `text-display` | 4 / 1.04 (mobile 2.75) | 700 | -0.035em | Landing page titles |
| `text-h1` | 1.75 / 1.15 | 700 | -0.022em | Page titles |
| `text-h2` | 1.25 / 1.3 | 600 | -0.017em | Sections |
| `text-h3` | 1 / 1.4 | 600 | | Card titles |
| `text-body` | 0.875 / 1.55 | 400 | | UI text |
| `text-small` | 0.75 / 1.45 | 500 | | Labels, captions |
| `text-figure` | 1.75 / 1.1 | 700, tabular | | Stat tile values |

---

## 4. Space, shape and depth

- **Spacing:** a 4 px base. Gutters are 16, 24 and 32 px. Content is at most 1600 px wide.
- **Radius:**
  - 16 px for cards;
  - 12 px for inner panels;
  - full pill for buttons;
  - 7 px for sidebar icon squircles.
- **Depth:** hairline borders. Frosted materials for the header and sidebar (`backdrop-blur` with saturation). One shadow, `--shadow-pop`, for menus and dialogs.
- **Focus:** a 2 px blue ring with an offset.

---

## 5. Motion

| Where | What | Duration |
|---|---|---|
| Page entry | fade and rise 8 px, staggered children | 250 ms |
| Tiles and cards | lift 2–4 px on hover; the tile's glow brightens | 300 ms |
| Buttons | press scale 0.97 | 150 ms |
| Sidebar icons | scale 1.05 on hover, 0.95 on press | 200 ms |
| Data | numbers count up; charts draw in once | 400–600 ms |
| LiveLedger | a pulse when a new ledger arrives | 600 ms |
| Landing page | chapter visual morphs (rows, chart, mismatch, seal) | 500–900 ms |

Everything is off under `prefers-reduced-motion` or the Settings "Reduced" option.

---

## 6. Signature components

All live in `src/components/brand/`, are built once and are used everywhere.

| Component | Purpose | Anatomy |
|---|---|---|
| `ProofChip` | Where a figure comes from | `On-chain` (green, links to the explorer) · `Your backend` (grey) · `Computed` (grey). Inside tiles it is icon-only, with the label in its tooltip |
| `CoverageBar` | How much of the period BlocRA holds | A thin bar showing the share held, with gaps marked, and a "62% of ledgers · 26 Nov–2 Dec" caption; amber below 90% |
| `StatTile` | One figure, Apple Health style | Coloured icon and label · large figure with its unit · change vs the previous period (green if good, red if bad) · sparkline in the tile's colour · a soft glow of the colour in the corner · optional `ProofChip` |
| `DataTable` | Lists | Sticky header, mono numbers aligned right, row hover; at 640 px or narrower it becomes stacked cards (label: value) |
| `EmptyState` | Nothing here yet | Icon · what will appear here · the next action (one primary button) |
| `LiveLedger` | In the header | `● 61,234,567`; the blue dot pulses on each new ledger; a tooltip gives the close time; it turns orange when the data is more than 30 s old |
| `ReportCover` | Page 1 of a Proof Report | Project · period · three headline `StatTile`s · verification badge (green "Verified on-chain" with tx link, or slate "Signed, not published") · owner-verified badge · coverage |

---

## 7. Charts

- **Colour:** each chart uses its figure's system colour.
- **Areas:** fill with a vertical fade from 45% to 0% of that colour, as in Apple Stocks.
- **Lines:** no dots; a dot appears on hover. Monotone curve, 2 px stroke.
- **Bars:** 4 px top radius, at most 48 px wide.
- **Grid and axes:** horizontal gridlines only, faint. No axis lines. Ticks in mono grey.
- **Time axis:** short labels (`14:05`) spaced at least 32 px apart. The tooltip gives the full time and the ledger.
- **Legends:** none on single series. Multi-series legends sit above the plot.
- **Missing data:** a gap in the line and a dash in tooltips.
- **Banned:** more than 5 pie slices, dual axes and 3D.

---

## 8. Navigation

The sidebar is Apple Settings style: each item has a white icon on its own coloured squircle. The active item gets a soft grey pill.

| Section | Item | Route | Colour |
|---|---|---|---|
| Overview | Overview | `/app` | blue |
| Projects | Projects | `/app/projects` | orange |
| Projects | Reports | `/app/reports` | indigo |
| Network | Dashboard | `/app/network` | green |
| Network | Agent Payments | `/app/agent-payments` | purple |
| Contracts | Contract Analysis | `/app/contracts` | teal |
| Verify | Verified Reports | `/verified` (public) | mint |
| Verify | Verify a file | `/verify` (public) | cyan |
| Build | Query Editor | `/app/query` | pink |
| Build | Dashboard Builder | `/app/builder` | yellow |
| Build | Library | `/app/library` | red |
| Learn | The Book | `/book` | orange |
| Learn | API | `/book/api` | indigo |
| Settings | Settings | `/app/settings` | grey |

**The Book and the API are separate pages.** The Book holds guides and chapters. The API page is a reference: endpoints by group, with method pills, parameters, a copyable `curl` command and a live "Try it" button.

**Header:** page title, Ctrl K search, LiveLedger, wallet (Varial) and account. There is no chain selector or chain name.

---

## 9. Landing page (`/`)

A four-chapter scroll story. Each headline ends in a phrase set in a gradient of two system colours:

1. **"Every ledger, *as it closes.*"** (blue to cyan). Live ledgers stream in as rows.
2. **"Turned into *charts you can read.*"** (purple to pink). The rows become a chart.
3. **"Laid beside *what your backend says.*"** (orange to red). A second series appears, and mismatches light up red.
4. **"Sealed with an *on-chain fingerprint.*"** (green to mint). A green seal appears.

After the story come three "Who it's for" cards, each with a coloured title. "What's included" lists features with coloured squircle icons. The page ends with the call to action **"Sign in with Google or GitHub"**.

Chapters 1 and 2 use live data; chapters 3 and 4 are labelled "Illustration".

---

## 10. Banned

- **Chain names in UI text.**
- **Colour without meaning:**
  - rainbow gradients across a whole card;
  - gradient backgrounds behind content;
  - a random colour on each card (a colour must match its figure).
- **Clutter and noise:**
  - emoji used as icons;
  - stacked heavy shadows;
  - dots on every chart point;
  - legends on single-series charts;
  - lorem ipsum.
- **Numbers without a unit or source.**

Gradients are allowed only:
- on a landing page headline phrase;
- in chart area fades;
- in the soft glow of stat tiles.

---

## 11. Accessibility

- Text contrast meets AA (4.5:1 body, 3:1 large text and UI parts), in both themes.
- Every interactive element is reachable by keyboard and has a visible focus ring.
- Touch targets are at least 44 px on touch screens.
- Charts have an accessible summary (title plus a one-line description, e.g. "Calls rose 12% vs Q3"), and their data is available as a table.
- axe-core shows zero serious or critical issues (Step 7 gate).
