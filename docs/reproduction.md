# EtherShield - Documentation de Reproduction

## 1. Prérequis

- Windows 10/11 ou Ubuntu 24.04
- Git
- Visual Studio Code
- Terminal Bash
- Foundry (Forge, Anvil, Cast)
- Solidity
- Slither
- Python 3

## 2. Récupération du projet

```bash
git clone --recurse-submodules https://github.com/Isleem-goui/EtherShield.git
cd EtherShield
git submodule update --init --recursive
```

Le projet peut être exécuté sous Windows ou Linux
depuis un terminal Bash.

## 3. Compilation

Commande:
forge build

Resultat observe:
Compiler run successful.

## 4. Tests automatisés

Commande :

```bash
forge test -vv
```

Résultats observés :

- 14 suites de tests.
- 34 tests réussis.
- 0 test échoué.
- Fuzz testing : 256 runs.
- Invariant testing : 128000 calls.

## 5. Analyse statique

Commande:
slither . --json slither-report-review.json

Resultats observes:
- 23 contrats analyses
- 102 detecteurs
- 38 resultats

Les resultats necessitent une interpretation manuelle.

## 6. Demarrage du reseau local

Dans un premier terminal:

anvil

Parametres:
- RPC: http://127.0.0.1:8545
- Chain ID: 31337
- Comptes de test: 10

Garder ce terminal ouvert.

## 7. Configuration du compte de test

Dans un deuxieme terminal:

Se placer dans le répertoire du projet EtherShield.

export PRIVATE_KEY="CLE_PRIVEE_DU_COMPTE_ANVIL"

Utiliser uniquement une cle de test Anvil.

## 8. Deploiement

Commande:

forge script script/DeployEtherShield.s.sol:DeployEtherShield --rpc-url http://127.0.0.1:8545 --broadcast

Resultats observes:
- 16 contrats deployes
- 16 bytecodes verifies
- Chain ID: 31337
- ONCHAIN EXECUTION COMPLETE & SUCCESSFUL

## 9. Verification du bytecode

Commande:

cast code ADRESSE_DU_CONTRAT --rpc-url http://127.0.0.1:8545

Un bytecode different de 0x indique que le contrat est deploye sur le reseau local.

## 10. Organisation du projet

- src/: contrats Solidity
- test/: tests de securite
- script/: scripts de deploiement
- lib/: dependances
- docs/: documentation et rapports
- broadcast/: resultats du deploiement
- slither-report-review.json: rapport Slither

## 11. Perimetre de securite

Toutes les experimentations sont effectuees sur un reseau Ethereum local avec des comptes et des fonds fictifs.

Aucune cle privee reelle ni aucun actif de valeur ne doit etre utilise.

## 12. Conclusion

Cette documentation presente les procedures de compilation, de test, d'analyse statique et de deploiement local du laboratoire EtherShield.
