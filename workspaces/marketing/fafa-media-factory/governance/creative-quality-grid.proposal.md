# Grille de qualité publicitaire des vidéos R0

> **Statut : PROPOSÉ, non en vigueur, à valider par Marwane.**
> Proposition du département 08 (mandat IV, 12 déc. 2026). Aucun code ne lit ce fichier et aucun contrôle n'en dépend.

## Objet

Noter la qualité publicitaire d'une vidéo R0 rendue (accueil du site, rôle global). Les contrôles existants vérifient la
conformité et la technique ; aucun ne dit si la vidéo est bonne.

## Grille (total 100)

| Critère | Points | Question posée à l'évaluateur |
|---|---:|---|
| Impact des premières secondes | 15 | L'ouverture donne-t-elle envie de rester ? |
| Qualité visuelle | 15 | Image, lumière, cadrage et animation sont-ils au niveau d'une publicité ? |
| Originalité | 10 | La vidéo se distingue-t-elle, sans reprendre l'expression d'une source ? |
| Compréhension de la proposition de valeur | 15 | Comprend-on ce que fait AutoMecanik, et pour qui ? |
| Crédibilité automobile | 10 | Pièces, gestes et vocabulaire sont-ils justes pour un professionnel ? |
| Cohérence de marque | 10 | Charte, ton et persona Fafa sont-ils respectés ? |
| Potentiel de conversion | 10 | La suite à donner est-elle claire, sans promesse ni urgence ? |
| Qualité sonore | 5 | Voix, mixage et musique sont-ils nets et bien dosés ? |
| Expérience mobile | 5 | La vidéo se lit-elle sur un téléphone, y compris sans le son ? |
| Performance technique | 5 | Poids, format et lecture conviennent-ils à la page d'accueil ? |
| **Total** | **100** | |

## Règles proposées

1. **Le producteur ne se note pas lui-même.** La personne ou l'agent qui a écrit, monté ou rendu la vidéo ne remplit pas la grille.
2. **Les contrôles techniques ne remplacent pas cette note.** Un MP4 dont tous les contrôles techniques sont verts et que personne
   n'a noté reste `NOT_ASSESSED`.
3. **La note porte sur le rendu visionné en entier.** Elle cite l'empreinte SHA-256 du fichier, l'évaluateur et la date. Une nouvelle
   version se note à nouveau.
4. **Une note ne lève aucun refus.** Une gate en FAIL ou une affirmation non prouvée arrête la vidéo, quelle que soit la note.
5. **Le potentiel de conversion est un jugement avant diffusion**, pas une mesure. Aucun chiffre de vente n'en découle.

## Trois décisions séparées

Aucune n'entraîne la suivante. Les champs cités existent déjà dans `approval-record.schema.json` ; cette proposition ne les change pas.

| Décision | Porte sur | Champ existant |
|---|---|---|
| Approbation du contenu | script, affirmations, sources | `content_approved` |
| Approbation du rendu | le fichier vidéo, par son empreinte | `render_approved` |
| Autorisation de publication | la mise en ligne, sur un support nommé | `publish_approved` |

## À décider par Marwane

- Adopter ou non cette grille et ses pondérations.
- Qui note, et combien d'évaluateurs.
- La note minimale, et un éventuel minimum par critère. Aucun seuil n'est proposé ici.
- L'endroit où la note est consignée.
