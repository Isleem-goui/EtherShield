pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureAuction} from "../src/SecureAuction.sol";

contract SecureAuctionTest is Test {
    SecureAuction public auction;

    address public attacker = address(1);
    address public victim = address(2);

    bytes32 public victimSecret = keccak256("victim secret");
    bytes32 public attackerSecret = keccak256("attacker secret");

    function setUp() public {
        auction = new SecureAuction(1 days, 1 days);
    }

    function testCommitRevealProtection() public {
        uint256 victimBid = 2 ether;
        uint256 attackerBid = 2.1 ether;

        bytes32 victimCommitment = keccak256(
            abi.encodePacked(victimBid, victimSecret)
        );

        bytes32 attackerCommitment = keccak256(
            abi.encodePacked(attackerBid, attackerSecret)
        );

        vm.prank(victim);
        auction.commitBid(victimCommitment);

        vm.prank(attacker);
        auction.commitBid(attackerCommitment);

        vm.warp(auction.commitDeadline());

        vm.expectRevert(bytes("Invalid commitment"));
        vm.prank(attacker);
        auction.revealBid(victimBid, victimSecret);

        vm.prank(victim);
        auction.revealBid(victimBid, victimSecret);

        vm.prank(attacker);
        auction.revealBid(attackerBid, attackerSecret);

        assertEq(auction.highestBidder(), attacker);
        assertEq(auction.highestBid(), attackerBid);
    }
}
