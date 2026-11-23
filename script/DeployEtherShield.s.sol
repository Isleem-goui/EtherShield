pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";
import {SecureVault} from "../src/SecureVault.sol";
import {ReentrancyAttacker} from "../src/ReentrancyAttacker.sol";
import {SecureReentrancyAttacker} from "../src/SecureReentrancyAttacker.sol";
import {VulnerableAccessControl} from "../src/VulnerableAccessControl.sol";
import {SecureAccessControl} from "../src/SecureAccessControl.sol";
import {VulnerableTxOrigin} from "../src/VulnerableTxOrigin.sol";
import {SecureTxOrigin} from "../src/SecureTxOrigin.sol";
import {TxOriginAttacker} from "../src/TxOriginAttacker.sol";
import {SecureTxOriginAttacker} from "../src/SecureTxOriginAttacker.sol";
import {VulnerableSignatureReplay} from "../src/VulnerableSignatureReplay.sol";
import {SecureSignatureReplay} from "../src/SecureSignatureReplay.sol";
import {VulnerableAuction} from "../src/VulnerableAuction.sol";
import {SecureAuction} from "../src/SecureAuction.sol";
import {VulnerableRefundAuction} from "../src/VulnerableRefundAuction.sol";
import {SecureRefundAuction} from "../src/SecureRefundAuction.sol";

contract DeployEtherShield is Script {
    function run() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(privateKey);

        vm.startBroadcast(privateKey);

        VulnerableVault vulnerableVault = new VulnerableVault();
        SecureVault secureVault = new SecureVault();

        new ReentrancyAttacker(vulnerableVault);
        new SecureReentrancyAttacker(secureVault);

        new VulnerableAccessControl();
        new SecureAccessControl();

        VulnerableTxOrigin vulnerableTxOrigin = new VulnerableTxOrigin();
        SecureTxOrigin secureTxOrigin = new SecureTxOrigin();

        new TxOriginAttacker(vulnerableTxOrigin);
        new SecureTxOriginAttacker(secureTxOrigin);

        new VulnerableSignatureReplay(deployer);
        new SecureSignatureReplay(deployer);

        new VulnerableAuction();
        new SecureAuction(1 days, 1 days);

        new VulnerableRefundAuction();
        new SecureRefundAuction();

        vm.stopBroadcast();
    }
}
