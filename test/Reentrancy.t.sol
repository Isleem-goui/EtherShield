pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";
import {ReentrancyAttacker} from "../src/ReentrancyAttacker.sol";

contract ReentrancyTest is Test {
    VulnerableVault public vault;
    ReentrancyAttacker public attacker;

    address public victim;

    function setUp() public {
        vault = new VulnerableVault();
        attacker = new ReentrancyAttacker(vault);

        victim = makeAddr("victim");

        vm.deal(victim, 5 ether);

        vm.prank(victim);
        vault.deposit{value: 5 ether}();
    }

    function testReentrancyAttack() public {
        vm.deal(address(this), 1 ether);

        attacker.attack{value: 1 ether}();

        assertEq(address(vault).balance, 0);
        assertEq(address(attacker).balance, 6 ether);
    }
}
