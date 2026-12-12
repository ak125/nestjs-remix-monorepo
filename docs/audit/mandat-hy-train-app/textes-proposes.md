# Mandat HY — textes proposés, à reporter après l'activation

Rien de ce qui suit n'est appliqué. `.spec/00-canon/**` est réservé à l'owner.

## 1. Journal, principe P20

À ajouter après le paragraphe « Le circuit est calculé par… » :

> **Accord lié au diff.** En circuit élevé, l'accord donné sur une tête vaut pour une tête suivante si
> elle n'en diffère que par des fusions automatiques de `main` et si le diff propre de la PR est
> identique. Tout autre changement l'annule et demande une nouvelle approbation.
> `scripts/ci/merge-train.mjs` calcule cette règle ; le train (`.github/workflows/merge-train.yml`) met à
> jour une PR autorisée à la fois. Il n'approuve, n'arme et ne fusionne rien.

## 2. Carte des départements

`agent-operating-map.yaml`, capacité `governance.merge-circuits` :

```yaml
        covers:
          - { workflow: ".github/workflows/merge-train.yml" }
        evidence:
          - { path: "scripts/ci/merge-train.mjs" }
```

## 3. Registre des automatisations

`automation-registry-coverage.yml` avertit, sans bloquer, quand un workflow nouveau n'a pas d'entrée
dans `automation-reality.yaml`. Les circuits n'en ont pas non plus. Une entrée « ACTIVE » demande une
preuve d'exécution : à écrire après la première mise à jour réelle, pas avant.
