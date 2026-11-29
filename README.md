# ETHERSHIELD

## Ethereum Smart Contract Security & Exploitation Lab

**Project:** Blockchain & Cybersecurity

**Academic Year:** 2026–2027

### Team Members

- Dekhil Iheb
- Goui Islem
- Hafedh Salem
- Setti Mahdi

## 1. Project Description

EtherShield is an educational cybersecurity project focused on
Ethereum smart contract security. It aims to develop, test,
audit and correct vulnerable Solidity smart contracts in
a local Ethereum environment.

## 2. Project Objectives

- Understand Ethereum and EVM fundamentals.
- Develop vulnerable smart contracts.
- Identify and demonstrate security vulnerabilities.
- Perform security audits using Slither.
- Correct vulnerabilities and improve contract security.
- Create automated security tests.

## 3. Technologies Used

- Solidity
- Foundry
- Anvil
- Forge
- Cast
- Slither
- OpenZeppelin
- Git and GitHub

## 4. Vulnerabilities Studied

| Vulnerability | Protection |
|---|---|
| Reentrancy | Checks-Effects-Interactions |
| Access Control | Role-Based Access Control |
| tx.origin | msg.sender authentication |
| Signature Replay | Nonce, expiration and EIP-712 |
| Front-running / MEV | Commit-Reveal |
| Denial of Service | Pull Payment |

## 5. Project Modules

- M1: Ethereum and Smart Contract Fundamentals
- M2: Vulnerable Smart Contracts
- M3: Exploitation Tests
- M4: Security Audit
- M5: Vulnerability Remediation
- M6: Final Report and Demonstration

## 6. Project Structure

- `src/`: Vulnerable and corrected smart contracts.
- `test/`: Automated security tests.
- `script/`: Deployment scripts.
- `lib/`: External dependencies.
- `docs/`: Audit report and reproduction documentation.

## 7. Installation and Execution

The project supports Windows and Linux.

### Clone the repository

```bash
git clone --recurse-submodules https://github.com/Isleem-goui/EtherShield.git
cd EtherShield
```

### Compile the smart contracts

```bash
forge build
```

### Run automated tests

```bash
forge test -vv
```

### Start the local blockchain

```bash
anvil
```

### Deploy smart contracts

In another terminal, from the project directory:

```bash
export PRIVATE_KEY="ANVIL_TEST_PRIVATE_KEY"
forge script script/DeployEtherShield.s.sol:DeployEtherShield --rpc-url http://127.0.0.1:8545 --broadcast
```

Replace the placeholder with a local Anvil test key.

### Run the security audit

```bash
slither .
```

## 8. Security Testing Results

| Metric | Result |
|---|---:|
| Vulnerability categories | 6 |
| Deployed smart contracts | 16 |
| Test suites | 14 |
| Successful tests | 34 |
| Failed tests | 0 |
| Skipped tests | 0 |
| Fuzz testing runs per fuzz test | 256 |
| Invariant testing calls | 128000 |
| Invariant testing reverts | 0 |
| Slither analyzed contracts | 23 |
| Slither detectors | 102 |
| Slither findings | 38 |

Slither findings require manual interpretation and do not
necessarily represent confirmed vulnerabilities.

## 9. Documentation

- [Security Audit Report](docs/rapport-audit.md)
- [Reproduction Documentation](docs/reproduction.md)

## 10. Security Scope

All experiments are performed exclusively on a local
Ethereum network using test accounts and fictional funds.

No real private keys or cryptocurrency assets are used.

This project is intended for educational purposes only.