pragma solidity ^0.8.13;

contract SecureTxOrigin {
    address public immutable owner;

    constructor() {
        owner = msg.sender;
    }

    receive() external payable {}

    function withdrawTo(address payable recipient) external {
        require(msg.sender == owner, "Not owner");
        require(recipient != address(0), "Invalid recipient");

        uint256 amount = address(this).balance;

        (bool success,) = recipient.call{value: amount}("");

        require(success, "Transfer failed");
    }
}
