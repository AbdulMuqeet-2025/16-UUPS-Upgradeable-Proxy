// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {CounterV1} from "../src/CounterV1.sol";

/// @notice Deploys CounterV1 behind an ERC1967Proxy and initializes it.
///         Run manually, e.g.:
///         forge script script/DeployCounter.s.sol --rpc-url $RPC_URL --broadcast
contract DeployCounter is Script {
    function run() external returns (address proxyAddress, address implementationAddress) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address owner = vm.envOr("OWNER_ADDRESS", vm.addr(deployerKey));
        uint256 initialValue = vm.envOr("INITIAL_VALUE", uint256(42));

        vm.startBroadcast(deployerKey);
        CounterV1 implementation = new CounterV1();
        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementation), abi.encodeCall(CounterV1.initialize, (owner, initialValue))
        );
        vm.stopBroadcast();

        proxyAddress = address(proxy);
        implementationAddress = address(implementation);
        console.log("CounterV1 implementation:", implementationAddress);
        console.log("ERC1967Proxy (use this address):", proxyAddress);
        console.log("Owner:", owner);
    }
}
