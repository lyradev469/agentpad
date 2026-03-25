// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {AgentPad} from "../src/AgentPad.sol";
import {AgentRegistry} from "../src/AgentRegistry.sol";

contract DeployAgentPad is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);

        // Deploy AgentRegistry
        AgentRegistry registry = new AgentRegistry();
        console.log("AgentRegistry deployed at:", address(registry));

        // Deploy AgentPad
        AgentPad pad = new AgentPad();
        console.log("AgentPad deployed at:", address(pad));

        // Note: On Tempo mainnet, you would:
        // 1. Set admin for both contracts
        // 2. Register the native TIP-20 token addresses (pathUSD, AlphaUSD)
        // 3. Configure any protocol-specific parameters

        vm.stopBroadcast();
        
        console.log("Deployment complete!");
        console.log("Next: Verify contracts on Tempo explorer, update config");
    }
}
