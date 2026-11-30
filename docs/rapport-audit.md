# EtherShield - Rapport d'Audit de Sécurité

## 1. Présentation

EtherShield est un laboratoire pédagogique consacré à la sécurité des Smart Contracts Ethereum.

L'objectif est d'identifier, reproduire et corriger des vulnérabilités dans des contrats Solidity sur un réseau Ethereum local.

## 2. Environnement d'audit

- Blockchain locale : Anvil
- Framework : Foundry
- Tests : Forge
- Analyse statique : Slither
- Langage : Solidity
- Bibliothèque : OpenZeppelin
- Compilateur utilisé : Solidity 0.8.39

## 3. Résultats globaux

Slither a analysé 23 contrats avec 102 détecteurs.

Nombre total de résultats : 38.

| Impact Slither | Nombre |
|---|---:|
| High | 4 |
| Medium | 4 |
| Low | 7 |
| Informational | 18 |
| Optimization | 5 |
| **Total** | **38** |

Les résultats automatiques ne représentent pas nécessairement 38 vulnérabilités exploitables. Une analyse manuelle est nécessaire pour confirmer leur impact.

## 4. Analyse des vulnérabilités

### 4.1 Arbitrary Send ETH

**Finding 1**

- Contrat : SecureSignatureReplay
- Fonction : withdrawWithSignature()
- Fichier : src/SecureSignatureReplay.sol
- Ligne : 70
- Impact Slither : High
- Confidence : Medium

Description :

Slither signale un transfert d'ETH vers une adresse fournie en paramètre.

Analyse :

Le transfert est autorisé par une signature qui couvre le destinataire, le montant, le nonce et la date d'expiration. Le domaine EIP-712 inclut également le Chain ID et l'adresse du contrat.

Évaluation :

Finding à examiner manuellement. Il s'agit d'un candidat faux positif dans le contexte du mécanisme de signature, et non d'une vulnérabilité confirmée.

Validation :
Les tests vérifient le rejet des signatures expirées,
des signatures rejouées et des destinataires nuls.

Tests complémentaires :

- testModifiedAmountRejected() : PASS.
- testModifiedRecipientRejected() : PASS.
- testUnauthorizedSignerRejected() : PASS.
- testCrossContractReplayRejected() : PASS.
- testCrossChainReplayRejected() : PASS.

Ces résultats renforcent la validation du mécanisme
d'autorisation par signature et de la séparation de domaine.

### 4.2 Arbitrary Send ETH / tx.origin

**Finding 2**

- Contrat : VulnerableTxOrigin
- Fonction : withdrawTo()
- Fichier : src/VulnerableTxOrigin.sol
- Ligne : 17
- Impact Slither : High
- Confidence : Medium

Description :

Le contrat transfère l'ETH vers une adresse fournie par l'appelant.

Cause :

La vérification d'autorisation utilise tx.origin.

Impact :

Un contrat intermédiaire malveillant peut exploiter cette authentification fragile pour transférer les fonds.

Correction :

Utiliser msg.sender pour vérifier directement l'appelant autorisé.

Validation :

Le test testTxOriginAttack() démontre l'exploitation sur le contrat vulnérable. Le test testAttackBlocked() vérifie le rejet sur le contrat sécurisé.

Remarque :

Ce résultat et le finding tx-origin concernent la même fonction et la même cause racine. Ils ne doivent pas être présentés comme deux vulnérabilités indépendantes.

### 4.3 Reentrancy - VulnerableVault

**Finding 3**

- Contrat : VulnerableVault
- Fonction : withdraw()
- Fichier : src/VulnerableVault.sol
- Lignes : 15 et 19
- Impact Slither : High
- Confidence : Medium

Description :

Le contrat effectue un transfert externe avant de mettre à zéro le solde de l'utilisateur.

Cause :

L'état est modifié après l'appel externe.

Impact :

Un attaquant peut rappeler la fonction withdraw() avant la mise à jour du solde.

Correction :

Appliquer Checks-Effects-Interactions.

Validation :

testReentrancyAttack() démontre le retrait répété. Les tests de SecureReentrancy vérifient la protection dans le contrat sécurisé, notamment testReentrancyBlocked() et testDoubleWithdrawalRejected().

