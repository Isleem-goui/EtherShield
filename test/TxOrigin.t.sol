pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VulnerableTxOrigin} from "../src/VulnerableTxOrigin.sol";
import {TxOriginAttacker} from "../src/TxOriginAttacker.sol";

contract TxOriginTest is Test {
    VulnerableTxOrigin public target;
    TxOriginAttacker public attacker;

    address public owner;

    function setUp() public {
        owner = makeAddr("owner");

        vm.prank(owner, owner);
        target = new VulnerableTxOrigin();

        attacker = new TxOriginAttacker(target);

        vm.deal(address(target), 5 ether);
    }

    function testTxOriginAttack() public {
        vm.prank(owner, owner);
        attacker.trickOwner();

        assertEq(address(target).balance, 0);
        assertEq(address(attacker).balance, 5 ether);
    }
}
