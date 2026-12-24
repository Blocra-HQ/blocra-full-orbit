# BlocRA design system

**Positioning:** *Data you can verify.*

BlocRA should feel like macOS and visionOS: dark first, **frosted glass panels over a soft ambient backdrop**, Apple's system colours used sparingly, and quiet, springy motion. It is for anyone. **The interface never names a specific blockchain:** it says "network", "ledger", "on-chain" and "smart contract". Chain-specific names stay in code and in data fields only, never in UI text.

This file is the source of truth. The code follows it:
- `src/index.css` holds the tokens;
- `tailwind.config.ts` maps them;
- `src/components/brand/*` holds the signature components.

*Revised twice on 22 December at the owner's request. The first ink, indigo and teal direction became Apple colours, no chain name in the UI and separate Book and API pages. Then glassmorphism replaced the coloured glows and gradient text, which read as AI-made.*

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
4. **Glass, not boxes.** Every surface is frosted glass over the ambient backdrop (see §4). Colour lives in small icon squircles, charts and status, not in panel fills or text gradients.
5. **Motion explains change.** Use spring-like 150–300 ms transitions on transform and opacity, with a gentle lift on hover and a squeeze on press. Everything respects reduced motion.
6. **Dark mode first; light mode equal,** using Apple's light system colours (darker variants for text contrast).

---

## 2. Colour

These are Apple's system colours, defined as HSL variables in `src/index.css`. Contrast ratios below were measured with the WCAG 2.x formula.

**Appearance follows the device** (owner, 24 Dec). The default is *System*: light or dark comes from the device's `prefers-color-scheme`, is applied before the app loads (`public/theme-init.js`, so there is no flash), and changes live when the device switches. Choosing Light or Dark in Settings pins it; the quick toggles (Book, command palette) go back to *System* when they land on the device's own appearance. Never default the app to one theme.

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

- **One accent:** every single-series chart is blue. Colour is not decoration.
- **Comparisons:** the second series is orange (for example failed next to succeeded).
- **Categories:** a fixed order, blue, orange, indigo, teal, pink (then yellow, cyan, purple, green, red for up to ten), and "Other" in grey.
- **Red** is kept for errors and failure counts in tables, never for a whole chart.

---

## 3. Typography

**Families:**
- **The system font:** SF Pro on Apple devices (`-apple-system`), with Inter bundled as the fallback elsewhere (`@fontsource-variable/inter`, no font requests to other hosts).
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

## 4. Space, shape, depth and glass

- **Spacing:** a 4 px base. Gutters are 16 and 20 px; the page gutter beside the sidebar is 20 px.
- **Page width:** content fills the space beside the sidebar at every width, with no cap. Every app page renders inside `<Page>` (`src/components/layout/Page.tsx`), which owns the padding. Pages never centre themselves in a capped box (`mx-auto` + `max-w-4xl` or wider); only empty states and the landing, sign-in and 404 pages may centre. Long-form reading (the Book) caps the text at about 72 characters but sits it beside its navigation, with the spare width used for an "On this page" list. CI enforces this with `npm run check:layout` (owner feedback, 24 Dec: "too much space … screen is wasting").
- **Radius:**
  - 18 px for panels;
  - 12 px for inner panels;
  - full pill for buttons;
  - 6–7 px for icon squircles.

**Ambient backdrop** (`.ambient`, fixed behind every page):
- **Colour fields:** three wide, soft fields that drift in slow motion (64 s and 90 s cycles; transform only; still for reduced motion). In dark mode they are muted steel blue, warm sand and sage over graphite; in light mode they are pastel. There is no neon blue-and-purple glow, which read as "AI-made" (owner feedback, 23 Dec). There is no CSS blur either: long gradient fades look the same and cost far less.
- **Grain:** 6% grain on top, so the glass has something to frost and never looks flat.

**Glass** (`.glass`):
- **Fill:** dark mode uses white at 4.5%; light mode uses white at 62%.
- **Frosting:** a backdrop blur of 24 px with 170% saturation.
- **Edges:** a 1 px hairline at white 9% and a 1 px inner highlight along the top edge.
- **Shadow:** a soft drop shadow.

**Strong glass** (`.glass-strong`):
- **Where:** the header, sidebar, menus, dialogs and tooltips.
- **How:** 72–80% fill with a 40 px blur, so text over it stays crisp.

**Hover** (`.glass-hover`): the fill brightens slightly and the panel lifts 2 px.

**Fallback:** browsers without `backdrop-filter` get solid cards.

**Focus:** a 2 px blue ring with an offset.

---

## 5. Motion

| Where | What | Duration |
|---|---|---|
| Page entry | fade and rise 8 px, staggered children | 250 ms |
| Glass panels | lift 2 px on hover; the fill brightens | 300 ms |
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
| `StatTile` | One figure on glass | Small coloured icon squircle and grey label · large figure with its unit · change vs the previous period (green if good, red if bad) · sparkline in the figure's colour · icon-only `ProofChip` |
| `DataTable` | Lists | Sticky header, mono numbers aligned right, row hover; at 640 px or narrower it becomes stacked cards (label: value) |
| `EmptyState` | Nothing here yet | Icon · what will appear here · the next action (one primary button) |
| `LiveLedger` | In the header | `● 61,234,567`; the blue dot pulses on each new ledger; a tooltip gives the close time; it turns orange when the data is more than 30 s old |
| `ReportCover` | Page 1 of a Proof Report | Project · period · three headline `StatTile`s · verification badge (green "Verified on-chain" with tx link, or slate "Signed, not published") · owner-verified badge · coverage |

