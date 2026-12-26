// Verifies a BlocRA-signed report with @blocra/sdk, trusting only the public
// signing key (no request to BlocRA). Run from a built clone of blocra-sdk:
//   git clone https://github.com/Blocra-HQ/blocra-sdk && cd blocra-sdk
//   npm ci && npm run build
//   node ../blocra-full-orbit/examples/verify-sdk.mjs ../blocra-full-orbit/examples/report-3.json
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

const KEY = "GB5HEBP2MFNHUPV6RM3GZRLWMUAPMAJ7CL63WHFW65RKYKZMYKTZMCKT";
const sdk = pathToFileURL(resolve("packages/sdk/dist/esm/index.js")).href;
const { verifyReport } = await import(sdk);

const raw = readFileSync(process.argv[2], "utf8");
const real = await verifyReport(raw, { trustedKeys: KEY });
console.log("report as published:", real.ok ? "VALID" : "FAIL");

const env = JSON.parse(raw);
const tampered = { ...env, report_json: env.report_json.replace(/"active_accounts":(\d+)/, (_, n) => `"active_accounts":${+n + 1}`) };
const bad = await verifyReport(tampered, { trustedKeys: KEY });
console.log("one figure changed: ", bad.ok ? "VALID" : "FAIL");
