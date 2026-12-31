# Format — SÉQUENCES-COURTES

> **Mode** : SHORT | **Plateformes** : TikTok / Reels / Shorts / FB Reels | **Durée cible** : 25-40 s | **Aspect** : 9:16

## Promesse éditoriale

« Une question, puis sa réponse en quelques séquences minutées. »

Format générique des courts qu'aucun format fixe ne rend sans inventer de contenu : une suite d'étapes (voyant d'huile :
par où commencer), des critères comparés (deux filtres identiques), les rôles des éléments d'un schéma (les clapets d'un
filtre vissé). Le nombre de séquences et leur durée viennent du script.

## Structure narrative (séquences libres)

| # | Séquence | Durée | Contenu |
|---|---|---|---|
| 1 | **Question** | 3 s | la question du court, texte à l'écran court ; visuel facultatif |
| 2 | **Identité** | 4-6 s | « Moi, c'est Fafa, le mécano expert automobile d'AutoMecanik. » + premier élément de réponse |
| 3 à n-1 | **Réponse** | 6-13 s chacune | une étape, un critère ou un rôle par séquence ; plusieurs textes à l'écran possibles |
| n | **Destination** | 4-6 s | la page AutoMecanik qui prolonge la réponse, sans prix ni promo |

**Disclaimer overlay** : « Conseil informatif. Diagnostic à confirmer selon véhicule. Fafa est un mécano IA. »

## Composition Remotion (V2)

`SequencesCourtes.tsx` (1080×1920, 30fps ; durée = fin de la dernière séquence, `calculateMetadata`,
`compositions/index.tsx`)

Deux jeux de champs, à ne pas confondre :

- **à écrire** : `compositionProps` de la requête, contrôlé par `services/remotion-renderer/src/types/short.ts`. Schéma strict :
  un champ inconnu est refusé, `imageUrl`, `audioUrl` et `brandName` compris ;
- **résolus** : `imageFile`, `videoFile` et `imageSize`, posés par `src/lib/short-media.ts` après contrôle du manifeste privé.
  Ils ne s'écrivent jamais dans un script.

```typescript
interface PlanCourt {
  startSec: number;     // début inclus ; les plans se suivent sans trou ni recouvrement
  endSec: number;       // fin exclue
  title?: string;
  items?: string[];     // textes apparus l'un après l'autre et conservés ; refusés s'ils ne tiennent pas
  warning?: string;     // avertissement limité au plan (disclaimer `overlay_segment`)
  imageKey?: string;    // clé d'un PNG du manifeste privé, jamais une adresse
  videoKey?: string;    // clé d'un MP4 du manifeste, muet, 30 images/s, de la durée exacte du plan ; pas avec imageKey
  focus?: { x: number; y: number; width: number; height: number; zoom?: number }; // détail de l'image, voir ci-dessous
}
type Props = { sequences: PlanCourt[]; disclaimer?: string };
```

Constaté dans le code de la composition ; « (test) » marque ce que vérifie le test de rendu
`services/remotion-renderer/test/sequences-courtes.render.test.ts` (`npm test` dans le service) :

- Aucune valeur de démonstration : sans séquence valide, le rendu échoue avec un message explicite (test).
- Les séquences sont triées par `startSec` ; entre deux séquences, seuls la marque et le bandeau restent à l'écran (test
  pour l'ordre et la séquence affichée).
- Les textes d'une séquence apparaissent à intervalles égaux sur sa durée (après l'arrêt du repère quand il y en a un) : le premier au début, le dernier
  à `(n-1)/n` de la séquence.
- La durée est la fin de la dernière séquence (test) ; `durationSecs` de la requête ne la fixe pas.
- Le rendu par ce contrat est muet : aucune voix n'est encore admise. Un script à voix ne se déclare pas rendu par ce chemin.
- `test/sequences-mp4.test.ts` et `test/focus.test.ts` mesurent un repère dans le MP4 décodé et refusent une version figée.

## Montrer un détail

Choisir le support le plus simple qui répond à la question, dans cet ordre. À résultat égal, garder le premier.

