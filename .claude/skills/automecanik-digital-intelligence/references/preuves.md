# Preuves — qualifier, compter, distinguer

## Ce que l'on enregistre pour chaque source

URL, titre, éditeur, domaine, groupe d'indépendance, type, date de lecture (UTC), état
`robots.txt`, statut HTTP, empreinte sha256, acquisition ([collecte](collecte.md)), droits connus,
et le **passage court** (une ou deux phrases mot pour mot) par affirmation appuyée. Rien d'autre
du texte d'un tiers.

## Compter les domaines indépendants (décisions 33, 34)

- Un fait de sécurité, de diagnostic ou chiffré n'entre dans un texte qu'avec **deux domaines
  indépendants** ; tout autre fait suit la même règle. Sinon `a_confirmer` : un fait général ou
  une valeur chiffrée à une seule source reste hors du texte ; une précaution de sécurité à une
  seule source reste dans le texte, attribuée à sa source, et part au 11 (décision de Marwane du 2026-12-12, 00:30 heure de Paris).
- Un même éditeur ou groupe (marques d'un même équipementier, filiales, sites pays) = un domaine.
  Une traduction, un miroir, un PDF et sa page HTML, une citation ou une reprise = la source
  d'origine, un seul domaine. Vérifier les quasi-copies (comparaison de texte) avant de compter.
- Une encyclopédie collaborative sert de corroboration, jamais de second domaine seule si
  l'allowlist RAW le précise.
- Le texte d'origine écrit à la main par Marwane, tracé comme tel (article d'origine, « expertise du
  fondateur »), compte pour un domaine (décision 47). Un texte collé dans une session n'en hérite
  pas : sans auteur et origine établis dans le dossier, il est une `soumission_manuelle` qui ne
  compte pour aucun domaine ; ses affirmations se sourcent comme les autres.
- Un domaine absent de l'allowlist RAW se lit sans capture (citation par URL et passage court) et
  part en proposition d'admission ; il ne compte pour aucun domaine avant son admission. Un domaine
  `deny` n'est jamais lu (décision 276). « Admis » = inscrit `allow` dans
  `manifests/ingestion-allowlist.yaml` ; l'admission « citation seule » d'un domaine qui ne se
  capture pas (eur-lex, iso.org) se décide à part par le 09 (décision de l'owner du 2026-12-12, 00:48 heure de Paris).
- Une source primaire seule (notice constructeur, norme, texte réglementaire) ne suffit pas : le
  fait reste `a_confirmer` jusqu'à un second domaine (décision 33).
- Valeurs divergentes entre deux sources = contradiction : `a_confirmer`, consignée sans trancher.
- Pas de second domaine : la recherche s'élargit par paliers, sans plafond (décision 34) ; l'absence
  se dit, elle ne se comble pas.

## Nature de ce qui est lu

| Nature | Traitement |
|---|---|
| fait technique sourcé | candidat à la table, règle des deux domaines |
| règle propre à un véhicule ou à un montage | vaut pour ce montage, jamais généralisée |
| recommandation d'un fabricant | attribuée, pas présentée comme une loi |
| témoignage (forum, avis, vidéo) | **observation** : nourrit une question, jamais un fait |
| opinion, hypothèse | hors table |
| chiffre promotionnel (« 70 % », « 500 000 cycles ») | à prouver comme un chiffre ; sinon écarté |
| popularité (vues, likes, partages) | signal d'intérêt, jamais une preuve de fiabilité |

## Statuts de la table

`retenu` (règle satisfaite) · `a_confirmer` (source unique, contradiction ou valeur
non vérifiée) · `ecarte` (affirmation servie ou trouvée sans preuve). Une affirmation non étayée ne
bloque qu'elle-même.

## Dépôt

RAW par PR en brouillon, ajout seul, sous `sources/web-research/<slug>/` :
`<méthode>-<AAAAMMJJ>-source-index.json` et `…-extraction-report.json`, puis
`python3 _scripts/regen-manifests.py --fix`. Un index de provenance n'est ni une source active,
ni un niveau de vérité, ni un droit de publication.
