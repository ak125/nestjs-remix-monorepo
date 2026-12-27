# Préparation de l’import P53 sur base partagée

Cette proposition reste désactivée. Les unités de ce dossier ne sont pas installées.
La commande historique reste limitée aux bases jetables. Seul l'importeur P53 lit
et écrit les exports. Son pilote `scripts/seo/p53_partage.py` refuse les options
d'ajout dans `__seo_keywords`. Il ne classe pas les mots-clés et ne modifie pas les pages.

## Conditions de passage

1. Faire relire séparément ce changement, la proposition de rôle et son retrait.
   Le banc de la PR #2502 ne les livre pas. Attendre la décision du propriétaire sur
   la levée du blocage, la migration de provenance et la mise en service. L'exception
   DoD5 de #2502 ne s'étend pas à ces opérations.
2. Avant tout changement partagé, vérifier la sauvegarde restaurable, les verrous
   de la clé étrangère, la fenêtre et le registre. Isoler la migration
   `20261213_seo_keyword_measure_provenance` selon le circuit manuel approuvé.
   Ne pas lancer tout le retard du registre. Contrôler tables, vue, garde,
   triggers, politiques RLS et checksum après application.
3. Le DBA doit examiner les fonctions accessibles via PUBLIC, les privilèges
   par défaut et les utilisateurs de la base. Le pilote refuse toute routine
   SECURITY DEFINER de public directement exécutable par le rôle. Les fonctions
   de déclenchement sont contrôlées séparément. En cas de refus, inventorier
   les bénéficiaires et les dépendances avec le DBA avant tout changement.
   Ne pas révoquer de droits à PUBLIC pour débloquer ce service sans revue
   des autres consommateurs. Le script `role.sql` est une proposition
   hors migrations. Il échoue si le rôle existe ou si une table n'a pas RLS.
   Le rôle est créé NOLOGIN. Vérifier les droits effectifs et les deux fonctions
   de correspondance véhicule avant de provisionner un accès dédié, jamais le
   compte de service. Prévoir la rotation et la révocation du secret.
4. Installer la version approuvée en lecture seule dans `/opt/p53-release`.
   Prévoir Python 3, psycopg2, PyYAML, jsonschema, git et tar. Préparer un compte
   système dédié `amk-p53`, un clone complet privé dans
   `/var/lib/automecanik-p53/miroir` et une authentification Git HTTPS limitée
   à la lecture du dépôt RAW. Aucun accès en écriture à la réception. Interdire
   les réécritures d'URL, filtres et hooks locaux non approuvés.
   Le certificat racine du projet et le secret PostgreSQL sont lus dans
   `/etc/automecanik/p53/ca.pem` et `mot-de-passe`, sous contrôle root,
   fichiers 0640, groupe dédié. Connexion directe en TLS verify-full sur le port
   5432, sans variable PG ni DSN extérieur.
5. Lancer la commande sans option pour contrôler RAW uniquement. Lancer ensuite
   `--mode simulation` avec les droits dédiés. Vérifier sur la cible la durée,
   la charge du RPC véhicule, les rapprochements et le bilan. La simulation
   effectue des SELECT dans une transaction en lecture seule. L'empreinte dépend
   des identifiants des mots-clés et du référentiel. Ne jamais reprendre celle du banc.

```sh
/usr/bin/python3 -I -B /opt/p53-release/scripts/seo/p53_partage.py /var/lib/automecanik-p53/miroir --mode simulation
```

## Décision et suivi

Le propriétaire conserve l'accord hors du dépôt sous `/etc/automecanik/p53/accord.json`,
mêmes protections. Champs obligatoires du document JSON, sans champ supplémentaire.

| Champ | Valeur à vérifier |
| --- | --- |
| hote | Hôte direct exact du projet relu dans le pilote |
| initial | f51102103e9f9494a28f37ec51497434f709e2de |
| plan | Empreinte SHA-256 calculée en simulation sur la cible |
| expiration | Date limite UTC en secondes Unix, entier |
| suivre | Booléen. Faux pour le lot initial seul. Vrai uniquement si les ajouts futurs sont autorisés |

Le premier passage exige `suivre=false` et le commit initial de 43 exports et 30 312 observations.
Si RAW main avance avant ce premier passage, arrêter et faire revalider le point
de départ. N'émettre aucun accord en cas d'écart. Le mode automatique relit la
tête distante et l'accord avant les insertions puis avant la fin de transaction.
Un échec tardif annule les lignes du lot. Les séquences peuvent avancer.
Le minuteur proposé vérifie la tête toutes les dix minutes puis le lot au moins
une fois par jour. L’expiration est contrôlée même avec un reçu
récent. Après le lot initial, vérifier les 43 provenances, les 30 312 observations
dont 195 zéros et 11 volumes absents, puis exiger zéro ajout en simulation.
Pour le suivi, conserver le plan initial approuvé et attendre une nouvelle
décision avant de passer à `suivre=true`. La vérification de provenance relit
la fiche, le chemin du dérivé et son empreinte à chaque rapprochement SQL.

En amont, le minuteur de réception DEV rassemble les fichiers par identifiant,
avec Europe/Paris par défaut. Un dépôt ne suffit pas. La revue et la fusion RAW
restent obligatoires. Seules les gammes Keyword Planner publiées, affichées et de
niveau 1 ou 2 sont éligibles. Les véhicules, les fiches absentes, les rejets, un
changement des scripts ou schémas, une divergence d'interprétation et la disparition
d'un export bloquent le lot. Contrôler le journal du service et la file de réception
après chaque passage. Les nouveaux exports sont ajoutés une seule fois. Ne pas
effacer de lignes pour relancer. Un incident ou une expiration impose une nouvelle
simulation et une décision du propriétaire.

## Surveillance

Le responsable désigné dans la PR contrôle le service au démarrage puis après
1 h, 24 h et 48 h. Vérifier le reçu, les refus et les durées, l’absence de
verrou bloquant, le nombre de lignes par export, les volumes absents et nuls,
et l’absence de modification des mots-clés servis. Au premier écart, suspendre
le suivi. Une réception en attente reste à traiter dans RAW.

## Arrêt et retour arrière

Retirer l'accord, arrêter le minuteur et vérifier la fin du service. Révoquer
la connexion et examiner les sessions côté DBA. Après arrêt effectif, le script
`retrait.sql` retire les droits et politiques spécifiques et conserve les mesures.
Un retrait de données ou de schéma relève d'une décision séparée.
