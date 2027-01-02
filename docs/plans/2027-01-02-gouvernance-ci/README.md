# Renommer le contrôle de gouvernance sans bloquer les PR

Le registre et les consignes citent l’identifiant stable `governance-check`.
GitHub utilise le nom affiché pour la protection de branche. Le renommer seul
laisserait les PR en attente de l’ancien nom.

## Avant la fusion de cette PR

Le propriétaire applique [le correctif](01-renommage.patch) sur **cette branche**
depuis son clone habilité, après avoir vérifié la tête et la propreté du clone.
Le correctif seul dans ce dossier ne modifie aucun workflow.

```sh
git apply --check docs/plans/2027-01-02-gouvernance-ci/01-renommage.patch
git apply --index docs/plans/2027-01-02-gouvernance-ci/01-renommage.patch
git diff --cached --check
git diff --cached
```

Vérifier que seuls `ci.yml` et `skills-canon-gate.yml` sont indexés avant
de signer et pousser. Attendre la revue et les contrôles sur cette nouvelle tête.

- **🛡️ Gouvernance et contrats des départements** exécute les contrôles existants.
  Les deux étapes qui annonçaient une conformité ADR et des signatures valides
  sans rien tester disparaissent. Aucun contrôle de signature n’est introduit.
- **🛡️ ADR-010 Governance** reste temporairement requis. Ce relais sans permission
  lit le résultat du premier job, même en cas d’échec. La commande
  `test "$RESULT" = success` échoue pour `failure`, `cancelled`, `skipped`
  et une valeur absente. Les dépendances de déploiement restent sur le vrai job.

Vérifier sur la PR que les deux noms apparaissent et que les tests des contrats
s’exécutent sous le nouveau nom. Ne pas fusionner si le correctif manque.

## Après intégration du workflow

1. Dans les paramètres GitHub, relever la protection effective de `main`, la source
   GitHub Actions du contrôle, les autres contrôles requis et l’exigence de mise à jour.
   Conserver ce relevé. Vérifier les deux résultats sur `main` et sur chaque tête
   de PR ouverte qui cible `main`. Reporter la bascule si le nouveau résultat manque.
2. Avec l’accord du propriétaire, ajouter **🛡️ Gouvernance et contrats des départements**
   aux contrôles requis avec la même application. Garder l’ancien. Relire la protection
   et vérifier les résultats sur une PR ouverte.
3. Retirer seulement l’exigence **🛡️ ADR-010 Governance**. Relire la protection
   et comparer au relevé initial. Seul le nom du contrôle doit avoir changé.
4. Quand aucune règle ne réclame plus l’ancien nom, supprimer le job
   `governance-compat` et son commentaire dans une PR de suivi.

## Retour arrière

Tant que le relais existe, rétablir d’abord l’ancienne exigence et vérifier son
résultat avant de retirer la nouvelle. Si le relais a déjà été supprimé, le
restaurer par PR avant de changer la protection. Ne revenir au workflow initial
que lorsque la branche ne réclame plus le nouveau nom.
