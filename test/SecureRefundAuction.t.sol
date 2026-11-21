pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureRefundAuction} from "../src/SecureRefundAuction.sol";

contract RejectRefund {
    function placeBid(address auction) external payable {
        SecureRefundAuction(auction).bid{value: msg.value}();
    }

    receive() external payable {
        revert("Reject refund");
    }
}

contract SecureRefundAuctionTest is Test {
    SecureRefundAuction public auction;

    address public victim = address(1);
    RejectRefund public attacker;

    function setUp() public {
        auction = new SecureRefundAuction();
        attacker = new RejectRefund();

        vm.deal(victim, 10 ether);
    }

    function testDenialOfServicePrevented() public {
        vm.prank(victim);
        auction.bid{value: 1 ether}();

        attacker.placeBid{value: 2 ether}(address(auction));

        vm.prank(victim);
        auction.bid{value: 3 ether}();

        assertEq(auction.highestBidder(), victim);
        assertEq(auction.highestBid(), 3 ether);

        assertEq(auction.pendingReturns(address(attacker)), 2 ether);
        assertEq(auction.pendingReturns(victim), 1 ether);
    }
}
