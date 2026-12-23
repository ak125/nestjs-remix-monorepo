# Pages communes et pages véhicules : index

Un dossier par page ou par modèle, à un seul endroit. Les gammes (R1, R3) restent dans
[`docs/gammes/`](../gammes/README.md), dont les règles s'appliquent ici : dépôt public, preuves dans
RAW, faits admis dans le WIKI, code et maquettes cités par numéro de PR. Les noms de fichiers sont
ceux du [gabarit](../../.claude/skills/automecanik-digital-intelligence/references/gabarit-dossier.md).

| Rôle | Dossier | Page servie | État au 2026-12-23 |
|---|---|---|---|
| R0 | [r0-accueil](r0-accueil/README.md) | accueil | voir le dossier |
| R7 constructeur | [renault](r7-constructeurs/renault/00-existant.md) | `/constructeurs/renault-140.html` | texte proposé, non publié |
| R7 constructeur | [peugeot](r7-constructeurs/peugeot/00-existant.md) | `/constructeurs/peugeot-128.html` | texte proposé, non publié |
| R8 véhicule | [renault / clio-iii](r8-vehicules/renault/clio-iii/00-existant.md) | `/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html` | texte proposé, non publié |
| R8 véhicule | [peugeot / 206](r8-vehicules/peugeot/206/00-existant.md) | `/constructeurs/peugeot-128/206-128014/1-1-i-9465.html` | texte proposé, non publié |
| R8 véhicule | [peugeot / 207](r8-vehicules/peugeot/207/00-existant.md) | `/constructeurs/peugeot-128/207-128018/1-6-hdi-33261.html` | texte proposé, non publié |

- Clio III, page modèle : `/constructeurs/renault-140/clio-iii-140004.html` répond 410, mais
  `/blog-pieces-auto/auto/renault/clio-iii` est servie et indexable. Sort de cette page : décision de
  Marwane, non prise. Détail dans le [dossier](r8-vehicules/renault/clio-iii/00-existant.md).
- 206 et 207, pages modèles : 410 sous `/constructeurs/`, mais `/blog-pieces-auto/auto/peugeot`,
  `/blog-pieces-auto/auto/peugeot/206` et `/blog-pieces-auto/auto/peugeot/207` sont servies et
  indexables. Celle nommée « 206 » affiche une 206+ sans motorisation. Sort de ces pages : décision
  de Marwane, non prise.
- R7 : `r7-constructeurs/<marque>/`. Un dossier par marque.
- R8 : `r8-vehicules/<marque>/<modele>/`. Un dossier par modèle, une partie par motorisation, car
  chaque page R8 présente une seule motorisation.
