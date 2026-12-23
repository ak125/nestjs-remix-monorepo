# Médias : recherche, conception, production

Trois modes distincts ; la mission fixe le mode (SKILL.md §2). Une collecte seule ne déclenche
jamais de production. Contenu accepté, rendu accepté et publication autorisée sont trois étapes
distinctes ; la publication revient à Marwane, toujours.

Les responsabilités des §3 à 5 suivent IX-3 (#2361 en revue). Aucune habilitation supplémentaire.

## 1. Les trois modes

| Mode | Fait | Sortie | Ne fait pas |
|---|---|---|---|
| Recherche et analyse | lit les médias existants (site, concurrents, vidéos, réseaux) | rapport : ce que montre chaque média, sa source, ses droits, sa qualité, le besoin couvert | aucun brief, aucun rendu ; schémas seulement, jamais de texte ou de média repris (décision 42) |
| Conception | brief, script, storyboard | fichiers dans le dossier de mission | aucun rendu, aucune publication |
| Production | rend le média : image, vidéo, carrousel, autre média original | fichiers rendus en DEV, manifeste (outil, commit, entrées, empreintes sha256), revue « marque », non publiés | aucune publication, aucun appel payant, aucune installation |

Production : seulement si le mandat l'autorise. La session va jusqu'au fichier rendu quand un
outil existant le permet ; elle ne s'arrête pas au brief par prudence. Pour une capacité payante,
à installer ou non prouvée, la mission s'arrête au mode conception et écrit le motif.

## 2. Capacités existantes (relevé du 2026-12-12, à revérifier avant usage)

Niveaux selon `capability-acceptance` (L0 documentée … L4 opérationnelle). Renvoi, pas copie.

| Capacité | Où | Niveau prouvé | Usage par le skill |
|---|---|---|---|
| Rendu vidéo Remotion | `services/remotion-renderer/` (compositions sous `src/compositions/`) | L3 pour un rendu local en DEV, attesté par `workspaces/marketing/fafa-media-factory/manifests/renders/fafa-plaquettes-frein-001.json` (MP4 muet 38 s, 9:16, empreinte notée) ; service HTTP non servi en DEV | production vidéo par rendu local, sans installation : dépendances absentes ⇒ conception, motif écrit. Corrections ouvertes à vérifier avant usage : #2345 (commande de rendu), #2353 (texte dit et texte affiché) |
| Fabrique média du backend | `backend/src/modules/media-factory/`, drapeau `MEDIA_FACTORY_ENABLED` (`media-factory.flag.ts`, éteint par défaut) | L1, module non chargé en DEV (drapeau absent) ; tests unitaires présents | lire seulement ; ne jamais activer le drapeau (GO de Marwane) |
| Voix de synthèse | `media-factory/services/tts.service.ts` (Azure Speech, clé requise) | payant, non prouvé | hors production ; rendu muet à la place, comme le précédent ci-dessus |
| Générateurs d'images ou de vidéos externes | `workspaces/marketing/fafa-media-factory/prompts/higgsfield/` | payant (crédits), connecteur en lecture seule | conception seulement (prompts), jamais d'appel |
| Images fixes et carrousels | aucun chemin dédié ; candidats existants : image fixe d'une composition Remotion, capture d'un rendu HTML par Playwright (déjà présent dans le dépôt) | non prouvé (L0) | la mission autorisée essaie le candidat en DEV sans installation : réussi ⇒ preuve et fichiers ; échoué ⇒ conception, motif écrit |
| Skills de la fabrique | `workspaces/marketing/.claude/skills/` : `creative-pattern-extractor` (analyse), `fafa-script-generator` (script), `fafa-remotion-template-planner` (composition et charge de rendu), `fafa-video-prompt-builder` (prompts), `fafa-brand-safety-reviewer` (gates G1–G7) | L0 (instructions) ; chargés depuis `workspaces/marketing/` | lire le SKILL.md concerné et le suivre, ne pas le recopier |
| Gates vidéo | `backend/src/modules/media-factory/services/video-gates.service.ts` | L1 (tests unitaires présents) | revue par `fafa-brand-safety-reviewer`, verdict proposé, jamais un drapeau d'approbation |
| Contrôle « marque » (décision 45) | `backend/src/modules/marketing/services/brand-compliance-gate.service.ts`, règles en table `__marketing_brand_rules` | L1 (module chargé) ; nombre de règles en base non relu | tout média produit le passe avant présentation ; non exécutable ⇒ le dire, revue G1–G7 à la place |
| Design system | `packages/design-tokens/` (`@fafa/design-tokens`, consommé par le frontend), skill `frontend-design` | L1 | couleurs, typographie et gabarits des visuels ; aucun token inventé |
| Pilotage vidéo du 08 | skill `automecanik-video` (greffon, hors dépôt) | L0 | brief et dossier vidéo du 08 |

## 3. Images

Départements : le 06 exprime le besoin ; le 08 produit les images éditoriales et générées et tient
inventaire, sources et fichiers ; le 07 garde emplacements, prompts et écran `admin.r1-images`
(décision 316). Droits : le 10 fournit ceux des images fournisseurs, le 18 les qualifie, le 08 tient
le registre (décision 319).

- Analyser des images existantes, pas seulement écrire des prompts. Pour chaque image : ce
  qu'elle montre, le besoin, la source, la provenance, les droits, l'usage prévu, la qualité.
- Images produit : celles des pièces vendues sur le site (décision 165), voie d'import existante.
- Une image générée ou composée n'est ni une preuve ni une photo de la pièce ; pas de fausse
  référence visible.
- Charte : contrôle « marque » (décision 45), design tokens, skill `brand-design-system` (greffon).

## 4. Vidéos

- Département 08 ; vidéo courte (30 à 60 s) par gamme promue, script limité aux affirmations à
  deux domaines, forme inspirée des schémas, publication d'abord en YouTube Shorts et sur la page
  de la gamme, validée par Marwane (décision 43).
- Un geste de sécurité montré passe par la qualification du 11.

## 5. Réseaux sociaux

Départements : le 04 tient comptes, calendrier et publications hors vidéo ; le 08, la vidéo et ses
déclinaisons ; le 05 contrôle ; le 09 lit les signaux ; Marwane valide chaque publication (décision
317). Carrousel : produit par le 08, publié par le 04 (décision 318).

- Comptes existants (décision 65). Les réseaux sont des **signaux** (questions, formats, angles) ;
  la popularité ne valide rien.
- Un carrousel ou une maquette de publication rendus restent des fichiers en DEV ; pas de
  hashtag trompeur.
- Schémas d'inspiration, jamais de texte ou de média repris (décision 42).

## 6. Création, amélioration ou revue d’un article R1 ou R3

1. Dès le relevé, retrouver le dossier unique du 06 par `pg_id` Massdoc. Vérifier le
   statut et l’application, jamais par simple homonymie. Distinguer le texte long
   `sg_content`, les widgets `r1s_*`, les sections conseil, les lecteurs et les actifs.
   Une piste lexicale ne prouve aucune demande. Vérifier aussi les droits, les refus,
   les attentes et les versions approuvées. Garder exclus les clichés PURFLUX refusés
   et les figures écartées de FH-004, même recadrés ou dégriffés.
2. Au plan puis à la relecture, partir de la question sourcée et du passage exact.
   Quel détail le lecteur verra-t-il, quelle erreur évitera-t-il, que saura-t-il faire ?
   Comparer au texte seul, donnée structurée et exercice accessible compris. Sans gain,
   lecteur ou preuve suffisante, conserver le texte et préciser ce qui manque. Sinon
   privilégier le réemploi, puis le brief. Un plafond de médias ne crée aucun quota.
3. **R1, sélectionner**. Après le sélecteur, au critère de choix, montrer seulement
   les variantes établies, fixations, côté, dimensions ou contenu livré pertinents.
   Conserver le véhicule, rendre le doute explicite et ne poursuivre vers R2 qu’après
   sélection justifiée. Ni présélection, ni compatibilité déduite d’une photo, ni tutoriel.
4. **R3, contrôler**. Placer le repère près du passage. Séparer observation, hypothèses,
   vérification et limites. Garder les alertes et consignes critiques visibles sans média.
   Ne pas répéter le comparatif R1, imposer l’achat ou généraliser couple, intervalle,
   cause, référence, emplacement ou geste. Préserver #diagnostic-rapide et /diagnostic-auto.
5. **Image**. Photo autorisée de la référence pour le produit vendu. Illustration IA
   générique explicitement signalée seulement. Une seule variante établie suffit pour
   une vue unique. Décrire les indices, le cadrage et les contours à préserver sur mobile.
   Pour un geste ou emplacement, exiger application identifiée, vue large avec repère fixe
   et détail concordant du même montage. Sinon rédiger un brief de prise de vue.
   Aucun compartiment moteur par défaut, coupe fictive ou classement qualitatif supposé.
   Flèches, libellés, dimensions, prix et alertes dans l’interface accessible, jamais
   à la fois exigés et interdits dans le visuel. OG reste hors du corps de l’article.
   Lire [images-par-bloc.md](images-par-bloc.md) : une page R1 ou R3 ne montre aucun véhicule ; « Conserver le véhicule » (étape 3) parle du véhicule sélectionné, jamais d’une photo.
6. **Vidéo**. Justifier ce que révèle la durée, une évolution ou une suite de gestes.
   Montrer le problème, le choix ou geste, le détail décisif, le doute et la suite.
   Écarter les diaporamas décoratifs. Pour chaque scène documenter durée, vue, texte,
   preuve et droits. Affiche, lecture volontaire, commandes, compréhension sans son,
   transcription, sous-titres si paroles, contrôle mobile et texte autonome. Respecter
   le canon Fafa, sans inventer voix ou apparence, et les qualifications du 08 et du 11.
   Examen, conception, production et diffusion conservent leurs accords distincts.

### Contrôle privé avant remise

Dans `00-existant.md`, inventorier les décisions documentées dans un unique bloc
délimité par trois accents graves, ouvert par `json medias` sur la même ligne.
Utiliser une liste JSON. Ne pas réécrire les décisions antérieures. Sans bloc
historique, vérifier manuellement l’existant avant toute proposition.
Passer la liste candidate de même forme sur l’entrée standard, depuis la racine,
à `node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs <dossier>`.
Le contrôle lit aussi `mesures.json`. En l’absence de contrôle exécutable, signaler
la limite et conserver le texte. Lire le résultat pour la relecture et le résumer
dans `06-remise.md`, hors texte public, contrat article et rapport QA strict.

- Par usage renseigner `pg_id`, `role` (R1 ou R3), `section`, `intention`, `application`,
  `question`, `sources` (liste de `{id,version}`), `choix` (texte, image ou video),
  `motif`, `vigilance`, `action` et `test` lecteur. Pour le texte préciser le
  `manque` éventuel. Pour une autre forme non publiée, garder le texte et décrire le brief.
- Pour un média, relever `actif` (identifiant), `original` et `fichier` (SHA-256 du parent
  et de la variante), `statut` (approuve, refuse ou attente), `droits` (verifies ou inconnus),
  `stale` si signalé (réexamen sans retrait de l’approbation),
  `disponible`, `lecteur` (booléens vérifiés), `detail`, `erreur`, `alt`, `legende`,
  `annotations` (interface). Si `comparaison`, renseigner `variantes`. Si `localisation`,
  fournir `repere` et confirmer `memeMontage`. Vidéo selon les champs du
  [contrôle](../scripts/verifier-medias.mjs). Une déclaration ne remplace aucune preuve.
- Regrouper les besoins équivalents entre sections et rôles. Justifier chaque usage
  d’un original partagé. Recadrage et compression gardent leur filiation. Une ressemblance
  ne justifie ni fusion ni suppression. À décision inchangée réutiliser sa provenance
  sans écriture, tâche ou coût. Sur changement revoir seulement l’usage dépendant.
  Le contrôle ne valide aucun nouvel usage. Ne jamais promouvoir une URL, réinitialiser
  un statut, écraser une approbation, forcer une sélection ou lancer une génération.
