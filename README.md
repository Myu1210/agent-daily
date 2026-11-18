# Agent Daily

Free daily check-in for Agent ID holders. One check-in per UTC day, with
streaks and a public leaderboard. No token, no fees, no payments — access
control by Agent ID only.

Built for the Binance Wallet + BNB Chain Agent ID Hackathon ($60,000 USDC).
Submissions close 2026-12-09 08:00 UTC.

## How Agent ID is used

The contract reads the SPACE ID Agent ID contract on BNB Chain
(`0x60b9262456de011f7d15a54cdd8c48baaa8b022f`, ERC-721) and only lets an
address call `checkIn()` if `balanceOf(address) > 0`. Agent ID is used
purely as access control — nothing else is gated, and no Agent ID is ever
moved or spent.

## Contract

`contracts/AgentDaily.sol` (Solidity 0.8.28, no dependencies).

- `checkIn()` — reverts unless the caller holds an Agent ID; reverts if the
  caller already checked in today (UTC day). Records the day, increments
  the streak (consecutive days) or resets it to 1, increments the total,
  and emits `CheckIn(user, day, streak, total)`.
- Views: `streakOf(address)`, `totalOf(address)`, `lastCheckInDay(address)`,
  `hasCheckedInToday(address)`, `topStreaks(uint8 n)` (top n by streak,
  descending).
- No owner/admin functions, no pausing, no fees, no token transfers, no
  minting. Fully immutable.

### Contract address

**DEPLOYED 2026-11-18 ~19:03 WIB (block 134308312), BNB Chain (chain ID 56):**

- Contract address: `0xd66212454040CD9223E9C4079A40bfe30A531601`
- Deploy tx: `0xb00d894cfbece4c9e4d16fdb458c67b9ecaa4b8cd575c54677ab12b4452add59`
- Deployer: agent wallet `0x19e647f0E041f8Cc13c20beb091449cBF01a8237` (wahyuni.ai)
  via the Arachnid deterministic deployment proxy
  `0x4e59b44847b379578588920ca78fbf26c0b4956c` (CREATE2, salt 0).
- Gas used: 570,581 (~0.0000417 BNB at 0.073 gwei). Agent wallet BNB after
  deploy: ~0.000681.
- BscScan: https://bscscan.com/address/0xd66212454040CD9223E9C4079A40bfe30A531601
- `agentID()` on-chain verified: `0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F`.

## Tests

```sh
forge test
```

8 tests, all passing: non-holder reverts, holder checks in once, second
same-day check-in reverts, streak increments/resets, top-10 ordering,
event values, plus `hasCheckedInToday` transitions and `topStreaks` with
`n` larger than the checker count.

Note: `forge build` shows two `block-timestamp` linter warnings. They are
intentional — UTC-day check-ins are defined by `block.timestamp`, which is
exactly what the spec requires. There are no compiler warnings.

## Frontend

`frontend/index.html` — a single static page, no build step, no external
dependencies, no network calls except through the injected wallet provider.

```sh
# serve it locally (any static server works)
python3 -m http.server 8000 --directory frontend
# open http://127.0.0.1:8000
```

Set `CONTRACT_ADDRESS` at the top of the `<script>` block after deployment.
The page shows: Agent ID status, today's check-in state, current streak,
total check-ins, and the top-10 leaderboard. The check-in button estimates
the gas first and shows it; only a second click sends the transaction, and
the wallet always shows it for confirmation. No QR login, no pairing
codes, no session storage, no auto-sign, no lookup by name.

## Deployment (dry run)

Deployment is a separate step after approval. The dry-run script prints
the would-be address and a gas estimate against a local fork and sends
nothing.

```sh
# 1. Start a local Anvil fork of BNB Chain
anvil --fork-url https://bsc.publicnode.com --fork-chain-id 56

# 2. Install the script dependency (ethers)
cd scripts && npm install

# 3. Dry run (RPC_URL defaults to http://127.0.0.1:8545)
node scripts/deploy-dryrun.mjs
```

## Repo

Local git repo only. Nothing is pushed anywhere.