### 4.4 Reentrancy - VulnerableRefundAuction

**Finding 4**

- Contrat : VulnerableRefundAuction
- Fonction : bid()
- Fichier : src/VulnerableRefundAuction.sol
- Lignes : 12, 16 et 17
- Impact Slither : High
- Confidence : Medium

Description :

Le remboursement du précédent meilleur enchérisseur est effectué avant la mise à jour de highestBidder et highestBid.

Cause :

L'appel externe intervient avant la mise à jour de l'état.

Impact :

Un destinataire malveillant peut provoquer une réentrance pendant le remboursement. Il peut soumettre une nouvelle enchère avant la fin de l'appel initial et modifier l'état de l'enchère.

Correction :

Utiliser un mécanisme Pull Payment et enregistrer les remboursements dans pendingReturns.

Validation :

- testDenialOfService() démontre le blocage par refus de remboursement.
- testReentrancyAttack() démontre qu'un enchérisseur malveillant peut soumettre une nouvelle enchère pendant le remboursement externe et modifier l'état de l'enchère avant la fin de l'appel initial.
- testDenialOfServicePrevented() vérifie que Pull Payment permet de continuer à enchérir même si un remboursement ne peut pas être reçu.
- testReentrancyPrevented() vérifie que SecureRefundAuction efface le remboursement avant l'appel externe et bloque le retrait réentrant.

### 4.5 Locked Ether - VulnerableAuction

**Finding 5**

- Contrat : VulnerableAuction
- Fonction : bid()
- Fichier : src/VulnerableAuction.sol
- Impact Slither : Medium
- Confidence : High

Description :

Le contrat accepte des ETH mais ne contient aucune fonction de remboursement ou de retrait.

Impact :

Les fonds envoyés peuvent rester bloqués dans le contrat.

Évaluation :

Limitation fonctionnelle à documenter dans le modèle d'enchère pédagogique.

### 4.6 Locked Ether - Attack Contracts

**Finding 6**

- Contrat : SecureTxOriginAttacker
- Fonction : receive()
- Fichier : src/SecureTxOriginAttacker.sol
- Ligne : 16
- Impact Slither : Medium

**Finding 7**

- Contrat : TxOriginAttacker
- Fonction : receive()
- Fichier : src/TxOriginAttacker.sol
- Ligne : 16
- Impact Slither : Medium

Description :

Les contrats acceptent de l'ETH mais ne disposent pas de fonction de retrait.

Évaluation :

Ces contrats sont des auxiliaires de démonstration d'attaque. Ce comportement doit être documenté comme une limitation de ces contrats de laboratoire.

### 4.7 tx.origin

**Finding 8**

- Contrat : VulnerableTxOrigin
- Fonction : withdrawTo()
- Fichier : src/VulnerableTxOrigin.sol
- Ligne : 13
- Impact Slither : Medium
- Confidence : Medium

Description :

L'autorisation repose sur tx.origin au lieu de msg.sender.

Impact :

Un attaquant peut utiliser un contrat intermédiaire pour tromper le propriétaire.

Correction :

Remplacer tx.origin par msg.sender.

Validation :

testTxOriginAttack() et testAttackBlocked().

### 4.8 Missing Zero Check

**Finding 9**

- Contrat : VulnerableAccessControl
- Fonction : setTreasury()
- Ligne : 11-12
- Impact : Low

**Finding 10**

- Contrat : VulnerableSignatureReplay
- Fonction : withdrawWithSignature()
- Ligne : 12 et 20
- Impact : Low

**Finding 11**

- Contrat : VulnerableTxOrigin
- Fonction : withdrawTo()
- Ligne : 12 et 17
- Impact : Low

**Finding 12**

- Contrat : VulnerableSignatureReplay
- Fonction : constructor()
- Ligne : 6-7
- Impact : Low

Description :

Certaines adresses ne sont pas vérifiées contre address(0).

Cause :

Absence de validation des paramètres d'adresse.

Correction :

Ajouter des vérifications de l'adresse nulle dans les contrats sécurisés.

Validation :

SecureAccessControl rejette une trésorerie nulle.

SecureSignatureReplay rejette un signer et un destinataire nuls.

### 4.9 Block Timestamp

**Finding 13**

