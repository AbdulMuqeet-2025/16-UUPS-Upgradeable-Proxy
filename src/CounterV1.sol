// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts/proxy/utils/UUPSUpgradeable.sol";

/// @title CounterV1
/// @notice UUPS-upgradeable counter (V1). Deployed behind an ERC1967Proxy.
/// @dev Note on dependencies: the OpenZeppelin Contracts (non-upgradeable)
///      package already ships `Initializable` and `UUPSUpgradeable` (both use
///      ERC-7201 namespaced / immutable storage, so they add no sequential
///      storage slots). `OwnableUpgradeable` is NOT in that package, so the
///      owner is kept in this contract's own storage slot instead.
///
///      Storage layout (must never change order in future versions):
///        slot 0: _owner
///        slot 1: value
///        slots 2..49: __gap (reserved for future V1-line variables)
contract CounterV1 is Initializable, UUPSUpgradeable {
    error NotOwner(address caller);
    error ZeroAddress();

    event CounterInitialized(address indexed owner, uint256 initialValue);
    event ValueChanged(uint256 newValue);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    address private _owner;
    uint256 public value;

    uint256[48] private __gap;

    /// @dev Locks the implementation contract itself: nobody can initialize
    ///      (and therefore take over) the bare implementation.
    constructor() {
        _disableInitializers();
    }

    modifier onlyOwner() {
        if (msg.sender != _owner) revert NotOwner(msg.sender);
        _;
    }

    /// @notice One-time initializer, called through the proxy at deploy time.
    function initialize(address owner_, uint256 initialValue) external initializer {
        if (owner_ == address(0)) revert ZeroAddress();
        _owner = owner_;
        value = initialValue;
        emit CounterInitialized(owner_, initialValue);
    }

    function owner() public view returns (address) {
        return _owner;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(_owner, newOwner);
        _owner = newOwner;
    }

    function setValue(uint256 newValue) external {
        value = newValue;
        emit ValueChanged(newValue);
    }

    function increment() external virtual {
        value += 1;
        emit ValueChanged(value);
    }

    function version() external pure virtual returns (uint256) {
        return 1;
    }

    /// @dev Only the owner may authorize an upgrade. Called by
    ///      `upgradeToAndCall` through the proxy (UUPS pattern).
    function _authorizeUpgrade(address) internal override onlyOwner {}
}
