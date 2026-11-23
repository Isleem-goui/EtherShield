pragma solidity ^0.8.13;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract SecureSignatureReplay {
    address public immutable signer;
    mapping(address => uint256) public nonces;

    bytes32 private constant DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(uint256 chainId,address verifyingContract)");

    bytes32 private constant WITHDRAW_TYPEHASH =
        keccak256("Withdraw(address recipient,uint256 amount,uint256 nonce,uint256 deadline)");

    constructor(address _signer) {
        require(_signer != address(0), "Invalid signer");
        signer = _signer;
    }

    receive() external payable {}

    function domainSeparator() public view returns (bytes32) {
        return keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                block.chainid,
                address(this)
            )
        );
    }

    function withdrawWithSignature(
        address payable recipient,
        uint256 amount,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        require(recipient != address(0), "Invalid recipient");
        require(block.timestamp <= deadline, "Signature expired");

        uint256 nonce = nonces[signer];

        bytes32 structHash = keccak256(
            abi.encode(
                WITHDRAW_TYPEHASH,
                recipient,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                domainSeparator(),
                structHash
            )
        );

        address recovered = ECDSA.recover(digest, v, r, s);

        require(recovered == signer, "Invalid signature");
        require(address(this).balance >= amount, "Insufficient balance");

        nonces[signer] = nonce + 1;

        (bool success,) = recipient.call{value: amount}("");

        require(success, "Transfer failed");
    }
}
