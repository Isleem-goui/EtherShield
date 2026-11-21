pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VulnerableAuction} from "../src/VulnerableAuction.sol";

contract VulnerableAuctionTest is Test {
    VulnerableAuction public auction;

    address public attacker = address(1);
    address public victim = address(2);

    function setUp() public {
        auction = new VulnerableAuction();

        vm.deal(attacker, 10 ether);
        vm.deal(victim, 10 ether);
    }

    function testFrontRunning() public {
        vm.prank(attacker);
        auction.bid{value: 2.1 ether}();

        vm.expectRevert(bytes("Bid too low"));
        vm.prank(victim);
        auction.bid{value: 2 ether}();

        assertEq(auction.highestBidder(), attacker);
        assertEq(auction.highestBid(), 2.1 ether);
    }
}
