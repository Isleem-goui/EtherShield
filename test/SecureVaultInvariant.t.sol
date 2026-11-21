
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {SecureVault} from "../src/SecureVault.sol";

contract VaultHandler {
    SecureVault public vault;
    uint256 public ghostBalance;

    constructor(SecureVault _vault) {
        vault = _vault;
    }

    receive() external payable {}

    function deposit(uint96 amount) external {
        uint256 value = (uint256(amount) % 1 ether) + 1;

        vault.deposit{value: value}();

        ghostBalance += value;
    }

    function withdraw() external {
        if (ghostBalance > 0) {
            vault.withdraw();
            ghostBalance = 0;
        }
    }
}

contract SecureVaultInvariantTest is StdInvariant, Test {
    SecureVault public vault;
    VaultHandler public handler;

    function setUp() public {
        vault = new SecureVault();
        handler = new VaultHandler(vault);

        vm.deal(address(handler), 1000 ether);

        targetContract(address(handler));
    }

    function invariant_VaultBalanceMatchesDeposits() public view {
        assertEq(
            address(vault).balance,
            handler.ghostBalance()
        );

        assertEq(
            vault.balances(address(handler)),
            handler.ghostBalance()
        );
    }
}
