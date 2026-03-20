// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script, console} from "forge-std/Script.sol";
import {NOA_AlphaNet} from "../src/NOA_AlphaNet.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract UpgradeScript is Script {
    function run() public {
        address proxy = vm.envAddress("PROXY_ADDRESS");

        vm.startBroadcast();

        // 1. Deploy new implementation
        NOA_AlphaNet newImplementation = new NOA_AlphaNet();
        console.log("New implementation deployed at:", address(newImplementation));

        // 2. Upgrade proxy to new implementation
        UUPSUpgradeable(proxy).upgradeToAndCall(address(newImplementation), "");
        console.log("Proxy upgraded successfully");

        vm.stopBroadcast();
    }
}
