pragma solidity ^0.8.13;

contract VulnerableTxOrigin {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}

    function withdrawTo(address payable recipient) external {
        require(tx.origin == owner, "Not owner");

        uint256 amount = address(this).balance;

        (bool success, ) = recipient.call{value: amount}("");

        require(success, "Transfer failed");
    }
}
