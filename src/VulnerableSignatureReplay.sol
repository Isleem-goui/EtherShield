pragma solidity ^0.8.13;

contract VulnerableSignatureReplay {
    address public signer;

    constructor(address _signer) {
        signer = _signer;
    }

    receive() external payable {}

    function withdrawWithSignature(
        address payable recipient,
        uint256 amount,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        bytes32 digest = keccak256(
            abi.encodePacked(recipient, amount)
        );

        address recovered = ecrecover(digest, v, r, s);

        require(recovered == signer, "Invalid signature");
        require(address(this).balance >= amount, "Insufficient balance");

        (bool success, ) = recipient.call{value: amount}("");

        require(success, "Transfer failed");
    }
}
