// Verifies a BlocRA-signed report with @blocra/sdk, trusting only the public
// signing key (no request to BlocRA). From this folder (Node 20+):
//   npm install @blocra/sdk
//   node verify-sdk.mjs report-3.json
import { readFileSync } from "node:fs";
import { verifyReport } from "@blocra/sdk";

const KEY = "GB5HEBP2MFNHUPV6RM3GZRLWMUAPMAJ7CL63WHFW65RKYKZMYKTZMCKT";

const raw = readFileSync(process.argv[2], "utf8");
const real = await verifyReport(raw, { trustedKeys: KEY });
console.log("report as published:", real.ok ? "VALID" : "FAIL");

const env = JSON.parse(raw);
const tampered = { ...env, report_json: env.report_json.replace(/"active_accounts":(\d+)/, (_, n) => `"active_accounts":${+n + 1}`) };
const bad = await verifyReport(tampered, { trustedKeys: KEY });
console.log("one figure changed: ", bad.ok ? "VALID" : "FAIL");
