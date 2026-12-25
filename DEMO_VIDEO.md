# 2-minute demo video script

Record at 1440 px wide in light mode, with the browser zoom at 100%. Everything shown is live on https://blocra-app.vercel.app, except the demo merchant, which runs on Stellar **testnet** (say so when it appears). Times are targets; the voice-over is what to say.

| Time | Screen | Voice-over |
|---|---|---|
| 0:00–0:10 | Landing page, scroll once | "Projects on Stellar make claims about usage. BlocRA turns those claims into numbers anyone can check against the ledger." |
| 0:10–0:25 | Click **Explore the app** → Overview. Point at the four tiles. | "No account needed. This is the network right now, straight from the ledgers BlocRA collects: the latest ledger, transactions, success rate and fees." |
| 0:25–0:45 | **Reports** → Contract, 7 days, pick the top contract → **Generate report**. Scroll the scorecard. | "Pick a contract or asset and a time frame. BlocRA computes its usage and signs the report. Every figure says where it comes from." |
| 0:45–1:00 | Click **Download PDF**, then **Email PDF**, type an address, **Send PDF**. | "Download it as a PDF, or send it to an investor or grant reviewer by email." |
| 1:00–1:15 | Click **Signed data (.json)**. Open **Verify a file**, drop the file: **VALID: signed by BlocRA**. Then show a terminal: `blocra verify report.md`. | "Anyone can check it, in the browser or with the CLI. Change one number and it fails." |
| 1:15–1:40 | Open the Demo Merchant Proof Report link (testnet). Scroll to **Reconciliation**; click the **underpaid** bucket. | "For your own project, connect your contract, your database and your app events. This testnet demo store's Proof Report lines its orders up with real payments: three matched, one failed, one missing, one underpaid, and one payment the store never recorded." |
| 1:40–1:50 | **Agent Payments** page | "BlocRA also tracks payments made by AI agents on Stellar, with daily signed snapshots." |
| 1:50–2:00 | **The Book** cover, then back to the landing page | "Twenty chapters explain Stellar, the data and the method. BlocRA: Stellar data you can verify." |

## Before recording

- Sign in once (Google or GitHub) so **Email PDF** shows the address box.
- Have the downloaded `.json` and `.md` in one folder for the Verify step.
- Close other tabs and notifications. Don't show your email inbox or any keys.
