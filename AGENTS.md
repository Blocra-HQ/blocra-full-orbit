# Notes for AI agents and contributors

How to work on BlocRA without breaking it. Humans: this applies to you too.

## Layout

- This folder is the submission: README, compose file, seed data, plans (`WORKPLAN.md`, `PROGRESS.md`), design rules (`DESIGN.md`), audits (`AUDIT.md`, `audit/`) and the threat model.
- Code lives in the sibling repositories: `blocra-frontend`, `blocra-backend`, `blocra-contracts`, `blocra-cli`, `blocra-research`.

## Rules

1. **Real data only.** Never invent a figure, a ledger, a transaction or a user. Testnet and demo data must be labelled as such in the UI.
2. **Testnet only for anything that signs or sends.** No mainnet transactions. Signing keys come from `stellar keys` identities or environment variables and are never printed or logged.
3. **Secrets.** Never commit, print or log one. Only `.env.example` files with empty values go into git. gitleaks runs in CI.
4. **Small commits** with clear messages. No force-push, no history rewrite, no backdating.
5. **Design.** Follow `DESIGN.md`: Apple system colours, the chart rules (`src/lib/chartTheme.ts`, `src/components/charts/Visual.tsx`), and no chain name in UI text.
6. **Ownership checks.** Another user's resource answers **404, never 403**, so ids can't be probed. Every new route that takes an id gets a case in `blocra-backend/scripts/e2e_security.py`.
7. **SQL from users or the AI** runs only through the read-only, time-limited path. The AI has no tools that write, sign or send.

## The one-command demo

`./run.sh` starts the backend, the frontend and the DEMO Merchant's Postgres (`seed/demo-merchant/`), then prints `Demo Merchant Proof Report: http://localhost:8080/r/<token>`. The backend seeds the demo itself when `BLOCRA_DEMO_SEED=1` (`blocra-backend/src/services/demo_seed.rs`, events in `src/demo/demo_merchant.json`). It refuses to run on Render, and it never invents data: the events and orders come from the merchant's real 24 Dec 2026 testnet run, and the report reads payments live from testnet Horizon. If you rerun the scenario, regenerate both files from the new run; don't edit the hashes by hand.

## Checks before you push

Backend:
```sh
cargo clippy --all-targets -- -D warnings && cargo test
python3 scripts/mock_oauth.py 9099 &   # then start the server as in .github/workflows/ci.yml
python3 scripts/e2e_auth.py && python3 scripts/e2e_security.py
```

Frontend:
```sh
npx tsc --noEmit -p tsconfig.app.json && npx eslint . && npx vite build
node e2e/auth.cjs && node e2e/crawl.cjs && node e2e/a11y.cjs && node e2e/ui-audit.cjs   # see e2e/README.md
```

If you share a cargo target directory between worktrees, run `touch src/main.rs` before building. Otherwise cargo can report "up to date" and hand you another worktree's binary.
