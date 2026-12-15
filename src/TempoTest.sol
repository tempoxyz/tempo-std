// SPDX-License-Identifier: MIT OR Apache-2.0
pragma solidity >=0.8.13 <0.9.0;

import {Tempo} from "./Tempo.sol";
import {IAccountKeychain} from "./interfaces/IAccountKeychain.sol";
import {ITIP20} from "./interfaces/ITIP20.sol";
import {SignatureLib} from "./sig/SignatureLib.sol";
import {VM_ADDRESS, VmTempoTest} from "./StdVm.sol";
import {TempoTransaction, TempoTransactionLib} from "./tx/TempoTransactionLib.sol";

/// @title Foundry test helpers for Tempo
/// @notice Funds accounts with any TIP-20, sets fee tokens, authorizes access keys and signs Tempo transactions
///         for `vm.executeTransaction` or broadcasting. Requires `network = "tempo"` in `foundry.toml`.
abstract contract TempoTest is Tempo {
    using TempoTransactionLib for TempoTransaction;

    VmTempoTest private constant TEMPO_VM = VmTempoTest(VM_ADDRESS);

    /// @dev Keychain V2 signature type: `0x04 || account || sign(keccak256(0x04 || txHash || account))`.
    uint8 private constant KEYCHAIN_V2 = 0x04;

    /// @notice Mints `amount` of `token` to `to`, also on forks where the test controls no issuer.
    /// @dev Grants this contract `ISSUER_ROLE` through the TIP-20 `roles` mapping (slot 0), mints through the
    ///      precompile so supply caps, policies and rewards apply, then restores the slot.
    function mintTIP20(ITIP20 token, address to, uint256 amount) internal {
        bytes32 slot = keccak256(abi.encode(token.ISSUER_ROLE(), keccak256(abi.encode(address(this), uint256(0)))));
        bytes32 previous = TEMPO_VM.load(address(token), slot);
        TEMPO_VM.store(address(token), slot, bytes32(uint256(1)));
        token.mint(to, amount);
        TEMPO_VM.store(address(token), slot, previous);
    }

    /// @notice Sets the token `account` pays fees in.
    function setFeeToken(address account, address token) internal {
        TEMPO_VM.prank(account, account);
        feeAMM.setUserToken(token);
    }

    /// @notice Authorizes secp256k1 access key `keyId` on `account` with `restrictions`.
    function authorizeKey(address account, address keyId, IAccountKeychain.KeyRestrictions memory restrictions)
        internal
    {
        TEMPO_VM.prank(account, account);
        keychain.authorizeKey(keyId, IAccountKeychain.SignatureType.Secp256k1, restrictions);
    }

    /// @notice Signs `transaction` with the root key `signerPk` and returns the raw transaction.
    /// @dev An unset chain ID defaults to `block.chainid` and an unset protocol nonce to the sender's nonce.
    function signTempoTx(TempoTransaction memory transaction, uint256 signerPk) internal view returns (bytes memory) {
        return _sign(transaction, TEMPO_VM.addr(signerPk), signerPk, 0);
    }

    /// @notice Signs `transaction` with the root key `signerPk`, sponsored by `feePayerPk`.
    function signTempoTx(TempoTransaction memory transaction, uint256 signerPk, uint256 feePayerPk)
        internal
        view
        returns (bytes memory)
    {
        return _sign(transaction, TEMPO_VM.addr(signerPk), signerPk, feePayerPk);
    }

    /// @notice Signs `transaction` with access key `keyPk` of `account`.
    /// @param feePayerPk Sponsor's key, or 0 for `account` to pay its own fees.
    function signAccessKeyTx(TempoTransaction memory transaction, address account, uint256 keyPk, uint256 feePayerPk)
        internal
        view
        returns (bytes memory)
    {
        return _sign(transaction, account, keyPk, feePayerPk);
    }

    /// @notice Executes a raw transaction from the `sign*` helpers.
    /// @dev Local execution does not charge fees or check the fee payer signature.
    function executeTempoTx(bytes memory rawTx) internal returns (bytes memory) {
        return TEMPO_VM.executeTransaction(rawTx);
    }

    function _sign(TempoTransaction memory transaction, address sender, uint256 signerPk, uint256 feePayerPk)
        private
        view
        returns (bytes memory)
    {
        // forge-lint: disable-next-line(unsafe-typecast)
        if (transaction.chainId == 0) transaction.chainId = uint64(block.chainid);
        if (transaction.nonceKey == 0 && transaction.nonce == 0) transaction.nonce = TEMPO_VM.getNonce(sender);
        if (feePayerPk != 0) {
            transaction = transaction.withFeePayerSignature(
                SignatureLib.signSecp(feePayerPk, transaction.feePayerSignatureHash(TEMPO_VM, sender))
            );
        }
        bytes32 hash = transaction.signingHash(TEMPO_VM);
        bytes memory signature = sender == TEMPO_VM.addr(signerPk)
            ? SignatureLib.signSecp(signerPk, hash)
            : abi.encodePacked(
                KEYCHAIN_V2,
                sender,
                SignatureLib.signSecp(signerPk, keccak256(abi.encodePacked(KEYCHAIN_V2, hash, sender)))
            );
        return transaction.encodeWithSignature(TEMPO_VM, signature);
    }
}