1. **Photo fixe** : la pièce entière suffit à répondre.
2. **Repère fixe**, `focus` avec `zoom: 1` : la photo contient plusieurs zones possibles, ou manque de pixels.
3. **Repère avec rapprochement**, `focus` avec `zoom` de 1 à 3 : le détail est trop petit sur un téléphone et la photo a
   assez de pixels.
4. **Comparaison alignée** : une seule image, les deux pièces dans le même cadre, gardée sur tous les plans comparés ; le
   repère passe de l'une à l'autre. Préférée à deux images séparées, qui demandent de se souvenir de la première.
5. **Clip préparé** (`videoKey`) : seulement si la profondeur ou un mouvement porte la réponse.

Fiche du repère :

| Point | Règle |
|---|---|
| Position initiale | la pièce entière, 1 s |
| Trajectoire | rapprochement 1 s vers le détail, trait tracé en 0,5 s, puis **arrêt** ; le titre et le texte n'arrivent qu'à 2,5 s, pour ne pas donner la réponse avant le trait |
| Variables | rectangle du détail en parts de l'image (0 à 1) et `zoom` |
| À préserver | géométrie de la pièce, avertissement et mention hors du cadre de l'image, une seule zone par plan |
| Lecture | 2 s à pleine opacité pour le titre et pour chaque texte, fondu non compté. Minimum : 4,9 s pour un texte d'une ligne, 6 s sur deux lignes, 7,5 s sur trois ; 7,3 s pour deux textes d'une ligne. Seules les lignes des `items` comptent, pas celles du titre |
| Refus automatique | `zoom` au-delà des pixels de la photo, trait coupé par le bord, plan trop court pour ses lignes, détail sans image |
| Refus en relecture | trait qui touche une autre pièce, à regarder sur chaque plan à repère ; plan comparé laissé sans repère ; détail non reconnaissable ; photo agrandie. Le contrôle ne voit que le `zoom` : à `zoom: 1`, une photo plus petite que son cadre de 900×640 est agrandie sans refus |
| Solution fixe | `zoom: 1`, ou demander une photo plus nette |
| Limite | un détail visible ne prouve jamais une compatibilité : le dernier plan renvoie au véhicule |
| Origine | méthode réécrite depuis Video ShotCraft (`scan-bracket-sweep`, `before-after-slider-scrub`, Apache-2.0) ; aucun code ni média repris |

Exemple, un canal d'air sur la tranche d'un disque :

```json
{ "startSec": 3, "endSec": 9, "title": "Ventilé", "imageKey": "disque-ventile",
  "items": ["Des canaux d'air dans son épaisseur"],
  "focus": { "x": 0.36, "y": 0.31, "width": 0.14, "height": 0.25, "zoom": 1 } }
```

## Exemples Fafa V2+

- Voyant d'huile allumé : faut-il changer le filtre ? (étapes de la notice)
- Deux filtres identiques sont-ils interchangeables ? (critères comparés)
- À quoi servent les clapets d'un filtre vissé ? (rôles d'un schéma)

## Gates critiques

- **G1 Truth** : chaque texte à l'écran qui affirme un fait est un claim rattaché à une preuve. Sans preuve rattachée ou sans `status` `verified`, chaque claim hors `procedure` et `safety` compte (pas de ratio) : un seul suffit au FAIL.
- **G2 Safety** : une étape de notice ou un geste d'atelier est un claim `procedure` ou `safety` → validation humaine obligatoire (G2 : un seul claim sans `validatedBy` = FAIL).
- **G3 Brand** : aucun prix, aucune promo. La dernière séquence nomme une destination, pas une offre.
- **G4 Platform** : le code lit la plage de `brief.type`, `short` = 15-60 s élargie de 10 % (13,5-66 s) ; la durée cible 25-40 s est éditoriale, aucune gate ne la mesure.
- **G6 `visual_role`** : un schéma ou un pictogramme illustre un principe, jamais l'état d'une pièce du client.

## Voir aussi

- Skill `[[fafa-script-generator]]`
- Skill `[[fafa-remotion-template-planner]]`
- `formats/piece-expliquee.md` (sibling)
- `formats/symptome-3-causes.md` (sibling)
