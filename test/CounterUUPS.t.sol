// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {CounterV1} from "../src/CounterV1.sol";
import {CounterV2} from "../src/CounterV2.sol";

contract CounterUUPSTest is Test {
    CounterV1 internal implementationV1;
    ERC1967Proxy internal proxy;
    CounterV1 internal counter; // proxy viewed through the V1 interface

    address internal owner = makeAddr("owner");
    address internal stranger = makeAddr("stranger");

    function setUp() public {
        implementationV1 = new CounterV1();
        bytes memory initData = abi.encodeCall(CounterV1.initialize, (owner, 42));
        proxy = new ERC1967Proxy(address(implementationV1), initData);
        counter = CounterV1(address(proxy));
    }

    function _upgradeToV2(uint256 step) internal returns (CounterV2) {
        CounterV2 implementationV2 = new CounterV2();
        vm.prank(owner);
        counter.upgradeToAndCall(
            address(implementationV2), abi.encodeCall(CounterV2.initializeV2, (step))
        );
        return CounterV2(address(proxy));
    }

    function test_InitializeSetsOwnerAndValue() public view {
        assertEq(counter.owner(), owner);
        assertEq(counter.value(), 42);
        assertEq(counter.version(), 1);
    }

    function test_InitializeOnlyOnceThroughProxy() public {
        vm.expectRevert(Initializable.InvalidInitialization.selector);
        counter.initialize(owner, 1);
    }

    function test_ImplementationCannotBeInitializedDirectly() public {
        // _disableInitializers() in the constructor locks the implementation.
        vm.expectRevert(Initializable.InvalidInitialization.selector);
        implementationV1.initialize(owner, 1);
    }

    function test_SetValueAndIncrementThroughProxy() public {
        counter.setValue(7);
        counter.increment();
        assertEq(counter.value(), 8);
    }

    function test_UpgradePreservesProxyAddressAndState() public {
        counter.setValue(123);
        address proxyBefore = address(proxy);

        CounterV2 counterV2 = _upgradeToV2(5);

        assertEq(address(counterV2), proxyBefore, "proxy address must not change");
        assertEq(counterV2.value(), 123, "stored value must survive the upgrade");
        assertEq(counterV2.owner(), owner, "owner must survive the upgrade");
        assertEq(counterV2.version(), 2);
    }

    function test_V2FunctionWorksAfterUpgrade() public {
        CounterV2 counterV2 = _upgradeToV2(5);
        counterV2.incrementByStep();
        assertEq(counterV2.value(), 47);
        counterV2.increment(); // V2 increment uses the step
        assertEq(counterV2.value(), 52);
    }

    function test_NonOwnerCannotUpgrade() public {
        CounterV2 implementationV2 = new CounterV2();
        vm.prank(stranger);
        vm.expectRevert(abi.encodeWithSelector(CounterV1.NotOwner.selector, stranger));
        counter.upgradeToAndCall(
            address(implementationV2), abi.encodeCall(CounterV2.initializeV2, (5))
        );
        assertEq(counter.version(), 1, "failed upgrade must not change implementation");
    }

    function test_ReinitializeV2OnlyOnce() public {
        CounterV2 counterV2 = _upgradeToV2(5);
        vm.prank(owner);
        vm.expectRevert(Initializable.InvalidInitialization.selector);
        counterV2.initializeV2(9);
        assertEq(counterV2.incrementStep(), 5);
    }
}
