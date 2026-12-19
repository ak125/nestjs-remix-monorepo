# Maquette R3 — page conseil du filtre à huile (mandat KE)

Statut : proposition à valider par Marwane (décision 57). Rien n'est fusionné, rien n'est servi.

Ce dossier est sous `docs/audits/` parce que `docs/gammes/` n'existe pas sur `main` au
19 déc. 2026. Il se déplacera dans le dossier de la gamme quand celui-ci existera.

## 1. Critères de réception, fixés avant le premier rendu

Écrits le 19 déc. 2026, avant toute capture et avant toute modification du code.

**Niveau visé.** L3 : le build de la branche est rendu en entier sur la machine DEV, ses
loaders lisant le backend DEV en lecture seule. L4 (servi en PREPROD ou en PROD) est hors
mandat : la fusion et le tag sont réservés à Marwane.

**Risque.** Élevé : la route sert des pages indexées. La PR reste en brouillon ; elle ne
change rien à ce qui est servi.

**Pages observées.** `/blog-pieces-auto/conseils/filtre-a-huile`, et deux autres gammes R3
choisies pour leur forme différente : `plaquette-de-frein` (une section de liens META,
24 véhicules) et `bougie-d-allumage` (ni section garage, ni diagnostic, aucun véhicule).
Largeurs : 390, 1280 et 1440 px.

**A. Ce qui ne doit pas changer.** Un seul écart entre « avant » et « après », sur une seule
page ou une seule largeur, fait échouer la réception :

1. réponse HTTP 200 ;
2. `<title>`, meta description, canonical, robots et balises `og:` ;
3. H1 ;
4. ensemble des H2 et des H3 (leur texte ; seul leur ordre peut changer, et seulement
   comme le §3 l'annonce) ;
5. ensemble des ancres `id` des sections, et `#diagnostic-rapide` quand la gamme a un
   diagnostic ;
6. données structurées JSON-LD (comparées après tri des clés) ;
7. texte de chaque section (empreinte du texte, ancre par ancre) ;
8. liens du corps : tout lien retiré ou ajouté est listé au §4 ;
9. aucune erreur de console ni réponse ≥ 400 qui n'existait pas avant ;
10. aucun défilement horizontal à 390 px.

**B. Ce que la maquette doit montrer.** À 390, 1280 et 1440 px, l'ordre observé des blocs
est celui du §3. À 390 px, le premier bloc de contenu arrive avant les blocs annexes
(articles liés, fiche de référence).

**C. Code.** Un test unitaire de l'ordre des sections est vu rouge sans le changement, puis
vert. Lint, typecheck et tests unitaires du frontend sont verts en local. Le diff se limite
à la route conseil, à ses composants, à leurs tests et à ce dossier.

**D. Confidentialité.** Le diff ne contient ni identifiant de session, ni chemin de la
machine, ni lien vers un outil interne, ni mesure interne.

**Vérificateur.** `outils/capture.cjs` (captures et relevé JSON par page et par largeur) et
`outils/comparer.cjs` (comparaison des relevés « avant » et « après », critère par critère).

**Méthode de rendu.** Celle de la maquette R1 (#2210) : le build de la branche est servi par
`react-router-serve` sur un port local, derrière `outils/proxy-lecture.mjs`, qui envoie
`/img/*` et les GET `/api/*` au backend DEV et refuse toute écriture. « Avant » est le build
de `7c31fb060` (`origin/main`), « après » le build de la tête de la branche. Le service DEV
partagé n'est ni modifié ni redémarré.