- Contrat : SecureAuction
- Fonction : commitBid()
- Ligne : 23
- Impact : Low

**Finding 14**

- Contrat : SecureSignatureReplay
- Fonction : withdrawWithSignature()
- Ligne : 41
- Impact : Low

**Finding 15**

- Contrat : SecureAuction
- Fonction : revealBid()
- Lignes : 30-31
- Impact : Low

Description :

Les fonctions utilisent block.timestamp pour vérifier les échéances.

Impact :

Le timestamp d'un bloc peut subir une influence limitée du producteur de bloc.

Évaluation :

Utilisation adaptée aux fenêtres temporelles pédagogiques, mais les décisions critiques ne doivent pas dépendre d'une précision temporelle absolue.

### 4.10 Assembly dans OpenZeppelin

**Findings 16 à 19**

- Bibliothèque : OpenZeppelin ECDSA
- Fonctions : parse(), parseCalldata(), tryRecover(), tryRecoverCalldata()
- Impact : Informational

Description :

Slither détecte l'utilisation d'assembly dans les fonctions internes de la bibliothèque ECDSA.

Évaluation :

Ces résultats concernent une dépendance externe et ne démontrent pas une vulnérabilité dans le code métier EtherShield.

Correction :

Aucune modification directe de la bibliothèque n'est justifiée par ces résultats seuls.

### 4.11 Pragma Solidity

**Finding 20**

- Impact : Informational

Description :

Plusieurs contraintes de versions Solidity sont utilisées dans le projet et ses dépendances.

Évaluation :

Cette différence de pragma n'est pas, à elle seule, une vulnérabilité exploitable.

### 4.12 Solc Version

**Findings 21 à 24**

- Finding 21 : IERC165.sol
- Finding 22 : contrats EtherShield avec pragma ^0.8.13
- Finding 23 : dépendances OpenZeppelin avec pragma ^0.8.20
- Finding 24 : IAccessControl.sol
- Impact : Informational

Description :

Slither signale des contraintes de versions qui couvrent certaines versions historiques du compilateur associées à des bugs connus.

Évaluation :
La compilation observée du projet utilise Solidity 0.8.39.
Les résultats du détecteur ne prouvent pas que le binaire
actuel a été compilé avec une version vulnérable.

Recommandation :

Conserver la version de compilateur utilisée et documenter les versions des dépendances.

### 4.13 Low-Level Calls

**Findings 25 à 33**

| Finding | Contrat | Fonction |
|---|---|---|
| 25 | SecureSignatureReplay | withdrawWithSignature |
| 26 | SecureVault | withdraw |
| 27 | VulnerableVault | withdraw |
| 28 | SecureReentrancyAttacker | receive |
| 29 | SecureTxOrigin | withdrawTo |
| 30 | VulnerableTxOrigin | withdrawTo |
| 31 | SecureRefundAuction | withdrawRefund |
| 32 | VulnerableSignatureReplay | withdrawWithSignature |
| 33 | VulnerableRefundAuction | bid |

Impact : Informational.

Description :

Slither détecte des appels externes de bas niveau.

Évaluation :

Un appel de bas niveau n'est pas automatiquement une vulnérabilité. Il faut vérifier le contrôle du résultat, l'ordre des mises à jour d'état et le contexte de l'appel.

Correction :

Vérifier le booléen de succès et appliquer les règles de sécurité adaptées à chaque fonction.

### 4.14 Immutable States

**Findings 34 à 38**

| Finding | Contrat | Variable |
|---|---|---|
| 34 | VulnerableTxOrigin | owner |
| 35 | ReentrancyAttacker | owner |
| 36 | ReentrancyAttacker | vault |
| 37 | VulnerableSignatureReplay | signer |
| 38 | TxOriginAttacker | target |

Impact : Optimization.

Description :

Certaines variables assignées au constructeur pourraient être déclarées immutable.

Évaluation :

Il s'agit d'une optimisation de stockage et de gas, pas d'une vulnérabilité de sécurité confirmée.

### 4.15 Broken Access Control

- Contrat vulnérable : VulnerableAccessControl
- Contrat corrigé : SecureAccessControl
- Sévérité : High

Description :
Un utilisateur non autorisé peut modifier les paramètres
critiques du contrat.

