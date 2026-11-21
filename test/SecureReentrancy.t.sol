pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureVault} from "../src/SecureVault.sol";
import {SecureReentrancyAttacker} from "../src/SecureReentrancyAttacker.sol";

contract SecureReentrancyTest is Test {
    SecureVault public vault;
    SecureReentrancyAttacker public attacker;
    address public victim;

    function setUp() public {
        vault = new SecureVault();
        attacker = new SecureReentrancyAttacker(vault);

        victim = makeAddr("victim");

        vm.deal(victim, 5 ether);

        vm.prank(victim);
        vault.deposit{value: 5 ether}();

        vm.deal(address(this), 1 ether);
    }

    function testReentrancyBlocked() public {
        attacker.attack{value: 1 ether}();

        assertEq(address(vault).balance, 5 ether);
        assertEq(vault.balances(victim), 5 ether);
        assertEq(vault.balances(address(attacker)), 0);
        assertEq(address(attacker).balance, 1 ether);
    }
}
