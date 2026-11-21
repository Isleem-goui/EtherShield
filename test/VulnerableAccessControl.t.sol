pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VulnerableAccessControl} from "../src/VulnerableAccessControl.sol";

contract VulnerableAccessControlTest is Test {
    VulnerableAccessControl public target;
    address public attacker;

    function setUp() public {
        target = new VulnerableAccessControl();
        attacker = makeAddr("attacker");
    }

    function testUnauthorizedCanChangeFee() public {
        vm.prank(attacker);
        target.setFee(999);

        assertEq(target.fee(), 999);
    }

    function testUnauthorizedCanChangeTreasury() public {
        address newTreasury = makeAddr("newTreasury");

        vm.prank(attacker);
        target.setTreasury(newTreasury);

        assertEq(target.treasury(), newTreasury);
    }
}

