pragma solidity ^0.8.13;

contract VulnerableAccessControl {
    uint256 public fee = 1;
    address public treasury;

    function setFee(uint256 newFee) external {
        fee = newFee;
    }

    function setTreasury(address newTreasury) external {
        treasury = newTreasury;
    }
}
