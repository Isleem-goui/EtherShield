pragma solidity ^0.8.13;

import "./SecureTxOrigin.sol";

contract SecureTxOriginAttacker {
    SecureTxOrigin public immutable target;

    constructor(SecureTxOrigin _target) {
        target = _target;
    }

    function trickOwner() external {
        target.withdrawTo(payable(address(this)));
    }

    receive() external payable {}
}
