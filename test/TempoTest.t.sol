// SPDX-License-Identifier: MIT OR Apache-2.0
pragma solidity >=0.8.13 <0.9.0;

import {TempoTest} from "../src/TempoTest.sol";
import {IAccountKeychain} from "../src/interfaces/IAccountKeychain.sol";
import {ITIP20} from "../src/interfaces/ITIP20.sol";
import {VM_ADDRESS} from "../src/StdVm.sol";
import {TempoTransaction, TempoTransactionLib} from "../src/tx/TempoTransactionLib.sol";

interface Vm {
    function addr(uint256 privateKey) external pure returns (address);
    function prank(address msgSender) external;
}

/// @dev End-to-end examples of the `TempoTest` helpers.
contract TempoTestTest is TempoTest {
    using TempoTransactionLib for TempoTransaction;

    Vm private constant vm = Vm(VM_ADDRESS);
    uint256 private constant ALICE_PK = 0xA11CE;
    uint256 private constant SPONSOR_PK = 0x5905;
    uint256 private constant KEY_PK = 0x4E7;
    address private constant BOB = address(0xB0B);

    address private alice = vm.addr(ALICE_PK);

    function setUp() public {
        deal(pathUSD, alice, 10e6);
    }

    function test_deal() public {
        // A token whose issuer the test doesn't control, like a forked one.
        ITIP20 token = ITIP20(tip20Factory.createToken("Foreign", "FRN", "USD", pathUSD, address(0xdead), bytes32(0)));
        deal(token, BOB, 5e6, true);
        require(token.balanceOf(BOB) == 5e6 && token.totalSupply() == 5e6, "up");
        deal(token, BOB, 2e6, true);
        require(token.balanceOf(BOB) == 2e6 && token.totalSupply() == 2e6, "down");
        vm.prank(BOB);
        token.transfer(alice, 2e6);
        require(token.balanceOf(alice) == 2e6, "transfer");
    }

    function test_sponsoredTransferWithMemo() public {
        executeTempoTx(signTempoTx(_transfer(1e6, "invoice-42"), ALICE_PK, SPONSOR_PK));
        require(pathUSD.balanceOf(BOB) == 1e6, "transfer");
    }

    function test_accessKeySpendingLimit() public {
        IAccountKeychain.TokenLimit[] memory limits = new IAccountKeychain.TokenLimit[](1);
        limits[0] = IAccountKeychain.TokenLimit({token: address(pathUSD), amount: 1e6, period: 0});
        authorizeKey(
            alice,
            vm.addr(KEY_PK),
            IAccountKeychain.KeyRestrictions({
                expiry: type(uint64).max,
                enforceLimits: true,
                limits: limits,
                allowAnyCalls: true,
                allowedCalls: new IAccountKeychain.CallScope[](0)
            })
        );

        executeTempoTx(signAccessKeyTx(_transfer(6e5, ""), alice, KEY_PK, 0));
        require(pathUSD.balanceOf(BOB) == 6e5, "transfer");
        (uint256 remaining,) = keychain.getRemainingLimitWithPeriod(alice, vm.addr(KEY_PK), address(pathUSD));
        require(remaining == 4e5, "limit");
    }

    function _transfer(uint256 amount, bytes32 memo) private pure returns (TempoTransaction memory) {
        return TempoTransactionLib.create()
            .withGasLimit(1_000_000)
            .withCall(address(pathUSD), 0, abi.encodeCall(ITIP20.transferWithMemo, (BOB, amount, memo)));
    }
}
