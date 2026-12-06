# Agent Daily — BscScan / Sourcify verification record

Contract: `0xd66212454040CD9223E9C4079A40bfe30A531601` (BNB Chain, chain ID 56)
Deployed: 2026-11-18 ~19:03 WIB, block 134308312, tx `0xb00d894cfbece4c9e4d16fdb458c67b9ecaa4b8cd575c54677ab12b4452add59`
Source: `contracts/AgentDaily.sol` — Solidity 0.8.28, optimizer ON, 200 runs, no dependencies
Constructor arg: Agent ID `0x60b9262456de011f7d15a54cdd8c48baaa8b022f`
  (ABI-encoded: `00000000000000000000000060b9262456de011f7d15a54cdd8c48baaa8b022f`)

## Bytecode proof (checked 2026-11-21 ~02:49 WIB via bsc.publicnode.com)
- Deploy-tx init code == compiled creation bytecode + constructor args (exact).
- On-chain runtime code (2380 bytes) == compiled deployedBytecode except exactly
  two 20-byte ranges (offsets 284-303 and 1274-1293): the immutable `agentID`
  slots, zero in the artifact, `60b926...022f` on-chain.
- Metadata (IPFS) hash tail byte-identical — same source + same compiler settings.

## Sourcify verification — ✅ SUCCEEDED 2026-11-21 02:49 WIB
- Status: `exact_match` (creationMatch: exact_match, runtimeMatch: exact_match)
- Verified at: 2026-11-20T19:49:25Z, matchId 59610311
- Job: d9e6c161-9a37-4e15-a3d7-1d6ba9320991
  (https://sourcify.dev/server/verify-ui/jobs/d9e6c161-9a37-4e15-a3d7-1d6ba9320991)
- Sourcify page: https://sourcify.dev/#/lookup/0xd66212454040CD9223E9C4079A40bfe30A531601
- Repo: https://repo.sourcify.dev/contracts/full_match/56/0xd66212454040CD9223E9C4079A40bfe30A531601/
- BscScan link: https://bscscan.com/address/0xd66212454040CD9223E9C4079A40bfe30A531601
  (BscScan surfaces Sourcify-verified source; the page itself could not be
  loaded from this VM — Cloudflare 403.)

## BscScan NATIVE verification — NOT done (blocked, no API key)
- BscScan is Cloudflare-walled from this VM (403 on browser.open and curl).
- Etherscan v2 API requires an API key: `Missing/Invalid API Key`.
- No BscScan/Etherscan API key exists in env, ~/workspace/api-keys/, or the project.
- Sourcify's job also forwarded an external Etherscan verification
  (guid `8fapax96svsfscsweimnfzxxx1682cpjjdec32f4ehj3tcnw4d`) but its status
  cannot be checked without an API key either.

## Next step (for native BscScan verification)
1. Get a free BscScan API key: https://bscscan.com/myapikey
2. From `agent-daily/` run:
   ```
   forge verify-contract 0xd66212454040CD9223E9C4079A40bfe30A531601 \
     contracts/AgentDaily.sol:AgentDaily \
     --chain-id 56 --compiler-version 0.8.28 --optimizer-runs 200 \
     --constructor-args 00000000000000000000000060b9262456de011f7d15a54cdd8c48baaa8b022f \
     --etherscan-api-key <KEY>
   ```
   (Bytecode already proven to match, so this should pass on first try.)
3. Alternatively verify from a non-Cloudflare-blocked network via the
   BscScan web form with the same source + compiler settings + constructor arg.
