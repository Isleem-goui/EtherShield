pragma solidity ^0.8.13;

contract SecureAuction {
    struct Commitment {
        bytes32 hash;
        bool revealed;
    }

    mapping(address => Commitment) public commitments;

    uint256 public immutable commitDeadline;
    uint256 public immutable revealDeadline;

    address public highestBidder;
    uint256 public highestBid;

    constructor(uint256 _commitDuration, uint256 _revealDuration) {
        commitDeadline = block.timestamp + _commitDuration;
        revealDeadline = commitDeadline + _revealDuration;
    }

    function commitBid(bytes32 commitment) external {
        require(block.timestamp < commitDeadline, "Commit phase ended");
        require(commitments[msg.sender].hash == bytes32(0), "Already committed");

        commitments[msg.sender].hash = commitment;
    }

    function revealBid(uint256 amount, bytes32 secret) external {
        require(block.timestamp >= commitDeadline, "Commit phase active");
        require(block.timestamp < revealDeadline, "Reveal phase ended");

        Commitment storage commitment = commitments[msg.sender];

        require(!commitment.revealed, "Already revealed");
        require(commitment.hash == keccak256(abi.encodePacked(amount, secret)), "Invalid commitment");
        require(amount > highestBid, "Bid too low");

        commitment.revealed = true;
        highestBid = amount;
        highestBidder = msg.sender;
    }
}
