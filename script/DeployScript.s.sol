// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Script} from "forge-std/Script.sol";
import {OurToken} from "../src/OurToken.sol";

contract DeployScript is Script {
    uint256 private constant INITIAL_SUPPLY = 1000 ether;
    OurToken private token;

    function run() external returns (OurToken) {
        vm.startBroadcast();
        token = new OurToken(INITIAL_SUPPLY);
        vm.stopBroadcast();

        return token;
    }
}
