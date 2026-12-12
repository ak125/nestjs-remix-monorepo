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
  comblé par une estimation.
- Relevé Google.fr par navigateur : canal **facultatif**, fait par Codex dans le navigateur de
  Marwane avec ses extensions Chrome, sur mandat du pilotage au fil Codex « 09 — Knowledge RAW et
  WIKI » (décision de Marwane du 2026-12-11, non retrouvée dans la feuille exportée le 10 déc.) ;
  sortie `candidats.json` au format `websearch-candidates/v1`. La session ne le lance pas ; elle
  lit le fichier s'il existe. Son absence n'arrête pas la gamme.
- Méthode de relevé détaillée (ordre suggestions → PAA → recherches associées) : archive Space,
  page « Méthode et règles communes », non reprise dans la feuille.
