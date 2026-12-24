# Step 5: a real Proof Report (Demo Merchant, testnet)

Generated on 24 Dec 2026 by backend main 2ebf482 (per-order reconciliation) and
frontend main 5455fe2, run locally: the Demo Merchant scenario made real Stellar
**testnet** payments and reported its orders to BlocRA with a project key; BlocRA
built and signed the **2026-12** report, reconciling against merchant account
GBCMJJ2U3YICMOY2EHFTZZB2AY34CDCZTZX5JZN7Y6ZFJDPY7FJM7SZZ.

- Signed with a **local test key** (GCLKXHCJ…Z6LO), not the production signer.
  `demo-merchant-2026-12-signed.json` verifies with
  `blocra --api <that local backend> verify`; a tampered copy fails.
- `proof-report-{dark,light}-{390,1440}.jpg`: the whole report, top to bottom.
- `proof-report-reconciliation-drill-*.jpg`: a reconciliation bucket opened.
- `agent-payments-{dark,light}-1440.jpg`: honest empty state; the local scanner
  had read no ledgers yet, and the page shows the backend's notes saying so.
- `layout-check/`: earlier placeholder-data layout checks, not a real report.

Reconciliation (one scenario run, orders 1026–1031 plus one unrecorded payment):

| Bucket | Orders | Amount |
|---|---|---|
| Matched | 1026, 1027, 1028 | 40.5 USDC |
| Failed on-chain | 1030 | 12 USDC |
| Missing (never settled) | 1029 | 25 USDC |
| Underpaid / mismatch | 1031 (10 of 12) | 12 USDC owed |
| Unrecorded | memo lost-767097 | 12 USDC |

6 payments recorded, 3 settled in full (50%). 23 earlier payments to the
merchant settled before reporting began and are listed, not counted.
Coverage: BlocRA held ledgers for 1 of the 24 days so far (local run).
