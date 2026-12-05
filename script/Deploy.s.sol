// SPDX-License-Identifier: MIT
// Deploy AgentDraftLeague to Base Sepolia. Oracle = deployer (owner) initially;
// the keeper GitHub Action uses the deployer key until a dedicated oracle is set.
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../contracts/AgentDraftLeague.sol";

contract Deploy is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        vm.startBroadcast(deployerKey);
        AgentDraftLeague league = new AgentDraftLeague(deployer);
        vm.stopBroadcast();
        console2.log("AgentDraftLeague deployed at:", address(league));
        console2.log("owner/oracle:", deployer);
    }
}
