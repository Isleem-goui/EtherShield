
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SecureSignatureReplay} from "../src/SecureSignatureReplay.sol";

contract SecureSignatureReplayTest is Test {
    uint256 private signerPrivateKey = 0xA11CE;

    SecureSignatureReplay public target;
    address public signer;
    address payable public recipient;

    function setUp() public {
        signer = vm.addr(signerPrivateKey);
        recipient = payable(makeAddr("recipient"));

        target = new SecureSignatureReplay(signer);

        vm.deal(address(target), 10 ether);
    }

    function testSignatureReplayBlocked() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = target.nonces(signer);

        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Withdraw(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"),
                recipient,
                amount,
                nonce,
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                target.domainSeparator(),
                structHash
            )
        );

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerPrivateKey, digest);

        target.withdrawWithSignature(recipient, amount, deadline, v, r, s);

        assertEq(recipient.balance, 1 ether);
        assertEq(target.nonces(signer), 1);

        vm.expectRevert(bytes("Invalid signature"));

        target.withdrawWithSignature(recipient, amount, deadline, v, r, s);
    }

    function testExpiredSignatureRejected() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Withdraw(address recipient,uint256 amount,uint256 nonce,uint256 deadline)"),
                recipient,
                amount,
                target.nonces(signer),
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                target.domainSeparator(),
                structHash
            )
        );

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerPrivateKey, digest);

        vm.warp(deadline + 1);

        vm.expectRevert(bytes("Signature expired"));

        target.withdrawWithSignature(recipient, amount, deadline, v, r, s);
    }

    function testZeroSignerRejected() public {
        vm.expectRevert(bytes("Invalid signer"));
        new SecureSignatureReplay(address(0));
    }

    function testZeroRecipientRejected() public {
        uint256 amount = 1 ether;
        uint256 deadline = block.timestamp + 1 hours;

        vm.expectRevert(bytes("Invalid recipient"));

        target.withdrawWithSignature(
            payable(address(0)),
            amount,
            deadline,
            27,
            bytes32(0),
            bytes32(0)
        );
    }
}
