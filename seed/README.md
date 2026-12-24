# Seed data

`analytics-seed.db.gz` is a slice of BlocRA's analytics store holding **real Stellar mainnet data**. Nothing in it is invented or generated.

| | |
|---|---|
| Network | Stellar mainnet (pubnet), read from Horizon and Stellar RPC |
| Ledgers | 66154556 to 66154655 (100 consecutive ledgers) |
| Ledger close times | 2026-12-23 22:16:37 to 22:24:52 UTC |
| Transactions | 30,834 (failed included) |
| Captured | 23 December 2026 by the BlocRA collector; exported 24 December 2026 |
| Tables | `blocks`, `transactions`, `operations`, `events`, `token_transfers`, `block_summaries`, `contract_interfaces` |

Daily rollups are not included: a partial day would understate the totals. With the seed alone, pages that need longer history show what the slice covers.

The compose file unpacks it to `analytics.db` on first start and turns the live collector off (`ANALYTICS_COLLECT=false`), so you see exactly this slice. Set `ANALYTICS_COLLECT=true` in `.env` to keep collecting from mainnet on top of it.
