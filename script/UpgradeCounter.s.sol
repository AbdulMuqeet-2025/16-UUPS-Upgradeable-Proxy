// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {CounterV1} from "../src/CounterV1.sol";
import {CounterV2} from "../src/CounterV2.sol";

/// @notice Upgrades an existing Counter proxy to V2. The broadcaster key must
///         belong to the proxy owner or `_authorizeUpgrade` reverts.
///         Requires PROXY_ADDRESS in .env. Run manually.
contract UpgradeCounter is Script {
    function run() external returns (address implementationAddress) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address proxyAddress = vm.envAddress("PROXY_ADDRESS");
        uint256 step = vm.envOr("INCREMENT_STEP", uint256(5));

        vm.startBroadcast(deployerKey);
        CounterV2 implementationV2 = new CounterV2();
        CounterV1(proxyAddress).upgradeToAndCall(
            address(implementationV2), abi.encodeCall(CounterV2.initializeV2, (step))
        );
        vm.stopBroadcast();

        implementationAddress = address(implementationV2);
        console.log("Proxy (unchanged):", proxyAddress);
        console.log("CounterV2 implementation:", implementationAddress);
        console.log("Value after upgrade:", CounterV2(proxyAddress).value());
    }
}
