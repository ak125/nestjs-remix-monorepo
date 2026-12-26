# Rapport du mandat JB — incident intermittent du panier et manifeste React Router (13 déc. 2026)

- **Département porteur** : 13 Commercial et Ventes. **Départements concernés** : 21 Runtime et Observability, 20 Produit et Expérience Client, 22 Data et Analytics.
- **Action de fiche** : 13-A1 (« Trouver pourquoi la sonde du parcours d'achat échoue alors que 12 essais réels ouvrent le panier »).
- **Skills du dépôt utilisés** : `runtime-truth-audit` (distinction présent, branché, activé, servi ; aucun de ses neuf contrôles ne porte sur cet objet), `capability-acceptance` (échelle L0 à L4, preuve en sept champs, test du test), `web-vitals-audit` (seulement son protocole de sonde labo : écritures neutralisées dans la page et auto-contrôle ; aucune mesure INP, LCP ou CLS n'a été faite), `code-review` (lu par son chemin, pour la revue de #2346).
- **Exécutant** : session Claude Code de DEV sous mandat (tmux `mandat-JB`, modèle Fable 5.2). Travail du 13 déc. 2026, de 06:45 à 08:50 UTC.
- **Dépôt** : `ak125/nestjs-remix-monorepo`. Aucune fusion, aucun déploiement, aucune écriture en PROD, aucune écriture en base.

## 1. L'essentiel

1. **Cause immédiate, prouvée sur DEV.** Après un ajout au panier, le site émet `cart:updated` ; 300 ms plus tard `root.tsx` appelle `revalidator.revalidate()` ; React Router interroge alors `/__manifest` avec la version du manifeste inscrite dans le HTML de la page. Si cette version n'est plus celle du serveur, React Router recharge la page courante. Ce rechargement annule une ouverture de `/cart` encore en attente : c'est le `net::ERR_ABORTED` de la sonde.
2. **Cause racine, prouvée par la chronologie et la version servie.** Le HTML des pages `/pieces/` est gardé 24 h par Cloudflare. Après la mise en production du 12 déc. à 20:37:36 UTC, les copies gardées portent encore l'ancienne version du manifeste. Sur 69 passages de la sonde : 0 incohérence sur les 33 passages d'avant la mise en production, 34 passages sur 36 avec incohérence après, et les 6 échecs sont tous après.
3. **Le client est touché, pas seulement la sonde.** Sur DEV, avec une page au manifeste périmé : le premier ajout recharge la page 0,3 s plus tard (50 essais sur 50) ; ensuite, si la page rechargée est encore périmée, le lien « Voir mon panier » n'affiche pas le panier (100 essais sur 100, ordinateur et mobile). En PROD, la condition de ce second défaut est observée dans les 6 échecs (la page rechargée annonce encore une incohérence) ; sa conséquence pour un client n'y est pas observée, la sonde n'utilisant pas ce lien.
4. **Revue de #2346 : deux défauts démontrés, corrigés par un commit sur sa branche** (`39e45a97378c8a5c50441e24ed5576053a1c3792`). Le classificateur n'exigeait pas la corrélation des cinq événements (il acceptait un rechargement ancien, inversé, hors origine ou vers une autre page) ; après une reprise, un double ajout ou une mauvaise pièce passaient pour un succès. Tests : 30 rouges avant, 80 verts après ; vraie sonde sur DEV : deux scénarios verts à tort avant, rouges après.
5. **Verdicts séparés.** Sonde (#2346 à la tête `39e45a9`) : **GO_WITH_WATCH**. Panier client : **HOLD** — l'incident n'est pas résolu ; les passages verts depuis 05:32 UTC portent encore l'incohérence de manifeste.

## 2. SHA audités et relevés (heures UTC du 13 déc. 2026)

| Objet | Valeur | Relevé |
|---|---|---|
| `origin/main` au départ (base du worktree JB) | `0c72bf9f398bc3abebf616cc0d60599ba25a8aeb` | 06:45 |
| `origin/main` en fin de mandat | `541d96dca02cdd76fbac5f35cfe51cdc473e983c` (la branche JB n'est pas resynchronisée, décision 122) | 08:27 |
| Checkout partagé de DEV (lecture seule) | `e74cf8f2495a4642ae9cd36601e65b03c00c8402`, branche `main` | 06:45 |
| SHA de la sonde des cinq runs | `779b34340f2f69ea1eefcd2d6757ed80196cee9b` | 06:50 |
| Version servie en PROD | `ce69d69cbb772eb1e4b8e479b060669f91076fb5`, lue une fois sur `/health` (statut ok, processus démarré depuis 36 729 s, soit vers 20:34:32 le 12 déc.) | 06:46:41 |
| Mise en production | run `release-prod` 49022989443, succès, 12 déc. 20:33:48 → 20:37:36 | 06:50 |
| #2346 avant mon commit | tête `475af7e17cf3a44b034c146a1a502ff78a3f90ce`, brouillon, BEHIND, base de fusion `94f44043cddb36cc0079f9709e1ce07cd9c11bc6` | 06:55 |
| #2346 après mon commit | tête `39e45a97378c8a5c50441e24ed5576053a1c3792`, brouillon, BEHIND, 4 fichiers | 08:27:49 |
| #2327 (HL) | fusionnée le 11 déc. à 20:59:42 | 06:50 |
| #2037, #2041 | fusionnées les 13 et 14 nov. | 06:50 |
| #2343 (purge du cache, mandat IL) | ouverte, brouillon ; non auditée, non touchée | 06:50 |

Les fichiers du frontend, du backend, de la sonde, du workflow et `package-lock.json` sont identiques entre `779b343`, `ce69d69` et `0c72bf9` (comparaison `git diff --stat` sur ces chemins, 06:52). L'audit de code vaut donc pour le SHA de la sonde, la version servie en PROD et la base du mandat.

DEV sert le checkout partagé en mode développement de Vite (un seul processus, `/health` sans révision). Conséquence : sur DEV la version du manifeste change à chaque démarrage et n'a pas de valeur de build ; l'incohérence y est donc simulée (section 8).

## 3. Les cinq runs du 13 déc. et leur classement

Artefacts préservés avant le mandat, relus sans modification. Empreintes sha256 des `result.json` :

| Run | Début | Verdict de la sonde | sha256 de `result.json` |
|---|---|---|---|
| 49061175922 | 03:22:51 | échec, étape `panier` | `309250a28c339923d7ad3bbfb5129237cf5fe158803a1ac58c177b4ce7478a95` |
| 49070958181 | 05:18:56 | échec, étape `panier` | `3ab65ca0b64a5ef47df85d41b1974850a0c4eb0ec4ef7d4bad66ac558f235643` |
| 49072116644 | 05:32:44 | succès | `192138793fa0a4bb6cdabfbe3fcd5b5c3dcd6ac7666ccea16b0a1bbe483208dd` |
| 49073013833 | 05:43:36 | succès | `3d30632d25dedd4400c5a95e61ecbc1c9f7c9efb0dd3fdecd0022fb1c681e4d0` |
| 49074095759 | 05:57:16 | succès | `057ae9e581078e3432ac476fcf20830d8d3cb7ae18d96012b026c6628e3130f5` |

### 3.1 Corrélation des cinq événements dans les deux échecs

Temps en millisecondes depuis le début de l'étape `ajout_panier`, lus dans `navigation_trace.events`.

| Événement | 49061175922 | 49070958181 |
|---|---|---|
| Début de l'étape `panier` (le POST d'ajout a répondu 201) | 489 | 517 |
| 1. Demande de navigation `/cart`, cadre principal | 494 | 521 |
| Avertissement de découverte anticipée (incohérence, sans rechargement) | 715 | 765 |
| 2. `/cart` annulée, `net::ERR_ABORTED` | 916 | 973 |
| 3. « Detected manifest version mismatch, reloading... » | 918 | 973 |
| 4. Demande du document précédent (page R2), cadre principal | 918 | 976 |
| Réponse 200 de ce document | 946 | 999 |
| 5. Navigation effective vers ce document, cadre principal | 960 | 1012 |

L'annonce suit l'annulation de 0 à 2 ms ; la page précédente revient 39 à 44 ms après. Aucun `vite:preloadError`, aucune réponse de `/cart`. Rien ne contredit les constats de la section 3 du mandat.

### 3.2 Rejeu contre le classificateur

Les traces d'avant #2346 ne notent pas la page de départ de l'ouverture de `/cart` ; le rejeu prend la page R2 fixe du parcours de la sonde. C'est une hypothèse du rejeu, vérifiée par la trace (c'est bien cette page qui est redemandée).

| Run | #2346 à `475af7e` (08:14:25) | #2346 à `39e45a9` (08:17:46) | Attendu du mandat |
|---|---|---|---|
| 49061175922 | annonce vue, retour **non reconnu**, pas de reprise | annonce vue, retour reconnu, reprise | compatible avec une reprise |
| 49070958181 | annonce vue, retour **non reconnu**, pas de reprise | annonce vue, retour reconnu, reprise | compatible avec une reprise |
| 49072116644 | pas d'annonce, pas de reprise | pas d'annonce, pas de reprise | succès sans faux classement |
| 49073013833 | pas d'annonce, pas de reprise | pas d'annonce, pas de reprise | succès sans faux classement |
| 49074095759 | pas d'annonce, pas de reprise | pas d'annonce, pas de reprise | succès sans faux classement |

**Écart à l'attendu, à `475af7e`** : les deux échecs n'étaient pas classés comme reprise. Raison : le classificateur exigeait que la navigation de retour porte l'étiquette d'étape `panier`, alors que la sonde d'alors était déjà entrée dans l'étape `nettoyage` au moment du retour. Cet écart tient à l'ancienne sonde (qui abandonnait l'étape dès l'erreur), pas à un comportement futur de #2346 ; le correctif du lot A ne lit plus l'étiquette d'étape sur les événements 2 à 5, il les lie par l'ordre, le cadre, le chemin et le temps. Les trois succès ne sont classés « récupération effective » ni avant ni après.

## 4. Chronologie comparée (69 passages, du 12 déc. 12:23 au 13 déc. 07:02)

Source : les 69 artefacts `purchase-path-probe-result` de la période, téléchargés en lecture seule de 07:03 à 07:04.

| | Avant la mise en production (20:37:36) | Après |
|---|---|---|
| Passages | 33 | 36 |
| Avec avertissement d'incohérence (découverte anticipée) | 0 | 34 |
| Avec annonce de rechargement | 0 | 6 |
| Échecs (tous à l'étape `panier`, sans réponse de `/cart`) | 0 | 6 (20:41, 21:42, 22:29, 23:42, 03:22, 05:18) |
| « Unable to discover routes » | 0 | 0 |
| Erreurs 404 de ressources en console | 0 | 20, dans 5 des 6 échecs, toutes après le rechargement |

- Aucun passage vert ne porte d'annonce de rechargement ; chaque échec en porte exactement une.
- Deux passages d'après (01:08 et 01:33) n'ont aucun avertissement : ils ont reçu une page à jour.
- Dans les passages verts, `/cart` répond en 328 à 577 ms. Dans les 6 échecs, l'annulation tombe 420 à 525 ms après la demande de `/cart`. La fenêtre de course est donc réelle en PROD : la réponse de `/cart` et le rechargement arrivent dans le même intervalle.
- Dans les 6 échecs, la page rechargée annonce de nouveau une incohérence 254 à 361 ms après son retour : **la copie reçue après le rechargement était encore périmée**. D'après le code et le relevé DEV (section 6.2), la session et son cookie naissent à l'ajout : cette requête portait donc un cookie, et la copie publique lui a quand même été servie.
- Les passages du 13 déc. de 05:32 à 08:22 sont verts (relevé 08:30) ; ceux relus jusqu'à 07:02 portent toujours 2 à 4 avertissements. Vert ne veut pas dire résolu.

## 5. Chemin réel de l'ajout au panier (section 5 du mandat)

Lu au SHA `779b343` (identique à la version servie).

1. **Clic** dans la fiche pièce (`PieceDetailModal.tsx`) → `useCart` → `cartApi.addItem` (`frontend/app/services/cart.api.ts`, lignes 150 à 201) : `POST /api/cart/items`.
2. **Serveur** : `backend/src/modules/cart/controllers/cart-items.controller.ts` (lignes 50 à 162) puis `cart-data.service.ts`, `addCartItem` (ligne 309). Le panier est écrit dans Redis **avant** la réponse ; une ligne déjà présente voit sa quantité augmentée. La session Express (cookie) naît à ce premier ajout. Effets de bord constatés : la clé Redis du panier et la session ; aucune écriture en base trouvée sur ce chemin.
3. **Client, à la réception** : le corps est lu, puis `window.dispatchEvent(new Event("cart:updated"))`.
4. **`root.tsx`, lignes 302 à 334** : l'écouteur de `cart:updated` attend 300 ms (anti-rebond) puis appelle `revalidator.revalidate()` (ligne 320). La route racine n'a pas de `shouldRevalidate` : tous les loaders actifs sont relancés.
5. **React Router** : la revalidation passe par `checkFogOfWar` puis la découverte de routes, donc par `/__manifest` (section 6).

Mesures sur DEV, application saine, en millisecondes depuis la réception des en-têtes du POST (test C1, 10 essais ; minimum / médiane / maximum) :

| Jalon | ms |
|---|---|
| Persistance serveur | faite avant l'envoi des en-têtes (lecture du code) |
| Corps de la réponse lu | 2 / 3 / 5 |
| `cart:updated` émis | −4 / 0 / 3 |
| Début de la revalidation | 302 / 307 / 312 |
| Demande des données (`.data`) | 338 / 344 / 360 |
| Fin de la revalidation (fin du traitement client) | 368 / 380 / 540 |

La sonde passe à `page.goto('/cart')` dès la réponse du POST : le traitement client n'est pas terminé, il commence 300 ms plus tard. Le rôle de `cart:updated` et de la revalidation est prouvé par comparaison (tests C2 et C3, section 8) : avec l'événement, rechargement 50 fois sur 50 ; événement arrêté dans la fixture, aucun rechargement, 50 fois sur 50.

Navigation vers le panier côté client : `CartSidebarSimple.tsx` (lien « Voir mon panier », lignes 188 à 200), `CartIcon.tsx:26`, `BottomNav.tsx:93`, `SmartHeader.tsx` (lignes 284 et 385). Page panier : `routes/cart.tsx` (loader ligne 98, lien vers la livraison ligne 541).

`chunk-reload.client.ts` ne joue pas dans cet incident : il ne réagit qu'à `vite:preloadError`, absent des 69 traces.

## 6. Manifeste et cache (section 6 du mandat)

### 6.1 Version verrouillée et condition exacte du rechargement

`react-router` **8.0.1** (`frontend/package.json` et `package-lock.json` ; `@react-router/dev`, `express`, `node`, `serve` à la même version). Découverte des routes en mode paresseux, chemin `/__manifest`.

Fichier du paquet installé : `node_modules/react-router/dist/production/lib/dom/ssr/fog-of-war.js` (sha256 `c144c69b104299b8da6b6c8ae90441b778166ede5ecf770fbc9117629e1672fd`), fonction `fetchAndApplyManifestPatches` :

```js
128  else if (res.status === 204 && res.headers.has("X-Remix-Reload-Document")) {
129    if (!errorReloadPath) {
130      console.warn("Detected a manifest version mismatch during eager route discovery. …");
131      return;
132    }
133    try {
134      if (sessionStorage.getItem(MANIFEST_VERSION_STORAGE_KEY) === manifest.version) {
135        console.error("Unable to discover routes due to manifest version mismatch.");
136        return;
137      }
138      sessionStorage.setItem(MANIFEST_VERSION_STORAGE_KEY, manifest.version);
139    } catch {}
140    window.location.href = errorReloadPath;
141    console.warn("Detected manifest version mismatch, reloading...");
142    await new Promise(() => {});
```

Le message « Detected manifest version mismatch, reloading... » (ligne 141) est donc émis si et seulement si, à la fois :

- la réponse de `/__manifest` a le statut 204 **et** l'en-tête `X-Remix-Reload-Document` (ligne 128). Le serveur les renvoie quand la version demandée n'est pas celle du build servi : `lib/server-runtime/server.js`, lignes 162 à 165, `build.assets.version !== url.searchParams.get("version")` ;
- la découverte vient d'une navigation ou d'une revalidation, pas de la découverte anticipée : `errorReloadPath` est non nul (ligne 129). La découverte anticipée passe `null` (ligne 80) et ne produit que l'avertissement de la ligne 130 ; une navigation ou une revalidation passe l'adresse courante ou visée (ligne 57) ;
- cette version n'a pas déjà provoqué un rechargement dans l'onglet : la clé `react-router-manifest-version` de `sessionStorage` est différente (ligne 134). Sinon : « Unable to discover routes… » et aucune route découverte.

Juste avant le message, la ligne 140 lance le rechargement vers `errorReloadPath`. Pour une revalidation, c'est la page courante : d'où le retour sur la page R2.

### 6.2 Relevés sur DEV (06:56 à 07:00, puis 08:27 à 08:28)

- Page R2 sans cookie : 200, `Cache-Control: public, max-age=60, s-maxage=86400, stale-while-revalidate=3600`, `Vary: Accept-Encoding`, ni `ETag` ni `Age` (pas de cache intermédiaire sur DEV), aucun `Set-Cookie`.
- Page R2 avec le cookie d'une session ayant un panier : 200, `Cache-Control: private, no-cache, no-store, must-revalidate`, et le HTML contient la ligne du panier. L'origine distingue donc bien les deux cas ; un cache qui ignore les cookies ne le fait pas.
- Le HTML porte la version du manifeste (`window.__reactRouterManifest`, champ `version`) et la découverte `{"mode":"lazy","manifestPath":"/__manifest"}`.
- `/__manifest?paths=/cart&version=<version du HTML>` : 200, `public, max-age=31536000, immutable`. Version fausse ou absente : 204 avec `X-Remix-Reload-Document: true`. Aucune redirection.
- Le HTML public contient aussi un identifiant de panier anonyme, différent à chaque requête et sans cookie associé. Ce n'est pas la session d'un visiteur ; il est néanmoins figé dans une réponse publique gardée 24 h. À faire regarder par le département 21 (observation, hors correctif).

### 6.3 PROD : preuves déjà disponibles seulement

- Version servie et heure de mise en production : section 2.
- Corrélation temporelle : section 4 (0 sur 33 avant, 34 sur 36 après).
- Cache Cloudflare de 24 h sur `/pieces/` et absence de purge dans `release-prod.yml` : repris du rapport IB (section 3 de ce rapport, lignes 147 à 157), non relu en PROD dans ce mandat. Les traces de la sonde ne contiennent pas les en-têtes de cache.
- Instances simultanées de builds différents : hypothèse non écartée par une preuve directe (une seule lecture de `/health`). Elle cadre mal avec les faits : aucune incohérence sur 33 passages avant, incohérence quasi constante après et pendant plus de dix heures, sur la seule page gardée en cache.
- Règles Caddy et configuration de cache de PROD : non lues (hors périmètre).

## 7. Causes

**Cause immédiate — prouvée (reproduite et attribuée sur DEV).** Ajout → `cart:updated` → 300 ms → `revalidator.revalidate()` (`root.tsx:320`) → `/__manifest` avec une version périmée → 204 et `X-Remix-Reload-Document` → `window.location.href = <page courante>` (`fog-of-war.js:140`) → la navigation `/cart` en attente est annulée. Preuves : test B2 (les cinq événements, 10 sur 10 puis 50 sur 50), tests C2 et C3 (attribution à `cart:updated`), traces de PROD (même ordre, section 3.1).

Limite : sur DEV, `/cart` répond avant les 300 ms ; la course naturelle n'y apparaît pas (test B1 : panier ouvert 60 fois sur 60). Le test B2 retarde la réponse de `/cart` pour placer la navigation dans la fenêtre que les traces de PROD montrent (réponse en 328 à 577 ms).

**Cause racine — prouvée par corrélation temporelle et preuve de version ; un maillon repris d'IB.** Le HTML des pages `/pieces/` gardé par Cloudflare porte la version de manifeste du build précédent ; depuis la mise en production du 12 déc. à 20:37:36, le serveur (`ce69d69`) refuse cette version. Ce qui manque pour une preuve directe : les en-têtes de cache de PROD (`cf-cache-status`, `Age`) d'une page périmée, que ce mandat n'avait pas le droit de demander.

Prévision vérifiable : les incohérences s'éteignent quand les copies gardées expirent (au plus tard vers 21:37 UTC le 13 déc., durée de cache plus revalidation différée) et reviennent à chaque mise en production tant que le HTML n'est pas purgé.

## 8. Recette DEV (section 8 du mandat)

Fichier : `frontend/tests/e2e/incident-panier-manifeste.spec.ts`, dans la suite Playwright existante. Il ne s'exécute que si `E2E_INCIDENT_PANIER=true` et si la cible est `localhost` ; ailleurs il est ignoré. Un bouchon posé dans la page ne laisse passer que les lectures et `POST /api/cart/items`, avec auto-contrôle ; chaque test vide son panier et vérifie qu'il est vide. Aucun `waitForTimeout`, aucune reprise globale, un seul worker. La page périmée est simulée en réécrivant le champ `version` du manifeste dans le HTML reçu par le navigateur du test ; le serveur n'est pas modifié.

| Test | Objet | Série de 10 (07:24:41 → 07:38:15) | Série de 50 (07:38:57 → 08:13:54) |
|---|---|---|---|
| A1 ×2 tailles | sain : ajout puis `goto('/cart')` immédiat | 20/20 | — |
| A2 ×2 tailles | sain : ajout puis lien « Voir mon panier » | 20/20 | — |
| B1 | page périmée, course naturelle | 10/10 panier ouvert | 50/50 panier ouvert |
| B2 | rechargement pendant l'ouverture de `/cart` : cinq événements | 10/10 | 50/50 |
| B3 | rechargement avant l'ouverture | 10/10 | — |
| B4 | `/cart` affiché avant la fin de la découverte : pas de rechargement | 10/10 | — |
| B5 ×2 tailles | cache chaud : après le rechargement, lien « Voir mon panier » | **20/20 échecs attendus** | **100/100 échecs attendus** |
| B6 | cache froid : page à jour au rechargement, puis lien | 10/10 | — |
| B7 | second ajout sur la page restée périmée : pas de second rechargement | 10/10 | — |
| C1 | mesures de la section 5 | 10/10 | — |
| C2 | témoin : page périmée, revalidation active → rechargement | 10/10 | 50/50 |
| C3 | `cart:updated` arrêté dans la fixture → aucun rechargement | 10/10 | 50/50 |

Totaux : série de 10, 150 résultats conformes, 0 inattendu, 0 instable ; série de 50, 300 conformes, 0 inattendu, 0 instable. Aucune écriture refusée par le bouchon.

Temps du test B2 sur 50 essais, depuis la demande de `/cart` : annulation 299 ms au minimum, annonce 324 à 325 ms en médiane, page revenue 950 / 1003 / 1081 ms. Test C2 : annonce 322 / 333 / 343 ms après les en-têtes du POST.

**B5 est le test rouge du défaut client.** Il est marqué « échec attendu » (`test.fail`) pour que la suite reste lisible ; un correctif du lot B devra retirer cette marque et le rendre vert. Après le rechargement, la page est encore périmée ; le garde-fou anti-boucle de React Router (ligne 134) empêche un second rechargement et la route `/cart` n'est jamais découverte : le clic change l'adresse mais la page panier ne s'affiche pas. Le chargement direct de `/cart` fonctionne (A1, B6).

Famille D (défaillances négatives) : jouée avec la vraie sonde contre DEV à travers un relais local d'injection, et en tests unitaires (section 9). La neutralisation de la revalidation (C3) n'existe que dans la fixture du test ; elle n'est pas proposée comme correctif.

Navigateurs : Chromium seul. Firefox et WebKit ne sont pas installés sur DEV ; je ne les ai pas installés (limite, section 14).

## 9. Revue indépendante de #2346 et lot A

### 9.1 Constat sur la tête `475af7e` (06:55)

Diff réel relu en entier (4 fichiers, +384 −38 ; sha256 du diff depuis sa base de fusion : `7ee218f79bef503999d951f1450d9770eab71994088914d4ca581f22f32d6ca6`). Aucune revue humaine ; commentaires de robots seulement. Contrôles verts sauf `🚦 Circuit de fusion` (rouge par construction pour un brouillon non approuvé) et une auto-évaluation DoD périmée.

Conformes : le POST d'ajout n'est jamais rejoué ; une seule réouverture de `/cart` ; l'erreur initiale et le compteur sont conservés même si la reprise réussit ; le schéma `purchase-path-probe/v1` reste compatible.

**Défaut 1 — la preuve du rechargement n'était pas corrélée.** `findVersionReload` cherchait une annonce et une navigation de retour sans les lier. Cas rejoués contre `475af7e` :

| Cas | Résultat à `475af7e` | Résultat à `39e45a9` |
|---|---|---|
| Événements anciens (rechargement d'avant l'ouverture de `/cart`) | accepté à tort | refusé |
| Ordre inversé (retour avant l'annulation) | accepté à tort | refusé |
| Hors origine | accepté à tort | refusé |
| Retour vers une autre page que la page de départ | accepté à tort | refusé |
| Cadre secondaire | refusé | refusé |
| Incomplet (sans demande, sans réponse 200, sans navigation effective) | refusé | refusé |
| Trace tronquée | refusé | refusé |
| Avertissement de découverte anticipée seul | pas une annonce | pas une annonce |

**Défaut 2 — après une reprise, le contenu du panier n'était pas vérifié.** La page panier affichée suffisait. Vraie sonde sur DEV, à travers le relais : reprise avec double ajout → **succès à tort** ; reprise avec une autre pièce → **succès à tort**.

Observations sans correctif (hors des deux fichiers touchés) :
- le compteur agrégé `version_reloads` additionne les reprises réussies et les rechargements suivis d'un échec (section 10) ;
- sur le chemin nominal (sans reprise), les lignes du panier ne sont pas relues par l'API. C'était déjà le cas avant #2346 ; je ne l'ai pas changé pour ne pas ajouter de requête au passage nominal en PROD. Option à décider par le pilote.

### 9.2 Correctif poussé sur `fix/sonde-rechargement-version-io` (R4)

Commit `39e45a97378c8a5c50441e24ed5576053a1c3792`, parent `475af7e`, poussé à 08:27:08 par un push simple (sans force, sans fusion de `main`). Deux fichiers, +234 −42 :

- `frontend/tests/purchase-probe/purchase-path.probe.ts`
  - `findVersionReload(events, previousPath)` exige, dans cet ordre et après la demande de `/cart` du cadre principal à l'étape `panier` : l'annulation de `/cart` en `net::ERR_ABORTED` ; l'annonce, à moins de 2 s de l'annulation ; la demande du document précédent dans le cadre principal ; sa réponse 200 ; sa navigation effective, postérieure aux trois autres. Chemin de la même origine uniquement, différent de `/cart`.
  - `runCartStep` retient la page de départ avant d'ouvrir `/cart`, ne rouvre qu'une fois, et, **seulement après une reprise**, relit le panier par `GET /api/cart` : il doit contenir la pièce du POST, à la quantité du POST, et elle seule. Message d'échec : « lignes du panier après la reprise : <vu>, attendu <ajouté> ».
  - Le passage nominal est inchangé : aucune requête de plus, même schéma de résultat.
- `frontend/tests/unit/purchase-probe-trace.test.ts` : 80 tests.

Non touchés : `probe-trace.ts`, `probe-network.ts`, les scripts shell, le workflow.

### 9.3 Tests rouges avant, verts après

| Vérification | Avant (sonde de `475af7e`) | Après (`39e45a9`) |
|---|---|---|
| `purchase-probe-trace.test.ts` (fichier de test final) | **30 échecs**, 50 réussites, code 1 (08:17:42) | **80 réussites**, code 0 (08:25:10) |
| `purchase-probe-network.test.ts` | — | 31 réussites |
| `scripts/ops/purchase-path-probe.test.sh` | — | tous les cas passent, code 0 (08:30) |
| ESLint sur les deux fichiers, typegen, `tsc` | — | code 0 |
| Vraie sonde sur DEV, reprise + double ajout | **succès à tort** | échec : « lignes du panier après la reprise : 70707 x 2, attendu 70707 x 1 » |
| Vraie sonde sur DEV, reprise + mauvaise pièce | **succès à tort** | échec : lignes du panier après la reprise |

Les 30 rouges : la signature de la reprise nominale, 4 cas de panier non conforme après reprise, 7 cas « sans preuve », 18 cas de `findVersionReload`, 1 test de forme du source.

### 9.4 Vraie sonde contre DEV (08:18 à 08:26), sonde du lot A

Sonde lancée avec `PURCHASE_PROBE_BASE_URL` pointant sur DEV (jamais sur PROD), jeton factice. Le relais local réécrit la version du manifeste et injecte les défaillances ; il reste hors du dépôt.

| N° | Scénario | Verdict | `version_reload` | Ouvertures de `/cart` |
|---|---|---|---|---|
| — | direct, sans relais | succès, 9 étapes | nul | 1 |
| 11 | témoin sain à travers le relais | succès | nul | 1 |
| 01 | page périmée, `/cart` retardé : reprise | succès | noté, erreur initiale conservée | 2 |
| 02 | 204 sur `/cart` (ERR_ABORTED sans rechargement) | échec `panier`, erreur d'origine | nul | 1 |
| 03 | 500 sur `/cart` | échec | nul | 1 |
| 04 | 503 sur `/cart` | échec | nul | 1 |
| 05 | reprise puis 500 | échec | noté | 2 |
| 06 | reprise puis nouvelle coupure (rechargements répétés) | échec, pas de troisième ouverture | noté | 2 |
| 07 | reprise + double ajout | échec, quantité 2 vue | noté | 2 |
| 08 | reprise + mauvaise pièce | échec | noté | 2 |
| 09 | reprise + session perdue | échec (panier vide) | noté | 2 |
| 10 | session perdue sans reprise | échec (panier vide) | nul | 1 |

Le POST d'ajout n'est émis qu'une fois par la sonde dans tous les scénarios (le doublon du scénario 07 est fabriqué par le relais). À `475af7e`, les scénarios 01, 07 et 08 donnent tous « succès ».

### 9.5 État de #2346 après le push

Relevé à 08:37:07 : brouillon, BEHIND, tête `39e45a9`. CI de cette tête : 31 contrôles réussis (tests du frontend et du backend, TypeScript, ESLint, CodeQL, détection de secrets compris), 11 ignorés, 1 rouge. Le rouge est `🚦 Circuit de fusion`, avec le message « Circuit élevé : approbation de l'owner absente sur 39e45a9… » : il le restera tant que Marwane n'a pas approuvé cette tête.

La description de #2346 décrit encore la tête `475af7e` (70 tests, CI relue sur `475af7e`). Je ne l'ai pas modifiée : la PR est celle du mandat IO et le mandat JB ne m'y permet que le push. Le message du commit `39e45a9` décrit le complément. Empreinte sha256 de `git diff origin/main...HEAD` sur cette branche : `7f1c8258e528e51726e950fbbf00c16620b35b8a76a5ff95f19362c3046836b0`.

## 10. Observabilité (section 9 du mandat)

| Indicateur demandé | Événement réellement observé | État |
|---|---|---|
| Parcours réussi au premier essai | `ok` vrai et `version_reload` nul | disponible avec #2346 |
| Parcours réussi après récupération | `ok` vrai et `version_reload` renseigné | disponible dans `result.json` ; **confondu** dans l'agrégat |
| Échec de parcours | `ok` faux, `failed_step` | existant |
| Incohérence de manifeste sans rechargement | avertissement de découverte anticipée dans `navigation_trace` | dans la trace ; pas de compteur |
| Rechargement effectivement déclenché | annonce de la ligne 141 dans la trace ; `version_reload` | disponible avec #2346 |
| Défaut constaté sur parcours client | aucun événement : la sonde n'emprunte pas le lien du panier | absent |
| Panne d'installation de la sonde | `runs_install_failed` (agrégat, #2346) | disponible avec #2346 |
| Résultat absent ou incomplet | `runs_without_detail` (agrégat, #2346) | disponible avec #2346 |

Propositions, sans création d'indicateur dans ce mandat :

- **Séparer, dans l'agrégat, « réussi après reprise » de « rechargement puis échec ».** Consommateur identifié : le rapport quotidien (décision 67). Sans cette séparation, la ligne du rapport ne dit pas si le parcours a fini par passer.
- **Compter les passages avec incohérence sans rechargement.** Consommateur : le rapport quotidien, pour savoir pendant combien de temps après une mise en production le site sert des pages périmées (34 passages sur 36 ici, alors que 30 étaient verts). C'est le seul signal qui reste quand la sonde se rétablit toute seule.
- **« Défaut constaté sur parcours client »** : pas d'indicateur tant qu'aucun événement ne l'alimente. L'alimenter demanderait que la sonde ouvre le panier par le lien du site, ce qui change le parcours de la décision 52 : à décider par le pilote, pas ici.

**Évaluation du patch d'IO `rapport-unique-compteurs.patch` (non appliqué).** Il ajoute au rapport du matin trois mentions tirées de l'agrégat. Deux sont justes (« panne(s) d'installation de la sonde hors taux », « passage(s) sans résultat hors taux »). La troisième, « N rechargement(s) de version repris », dit plus que la donnée : `version_reloads` compte aussi les rechargements suivis d'un échec. Recommandation : écrire « constaté(s) », ou attendre le compteur séparé ci-dessus. Le patch reste à appliquer par un mandat du rapport quotidien.

Confidentialité : le lot A n'ajoute aucun champ ; la trace reste celle de #2327 (chemins sans paramètres, pas d'en-têtes, pas de cookies).

## 11. Risque réel pour les clients

Reproduit sur DEV avec une page au manifeste périmé ; en PROD, seul ce qui est dit « observé » l'est.

1. **Rechargement de la page 0,3 s après le premier ajout.** La fiche pièce se ferme, la page se recharge, une navigation lancée dans l'intervalle est annulée. L'article reste dans le panier, une seule fois (B2, B3, B7). Observé en PROD : 6 fois sur 36 passages de la sonde, quand `/cart` était en attente ; quand `/cart` a répondu à temps, la navigation de la sonde a gagné la course.
2. **Lien « Voir mon panier » sans effet après ce rechargement, si la page rechargée est encore périmée** (B5, 120 essais sur 120). Condition observée en PROD dans les 6 échecs (section 4). Conséquence non observée en PROD. Un client dans cet état voit l'adresse changer sans que le panier s'affiche ; recharger la page ou ouvrir `/cart` directement fonctionne.
3. **Durée d'exposition** : jusqu'à 24 h (plus la revalidation différée) après chaque mise en production, pour les pages `/pieces/` déjà en cache. Le nombre de visiteurs touchés n'est pas mesuré (déjà noté par IB).
4. **Fidélité de la simulation** : sur DEV, seule la chaîne de version change ; les ressources JavaScript sont celles du build courant. En PROD une page périmée référence les ressources du build précédent. Les 20 erreurs 404 relevées après rechargement dans 5 échecs vont dans ce sens, mais la trace ne donne pas l'adresse de ces ressources : non attribué.

Ce risque n'est pas levé par la reprise de la sonde. Avec #2346, la sonde redevient verte dans ce cas ; le défaut client, lui, reste.

## 12. Lot B : correctif minimal proposé (rien d'écrit)

Aucune modification applicative dans ce mandat : panier = zone à accord nominatif, et la correction applicative est réservée à une décision de Marwane sur mandat séparé. Propositions, par ordre :

1. **Cause racine : purger le HTML `/pieces/` à la mise en production.** Déjà porté par #2343 (mandat IL, brouillon). Pas de PR concurrente. Critère de réception proposé : après une mise en production, 0 passage de la sonde avec incohérence de manifeste au-delà du délai de purge.
2. **Filet côté site pour le lien du panier.** Faire des liens vers `/cart` des navigations de document (`reloadDocument`) dans `CartSidebarSimple.tsx`, `CartIcon.tsx`, `BottomNav.tsx` et `SmartHeader.tsx` : une navigation de document ne dépend pas de la découverte des routes. Test rouge existant : B5, à rendre vert. Coût : l'ouverture du panier devient un chargement complet. Non testé.
3. **Ne plus recharger la page à l'ajout.** Mettre à jour le compteur du panier sans revalidation générale (donnée du panier lue par le hook du panier, ou `shouldRevalidate` borné sur la route racine). Tests existants : C2 doit cesser de recharger, B2 et B3 changent d'attendu. Touche `root.tsx` et le hook du panier : à cadrer, plus large que le point 2. Non testé.
4. **Politique de cache du HTML** (durée plus courte) : non recommandé sans mesure de charge et d'effet SEO.

Ne pas faire : désactiver la découverte des routes, supprimer la revalidation ou le garde-fou anti-boucle.

**Risques et retour arrière.**
- Lot A (`39e45a9`) : change la sonde seule. Risque : une reprise réelle refusée faute d'un des cinq événements redevient un échec, comme avant #2346, donc une alerte en trop plutôt qu'une panne masquée. Retour arrière : commit de retrait de `39e45a9` sur la branche (push simple), ou ne pas approuver #2346.
- PR du mandat JB : un test ignoré par défaut et un rapport. Retour arrière : fermer la PR.
- Lot B, points 2 et 3 : retour arrière par retrait du commit ; aucune donnée, aucun schéma, aucune URL modifiés.

## 13. Capacités, niveaux et verdicts

| Capacité | Proposé | Testé | Intégré | Opérationnel | Niveau | Preuve, limite |
|---|---|---|---|---|---|---|
| Sonde : reprise prouvée par cinq événements (#2346 à `39e45a9`) | oui | oui, rouge puis vert | DEV, vraie sonde par relais | non | **L3 sur DEV ; BLOQUÉ pour L4** : approbation de Marwane, fusion par le train, puis passages planifiés en PROD | sections 9.3 et 9.4 |
| Sonde : panier vérifié après reprise (pièce, quantité, session) | oui | oui, rouge puis vert | DEV, vraie sonde par relais | non | **L3 sur DEV ; BLOQUÉ pour L4**, même raison | scénarios 07 à 10 |
| Sonde : compteurs agrégés d'IO | — | test shell vert rejoué ; rouge non rejoué par moi | non observé | non | **L2 (repris d'IO)** | section 9.3 |
| Recette `incident-panier-manifeste.spec.ts` | oui | 450 résultats conformes | DEV, Chromium | sans objet | **L3 sur DEV**, Chromium seul | section 8 |
| Site : ouvrir le panier depuis une page `/pieces/` périmée | — | **échec confirmé** sur DEV (B5) | — | PROD : condition observée, conséquence inconnue | **Échec confirmé (DEV) ; INCONNU en PROD** | sections 8 et 11 |
| Purge du cache à la mise en production (#2343) | par IL | non audité | non | non | **INCONNU** dans ce mandat | — |
| Lot B, points 2 et 3 | oui | non | non | non | **L0** | section 12 |
| Mentions du rapport quotidien (patch d'IO) | par IO | non | non | non | **L0**, évalué, non appliqué | section 10 |

**Verdict sonde : GO_WITH_WATCH.** #2346 à la tête `39e45a9` peut être présentée à l'approbation de Marwane, sous deux réserves (la CI de cette tête est verte hors circuit de fusion, relevé de 08:37) : l'agrégat confond encore reprise réussie et rechargement suivi d'un échec ; une fois la reprise en service, l'alerte « deux échecs de suite » ne se déclenchera plus pour ce défaut, et le seul signal restant sera `version_reload`, qui n'a pas encore de lecteur dans le rapport quotidien. Surveillance : les 24 h qui suivent la prochaine mise en production ; critère d'abandon : un passage vert avec un panier non conforme, ou une reprise sans les cinq événements dans la trace.

**Verdict panier client : HOLD.** Cause prouvée, défaut client reproduit sur DEV, aucun correctif en service. L'incident n'est pas à clore sur la foi des passages verts. Sortie de HOLD : purge en service et constatée après une mise en production (0 passage avec incohérence), et décision de Marwane sur les points 2 et 3 du lot B.

## 14. Limites, inconnues et refus

- **Navigateurs** : Chromium seul ; Firefox et WebKit absents de DEV.
- **PROD** : une seule lecture de `/health` ; aucun en-tête de cache relevé ; le second défaut (lien du panier) n'y est pas observé ; nombre de clients touchés inconnu.
- **Simulation** : version du manifeste réécrite dans le HTML ; la course naturelle n'apparaît pas sur DEV.
- **Rejeu** : la page de départ des traces d'avant #2346 est supposée être la page R2 du parcours.
- **Famille D** : jouée par la vraie sonde et le relais, et en tests unitaires ; pas dans le fichier de recette.
- **Erreurs 404 après rechargement** et « Failed to fetch manifest patches » (17 passages d'après) : relevés, non attribués.
- **Instances simultanées en PROD** : non écartées par une preuve directe.
- **#2343** : non auditée.
- **Refus d'une garde** (07:23) : l'écriture d'un fichier `tsconfig` temporaire hors dépôt a été refusée par la garde des fichiers de configuration. Geste abandonné, aucun contournement ; la vérification de types a été faite avec la configuration existante.
- **Série de 50** : lancée sans attendre la fin dans le même script ; les copies finales des sorties ont été faites après coup, sans relance.
- **Description de #2346** : non mise à jour après mon commit (section 9.5) ; à reprendre par le pilote ou l'auteur.
- **Circuit de fusion de #2346** : rouge, en attente de l'approbation de Marwane (section 9.5).

**Question pour Marwane.** Le mandat autorise (R5) une PR brouillon séparée pour le lot B si la cause est reproduite et attribuée, et réserve en même temps toute correction applicative à sa décision sur mandat séparé. J'ai retenu la lecture la plus stricte : aucune PR applicative. Faut-il ouvrir le lot B (points 2 et 3 de la section 12) sous un mandat séparé ?

## 15. Reprises des mandats précédents

- **HI** : fréquence et forme de l'échec (ERR_ABORTED entre 421 et 496 ms, jamais de réponse de `/cart`), hypothèse d'une navigation lancée par la page après l'ajout. Repris sans le refaire ; l'hypothèse est ici prouvée.
- **HL** (#2327) : la trace `navigation_trace`, source de toutes les lectures des sections 3 et 4. Non réaudité.
- **IB** : cache Cloudflare de 24 h sur `/pieces/`, absence de purge dans `release-prod.yml`, « Sonde ou site ? Les deux. », proposition de purge. Repris ; complété par la corrélation sur 69 passages, la reproduction sur DEV et le second défaut (lien du panier).
- **IO** (#2346) : reprise unique, compteurs, tests. Revu en entier ; deux défauts corrigés (section 9), patch du rapport évalué (section 10).

## 16. Fichiers concernés

- PR du mandat JB : `docs/audit/incident-panier-20261213/rapport-JB.md`, `frontend/tests/e2e/incident-panier-manifeste.spec.ts`.
- #2346, commit `39e45a9` : `frontend/tests/purchase-probe/purchase-path.probe.ts`, `frontend/tests/unit/purchase-probe-trace.test.ts`.
- Lus, non modifiés : `frontend/tests/purchase-probe/{probe-trace.ts,probe-network.ts,playwright.config.ts}`, `frontend/tests/e2e/commerce-journey.spec.ts`, `frontend/app/components/pieces/PieceDetailModal.tsx`, `frontend/app/hooks/useCart.ts`, `frontend/app/root.tsx`, `frontend/app/routes/cart.tsx`, `frontend/app/services/{cart.server.ts,cart.api.ts}`, `frontend/app/utils/chunk-reload.client.ts`, `frontend/app/components/{layout/BottomNav.tsx,navbar/CartSidebarSimple.tsx,cart/CartIcon.tsx,ecommerce/SmartHeader.tsx}`, la route R2 `pieces.$gamme.$marque.$modele.$type[.]html.tsx`, `backend/src/modules/cart/controllers/cart-items.controller.ts`, `backend/src/database/services/cart-data.service.ts`, `scripts/ops/purchase-path-probe.sh` et son test, `.github/workflows/purchase-path-probe.yml`, le paquet `react-router` 8.0.1 installé.

## 17. Preuves

Les résultats bruts restent hors du dépôt, dans le dossier de preuves du mandat JB sur DEV (`preuves/`) ; ils contiennent des traces de PROD et ne sont pas publiés. Empreintes sha256 :

| Fichier (sous `preuves/`) | Contenu | sha256 |
|---|---|---|
| `chronologie-69-runs.tsv` | 69 passages, une ligne par passage | `64df21e8899d688bfe8e5ea03b2936bf48c93411084c057417c03667c5a756c3` |
| `lotA-475af7e-vers-tete.diff` | diff du commit du lot A | `88111c472bd808b052e385454776c2cec075faedb26390408a508ef025e9eef8` |
| `lotA-test-shell.txt` | test du script shell | `bcacff858d18384656a0f7b54b34293fa6bfed01b478fe21cf656d3f50c2c8dd` |
| `lotA-vitest-reseau.txt` | tests du réseau de la sonde | `e4d42cf001f4ddac7f9d733ccd1b3900936a7bbc88ff0e801b2cf1e4d0f74d3c` |
| `lotA-vitest-rouge-475af7e.txt` | tests unitaires, rouge | `4724714db9c3ac112de3e19f12c8d502f58019137052097a9d7c120a7bffd3d0` |
| `lotA-vitest-vert.txt` | tests unitaires, vert | `13cf1e1e85910e561b87f6393d2c2066e23ac5fb6dc87d6947bea3e39f88787d` |
| `outils/compte-404.mjs` | comptage des 404 | `36a5d55e03adc24fa9a8dc200feeaf2c51663bb66be19eaa9a351e6baa075412` |
| `outils/rejeu-artefacts.local.test.ts` | outil de rejeu | `0a63c9ab681744b2cf50003397507a0fe85e574b53f58127ee5614fa9489ab04` |
| `outils/relais-injection.mjs` | relais local d'injection | `a05fe878c395d698f20e6570666a67f649f32b1b34c003eaf3ebeafb2dfbd82c` |
| `pr-2346-475af7e.diff` | diff de #2346 avant mon commit | `df87c3dad401f839b89d44de1938b233ba32b3a1763b20753cc9cd80fbc57959` |
| `recette-serie10-chromium.json` | recette, série de 10 (JSON) | `4983303ed58559a12ad2c16ac2025507e2679f407049efcf972891abbc373509` |
| `recette-serie10-chromium.txt` | recette, série de 10 | `b008689ece42a58642d3e351f5d3230058c78f45e58639fb06a261dd39057b74` |
| `recette-serie50-chromium.json` | recette, série de 50 (JSON) | `1b16e28ee3b625210837409b5aea555269c6a70448950ee6297d4b0c3a8d6245` |
| `recette-serie50-chromium.txt` | recette, série de 50 | `f78280a0e7c2ae594bd3846e0f60ae55e6240e6e34c8009bf86f242e086808bc` |
| `rejeu-apres-lotA.jsonl` | rejeu des cinq artefacts, après | `fbd515632aef47a597de2abbc5dbba4b28fbbb4a106154aa69cbbb81ef9fbadd` |
| `rejeu-apres-lotA-vitest.txt` | sortie du rejeu, après | `25f24b433aca98103f015bf027c4a6b4a340c0c7d5400f2fb3e424b1e481c186` |
| `rejeu-avant-475af7e.jsonl` | rejeu des cinq artefacts, avant | `01603c1993765e6e521ce9d9c0684892a091a51ffd6bc85985632431ca4e1c18` |
| `rejeu-avant-475af7e-vitest.txt` | sortie du rejeu, avant | `d89c4783ba4410ba34d96494e847cbb75ce459d01a3b7b579f4ecbef2a97ce2d` |
| `sonde-dev/resume.json` | résumé des passages de la vraie sonde sur DEV | `3c73e9f5ca57c0412d6abd98379dc6d765802758f61488e9ee6f3ef229833a37` |
| `chronologie/ (138 fichiers, empreinte de la liste triée des empreintes)` | 69 artefacts bruts de la sonde | `eabadeac4cec482f56c9f7e82a3bb981ac47ed703f6166f2692a4b27055530ac` |
| `SHA256SUMS.txt` | empreinte de chaque fichier, dont les 45 fichiers de `sonde-dev/` (journal du relais, sortie et `result.json` de chaque scénario) | `429ce604c62f6cbeb3ff0e2b2966c49ac9f0cd11208c60b8d70a52d7f32e4c77` |

Commandes principales (depuis `frontend/` du worktree concerné) :

```
E2E_INCIDENT_PANIER=true ./node_modules/.bin/playwright test tests/e2e/incident-panier-manifeste.spec.ts --project=chromium --workers=1 --retries=0 --repeat-each=10
(même commande, --repeat-each=50, restreinte par --grep à B1, B2, B5, C2 et C3)
../node_modules/.bin/vitest run tests/unit/purchase-probe-trace.test.ts --reporter=verbose
../node_modules/.bin/vitest run tests/unit/purchase-probe-network.test.ts
bash scripts/ops/purchase-path-probe.test.sh
PURCHASE_PROBE_BASE_URL=<DEV local ou relais local> ./node_modules/.bin/playwright test -c tests/purchase-probe/playwright.config.ts
gh run download <run> -n purchase-path-probe-result        (69 passages, lecture seule)
gh pr view 2346 … ; gh pr diff 2346 ; gh pr checks 2346
```

Branche du mandat JB : `test/incident-panier-JB-20261213`, créée depuis `origin/main` au départ du mandat (`0c72bf9f398bc3abebf616cc0d60599ba25a8aeb`), base de la PR : `main`. La tête de cette branche et l'empreinte de son `git diff origin/main...HEAD` ne peuvent pas figurer dans un fichier du commit qu'elles décrivent : elles sont dans la description de la PR et dans le rapport complet remis au pilotage.

## 18. Actions remises au pilote global et actes réservés

Au pilote global (action 13-A1, départements 13, 21, 20, 22) :

1. Présenter #2346 à la tête `39e45a9` à Marwane, avec les réserves du verdict GO_WITH_WATCH, et faire mettre à jour sa description (elle décrit encore `475af7e`).
2. Faire avancer la purge (#2343, mandat IL) : c'est le correctif de la cause racine. Critère proposé en section 12.
3. Décider d'un mandat pour le lot B (points 2 et 3), avec B5 comme test rouge.
4. Rapport quotidien : séparer « repris » de « rechargement puis échec », compter les incohérences sans rechargement, corriger le mot « repris » du patch d'IO.
5. Département 21 : regarder l'identifiant de panier anonyme figé dans le HTML public, et le fait que Cloudflare serve la copie publique à une requête portant un cookie de session (section 4, dernier constat).
6. Vérifier la prévision de la section 7 après 21:37 UTC le 13 déc. : plus d'avertissement d'incohérence dans les passages de la sonde.

Réservé à Marwane : approbation et sortie de brouillon de #2346 ; toute correction applicative ; toute intervention en PROD (tag, cache, Cloudflare).

## 19. Manifeste de sortie (AEC)

- **scope_requested** : sections 5 à 11 du mandat JB.
- **scope_actually_scanned** : 12 fichiers nommés par le mandat et 11 fichiers liés (liste en section 16), le paquet `react-router` 8.0.1 (3 fichiers), 69 artefacts de la sonde, 4 rapports précédents, le diff de #2346.
- **files_read_count** : 26 fichiers de code (12 nommés, 11 liés, 3 du paquet), 138 fichiers d'artefacts (69 passages), 4 rapports et 4 mandats.
- **excluded_paths** : configuration Caddy et Cloudflare de PROD, journaux de PROD, base de données, #2343.
- **unscanned_zones** : Firefox et WebKit ; en-têtes de cache de PROD ; comportement du lien du panier en PROD.
- **corrections_proposed** : lot B (4 points), 2 indicateurs, 1 correction de libellé du patch d'IO.
- **corrections_applied** : commit `39e45a9` sur `fix/sonde-rechargement-version-io` (mandat JB, R4), 2 fichiers ; vérifications en section 9.3 et 9.4 ; limite : CI et PROD non constatées.
- **validation_executed** : tests unitaires rouges puis verts, test shell, ESLint, `tsc`, vraie sonde sur DEV (12 scénarios), recette (450 résultats), rejeu des cinq artefacts.
- **remaining_unknowns** : section 14.
- **final_status** : `PARTIAL_COVERAGE`.

## 20. Suite du 19 déc. 2026 (complément JB-2)

Les sections 1 à 19 restent le relevé du 13 déc. et ne sont pas réécrites. Ce qui change depuis :

- **Lot B écrit** (décision de Marwane du 19 déc. 2026, 14:27 UTC) : PR brouillon #2412, tête `706623ba70050b6fb2b053128c32ad4185f5a65c`, base `584f61a5411062d161208ad7eb6e6fcb3bcdbea6`. Les six liens React Router vers `/cart` passent en navigation document (`reloadDocument`). `SmartHeader.tsx` utilisait déjà un lien `<a>` et `BottomNav.tsx` ouvre le tiroir par un bouton : la liste de la section 12, point 2, est corrigée sur ce point.
- **B5 n'est plus marqué `test.fail`** dans `frontend/tests/e2e/incident-panier-manifeste.spec.ts` : il attend désormais le panier affiché avec sa ligne. Il est rouge sur `main` sans le lot B (build de `584f61a`, 19 déc. 14:50 UTC) et vert avec lui (100 essais sur 100, 15:16 à 15:27 UTC). Le spec reste inactif sans `E2E_INCIDENT_PANIER=true` ; activé sur un build sans #2412, B5 et B8 échouent.
- **Test B8 ajouté** : clic sur « Voir mon panier » avant le rechargement automatique, sur une page périmée. Avec le lot B, la requête `/cart` est annulée par ce rechargement, le client reste sur la page produit, le panier garde sa ligne une seule fois et le geste suivant ouvre le panier (50 essais sur 50). Sans le lot B, ce premier clic aboutissait. C'est la fenêtre résiduelle du correctif ; elle ne se ferme que par la purge du cache (#2343).
- **Aide `openCartByLink`** : depuis #2388 le tiroir s'ouvre seul après un ajout confirmé ; l'aide distingue ce cas de l'ouverture par le bouton d'en-tête.
- **Revalidation après ajout (section 12, point 3) : non modifiée.** Aucune limitation prouvée sûre avec React Router 8.0.1 ; détail dans #2412.

Séries du 19 déc. sur le build du lot B (Chromium, DEV) : famille A 40/40, B1 à B4 40/40, B5 à B8 50/50, famille C 30/30 en 10 répétitions ; B5 50/50 par taille d'écran et B8 50/50 en 50 répétitions. Sorties brutes hors dépôt : `JB/preuves/JB-2/`, liste et sha256 dans `SHA256SUMS-JB-2.txt`.

Niveau de la capacité « ouvrir le panier depuis une page `/pieces/` périmée, après le rechargement » : L3 sur DEV avec le lot B (non fusionné) ; BLOCKED pour L4 : approbation, fusion et tag réservés à Marwane.
