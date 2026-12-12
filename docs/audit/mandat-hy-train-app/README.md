# Mandat HY — train de fusion porté par l'App

La protection de `main` exige une branche à jour. Chaque fusion met donc en retard les autres PR
autorisées : il faut les mettre à jour, et l'approbation de l'owner tombe avec l'ancienne tête. Le
train met à jour une PR à la fois et garde l'accord de l'owner quand le diff propre de la PR n'a pas
changé. Il n'approuve, n'arme et ne fusionne rien.

## État

| Élément | État |
|---|---|
| `scripts/ci/merge-train.mjs` et ses tests | dans cette PR, sans effet seuls : aucun workflow ne les appelle |
| Patches 01 à 05 | préparés et contrôlés à blanc, non appliqués |
| Train en service | non : il faut la PR des patches, commitée et fusionnée par l'owner |

## Les patches

Base : `9736f50405b4383e937a7339a970f288533f013c`. Les patches 01 à 04 s'appliquent sur cette base. Le 05 s'applique sur la
version des tests livrée par la PR du module, qui doit donc être fusionnée d'abord.

| Patch | Fichier | Effet |
|---|---|---|
| 01 | `.github/workflows/merge-circuits.yml` | circuit élevé : sans approbation sur la tête exacte, l'accord reporté calculé par le module compte aussi |
| 02 | `.github/workflows/merge-circuits-relais.yml` | même règle dans le relais, qui sinon désarmerait la PR mise à jour |
| 03 | `.github/workflows/merge-train.yml` | nouveau : plan en lecture seule, puis une mise à jour par l'App |
| 04 | `.github/CODEOWNERS` | le module porte la règle d'accord : toute modification passe en circuit élevé |
| 05 | `scripts/ci/merge-circuit.test.mjs` | tests des étapes modifiées et du nouveau workflow |

Les cinq vont dans un seul commit : les tests du 05 échouent sans les quatre autres, et l'assertion
du relais échoue sans le 05.

Contrôle, sans rien modifier :

```bash
bash docs/audit/mandat-hy-train-app/controle-patches.sh            # module lu sur HEAD
bash docs/audit/mandat-hy-train-app/controle-patches.sh origin/main # après la fusion du module
```

## Règle d'accord

Un accord donné sur la tête A vaut pour la tête B si, et seulement si :

1. le dernier avis décisif de l'owner est une approbation, sur A ;
2. B s'obtient de A par des fusions de `main` seulement, et chacune a exactement l'arbre que Git
   calcule seul : une retouche glissée dans un commit de fusion, ou un conflit résolu à la main, est vue ;
3. l'empreinte du diff propre (base de fusion → tête) est la même pour A et pour B.

Toute lecture impossible vaut refus. Dans les workflows, c'est le code de la base qui calcule, jamais
celui de la PR, et une panne du calcul rend « pas d'accord ».

## Passage du train

Déclenché par un push sur `main`, par la fin d'un run du circuit, et toutes les 15 minutes. Chaque
passage relit tout. Si une PR du train est en cours, rien d'autre n'est mis à jour ; au bout de
60 minutes elle sort. Sinon la plus ancienne autorisation est mise à jour, avec la tête attendue. Une
PR en conflit, refusée par GitHub ou dont un contrôle requis échoue sort avec un commentaire, unique
par PR et mis à jour sur place, et la suivante est essayée. Le résumé du job liste chaque décision.

## Limites connues

- Les projections générées (`canonical.json`, `REPO_MAP.md`, `audit/…`) entrent souvent en conflit :
  9 fusions de `main` sur 13 rejouées. Ces PR sortent du train et demandent une resynchronisation,
  puis une nouvelle approbation.
- L'App n'a pas la permission `workflows`. GitHub la demande pour certaines écritures qui touchent un
  workflow. Que ce soit le cas d'une mise à jour qui apporte un changement de workflow venu de `main`
  n'est pas établi ; 23 des 100 derniers commits de `main` en touchent un. En cas de refus, la PR sort
  du train avec le motif, et rien n'est forcé.
- Une PR approuvée vers une autre branche puis redirigée vers `main` garde son check vert. Ce cas
  existe sans le train et n'est pas traité ici.
- Les correctifs de la PR #2312 et ceux-ci ne peuvent pas être actifs ensemble en l'état.

Gestes de l'owner : `commandes-owner.md`. Textes à reporter après activation : `textes-proposes.md`.
