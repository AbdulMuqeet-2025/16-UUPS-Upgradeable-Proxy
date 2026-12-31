# Assignment 16 — UUPS Upgradeable Proxy

## Required demonstration
Deploy a Counter V1 implementation behind an ERC-1967 proxy, set a value through the proxy, upgrade to V2, and prove the proxy address and stored value remain unchanged while a new V2 function works.

## Dependency and implementation
Use OpenZeppelin Contracts Upgradeable and Contracts:
```bash
forge install OpenZeppelin/openzeppelin-contracts-upgradeable
forge install OpenZeppelin/openzeppelin-contracts
```
Implement `CounterV1` with `Initializable`, `UUPSUpgradeable`, an initializer, a counter value, and `_authorizeUpgrade` restricted to the owner. Implement `CounterV2` inheriting the exact same storage layout and adding a new function. Deploy with `ERC1967Proxy` initialized using encoded initializer calldata. Upgrade by calling `upgradeToAndCall` through the proxy.

## Acceptance checks
- Proxy address before and after upgrade is identical.
- Existing counter storage value is unchanged.
- V2-only function is callable through the proxy.
- Non-owner upgrade attempt reverts.

## Safety
Never change or reorder existing storage variables during an upgrade. Use a storage gap or namespaced storage for future state. Test upgrades with the exact compiler and dependency versions intended for deployment.

## Implementation (done)

- `src/CounterV1.sol` — `Initializable` + `UUPSUpgradeable`, `initialize(owner, initialValue)` (initializer-guarded), implementation locked with `_disableInitializers()`, `_authorizeUpgrade` owner-only. Storage: slot 0 `_owner`, slot 1 `value`, slots 2-49 `__gap`.
- `src/CounterV2.sol` — inherits V1 (identical layout), appends `incrementStep` after V1 storage, set once via `initializeV2(step)` with `reinitializer(2)`; adds `incrementByStep()` and makes `increment()` use the step.
- Dependency note: `openzeppelin-contracts-upgradeable` was not available locally, but the OpenZeppelin Contracts package in `lib/` already ships `Initializable` and `UUPSUpgradeable` (ERC-7201 namespaced/immutable storage). Only `OwnableUpgradeable` is missing, so the owner lives in the contract's own slot. `ERC1967Proxy` also comes from that package.
- `test/CounterUUPS.t.sol` — initialize once, direct implementation initialize reverts, proxy address + value + owner preserved across upgrade, V2 function works, non-owner upgrade reverts, `initializeV2` runs only once.
- Scripts: `script/DeployCounter.s.sol` (V1 + proxy) and `script/UpgradeCounter.s.sol` (needs `PROXY_ADDRESS`). Copy `.env.example` to `.env` first. Run `forge test` locally; deploy/upgrade are manual steps.

## Status (2026-12-31)

- Code complete; tests **8/8 pass** (re-run 2026-12-31).
- **Pending:** live testnet deployment of V1 + proxy and the upgrade to
  V2, with proxy/implementation addresses and transaction hashes
  recorded here. No deployed address is claimed yet.
