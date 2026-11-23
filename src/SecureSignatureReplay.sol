// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract SecureSignatureReplay {
    using ECDSA for bytes32;

    address public signer;
    uint256 public nonce;

    constructor(address _signer) {
        require(_signer != address(0), "Invalid signer");
        signer = _signer;
    }

    receive() external payable {}

    function getDigest(address recipient, uint256 amount, uint256 nonce_) public view returns (bytes32) {
        bytes32 messageHash = keccak256(
            abi.encode(address(this), block.chainid, recipient, amount, nonce_)
        );

        return MessageHashUtils.toEthSignedMessageHash(messageHash);
    }

    function withdrawWithSignature(
        address payable recipient,
        uint256 amount,
        uint256 nonce_,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        require(recipient != address(0), "Invalid recipient");
        require(nonce_ == nonce, "Invalid nonce");
        require(address(this).balance >= amount, "Insufficient balance");

        bytes32 digest = getDigest(recipient, amount, nonce_);
        require(digest.recover(v, r, s) == signer, "Invalid signature");

        // Consume the signature before sending Ether, preventing replay and reentrancy.
        nonce++;

        (bool success,) = recipient.call{value: amount}("");
        require(success, "Transfer failed");
    }
}
