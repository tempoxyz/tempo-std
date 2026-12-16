<br>
<br>

<p align="center">
  <a href="https://tempo.com">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/tempoxyz/tempo/refs/heads/main/.github/assets/tempo-wordmark-white.svg">
      <img alt="Tempo wordmark" src="https://raw.githubusercontent.com/tempoxyz/tempo/refs/heads/main/.github/assets/tempo-wordmark-black.svg" width="360">
    </picture>
  </a>
</p>

<br>
<br>

# Tempo Standard Library

Tempo Standard Library is a collection of helpful Tempo specific contracts and libraries for use with [Foundry](https://github.com/foundry-rs/foundry).

## Installation

```bash
forge install tempoxyz/tempo-std
```

## Testing with Tempo

Inherit `TempoTest` alongside forge-std's `Test` and set `network = "tempo"` in `foundry.toml`:

```solidity
import {Test} from "forge-std/Test.sol";
import {TempoTest} from "tempo-std/TempoTest.sol";
import {TempoTransaction, TempoTransactionLib} from "tempo-std/tx/TempoTransactionLib.sol";

contract PayTest is Test, TempoTest {
    using TempoTransactionLib for TempoTransaction;

    function test_sponsoredPayment() public {
        address alice = vm.addr(1);
        deal(address(pathUSD), alice, 10e6); // forge-std deal works on any TIP-20, also on forks
        TempoTransaction memory payment = TempoTransactionLib.create().withGasLimit(1_000_000)
            .withCall(address(pathUSD), 0, abi.encodeCall(pathUSD.transferWithMemo, (address(0xB0B), 1e6, "invoice-42")));
        executeTempoTx(signTempoTx(payment, 1, 2)); // signed by alice, fees sponsored by key 2
    }
}
```

<pre>
src
└── <a href="./src/TempoTest.sol">TempoTest.sol</a>: set fee tokens, authorize access keys, sign root, access-key and sponsored Tempo transactions
</pre>

forge-std `deal`, `stdstore` and `vm.record` work on TIP-20s like on ERC-20s, from the first Foundry nightly after 2026-12-16 ([foundry#19316](https://github.com/foundry-rs/foundry/pull/19316)). Update with `foundryup -i nightly`.

See [`test/TempoTest.t.sol`](./test/TempoTest.t.sol) for sponsored transfers with memos and access keys with spending limits. Local execution does not charge fees or check fee payer signatures, so verify sponsorship economics on Moderato.

## Networks and Tokens

<pre>
src
├── <a href="./src/StdNetworks.sol">StdNetworks.sol</a>: chain IDs, RPC and explorer URLs for mainnet and Moderato
└── <a href="./src/StdTokens.sol">StdTokens.sol</a>: pathUSD, OUSD, USDC.e, EURC.e, USDT0 and the Moderato test tokens, plus chain-aware <code>usdcE()</code> and <code>eurcE()</code>
</pre>

Bridged tokens have different addresses on mainnet and Moderato. Accounts and transactions without a fee token pay in `DEFAULT_FEE_TOKEN` (pathUSD).

## Selectors

[`SELECTORS.md`](./SELECTORS.md) lists every function, error and event selector of the precompile interfaces. CI regenerates it with `script/selectors.sh`, and Tempo's CI checks these interfaces against the node's ABIs.

## Standard Precompiles

<pre>
src
├── interfaces
│   ├── <a href="./src/interfaces/IAccountKeychain.sol">IAccountKeychain.sol</a>: Account Keychain (T3: call scopes, periodic limits) | <a href="https://tempo.com/developers/docs/protocol/transactions/spec-tempo-transaction#keychain-precompile">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/account_keychain/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IAddressRegistry.sol">IAddressRegistry.sol</a>: TIP-1022 Virtual Address Registry (T3+) | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/address_registry/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ICurrentCommittee.sol">ICurrentCommittee.sol</a>: TIP-1070 Current Committee (T8+) | <a href="https://github.com/tempoxyz/tempo/blob/main/tips/tip-1070.md">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/current_committee/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IFeeAMM.sol">IFeeAMM.sol</a>: Fee AMM | <a href="https://tempo.com/developers/docs/protocol/fees/fee-amm">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip_fee_manager/amm.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IFeeManager.sol">IFeeManager.sol</a>: Fee AMM Management | <a href="https://tempo.com/developers/docs/protocol/fees/spec-fee-amm#2-feemanager-contract">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip_fee_manager/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/INonce.sol">INonce.sol</a>: 2D Nonce Management for Tempo Transactions | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/nonce/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IReceivePolicyGuard.sol">IReceivePolicyGuard.sol</a>: TIP-1028 Receive Policy Guard | <a href="https://github.com/tempoxyz/tempo/blob/main/tips/tip-1028.md">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/receive_policy_guard/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ISignatureVerifier.sol">ISignatureVerifier.sol</a>: TIP-1020 Signature Verification Precompile (T3+) | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/signature_verifier/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IStablecoinDEX.sol">IStablecoinDEX.sol</a>: Stablecoin DEX | <a href="https://tempo.com/developers/docs/protocol/exchange/spec#stablecoin-dex">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/stablecoin_dex/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IStorageCredits.sol">IStorageCredits.sol</a>: Storage credits precompile (T7+) | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/storage_credits/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ITempoStreamChannel.sol">ITempoStreamChannel.sol</a>: Streaming payment channel escrow (concept) | <a href="https://github.com/tempoxyz/tempo/blob/main/tips/ref-impls/src/TempoStreamChannel.sol">Implementation</a>
│   ├── <a href="./src/interfaces/ITIP20Factory.sol">ITIP20Factory.sol</a>: TIP-20: Factory Contract | <a href="https://tempo.com/developers/docs/protocol/tip20/spec#tip20factory">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip20_factory/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ITIP20RolesAuth.sol">ITIP20RolesAuth.sol</a>: TIP-20: Roles & Permissions | <a href="https://tempo.com/developers/docs/protocol/tip20/spec#role-based-access-control">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip20/roles.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ITIP20.sol">ITIP20.sol</a>: TIP-20: Core Token Standard | <a href="https://tempo.com/developers/docs/protocol/tip20/overview">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip20/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/ITIP403Registry.sol">ITIP403Registry.sol</a>: TIP-403: Policy Registry System | <a href="https://tempo.com/developers/docs/protocol/tip403/overview">Docs</a> | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/tip403_registry/mod.rs">Implementation</a>
│   ├── <a href="./src/interfaces/IValidatorConfig.sol">IValidatorConfig.sol</a>: Manage consensus validators | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/validator_config/mod.rs">Implementation</a>
│   └── <a href="./src/interfaces/IValidatorConfigV2.sol">IValidatorConfigV2.sol</a>: Validator Config V2 (append-only) | <a href="https://github.com/tempoxyz/tempo/blob/main/crates/precompiles/src/validator_config_v2/mod.rs">Implementation</a>
└── <a href="./src/StdPrecompiles.sol">StdPrecompiles.sol</a>: Collection of precompiles and their interfaces on Tempo
</pre>

## Standard Contracts

<pre>
src
├── interfaces
│   ├── <a href="./src/interfaces/ICreateX.sol">ICreateX.sol</a>: <a href="https://github.com/pcaversaccio/createx">@pcaversaccio/createx</a>
│   ├── <a href="./src/interfaces/IMulticall3.sol">IMulticall3.sol</a>: <a href="https://github.com/mds1/multicall3">@mds1/multicall3</a>
│   └── <a href="./src/interfaces/IPermit2.sol">IPermit2.sol</a>: <a href="https://github.com/Uniswap/permit2">@uniswap/permit2</a>
└── <a href="./src/StdContracts.sol">StdContracts.sol</a>: Collection of predeployed contracts and their interfaces on Tempo
</pre>

## Standard Vm

<pre>
src
└── <a href="./src/StdVm.sol">StdVm.sol</a>: Minimal Vm interfaces for RLP encoding, transaction execution, and signing cheatcodes
</pre>

## Signature Helpers

Solidity helpers for building, encoding, and signing the byte-packed signature blobs
consumed by the [TIP-1020 SignatureVerifier precompile](./src/interfaces/ISignatureVerifier.sol).
Useful for testing AA flows with Foundry without re-implementing low-S normalization,
WebAuthn assertion construction, base64url, or P-256 address derivation.

<pre>
src
└── sig
    └── <a href="./src/sig/SignatureLib.sol">SignatureLib.sol</a>: Encoders, low-S normalization, WebAuthn data builder, and Vm-based signers for secp256k1 / P-256 / WebAuthn signatures
</pre>

## Transaction Builders

Solidity libraries for building and RLP-encoding Ethereum and Tempo transactions, useful for testing with Foundry.

<pre>
src
└── tx
    ├── <a href="./src/tx/AccessListTypes.sol">AccessListTypes.sol</a>: EIP-2930 access list types
    ├── <a href="./src/tx/Eip1559TransactionLib.sol">Eip1559TransactionLib.sol</a>: EIP-1559 (type 2) transaction builder
    ├── <a href="./src/tx/Eip7702TransactionLib.sol">Eip7702TransactionLib.sol</a>: EIP-7702 (type 4) transaction builder with authorization support
    ├── <a href="./src/tx/KeyAuthorizationLib.sol">KeyAuthorizationLib.sol</a>: access-key authorization builder, canonical RLP encoder, and Foundry signer
    ├── <a href="./src/tx/KeyAuthorizationRlp.sol">KeyAuthorizationRlp.sol</a>: canonical signed-key-authorization wire validation (not signature recovery or chain-state validation)
    ├── <a href="./src/tx/LegacyTransactionLib.sol">LegacyTransactionLib.sol</a>: Legacy (type 0) transaction builder
    ├── <a href="./src/tx/TempoTransactionLib.sol">TempoTransactionLib.sol</a>: Tempo (type 0x76) transaction builder with batch calls, 2D nonces, and fee payer support
    └── <a href="./src/tx/TxRlp.sol">TxRlp.sol</a>: RLP encoding helpers for transaction builders
</pre>

## Support

The current minimum supported Solidity version is `0.8.20`.

## Contributing

Our contributor guidelines can be found in [`CONTRIBUTING.md`](https://github.com/tempoxyz/tempo-std?tab=contributing-ov-file).

## Security

See [`SECURITY.md`](https://github.com/tempoxyz/tempo-std?tab=security-ov-file).

## License

Licensed under either of [Apache License](./LICENSE-APACHE), Version
2.0 or [MIT License](./LICENSE-MIT) at your option.

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in these packages by you, as defined in the Apache-2.0 license,
shall be dual licensed as above, without any additional terms or conditions.
