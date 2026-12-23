# Images par bloc : pages R1 et R3 d'une gamme

Complète le §6 de [medias.md](medias.md), qui décide s'il faut un média et contrôle les droits.
Cette page dit quelle image montrer, où la trouver et quand la refuser. Une prise sert à la page
et à la vidéo.

## 1. Aucun véhicule sur une page gamme

Décision de Marwane, 23 décembre 2026, 20:01 UTC : « sur une page gamme on ne montre pas un
véhicule ».

- R1 et R3 montrent la pièce, ses détails, son contenu livré, le geste, le défaut ou le voyant.
- Ni voiture, ni habitacle, ni compartiment moteur reconnaissable. Aucun modèle dans la légende
  ou le texte alternatif, aucune référence présentée comme celle d'un modèle.
- Les cartes du sélecteur et des véhicules compatibles ne sont pas des images de bloc : cette
  règle ne les change pas. Les photos de véhicules vont sur les pages véhicules (R8).
- Un geste se cadre serré sur la pièce et les mains. Le véhicule de la prise se note dans le
  dossier privé, jamais dans la page. Si le geste ne se comprend qu'avec le véhicule, garder le texte.

## 2. Quelle image pour quel bloc

Partir de la question du lecteur, écrite en une phrase depuis le texte validé du bloc.

| Type | L'image montre | Elle ne prouve pas |
|---|---|---|
| Pièce | la vraie pièce, son type, sa face utile | la compatibilité |
| Contenu livré | toutes les pièces de la boîte, à plat | le contenu des autres références |
| Démontage | la zone à regarder, l'ancien joint | l'emplacement sur un autre montage |
| Remontage | un seul geste, la main et la pièce | le couple ou le nombre de tours |
| Panne | le signe visible, en gros plan | la cause |
| Voyant | le symbole, dessiné par la page | la panne |
| Intervalle | rien : l'échéance est une donnée de la page | |
| Diagnostic | le constat et le point à contrôler | le résultat du contrôle |
| Erreur à éviter | le bon et le mauvais état côte à côte | |

Une image par question, sans quota par page. Ne pas répéter la même vue dans deux blocs d'une page.

## 3. Où chercher, dans cet ordre

1. **Le catalogue** : `pieces_media_img` donne le dossier et le nom, le bucket `rack-images` le
   fichier. Lecture seule. Prendre une pièce affichée à la vente et vérifier que le fichier existe :
   la table cite aussi des fichiers absents.
2. **Nos propres prises**, en photo et en vidéo pendant la même séance.
3. **Une photo sous licence libre**, avec auteur, licence et adresse notés.
4. **Un schéma ou un symbole dessiné**, si une photo ne peut pas montrer le détail.
5. **Une image générée**, en illustration signalée seulement (§6, étape 5 de medias.md). Jamais
   pour une pièce vendue, un geste ou une panne.

Conditions générales TecAlliance (GTC 3.2, version du 1er avril 2026, §2.1.2.5 à 2.1.2.9) : une image du
catalogue s'utilise seulement avec l'article concerné, réellement vendu, avec sa marque et sa référence.
Elle convient à une fiche produit. Détourée ou sans marque dans un guide R1 ou R3 : non.
Le contrat propre à AutoMecanik n'a pas été vérifié ; il prime s'il dit autre chose.

Avant de retenir une photo, prouver que la pièce montrée est bien celle de la gamme, et écrire cette
preuve à côté du fichier : titre ou référence qui nomme la pièce, emplacement visible, forme. Un titre
vague ne suffit pas, une ressemblance non plus : sans preuve, la photo est refusée.
Exemples refusés le 23 décembre 2026 : un filtre d'habitacle classé « filtre à air » par sa source, et
une photo « Air Filter Change » où Marwane a reconnu un filtre d'habitacle.

Avoir une photo de fabricant dans le catalogue ne prouve pas le droit de l'utiliser dans un guide.
Sans droit établi pour cet usage : `droits: inconnus`, aucune publication. Respecter les refus déjà
notés pour une marque ou une figure.

Relevé du 23 décembre 2026 sur le filtre à huile, à refaire pour chaque gamme : les fichiers
MANN-FILTER font environ 1000 px, les autres marques vues entre 300 et 600 px.

## 4. Regarder avant de choisir