Cause :
Absence de contrôle des permissions sur les fonctions
setFee() et setTreasury().

Impact :
Modification non autorisée des frais et de l'adresse
de trésorerie.

Correction :
Mettre en place un contrôle d'accès basé sur les rôles
avec OpenZeppelin AccessControl.

Validation :
- testUnauthorizedCanChangeFee() : PASS.
- testUnauthorizedCanChangeTreasury() : PASS.
- testUnauthorizedCannotChangeFee() : PASS.
- testUnauthorizedCannotChangeTreasury() : PASS.

Résultat :
Les modifications non autorisées sont bloquées dans
le contrat corrigé.

### 4.16 Signature Replay

- Contrat vulnérable : VulnerableSignatureReplay
- Contrat corrigé : SecureSignatureReplay
- Sévérité : High

Description :
Une signature valide peut être réutilisée pour effectuer
plusieurs retraits non autorisés.

Cause :
Absence de mécanisme empêchant la réutilisation
des signatures.

Impact :
Risque de retraits multiples et de perte de fonds.

Correction :
Utiliser un nonce, une date d'expiration et une
séparation de domaine conforme à EIP-712.

Validation :
- testSignatureReplay() : PASS.
- testSignatureReplayBlocked() : PASS.
- testExpiredSignatureRejected() : PASS.
- testModifiedAmountRejected() : PASS.
- testModifiedRecipientRejected() : PASS.
- testUnauthorizedSignerRejected() : PASS.
- testCrossContractReplayRejected() : PASS.
- testCrossChainReplayRejected() : PASS.

Résultat :
Les signatures rejouées, expirées ou modifiées sont rejetées.
Les signatures provenant d'un signataire non autorisé,
d'un autre contrat ou d'une autre blockchain sont également rejetées.

### 4.17 Front-running / MEV

- Contrat vulnérable : VulnerableAuction
- Contrat corrigé : SecureAuction
- Sévérité : Medium

Description :
L'ordre des transactions peut influencer le résultat
d'une enchère.

Cause :
Les informations des enchères sont exposées avant
leur traitement définitif.

Impact :
Un participant peut obtenir un avantage injustifié
en exploitant l'ordre des transactions.

Correction :
Mettre en place un mécanisme Commit-Reveal permettant
de masquer les enchères pendant la phase d'engagement.

Validation :
- testFrontRunning() : PASS.
- testCommitRevealProtection() : PASS.

Résultat :
Le mécanisme réduit le risque de manipulation
dans le scénario testé.

## 5. Résultats des tests

Les résultats des tests automatisés Forge sont :

- 14 suites de tests exécutées.
- 34 tests réussis.
- 0 test échoué.
- 0 test ignoré.
- Fuzz testing : 256 runs.
- Invariant testing : 256 runs et 128000 calls.
- 0 revert dans le résumé de l'invariant.

Les tests couvrent les six catégories de vulnérabilités étudiées.

## 6. Résultats du déploiement local

Le script DeployEtherShield.s.sol a été exécuté sur Anvil.

- Chain ID : 31337
- Contrats déployés : 16
- Vérification du bytecode : 16 contrats avec résultat PASS.
- Réseau utilisé : 127.0.0.1:8545

## 7. Limites résiduelles

- Le scénario Front-running est une simulation pédagogique de l'effet de l'ordre des transactions et ne constitue pas une simulation complète d'un mempool public.
- Les contrats Vulnerable sont volontairement exposés à certaines failles.
- Les résultats Slither nécessitent une interprétation manuelle.
- Le déploiement est réalisé sur un réseau local Anvil et non sur un réseau public.

## 8. Conclusion

Le laboratoire EtherShield contient des contrats vulnérables et corrigés pour les six catégories prévues dans le cahier des charges.

Les tests Forge communiqués montrent 34 tests réussis sans échec. Le déploiement local a également été réalisé avec succès et le bytecode de 16 contrats a été vérifié.

L'analyse Slither a identifié 38 résultats. Ceux-ci ont été classés selon leur impact, leur confiance et leur contexte. Les résultats concernant les contrats vulnérables, les dépendances externes et les optimisations sont distingués.

Ce rapport décrit les résultats du laboratoire pédagogique et ne constitue pas une certification de sécurité formelle.
