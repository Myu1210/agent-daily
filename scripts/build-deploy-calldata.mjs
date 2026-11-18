// Build the factory deployment calldata for AgentDaily (one-off deploy helper).
// Uses the Arachnid deterministic deployment proxy on BSC:
//   0x4e59b44847b379578588920ca78fbf26c0b4956c
// Its calldata format (per the upstream README) is: 32-byte salt ++ initCode
// (no function selector — the proxy's fallback does the CREATE2).
// Sends NOTHING.
import { readFileSync } from "node:fs";
import { ethers } from "ethers";

const AGENT_ID = "0x60b9262456de011f7d15a54cdd8c48baaa8b022f";
const FACTORY = "0x4e59b44847b379578588920ca78fbf26c0b4956c";
const SALT = "0x0000000000000000000000000000000000000000000000000000000000000000";

const artifact = JSON.parse(
  readFileSync(
    "/home/hatch/workspace/agent-id-hackathon/agent-daily/out/AgentDaily.sol/AgentDaily.json",
    "utf8"
  )
);
const iface = new ethers.utils.Interface(artifact.abi);
const initCode = artifact.bytecode.object + iface.encodeDeploy([AGENT_ID]).slice(2);

// CREATE2 address: keccak256(0xff ++ factory ++ salt ++ keccak256(initCode))[12:]
const create2Addr = ethers.utils.getCreate2Address(
  FACTORY,
  SALT,
  ethers.utils.keccak256(initCode)
);

const calldata = "0x" + SALT.slice(2) + initCode.slice(2);

console.log("initCode bytes:", (initCode.length - 2) / 2);
console.log("CREATE2 address:", create2Addr);
console.log("calldata bytes:", (calldata.length - 2) / 2);
console.log("calldata:", calldata);
