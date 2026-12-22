# Screen review (before)

Captured 22 December 2026 from the local build of `blocra-frontend` `22d573e` and `blocra-backend` `870d854`.
- **Dark mode:** 14 routes at 390, 768 and 1440 px.
- **Light mode:** 14 routes at 1440 px.
- **Screenshots:** in `audit/before/` (`<theme>-<width>-<route>.jpg`), with contact sheets `sheet-1440.jpg`, `sheet-390.jpg` and `light/sheet-1440-light.jpg`.
- **Raw results:** `scan-report.json` holds per-route console errors, horizontal overflow, broken images and small tap targets.

## Across every screen

- **No brand colour.** The primary colour is pure white in dark mode and pure black in light mode. The logo's indigo, blue and teal appear nowhere in the interface. `ThemeController` themes 9 other chains but not Stellar.
- **Colour carries no meaning:**
  - Stat cards each have a different coloured stripe (blue, green, purple, orange, pink).
  - Chart fills are blue, purple, green and orange with no rule.
  - Every page tip uses a sky, indigo and teal gradient.
- **The page tip sits on top of every page** and takes 70–140 px, plus about 180 px on phones. It repeats the page subtitle.
- **One console error on every page:** `index.html` links `/manifest.json`, which doesn't exist, so the browser parses the HTML fallback as a manifest.
- **No public landing page.** `/` is the network dashboard, and a first-time visitor can't tell in 3 seconds what BlocRA is or who it's for.
- **No route requires sign-in.**
  - `/profile` and `/settings` show "not signed in" placeholders instead of redirecting.
  - `/admin` is a shared-password page.
- **Type and numbers.** One family, Outfit, is used everywhere. Numbers, hashes and ledger IDs use a mix of Outfit and monospace, and figures are not tabular in stat cards.

## Per screen

| Route | Purpose and main action clear in 3 s? | Notes |
|---|---|---|
| `/` Dashboard | Purpose yes; no main action | 5 multicoloured stat stripes. Line charts dot every point. Time labels `07:52:40 PM`. Purple area chart. The tip repeats the subtitle. On mobile, 5 stat cards and 13 charts make a 6000 px scroll |
| `/auth` | Yes | The left panel uses two blurred colour blobs (banned list), and the panel stays dark in light mode. Offers email/password and Freighter; Google only when configured; no GitHub |
| `/docs` | Partly | 14 short sections. The contents list is good but the text is dense. Not a book: no reading progress, search or previous/next |
| `/profile` (signed out) | No | An empty "You're not signed in" card in the middle of the page; should redirect to sign-in |
| `/query` | Yes | Good workspace. 18 tap targets under 32 px on phones (schema column names, tab triggers). The schema rail is very long on mobile |
| `/library` | Yes | Clear empty state; consistent |
| `/admin` | n/a | Different visual language (a white card on a flat background, no app shell). A shared password instead of a server-side role |
| `/contract-events-eda` | Yes | Scrolls 4 px sideways at 390 px. Results tiles mix 8 tinted colours. The empty state is good (most active contracts) |
| `/settings` (signed out) | No | The account section shows a sign-in placeholder; preferences work signed out |
| `/verify-report` | Yes | Strong page. The registry lookup fails when the network setting doesn't match where the registry is deployed |
| `/reports` | Yes | Dense: tip, step guide, form and leaderboard all above the fold. Mobile is long but usable |
| `/builder` | Yes | Good empty state with a template. Consistent |
| `/data-explorer` | Unclear | Not in the navigation. Different page header. Raw column names (`block_number`). Scrolls 44 px sideways at 390 px |
| `/this-does-not-exist` | Yes | Fine 404 |

## Looks generic or AI-made

- Blurred gradient blobs on the sign-in page.
- Rainbow stat stripes.
- Gradient tip banners.
- A purple area chart.
- Lucide icons in tinted squares on every card.
- The "Welcome back" form is a standard template.