Étudier au moins trois images réelles de la même pièce, chez des fabricants ou dans des tutoriels.
Noter ce qui ne change jamais (joint, filetage, trous, sens) et ce qui varie selon la référence.
Reprendre un principe de cadrage, jamais l'image.

Étudier aussi les vidéos de la gamme avant de choisir les images : demande de Marwane, 23 décembre
2026, 19:37 et 20:51 UTC. Le relevé unique est `01-videos.md`, décrit dans `gabarit-dossier.md` et au
§2 de `gamme.md` ; ne pas en tenir un second ici. En tirer un plan par bloc : geste, cadrage, moment.
L'analyse suit `workspaces/marketing/.claude/skills/creative-pattern-extractor/SKILL.md`.

Une image tirée d'une vidéo n'est permise que si la page de la vidéo affiche une licence Creative
Commons qui autorise l'usage commercial et si la chaîne est l'auteur des images. Noter l'adresse, le
moment, la licence et la date ; citer l'auteur ; ne garder ni texte incrusté, ni logo, ni visage.
Accord de Marwane, 23 décembre 2026, 21:03 UTC : exception à la règle vidéo pour cette seule licence.
Pour toute autre vidéo, reprendre l'idée du plan, jamais l'image.

- Fond blanc, lumière douce, pièce entière, reflet léger.
- Face utile tournée vers le lecteur, par exemple le joint et le filetage d'un filtre vissé.
- Un gros plan par explication. Les repères numérotés sont écrits par la page.
- Même fond, même angle et même échelle pour les pièces comparées.
- Pièces neuves dans un bloc « types » ou « choisir » (Marwane, 23 décembre 2026, 20:58 UTC). Une pièce
  usagée ne se montre que dans les blocs panne, usure, démontage ou comparaison avec l'ancienne.
- Largeur d'origine au moins égale à la largeur affichée ; sinon chercher un autre fichier.

## 5. Refuser

- Véhicule visible ou nommé sur une page gamme.
- Pièce d'une autre gamme, ou pièce dont la gamme n'est pas prouvée.
- Photo d'ambiance : garage, mécanicien souriant, outils sans rapport avec le geste.
- Prix, délai, couple, avis ou consigne ajoutés dans l'image. La marque imprimée sur la pièce
  réelle reste acceptable.
- Pièce impossible : papier plissé visible sur un filtre vissé fermé, joint absent, filetage faux.
- Texte étranger lisible, filigrane, compteur en miles.
- Photos d'une même page aux fonds, lumières ou échelles disparates.
- Origine, auteur ou droits inconnus.

## 6. Légende et texte alternatif

- Relire avec `.claude/prompts/_shared/editorial-review.md`.
- La légende apporte un fait du bloc ou un repère. Elle ne commente pas la photo.
- Le texte alternatif décrit ce qui est visible, sans mots-clés ajoutés.
- Couleurs, polices et rayons : `packages/design-tokens/src/tokens.json`.

## 7. Même prise pour la vidéo

Prendre chaque vue en large et en vertical, puis filmer le geste cinq secondes. Un plan montre un
seul geste. La pièce apparaît dès la première seconde. La vidéo d'une gamme suit la règle du §1.
Le script et les contrôles suivent les skills de `workspaces/marketing/.claude/skills/`.

## 8. Champs à ajouter à la liste `json medias`

`type` (§2), `vehiculeVisible` (booléen), `vehiculePrise` (privé), `provenance` (catalogue, prise,
libre, schema, generee), `referencesReelles` (trois au moins), `auteur`, `licence`,
`nePasConclure`, `reemploiVideo`, `preuvePiece` (ce qui prouve que c'est la pièce de la gamme).

`verifier-medias.mjs` refuse un média R1 ou R3 si `vehiculeVisible` n'est pas `false`, si `type` ou
`provenance` manque, si `preuvePiece` est vide, si moins de trois références réelles sont notées, ou
si `provenance` vaut `generee` pour les types pièce, contenu livré, démontage, remontage ou panne.
Une licence libre exige `auteur` et `licence`.

## 9. Avant de montrer à Marwane

Rendu dans la page avec son vrai contenu, en 1440 et 390 px, regardé image par image. Dire la
source de chaque image, ses droits et ce qui reste à photographier. Son accord sur un style ne vaut
ni accord de droits ni mise en ligne.
