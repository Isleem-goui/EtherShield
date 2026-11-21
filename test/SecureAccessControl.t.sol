pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureAccessControl} from "../src/SecureAccessControl.sol";

contract SecureAccessControlTest is Test {
    SecureAccessControl public target;
    address public attacker;
    address public feeManager;
    address public treasuryManager;

    function setUp() public {
        target = new SecureAccessControl();

        attacker = makeAddr("attacker");
        feeManager = makeAddr("feeManager");
        treasuryManager = makeAddr("treasuryManager");

        target.grantRole(target.FEE_MANAGER_ROLE(), feeManager);
        target.grantRole(target.TREASURY_MANAGER_ROLE(), treasuryManager);
    }

    function testUnauthorizedCannotChangeFee() public {
        vm.expectRevert();
        vm.prank(attacker);
        target.setFee(999);

        assertEq(target.fee(), 1);
    }

    function testUnauthorizedCannotChangeTreasury() public {
        address newTreasury = makeAddr("newTreasury");

        vm.expectRevert();
        vm.prank(attacker);
        target.setTreasury(newTreasury);

        assertEq(target.treasury(), address(0));
    }

    function testFeeManagerCanChangeFee() public {
        vm.prank(feeManager);
        target.setFee(10);

        assertEq(target.fee(), 10);
    }

    function testTreasuryManagerCanChangeTreasury() public {
        address newTreasury = makeAddr("newTreasury");

        vm.prank(treasuryManager);
        target.setTreasury(newTreasury);

        assertEq(target.treasury(), newTreasury);
    }

    function testZeroTreasuryRejected() public {
        vm.expectRevert(bytes("Invalid treasury"));
        vm.prank(treasuryManager);
        target.setTreasury(address(0));

        assertEq(target.treasury(), address(0));
    }
}
