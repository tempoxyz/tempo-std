// SPDX-License-Identifier: MIT OR Apache-2.0
pragma solidity >=0.8.13 <0.9.0;

/// @title Standard Networks Library for Tempo
///
/// @notice <https://docs.tempo.xyz/quickstart/connection-details>
/// @notice <https://github.com/tempoxyz/tempo/blob/main/crates/hardfork/src/constants.rs>
library StdNetworks {
    uint256 internal constant MAINNET_CHAIN_ID = 4217;
    uint256 internal constant MODERATO_CHAIN_ID = 42431;

    string internal constant MAINNET_RPC_URL = "https://rpc.tempo.xyz";
    string internal constant MODERATO_RPC_URL = "https://rpc.moderato.tempo.xyz";

    string internal constant MAINNET_EXPLORER_URL = "https://explore.tempo.xyz";
    string internal constant MODERATO_EXPLORER_URL = "https://explore.testnet.tempo.xyz";
}
