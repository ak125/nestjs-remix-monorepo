# Contenu proposé — R8 Renault Clio III

Brouillon du 2026-12-23, non publié. Il se place dans le rendu réel de la 86 ch,
gardé par Marwane le 2026-12-23 comme base des pages véhicule (PR #2224, brouillon). Les renvois
S1 à S7 sont en fin de fichier.

## 1.5 dCi 86 ch (type 19052)

### Balises

Changer un titre, une description ou un H1 servi demande l'accord de Marwane.

| Balise | Servie | Proposée |
|---|---|---|
| Titre | « Pièces RENAULT CLIO III 1.5 dCi à prix discount » | « Pièces Renault Clio III 1.5 dCi 86 ch (2005-2012) \| AutoMecanik » |
| Description | « Catalogue pièces détachées pour RENAULT CLIO III 1.5 dCi 86 ch de 2005 à 2012 neuves et équipements » | « Pièces pour Renault Clio III 1.5 dCi 86 ch diesel, de 2005 à 2012 : filtres, freinage, distribution, embrayage. Vérifiez les critères de montage sur chaque pièce. » |
| H1 | « RENAULT CLIO III 1.5 dCi 86 ch de 2005 à 2012 » | inchangé ; la maquette garde ce texte |

### Votre véhicule

Vous consultez les pièces de la Renault Clio III 1.5 dCi 86 ch, un diesel à trois ou cinq portes, produit de 2005 à 2012. Ce n'est pas votre voiture ? Utilisez « Changer de véhicule » en haut de la page.
<!-- S1. « Changer de véhicule » existe dans la maquette, pas sur la page servie. -->

### Préparer mon entretien

Ne vous fiez pas à un kilométrage trouvé pour « une Clio 3 ». Les intervalles de révision varient selon le modèle et le moteur. Suivez le carnet d'entretien de votre voiture. S'il manque, demandez à un garagiste les opérations prévues pour votre version.
<!-- S2 et S6 pour la variation. Carnet et garagiste : simple renvoi. -->

Pour une révision, commencez par les quatre filtres : huile, air, carburant et habitacle.
<!-- Les quatre gammes sont dans le catalogue de la page servie (S1). -->

### Questions fréquentes

Textes rendus par la PR #2224 (brouillon, tête `203b2207c8`), gardés par Marwane le 2026-12-23. Ces trois questions s'affichent sur toutes les pages véhicule : le nom du véhicule vient des données. Sans balisage FAQ (contrat R8). Le rendu ajoute à la première réponse « La notice Renault de la Clio III y renvoie » ; cette phrase, à une seule source, est retirée ici le 2026-12-24 et reste à retirer dans #2224.

**Où trouver la périodicité des révisions de votre Renault Clio III ?** Dans le carnet d'entretien de la voiture.
<!-- Simple renvoi. -->

**Où trouver la référence de votre pièce actuelle ?** Sur la pièce, sur sa boîte ou sur la facture de la dernière intervention. Saisissez-la dans la recherche générale du site, puis vérifiez que la pièce est bien proposée pour votre Renault Clio III.
<!-- « recherche générale du site » est un lien vers la recherche, en nofollow. -->

**Où lire le numéro d'identification de votre Renault Clio III ?** Au champ E de la carte grise. Donnez-le à notre service client si vous hésitez sur les restrictions d'une pièce.
<!-- S4, S7. La page servie donne déjà le même repère. -->

## Retiré du premier brouillon

| Passage | Raison |
|---|---|
| « Est-ce bien votre Clio ? », 63 ou 65 kW, 86 ou 88 ch, renvoi vers le break | décision du 21 déc. 2026 : pas d'hésitation entre deux versions en R8 ; le repère P.2 passe en [R7](../../../r7-constructeurs/renault/04-contenu.md) |
| « Les pièces de la 106 ch vont-elles sur la 86 ch ? » | même décision |
| « Cette page correspond à 63 kW » | des codes rattachés à ce type portent 62 kW (S5) |

## Hors du texte, à confirmer

Règle P52 du journal des principes, appliquée le 2026-12-24 : un fait qui n'a qu'une source sort du texte
et reste ici. Les sites d'un même groupe comptent pour une seule source.

| Fait | Source | Deuxième source cherchée |
|---|---|---|
| Les intervalles varient aussi selon l'année du véhicule | S2 | S6 confirme le modèle et le moteur, pas l'année |
| Concessionnaire Renault et espace My Renault donnent les intervalles | S2 | aucune : ces services sont ceux du constructeur |
| La notice de la Clio III renvoie au carnet | S3 | sans objet : le texte garde un simple renvoi |


## Sources et réserves

- S1. Catalogue AutoMecanik et page servie, lus le 2026-12-23. À confirmer chez le constructeur (décision 159).
- S2. Renault, [« Comment puis-je connaître les intervalles de révision de mon véhicule ? »](https://www.renault.fr/faq/apres-vente/intervalles-revision.html), lue le 2026-12-23. Absente de RAW.
- S3. Renault, [notice Clio III phase 1, 747-9](https://www.user-manual.renault.com/sites/renault/files/Clio_3_Ph1_-_747-9_FRA.pdf), lue le 2026-12-23, SHA-256 `fa308ccfa2e7891dfdd3da5afa3dfdd947481d11672cd24db78fc52d8c5b3468`. Absente de RAW. Elle couvre la phase 1 ; notice de la phase 2 à trouver.
- S4. Directive 1999/37/CE, annexe I, champ E, version d'origine, [EUR-Lex](https://eur-lex.europa.eu/legal-content/FR/TXT/HTML/?uri=CELEX:31999L0037), lue le 2026-12-23. Absente de RAW.
- S5. Relevé de la PR #2224, `docs/audit/maquette-r8-clio-iii-20261120/README.md`.
- S6. Haynes, [huile et filtre](https://us.haynes.com/blogs/tips-tutorials/change-engine-oil-and-filter), lue le 2026-12-24 (SHA-256 `67dc65ca07ec380e23ff284fcf3c721dfd90d124f81f83674fb7cb348344854c`) : la réponse change selon la voiture et le moteur.
- S7. Codes Rousseau, éditeur de manuels de conduite, [« Comment lire une carte grise »](https://public.codesrousseau.fr/conseils-pratiques/1155-comment-lire-une-carte-grise-comprendre-chaque-champ-du-certificat-dimmatriculation.html), lue le 2026-12-24 (SHA-256 `07457db9c5e23fe31f63f3c2a65bf6e287e59d746981f4882b5b99c7013d38e1`) : champ E.
- Volontairement absents : kilométrages, contenance et norme d'huile, couples de serrage, différences de turbo, d'injecteurs ou de volant moteur.
- À confirmer : l'appellation « dCi 85 », souvent employée pour cette version, n'a pas de source constructeur archivée.
