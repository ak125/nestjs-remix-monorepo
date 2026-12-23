# Pages communes et pages véhicules : index

Un dossier par page ou par modèle, à un seul endroit. Les gammes (R1, R3) restent dans
[`docs/gammes/`](../gammes/README.md), dont les règles s'appliquent ici : dépôt public, preuves dans
RAW, faits admis dans le WIKI, code et maquettes cités par numéro de PR. Les noms de fichiers sont
ceux du [gabarit](../../.claude/skills/automecanik-digital-intelligence/references/gabarit-dossier.md).

| Rôle | Dossier | Page servie | État au 2026-12-23 |
|---|---|---|---|
| R0 | [r0-accueil](r0-accueil/README.md) | accueil | voir le dossier |
| R7 constructeur | [renault](r7-constructeurs/renault/00-existant.md) | `/constructeurs/renault-140.html` | texte proposé, non publié |
| R8 véhicule | [renault / clio-iii](r8-vehicules/renault/clio-iii/00-existant.md) | `/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html` | texte proposé, non publié |

- Clio III, page modèle : `/constructeurs/renault-140/clio-iii-140004.html` répond 410, mais
  `/blog-pieces-auto/auto/renault/clio-iii` est servie et indexable. Sort de cette page : décision de
  Marwane, non prise. Détail dans le [dossier](r8-vehicules/renault/clio-iii/00-existant.md).
- R7 : `r7-constructeurs/<marque>/`. Un dossier par marque.
- R8 : `r8-vehicules/<marque>/<modele>/`. Un dossier par modèle, une partie par motorisation, car
  chaque page R8 présente une seule motorisation.
