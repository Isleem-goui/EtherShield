pragma solidity ^0.8.13;

import "./SecureVault.sol";

contract SecureReentrancyAttacker {
    SecureVault public vault;
    address public owner;

    constructor(SecureVault _vault) {
        vault = _vault;
        owner = msg.sender;
    }

    function attack() external payable {
        require(msg.sender == owner, "Not owner");
        require(msg.value == 1 ether, "Send 1 ETH");

        vault.deposit{value: 1 ether}();
        vault.withdraw();
    }

    receive() external payable {
        if (address(vault).balance >= 1 ether) {
            (bool success, ) = address(vault).call(
                abi.encodeWithSignature("withdraw()")
            );
            require(!success, "Reentrancy succeeded");
        }
    }
}
