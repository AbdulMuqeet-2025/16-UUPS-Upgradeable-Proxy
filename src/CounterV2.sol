// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterV1} from "./CounterV1.sol";

/// @title CounterV2
/// @notice V2 inherits CounterV1, so the V1 storage layout (owner, value,
///         gap) is preserved exactly. The only new state, `incrementStep`,
///         is appended AFTER all V1 storage, and is set once through a
///         `reinitializer(2)` during the upgrade call.
contract CounterV2 is CounterV1 {
    error StepNotSet();

    event IncrementStepSet(uint256 step);

    /// @dev Appended after V1 storage (slot 50). Never move/reorder.
    uint256 public incrementStep;

    /// @notice One-time V2 setup. Runs via `upgradeToAndCall` calldata.
    /// @dev `reinitializer(2)` guarantees this can run exactly once, and only
    ///      after V1's `initialize` (version 1) has already run.
    function initializeV2(uint256 step) external reinitializer(2) onlyOwner {
        incrementStep = step;
        emit IncrementStepSet(step);
    }

    /// @notice New V2-only function: increase the counter by the configured step.
    function incrementByStep() external {
        if (incrementStep == 0) revert StepNotSet();
        value += incrementStep;
        emit ValueChanged(value);
    }

    /// @dev V2 behaviour change: plain increment() now uses the step when set.
    function increment() external override {
        value += incrementStep == 0 ? 1 : incrementStep;
        emit ValueChanged(value);
    }

    function version() external pure override returns (uint256) {
        return 2;
    }
}