---

## 7. Charts

The reference is a Power BI report: plain panels, one accent, thin marks, numbers you can read.

- **Code:** `src/lib/chartTheme.ts` holds the axis, grid, line, area, bar and colour presets; `src/components/charts/Visual.tsx` holds the `Visual` panel, `Plot` (fixed height, quiet empty state) and `Donut`. New charts use these, nothing local.
- **Panel:** 13 px semibold title, one 12 px grey description line, no icon, compact padding. A legend for two series sits at the top right as short line keys.
- **Lines:** straight segments (`linear`), 1.75 px, no dots; a small dot on hover.
- **Areas:** the same line over a flat 10% fill. No gradients.
- **Columns:** 2 px top radius, at most 28 px wide, with gaps.
- **Grid and axes:** one faint horizontal grid; a hairline baseline on the x-axis; no y-axis line. 11 px grey sans-serif ticks with tabular digits, about four value ticks, compact numbers (1.2K, 3.4M).
- **Donuts:** a thin ring (inner radius 70%), the total in the middle, and a legend table beside or under it with name, value and percent. At most five slices; the rest is "Other".
- **Rankings:** a table with hairline rows and a thin blue data bar, not a bar chart and not a stack of cards.
- **KPI tiles:** a grey label above a large tabular figure; no coloured icon squares.
- **Time axis:** short labels spaced at least 40 px apart; buckets (10 s, minute, hour, day) chosen from the data's span. The tooltip gives the full time and the ledger.
- **Empty and missing data:** one grey line in the plot area ("Collecting data…"); a gap in the line and a dash in tooltips. A panel with nothing to show is removed, not left empty.
- **Duplicates:** one chart per measure on a page.
- **Banned:** gradients, smoothed curves, rainbow series, pies with outside labels, dual axes and 3D.
---

## 8. Navigation

The sidebar uses **single-colour line icons** (lucide, 1.75 stroke, 17 px), muted grey, turning to the accent colour on the active page. This replaced the emoji tiles on 23 Dec at the owner's request, because they looked childish. The active item gets a soft tinted pill. There are four groups with 32 px rows, so the whole list fits a 768 px-tall window without scrolling. Settings is a gear beside the account at the bottom.

| Group | Item | Route | Icon |
|---|---|---|---|
| Workspace | Overview | `/app` | Home |
| Workspace | Projects | `/app/projects` | FolderKanban |
| Workspace | Reports | `/app/reports` | FileBarChart |
| Explore | Network | `/app/network` (public) | Gauge |
| Explore | Contracts | `/app/contracts` (public) | Activity |
| Explore | Agent Payments | `/app/agent-payments` (public) | Bot |
| Build | Query Editor | `/app/query` (public) | Database |
| Build | Dashboard Builder | `/app/builder` | Layout |
| Build | Library | `/app/library` | Book |
| Verify and learn | Verified Reports | `/verified` (public) | BadgeCheck |
| Verify and learn | Verify a file | `/verify` (public) | ShieldCheck |
| Verify and learn | The Book | `/book` (public) | BookOpen |
| Verify and learn | API | `/book/api` (public) | Code2 |
| Footer | Settings | `/app/settings` | Settings (gear) |

**The Book and the API are separate pages.** The Book holds guides and chapters. The API page is a reference: endpoints by group, with method pills, parameters, a copyable `curl` command and a live "Try it" button.

**Header:** page title, Ctrl K search, LiveLedger, wallet (Varial) and account. There is no chain selector or chain name.

---

## 9. Landing page (`/`)

Redone on 23 Dec after owner feedback: the scroll story's drawn charts looked AI-made, and its heading sat below a large gap.

- **Hero:** centred. "Blockchain analytics **you can prove.**", with the second phrase in solid system blue (no gradient text). One line of explanation, then "Get started free" and "Explore without an account".
- **Live ledgers:** a small glass table of the latest real ledgers, marked Live. It is hidden when there are none.
- **How it works:** four cards with icon squircles: Read every ledger, Turn it into charts, Match your own data, Publish proof.
- **Then:** Who it's for (icon cards), What's included, one call to action, and the footer.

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
- in the ambient backdrop;
- in chart area fades.

Never use gradient text or coloured glows on cards.

---

## 11. Accessibility

- Text contrast meets AA (4.5:1 body, 3:1 large text and UI parts), in both themes.
- Every interactive element is reachable by keyboard and has a visible focus ring.
- Touch targets are at least 44 px on touch screens.
- Charts have an accessible summary (title plus a one-line description, e.g. "Calls rose 12% vs Q3"), and their data is available as a table.
- axe-core shows zero serious or critical issues (Step 7 gate).
