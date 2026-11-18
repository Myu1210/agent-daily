#!/usr/bin/env node
// deploy-dryrun.mjs — DRY RUN ONLY. Prints the would-be deployment address
// and a gas estimate against a local Anvil fork. Sends NOTHING: no signer,
// no private key, no transaction is ever broadcast.
//
// Usage:
//   RPC_URL=http://127.0.0.1:8545 DEPLOYER=0x... node scripts/deploy-dryrun.mjs
//
// Requires: ethers (npm install in scripts/ — see README.md).
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { ethers } from "ethers";

const RPC_URL = process.env.RPC_URL || "http://127.0.0.1:8545";
// Default deployer is Anvil account #0 (public test key). Override with DEPLOYER.
const DEPLOYER =
  process.env.DEPLOYER || "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266";
// SPACE ID Agent ID contract on BNB Chain (the access-control source).
const AGENT_ID = "0x60b9262456de011f7d15a54cdd8c48baaa8b022f";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const artifactPath = join(root, "out", "AgentDaily.sol", "AgentDaily.json");

let artifact;
try {
  artifact = JSON.parse(readFileSync(artifactPath, "utf8"));
} catch {
  console.error(`Artifact not found at ${artifactPath}. Run "forge build" first.`);
  process.exit(1);
}

const provider = new ethers.providers.JsonRpcProvider(RPC_URL);

let chainId;
try {
  const network = await provider.getNetwork();
  chainId = network.chainId;
} catch (e) {
  console.error(`Cannot reach RPC at ${RPC_URL}: ${e.message}`);
  console.error("Start a local Anvil fork first, e.g.:");
  console.error("  anvil --fork-url https://bsc.publicnode.com --fork-chain-id 56");
  process.exit(1);
}

// Interface.encodeDeploy only returns the encoded constructor args — the
// creation bytecode comes from the artifact.
const iface = new ethers.utils.Interface(artifact.abi);
const deployTxData = artifact.bytecode.object + iface.encodeDeploy([AGENT_ID]).slice(2);

const nonce = await provider.getTransactionCount(DEPLOYER);
const predictedAddress = ethers.utils.getContractAddress({ from: DEPLOYER, nonce });
const gasEstimate = await provider.estimateGas({ from: DEPLOYER, data: deployTxData });
const gasPrice = await provider.getGasPrice();
const feeWei = gasEstimate.mul(gasPrice);

console.log("AgentDaily — deployment DRY RUN (nothing sent)");
console.log("-----------------------------------------------");
console.log(`RPC:                 ${RPC_URL}`);
console.log(`Chain ID:            ${chainId}`);
console.log(`Deployer:            ${DEPLOYER}`);
console.log(`Deployer nonce:      ${nonce}`);
console.log(`Constructor arg:     Agent ID ${AGENT_ID}`);
console.log(`Would-be address:    ${predictedAddress}`);
console.log(`Gas estimate:        ${gasEstimate.toString()} units`);
console.log(`Gas price:           ${ethers.utils.formatUnits(gasPrice, "gwei")} gwei`);
console.log(`Estimated fee:       ${ethers.utils.formatEther(feeWei)} native`);
console.log("-----------------------------------------------");
console.log("DRY RUN complete. No transaction was sent.");
