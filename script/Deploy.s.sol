// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script, console} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {NOA_AlphaNet} from "../src/NOA_AlphaNet.sol";

contract DeployScript is Script {
    function run() public {
        address deployer = msg.sender;

        vm.startBroadcast();

        // 1. Deploy implementation
        NOA_AlphaNet implementation = new NOA_AlphaNet();
        console.log("Implementation deployed at:", address(implementation));

        // 2. Deploy UUPS proxy pointing to implementation (deployer is owner + recipient)
        bytes memory initData = abi.encodeCall(NOA_AlphaNet.initialize, (deployer, deployer));
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        console.log("Proxy deployed at:", address(proxy));

        vm.stopBroadcast();
    }
}
