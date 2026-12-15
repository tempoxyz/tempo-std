// SPDX-License-Identifier: MIT OR Apache-2.0
pragma solidity >=0.8.13 <0.9.0;

import {ITIP20} from "./interfaces/ITIP20.sol";
import {StdNetworks} from "./StdNetworks.sol";

/// @title Standard Tokens Library for Tempo
///
/// @notice Tokens marked "mainnet" or "Moderato" only exist on that network. Bridged tokens use different
///         addresses on each network, so prefer the chain-aware getters such as `usdcE()`.
/// @notice <https://github.com/tempoxyz/tempo/blob/main/crates/contracts/src/precompiles/mod.rs>
/// @notice <https://tokenlist.tempo.xyz/list/4217>
/// @notice <https://tokenlist.tempo.xyz/list/42431>
library StdTokens {
    error UnsupportedChain(uint256 chainId);

    /// @dev Root quote token of the Stablecoin DEX, all networks.
    address internal constant PATH_USD_ADDRESS = 0x20C0000000000000000000000000000000000000;
    /// @dev Moderato and local test genesis.
    address internal constant ALPHA_USD_ADDRESS = 0x20C0000000000000000000000000000000000001;
    /// @dev Moderato and local test genesis.
    address internal constant BETA_USD_ADDRESS = 0x20C0000000000000000000000000000000000002;
    /// @dev Moderato and local test genesis.
    address internal constant THETA_USD_ADDRESS = 0x20C0000000000000000000000000000000000003;
    /// @dev OpenUSD (OUSD), same address on Tempo mainnet and testnet.
    /// <https://github.com/tempoxyz/tempo/blob/main/crates/hardfork/src/constants.rs>
    address internal constant OUSD_ADDRESS = 0x20c0000000000000000000006a37DA5C996874BE;
    /// @dev Bridged USDC, mainnet.
    address internal constant USDC_E_ADDRESS = 0x20C000000000000000000000b9537d11c60E8b50;
    /// @dev Bridged EURC, mainnet.
    address internal constant EURC_E_ADDRESS = 0x20c0000000000000000000001621e21F71CF12fb;
    /// @dev USDT0, mainnet.
    address internal constant USDT0_ADDRESS = 0x20C00000000000000000000014f22CA97301EB73;
    /// @dev Bridged USDC, Moderato.
    address internal constant MODERATO_USDC_E_ADDRESS = 0x20C0000000000000000000009e8d7eB59B783726;
    /// @dev Bridged EURC, Moderato.
    address internal constant MODERATO_EURC_E_ADDRESS = 0x20c000000000000000000000D72572838BbEe59C;

    /// @dev Fee token for accounts and transactions that set none.
    address internal constant DEFAULT_FEE_TOKEN_ADDRESS = PATH_USD_ADDRESS;

    ITIP20 internal constant PATH_USD = ITIP20(PATH_USD_ADDRESS);
    ITIP20 internal constant ALPHA_USD = ITIP20(ALPHA_USD_ADDRESS);
    ITIP20 internal constant BETA_USD = ITIP20(BETA_USD_ADDRESS);
    ITIP20 internal constant THETA_USD = ITIP20(THETA_USD_ADDRESS);
    ITIP20 internal constant OUSD = ITIP20(OUSD_ADDRESS);
    ITIP20 internal constant USDC_E = ITIP20(USDC_E_ADDRESS);
    ITIP20 internal constant EURC_E = ITIP20(EURC_E_ADDRESS);
    ITIP20 internal constant USDT0 = ITIP20(USDT0_ADDRESS);
    ITIP20 internal constant MODERATO_USDC_E = ITIP20(MODERATO_USDC_E_ADDRESS);
    ITIP20 internal constant MODERATO_EURC_E = ITIP20(MODERATO_EURC_E_ADDRESS);
    ITIP20 internal constant DEFAULT_FEE_TOKEN = ITIP20(DEFAULT_FEE_TOKEN_ADDRESS);

    /// @notice Bridged USDC on the current chain.
    function usdcE() internal view returns (ITIP20) {
        return _select(USDC_E, MODERATO_USDC_E);
    }

    /// @notice Bridged EURC on the current chain.
    function eurcE() internal view returns (ITIP20) {
        return _select(EURC_E, MODERATO_EURC_E);
    }

    function _select(ITIP20 mainnet, ITIP20 moderato) private view returns (ITIP20) {
        if (block.chainid == StdNetworks.MAINNET_CHAIN_ID) return mainnet;
        if (block.chainid == StdNetworks.MODERATO_CHAIN_ID) return moderato;
        revert UnsupportedChain(block.chainid);
    }
}
