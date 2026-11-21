pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureTxOrigin} from "../src/SecureTxOrigin.sol";
import {SecureTxOriginAttacker} from "../src/SecureTxOriginAttacker.sol";

contract SecureTxOriginTest is Test {
    SecureTxOrigin public target;
    SecureTxOriginAttacker public attacker;
    address public owner;

    function setUp() public {
        owner = makeAddr("owner");

        vm.prank(owner, owner);
        target = new SecureTxOrigin();

        attacker = new SecureTxOriginAttacker(target);

        vm.deal(address(target), 5 ether);
    }

    function testAttackBlocked() public {
        vm.expectRevert(
            abi.encodeWithSignature("Error(string)", "Not owner")
        );

        vm.prank(owner, owner);
        attacker.trickOwner();

        assertEq(address(target).balance, 5 ether);
        assertEq(address(attacker).balance, 0);
    }

    function testOwnerCanWithdraw() public {
        vm.prank(owner, owner);
        target.withdrawTo(payable(owner));

        assertEq(address(target).balance, 0);
        assertEq(owner.balance, 5 ether);
    }
}
