# Collecte — choisir la méthode la plus simple qui marche

## Ordre (le premier canal qui suffit l'emporte)

1. Données internes : dépôt, RAW (`sources/`), WIKI (lecture), fichiers de mots-clés, pages servies.
2. Connecteurs et outils déjà en place (MCP, skills, scripts RAW).
3. API officielles gratuites ; flux RSS ou Atom.
4. HTTP autorisé (`robots.txt` lu) ; HTML et données structurées.
5. Navigation avec les outils existants (`seo-paa-scraper` pour les PAA).
6. Extraction de documents (PDF) ; analyse multimédia.
7. IA seulement si la tâche n'est pas déterministe : un tri, un comptage ou un parsing ne passe
   pas par un modèle.

Aucun abonnement, aucun service payant, aucune installation, aucun nouveau scraper concurrent :
auditer l'existant d'abord et l'étendre par PR si un besoin est établi. Ne jamais contourner un
CAPTCHA, une authentification, un `robots.txt`, l'allowlist RAW ou une garde. Un canal bloqué
n'arrête pas les autres : le noter et continuer.

## Capacités existantes (vérifier l'état au moment de la mission)

| Capacité | Où | Vérifier avant usage |
|---|---|---|
| Capture native d'une page HTML d'un domaine `allow` | RAW `_scripts/auto-capture-runner.py`, `manifests/ingestion-allowlist.yaml` | allowlist et `discovery` du manifeste (P51) |
| Collecteur des sources découvertes | RAW `_scripts/collecteur.py` | qui l'appelle (minuterie, appelant) ; sinon non actif |
| Index de sources par gamme | RAW `sources/web-research/<slug>/*-source-index.json` | format du fichier le plus récent |
| Dépôt des exports de mots-clés | RAW `sources/seo-keywords/gammes/<pg_id>/` (convention `docs/seo-keywords-convention.md` de RAW, gate K) et liste close `manifests/seo-keywords-legacy.yaml` | dépôt seul : la mesure se lit dans `__seo_keywords`, jamais dans ces fichiers (P53 ; import gouverné non câblé au 2026-12-12) |
| PAA Google | skill `seo-paa-scraper` | navigateur disponible sur la machine |
| Liens entrants | `scripts/analytics/backlinks-gsc.ts`, export manuel de la Search Console | type du fichier reconnu ; collecte automatique non implémentée |
| Contrôle d'un relevé Google France pour la lentille | `scripts/analytics/serp-releve.ts`, relevé manuel | statut complet, partiel ou indisponible |
| Vidéo | skill `automecanik-video` (département 08) ; fabrique média du backend | drapeau de la fabrique |
| Relecture | `.claude/prompts/_shared/editorial-review.md` | version en tête |

Une capacité présente dans le code n'est ni branchée, ni activée, ni servie tant que ce n'est pas
vérifié (CLAUDE.md, invariant 8).

## Acquisition : dire comment chaque donnée est arrivée

| Valeur | Sens |
|---|---|
| `capture_native` | page capturée par le runner RAW (empreinte, `robots`, date) |
| `consultation_directe` | lue par la session ; URL, date, empreinte et passage court, sans copie |
| `soumission_manuelle` | texte ou fichier fourni par une personne : on ne prétend pas l'avoir extrait ; source et URL à vérifier |
| `capture_existante_reutilisee` | archive RAW antérieure, citée par son chemin |
| `non_consulte` / `inaccessible` / `sans_resultat` | canal prévu non lancé / refusé ou bloqué / lancé sans résultat |

Un lien n'est pas une lecture ; une miniature n'est pas une vidéo vue ; un aperçu généré par un
moteur n'est pas une source.

## Google France

- Les décisions 157 et 158 de la feuille demandent de croiser le SEO avec les requêtes réelles et
  de vérifier sur Google.fr.
- Une observation n'est qualifiée « France » que si le pays de sortie est vérifié avant et après le
  relevé, contexte noté. Sinon elle est notée avec son pays réel, ou le canal est `inaccessible`.
- Google.fr indisponible ou bloqué : les autres canaux continuent (fichiers de mots-clés, Search
  Console si accessible, sources d'autorité, forums). Le manque est écrit dans le rapport, jamais
  comblé par une estimation. Arrêt au premier blocage, sans contournement.
- Les exports par extensions Chrome (suggestions, `candidats.json`) restent un complément facultatif.
- Méthode de relevé détaillée (ordre suggestions → PAA → recherches associées) : archive Space,
  page « Méthode et règles communes », non reprise dans la feuille.

Pour exploiter un export ou un relevé déjà reçu (Search Console, Ads, concurrence, liens entrants, réponses des IA), suivre la [procédure commune de reprise hors ligne](seo-pages.md#mesure-privée-par-gamme-et-reprise-hors-ligne). Conserver la date, le contexte et la preuve. Cette procédure ne lance aucune collecte en ligne. Elle ne remplace pas et ne limite pas le relevé google.fr et Google Images ci-dessous : il reste obligatoire pour R1 et R3, se fait dans un navigateur et se range dans le dossier de gamme.

### Relevé des meilleurs résultats, pour R1 et R3

Seul texte de cette étape ; les autres fichiers y renvoient. **Obligatoire** avant d'écrire ou de
refaire une page R1 ou R3, son titre ou ses images. Il se fait dans un navigateur, par la session qui
en a un (Claude ou Codex). Une session sans navigateur le reçoit avec son mandat ; s'il manque, elle le
réclame et prépare le reste. Google bloqué : le dire à Marwane, qui choisit d'attendre ou non
([pages-r.md](pages-r.md), « Images et relevé Google »). Cette étape remplace le relevé facultatif confié
à Codex le 2026-12-11 (Marwane, 2026-12-31).

1. Prendre au moins trois recherches réelles de la page (Search Console). Sans mesure, prendre le nom
   de la gamme et deux questions de `01-questions.md`, et le dire.
2. Sur `www.google.fr` (`hl=fr&gl=fr`), noter l'heure UTC, le pays de sortie, les premières pages, la
   forme de leurs titres, les questions posées, les recherches associées et la place d'AutoMecanik.
3. Ouvrir au moins trois des meilleures pages en tout ; une page peut servir à plusieurs recherches.
   Noter celles que leur site refuse d'ouvrir, sans contourner le refus. Pour les autres, noter leurs parties, les questions traitées, et ce que
   montre chaque image, bloc par bloc.
4. Faire la même recherche dans Google Images : sujet, cadrage et moment des images qui expliquent le
   mieux. Elles donnent une idée de plan, jamais un fichier ([medias.md](medias.md) §7).
5. Conclure par « ce qu'ils traitent et pas nous » et « ce que leurs images montrent et pas les
   nôtres ». Chaque point est repris, ou écarté avec sa raison.

Ranger le relevé dans `01-questions.md` et son résumé dans `mesures.json`
([gabarit](gabarit-dossier.md)). Une position relevée ne prouve aucun fait technique. Un relevé de
moins de 90 jours sur les mêmes recherches se réutilise. Le dossier est public : y écrire le texte de
la recherche seulement, jamais ses impressions, ses clics ni sa position dans Search Console.
