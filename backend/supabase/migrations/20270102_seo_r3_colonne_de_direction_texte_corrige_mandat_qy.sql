-- =============================================================================
-- Migration : colonne de direction (gamme 1211), texte servi de la page conseils R3 corrigé (mandat QY)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 1211, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne S2_DIAG, vide, le reste. La ligne META et les textes Google ont leur propre migration.
-- =============================================================================
-- POURQUOI : kilométrage et angles sans deux sources, marques citées, liens sans numéro ou cassés, phrases internes
--    affichées, travail de l'atelier près du coussin gonflable à peine expliqué, pièces voisines sans raison.
-- ORDRE : LE GROUPE 50 PASSE D'ABORD (20270101_seo_r3_colonne_direction_danger_50). Ses huit arrivées (S2, S3, S4_DEPOSE,
--    S4_REPOSE, S5, S6, S7, S8) sont les départs de cette migration. Sans lui, elle s'arrête et rien n'est écrit.
--    Ensuite : avant ou après la R1, les textes Google et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, NULL distinct du texte vide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_colonne_de_direction_texte_corrige_mandat_qy.down.sql, à la main.

DO $qy_colonne_direction_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1). NULL vaut chr(2) : il ne se confond pas avec un texte vide.
  CREATE TEMP TABLE qy_colonne_direction_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qy_colonne_direction_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('549', '1211', 'S1', 'e048b640746b5af6cc74168f105ebe72', 'fd3b4e60c1ae4f8ca2ace901dcff11d5',
     'Colonne de direction d''une voiture : rôle et emplacement',
     $qy_txt$<p>La colonne de direction relie le volant à la <a href="/blog-pieces-auto/conseils/cremailliere-de-direction">crémaillère de direction</a> et lui transmet votre geste quand vous tournez. Sans elle, le volant ne commande plus les roues.</p>
<p><strong>Où se trouve-t-elle ?</strong> La colonne est juste derrière le volant, sous le tableau de bord, cachée par des habillages en plastique. Elle descend ensuite vers les pédales.</p>
<p><strong>De quoi est-elle faite ?</strong></p>
<ul>
<li><b>Axe de direction</b> : c'est l'arbre qui tourne avec le volant, à l'intérieur du tube de la colonne.</li>
<li><b>Cardan de colonne de direction</b> : cette articulation se trouve vers le bas, sur l'arbre intermédiaire. Elle permet à l'axe de changer d'angle pour rejoindre la crémaillère.</li>
<li><b>Réglage du volant</b> : sur beaucoup de voitures, un levier libère la colonne pour régler la hauteur ou la profondeur. Réglez le volant à l'arrêt, verrouillez-le, puis seulement roulez.</li>
<li><b>Antivol</b> : le <a href="/pieces/neiman-1367.html">neiman</a> ou un verrou électrique bloque la colonne quand la voiture est garée.</li>
<li><b>Commandes</b> : la <a href="/pieces/commande-d-eclairage-809.html">commande d'éclairage</a> et la <a href="/pieces/commande-d-essuie-glace-751.html">commande d'essuie-glace</a> sont fixées en haut de la colonne.</li>
<li><b>Contacteur tournant</b> : placé sous le volant, il garde le coussin gonflable et les boutons du volant reliés à la voiture quand vous tournez. On l'appelle aussi ressort spiral.</li>
<li><b>Assistance électrique</b> : sur certaines voitures, le moteur qui aide à tourner le volant est monté sur la colonne, avec ses capteurs.</li>
</ul>
<p><strong>Que fait-elle en cas de choc ?</strong> De nombreuses colonnes s'enfoncent pour protéger le conducteur. Après un accident, même si le volant semble normal, faites contrôler la colonne avant de rouler.</p>
<p>Pour le sens exact des mots, lisez la <a href="/reference-auto/colonne-de-direction">définition de la colonne de direction</a>.</p>$qy_txt$),
    ('551', '1211', 'S2', '2d9d8d5f0908159802e747e0e5622b28', 'b9fcf71f97cbb37700b599ba33f4f332',
     'Colonne de direction : symptômes et moment de la changer',
     $qy_txt$<p>Une colonne de direction usée se signale surtout par du jeu dans le volant, un point dur ou un bruit quand vous tournez. Il n'y a pas de kilométrage fixe : l'atelier la change si son contrôle montre un défaut.</p>
<p><strong>Les symptômes à prendre au sérieux :</strong></p>
<ul>
<li><b>Jeu dans le volant</b> : il bouge de haut en bas, de côté, ou tourne un peu sans que les roues suivent. Même léger, ce jeu compte. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Point dur ou volant dur</b> : un cardan grippé peut bloquer le volant à certains angles. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Craquement, claquement ou frottement</b> : un roulement ou un cardan peut être usé. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Volant qui revient mal après un virage</b> : une pièce de la direction force peut-être. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Voyant de direction allumé</b> : l'assistance électrique a peut-être un défaut. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Volant qui ne se verrouille plus après le réglage</b> : il peut bouger en roulant. Ne démarrez pas et faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Voyant de coussin gonflable, klaxon ou boutons du volant en panne</b> : le contacteur tournant est peut-être abîmé. Ne démontez rien et ne roulez pas. Faites venir un professionnel ou faites remorquer la voiture.</li>
</ul>
<p><strong>Colonne ou crémaillère ?</strong> Un signe oriente, il ne désigne pas la pièce. Du jeu ou un claquement peut aussi venir d'une <a href="/blog-pieces-auto/conseils/rotule-de-direction">rotule de direction</a> ou de la crémaillère. L'atelier contrôle l'ensemble avant de commander.</p>
<p><strong>Que se passe-t-il si vous continuez à rouler ?</strong> Le volant peut se bloquer. Si une liaison se desserre et se sépare, les roues ne répondent plus au volant. Au moindre de ces signes, arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.</p>
<p><strong>Et au contrôle technique ?</strong> Une colonne mal fixée ou un réglage du volant qui ne se verrouille plus est une défaillance majeure. La défaillance est critique en cas de risque très grave de détachement. Ne roulez pas avec un tel défaut, même pour aller au contrôle : faites remorquer la voiture jusqu'à un atelier.</p>$qy_txt$),
    ('conseil-1211-S3-1771439204053', '1211', 'S3', '95e88263689a93411e2b9540915344ae', '856f4845c908c86b0cfbe2f553bcb5b4',
     'Comment choisir votre colonne de direction ?',
     $qy_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : la marque, le modèle, l'année et la motorisation exacte.</li>
<li><b>Référence d'origine</b> : demandez-la à l'atelier. Ne démontez ni le volant ni les habillages pour la lire : le coussin gonflable est juste à côté.</li>
<li><b>Assistance</b> : certaines colonnes portent un moteur électrique et des capteurs, d'autres non. Gardez le type monté d'origine.</li>
<li><b>Réglage du volant</b> : fixe, en hauteur, ou en hauteur et en profondeur : il doit être le même.</li>
<li><b>Fixations, longueur et connecteurs</b> : comparez la fiche du produit avec les renseignements donnés par l'atelier.</li>
<li><b>Contenu</b> : regardez si l'arbre intermédiaire, le cardan et l'antivol sont fournis. Sinon, l'atelier doit savoir s'il peut reprendre ceux d'origine.</li>
<li><b>Programmation</b> : pour une colonne à assistance électrique, demandez avant l'achat si l'atelier a l'outil de diagnostic adapté à la voiture.</li>
</ul>
<p><strong>Le cardan se vend-il seul ?</strong> Cela dépend de la voiture. Il existe parfois seul, parfois avec l'arbre intermédiaire, parfois seulement avec la colonne. L'atelier trouve d'abord la pièce usée, puis vous commandez.</p>
<p><strong>Un doute sur la référence ?</strong> Prenez la carte grise : le numéro d'identification du véhicule (VIN), en case E, aide à retrouver la bonne pièce.</p>
<p><strong>La direction a déjà un défaut ?</strong> Jeu, même léger, point dur, bruit ou voyant : ne roulez pas en attendant la pièce. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</p>
<p>Les références se trouvent sur la <a href="/pieces/colonne-de-direction-1211.html">page des colonnes de direction</a>.</p>$qy_txt$),
    ('552', '1211', 'S4_DEPOSE', 'f87cde04ed7365ad84ca06c4bc517df8', '5587f5c0b03e80b7a695f589636a2c45',
     'Changer la colonne de direction : le démontage par l''atelier',
     $qy_txt$<p><strong>Danger : le coussin gonflable du volant peut se déclencher pendant le travail et tuer.</strong> Seul un professionnel formé à ce système peut intervenir. Confiez tout le travail à un atelier, du début à la fin. Les étapes ci-dessous expliquent ce qu'il fait. Ne les réalisez pas vous-même : elles ne remplacent pas la procédure de la voiture.</p>
<p><strong>Comment la voiture arrive-t-elle à l'atelier ?</strong> Avec du jeu, même léger, un point dur, un bruit ou un voyant allumé, elle est remorquée. Personne ne la conduit.</p>
<p><strong>Avant de commencer,</strong> l'atelier vérifie la référence de la colonne neuve, les vis et écrous neufs demandés par la procédure et l'outil de diagnostic. S'il manque quelque chose, rien n'est démonté. Si le moteur doit tourner à la fin, il place dès le départ la voiture dehors, loin des portes et des fenêtres. La voiture n'est ni conduite ni poussée avant la fin du remontage et des contrôles.</p>
<ol>
<li><strong>L'atelier immobilise la voiture</strong> : elle doit déjà se trouver sur un sol plat et dur. Sinon, elle est remorquée, ou un professionnel vient sur place. Le moteur est arrêté, le frein de stationnement serré et les roues calées.</li>
<li><strong>L'atelier relève les défauts</strong> : la voiture est calée et le moteur reste arrêté. L'atelier note les codes et ne les efface que si la procédure le prévoit. Il ne démonte rien à cette étape.</li>
<li><strong>L'atelier place le volant droit</strong> : la voiture est calée et le moteur arrêté. Les roues avant et le volant sont droits. La direction est ensuite bloquée dans cette position selon la procédure, jusqu'au remontage.</li>
<li><strong>L'atelier met le système hors tension</strong> : voiture calée, il respecte la position du contact et la procédure de déconnexion de la batterie prescrites par le constructeur pour ce véhicule. Il respecte chaque délai prescrit, avant comme après la déconnexion, et vérifie la mise en sécurité du système avant toute intervention. Sans cette procédure, il s'arrête.</li>
<li><strong>Le professionnel formé retire le coussin gonflable</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Il manipule et range le coussin comme le demande la procédure. Selon TRW, il le pose toujours côté rembourré vers le haut. Il ne mesure rien sur ses fils. Personne d'autre ne touche au coussin ni à ses connecteurs.</li>
<li><strong>L'atelier retire le volant</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Le coussin gonflable est déjà retiré. Avant de dégager le volant, l'atelier vérifie que les roues et la direction restent droites et immobilisées. Il empêche le contacteur tournant de pivoter pendant la dépose, selon la procédure du véhicule. L'atelier repère la position du volant sur l'axe, retire sa fixation, puis retire le volant sans le forcer.</li>
<li><strong>L'atelier protège le contacteur tournant</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. L'atelier maintient le contacteur centré et l'immobilise au moment prescrit. Si sa position est incertaine, il s'arrête et suit la procédure du constructeur sans le tourner au hasard. Le contacteur et les commandes d'éclairage et d'essuie-glace sont ensuite retirés, si la procédure le demande.</li>
<li><strong>L'atelier débranche l'antivol et les capteurs</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Les habillages sont retirés. Les connecteurs sont débranchés sans tirer sur les fils, et le faisceau est dégagé de la colonne.</li>
<li><strong>L'atelier lève la voiture, seulement si la procédure le demande</strong> : sol plat et dur, frein de stationnement serré, roues restées au sol calées, personne dessous. La voiture est levée aux points prévus, puis posée sur un pont ou des chandelles. Si elle bouge, la levée s'arrête. Personne ne travaille sous une voiture tenue par un cric seul.</li>
<li><strong>L'atelier sépare l'arbre de direction</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. La voiture est stable et l'arbre est soutenu. L'atelier repère la position de l'arbre par rapport à la colonne. Il retire le verrouillage de la fixation du cardan, s'il existe, sans libérer le maintien de la direction. Il retire ensuite cette fixation. Si l'arbre résiste, il s'arrête et ne force pas.</li>
<li><strong>L'atelier soutient la colonne, puis la dévisse</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. La colonne est soutenue avant de toucher à la première vis, et jusqu'à sa sortie. Dans le doute, rien n'est desserré.</li>
<li><strong>L'atelier sort la colonne</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. La colonne est portée, jamais pendue à un câble. Si elle coince, l'atelier s'arrête, cherche ce qui la retient et ne force pas.</li>
</ol>$qy_txt$),
    ('553', '1211', 'S4_REPOSE', '2d5e76fed23c94b1c8e9de790a8089a8', '14295cc296473515997174b0f08ef217',
     'Remplacer la colonne de direction : le remontage par l''atelier',
     $qy_txt$<p><strong>Ces étapes décrivent le travail de l'atelier. Ne les réalisez pas vous-même : le coussin gonflable peut se déclencher et tuer.</strong> La voiture est toujours calée, contact coupé, batterie débranchée, roues droites. Elle n'est ni conduite ni poussée avant la fin des contrôles.</p>
<p>Chaque vis et chaque écrou est serré au couple de la procédure. Ceux que le constructeur demande de changer sont neufs. Filetage abîmé, pièce bloquée, jeu ou pièce manquante : l'atelier s'arrête et la voiture ne roule pas.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ol>
<li><strong>L'atelier compare les deux colonnes</strong> : la voiture est calée et la batterie débranchée. Fixations, longueur, connecteurs, réglage et assistance doivent être identiques. En cas d'écart, la neuve n'est pas montée et la voiture ne roule pas.</li>
<li><strong>L'atelier contrôle l'arbre et le cardan</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Le cardan doit bouger librement, sans jeu ni point dur. Sinon, il est remplacé, seul ou avec son arbre selon la voiture. La voiture ne roule pas tant que ce n'est pas fait.</li>
<li><strong>L'atelier fixe la colonne</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. La colonne est soutenue jusqu'à ce que toutes ses fixations soient en place, puis serrées au couple. Aucun câble n'est pincé. Si la colonne ne se place pas librement, l'atelier s'arrête.</li>
<li><strong>L'atelier raccorde l'arbre de direction</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. La voiture est stable et l'arbre est soutenu. Les repères pris au démontage sont alignés. La fixation du cardan est remise et serrée au couple, puis son verrouillage est remis. S'il reste du jeu, la voiture ne roule pas.</li>
<li><strong>L'atelier redescend la voiture, si elle a été levée</strong> : les serrages faits par-dessous sont terminés et les outils retirés. Si des roues ont été retirées, elles sont remises et leurs écrous préserrés. Avant la descente, moteur arrêté, contact coupé, la voiture est stable, les roues restées au sol sont calées et personne n'est dessous. Sur un pont, l'atelier suit la procédure du pont. Sur chandelles, il reprend la charge aux points prévus, juste assez pour les libérer, puis les retire sans se glisser dessous. Il abaisse la voiture et termine le serrage des roues selon la procédure du véhicule. Une fois au sol, la voiture est calée.</li>
<li><strong>L'atelier remet l'antivol et les connecteurs</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Chaque connecteur est enfoncé et verrouillé, sauf ceux du coussin gonflable, que personne ne touche à cette étape. Le faisceau est fixé sans tension.</li>
<li><strong>L'atelier remet le contacteur tournant</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Le contacteur est centré selon la procédure avant d'être fixé. Son blocage est retiré au moment qu'elle prévoit. Mal centré, il peut casser ou fausser la mesure d'angle du volant. Les commandes et les habillages sont remis ensuite.</li>
<li><strong>L'atelier remet le volant</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Les roues sont droites et le repère du volant est aligné avec celui de l'axe. La fixation du volant est serrée au couple, avec une vis ou un écrou neuf si la procédure le demande. La direction reste bloquée jusqu'au moment prévu par la procédure.</li>
<li><strong>Le professionnel formé remet le coussin gonflable</strong> : La voiture est calée, le contact coupé, la batterie débranchée et tous les délais prescrits écoulés. Lui seul rebranche le coussin gonflable, verrouille son connecteur et le fixe, selon la procédure du constructeur.</li>
<li><strong>L'atelier vérifie la zone des pédales</strong> : la voiture est calée et la batterie encore débranchée. Le tapis est remis à plat, aucun outil ne reste au sol et rien ne gêne les pédales.</li>
<li><strong>Le professionnel formé rebranche la batterie</strong> : voiture calée, intervention terminée et tout le monde dégagé, le professionnel formé au système de coussin gonflable rétablit l'alimentation en respectant la position du contact, l'ordre et les délais prescrits par le constructeur pour ce véhicule. Selon TRW, personne ne doit alors se trouver dans la voiture.</li>
<li><strong>L'atelier étalonne la direction</strong> : la voiture est calée, au sol, et personne n'est dessous ni près des roues. Le blocage de la direction est retiré comme le prévoit la procédure. Si le moteur doit tourner, la voiture est déjà dehors, loin des portes et des fenêtres. Si le constructeur le prévoit, l'atelier étalonne le capteur d'angle du volant avec un outil de diagnostic. Si l'étalonnage prescrit échoue ou reste à faire, l'atelier ne passe pas à l'essai final et ne remet pas la voiture au conducteur. Si un voyant de direction ou de coussin gonflable reste allumé, la voiture ne roule pas.</li>
<li><strong>L'atelier finit par les contrôles, puis l'essai</strong> : avant tout démarrage, la voiture est calée, dehors, loin des portes et des fenêtres, et personne n'est dessous ni près des roues. Le volant est droit, sans jeu ni point dur. L'atelier vérifie à l'arrêt que rien ne gêne les pédales et que la commande de frein répond comme le prévoit le constructeur. Au moindre doute, aucun essai roulant. Le professionnel ne commence l'essai qu'après validation de tous les contrôles à l'arrêt, notamment les serrages et verrouillages, la liberté de la direction et des pédales, l'absence de voyant de défaut et la réussite de l'étalonnage prescrit. Si un point manque ou si un doute subsiste, la voiture reste immobilisée. Le professionnel réalise cet essai à faible vitesse hors de la voie publique. Bosch le précise pour ses systèmes de direction électrique. Au premier défaut, le professionnel s'arrête en sécurité et la voiture ne repart pas.</li>
</ol>$qy_txt$),
    ('conseil-1211-S5-1771439204117', '1211', 'S5', '239c3b81e9445e262ee310f4f53e34f7', '1f030afa4cfa7544340a6edbceedd110',
     'Erreurs à éviter avec une colonne de direction',
     $qy_txt$<ul>
<li><b>Démonter le volant soi-même</b> : le coussin gonflable peut se déclencher et tuer, même contact coupé et batterie débranchée. N'y touchez pas. Seul un professionnel formé intervient après la mise en sécurité du système et le respect de tous les délais du constructeur.</li>
<li><b>Se fier à un délai lu sur Internet</b> : le temps d'attente change d'une voiture à l'autre. Seule la procédure du constructeur compte, et l'atelier l'applique.</li>
<li><b>Laisser tourner le contacteur sous le volant</b> : il casse ou se décale. Le coussin gonflable peut alors ne plus fonctionner. L'atelier maintient le contacteur centré et l'immobilise au moment prescrit. Si sa position est incertaine, il s'arrête et suit la procédure du constructeur sans le tourner au hasard.</li>
<li><b>Forcer le volant ou son levier de réglage</b> : vous pouvez abîmer la colonne. Si le volant ne se verrouille plus, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Régler le volant en roulant</b> : vous pouvez perdre le contrôle. Réglez-le à l'arrêt et vérifiez qu'il est verrouillé avant de rouler.</li>
<li><b>Réparer une colonne à moteur électrique</b> : pour la colonne décrite dans sa notice, TRW l'interdit et demande de la remplacer entière. Un défaut d'assistance ? Ne roulez pas et faites remorquer la voiture.</li>
<li><b>Réutiliser une vis à usage unique</b> : elle peut se desserrer. L'atelier pose les vis et écrous neufs que demande la procédure.</li>
<li><b>Oublier l'étalonnage</b> : le capteur d'angle du volant peut donner une mauvaise mesure et l'antidérapage (ESP) peut se couper. L'atelier réalise les réglages et étalonnages prescrits pour ce véhicule. S'il en manque un, ou si un voyant reste allumé, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Rouler en attendant la pièce</b> : jeu, même léger, point dur, bruit ou voyant : arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</li>
</ul>$qy_txt$),
    ('conseil-1211-S6-20260301', '1211', 'S6', '374dbdf9ca981a8ea5fd128584bf4eb0', '5ccd4ce5260a223d068765fd8d3a3dc7',
     'Vérifications après le changement de la colonne',
     $qy_txt$<p><strong>Ne reprenez pas la voiture avant la fin de ces contrôles.</strong> L'atelier les fait à l'arrêt, puis vous les confirme. Un point manque ou vous doutez ? Ne roulez pas et faites remorquer la voiture.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ul>
<li><b>Fixations</b> : l'atelier confirme que la colonne, le cardan et le volant sont serrés au couple, et que chaque verrouillage est remis. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Jeu</b> : le volant ne bouge ni de haut en bas, ni de côté, ni d'avant en arrière. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Position</b> : le volant est droit quand les roues sont droites. Sinon, ne démontez ni le volant ni le coussin gonflable, ne roulez pas et faites remorquer la voiture jusqu'à un professionnel formé.</li>
<li><b>Réglage du volant</b> : voiture arrêtée, l'atelier vérifie que le volant se verrouille dans la position choisie. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Voyants</b> : avant de démarrer, l'atelier vérifie que la voiture est calée dehors, loin des ouvertures, et que personne n'est dessous ni près des roues. Les voyants du coussin gonflable et de la direction s'éteignent ensuite. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Étalonnage</b> : si le constructeur impose un étalonnage, l'atelier en confirme la réussite. S'il manque ou a échoué, ne roulez pas et faites transporter la voiture.</li>
<li><b>Commandes</b> : klaxon, feux, clignotants, essuie-glaces et boutons du volant fonctionnent. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Antivol</b> : l'atelier vérifie, voiture arrêtée, que l'antivol libère bien la colonne. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Rotation du volant</b> : l'atelier la contrôle selon la procédure, voiture calée, personne dessous ni près des roues. Il n'y a ni craquement, ni point dur, ni frottement. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Pédales</b> : l'atelier vérifie à l'arrêt que rien ne gêne les pédales et que la commande de frein répond comme le prévoit le constructeur. Au moindre doute, aucun essai roulant : ne roulez pas et faites remorquer la voiture.</li>
</ul>
<p><strong>L'essai vient en dernier,</strong> une fois tous ces points validés. Si un point manque ou si un doute subsiste, la voiture reste immobilisée. Le professionnel réalise cet essai à faible vitesse hors de la voie publique. Bosch le précise pour ses systèmes de direction électrique. Au premier défaut, le professionnel s'arrête en sécurité et la voiture ne repart pas.</p>
<p><strong>Et ensuite ?</strong> Si du jeu, un bruit, un point dur ou un voyant apparaît dans les semaines qui suivent, arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à l'atelier.</p>$qy_txt$),
    ('conseil-1211-S_GARAGE-1775230167930', '1211', 'S_GARAGE', '5214d5b37e810568cd91a3b936e1e5f1', '71ae03308c353e6564bf35e172fed6dd',
     'Pourquoi confier la colonne de direction à un atelier ?',
     $qy_txt$<div class="garage-callout"><p><strong>Le changement de la colonne de direction est un travail de professionnel :</strong></p>
<ul>
<li>Le coussin gonflable peut se déclencher et tuer. Il faut une formation pour y toucher.</li>
<li>Le contacteur tournant casse si le volant ou l'axe tourne sans précaution.</li>
<li>Une liaison mal serrée peut se séparer. Les roues ne répondent alors plus au volant.</li>
<li>Une colonne à assistance électrique demande un outil de diagnostic adapté.</li>
<li>Le bruit ou le jeu peut venir d'une autre pièce : il faut contrôler toute la direction avant de commander.</li>
</ul>
<p>Jeu, même léger, point dur, bruit ou voyant : ne conduisez pas la voiture jusqu'à l'atelier, faites-la remorquer. Demandez un devis qui sépare la pièce, la main-d'œuvre, les vis neuves et l'étalonnage.</p></div>$qy_txt$),
    ('554', '1211', 'S7', 'd5e81e0bc8f024cdd99482c3fa96b2d9', '6c137e0efae082558da76a4ffaa7f4b0',
     'Pièces à contrôler avec la colonne de direction',
     $qy_txt$<p>L'atelier contrôle ces pièces pendant le travail, voiture calée, contact coupé et batterie débranchée. N'y touchez pas vous-même : le coussin gonflable est tout près.</p>
<ul>
<li><strong>Cardan et arbre intermédiaire</strong> : usés, ils donnent du jeu, un point dur ou un claquement, comme une colonne abîmée. Ne roulez pas avec ce défaut et faites remorquer la voiture.</li>
<li><strong>Contacteur tournant</strong> : sous le volant, il doit rester centré pendant l'intervention. S'il est abîmé, le coussin gonflable et le klaxon peuvent ne plus fonctionner. Voyant allumé : ne roulez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/neiman-1367.html">Neiman</a></strong> : cet antivol passe parfois de l'ancienne colonne à la neuve. S'il bloque ou accroche, ne roulez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/cremailliere-de-direction-286.html">Crémaillère de direction</a></strong> : la colonne s'y raccorde. Si la crémaillère a du jeu, changer la colonne ne corrige pas la direction. Ne roulez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/rotule-de-direction-2066.html">Rotule de direction</a></strong> : usée, elle donne aussi du jeu et des claquements. L'atelier la contrôle avant d'accuser la colonne. Avec du jeu, même léger, ne roulez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : sur une direction hydraulique, une pompe en panne rend le volant dur, comme un cardan grippé. Volant dur : ne roulez pas et faites remorquer la voiture.</li>
</ul>
<p><strong>À prévoir aussi :</strong> les vis et écrous neufs que demande la procédure, dont celui du volant ou du cardan selon la voiture.</p>$qy_txt$),
    ('conseil-1211-S8-1771439204165', '1211', 'S8', '596a1c04a34fb3c594e064e86a4076ad', '660c1159de6f811e313796302ca0ffec',
     'Questions fréquentes sur la colonne de direction',
     $qy_txt$<details><summary><b>Comment savoir si la colonne de direction est usée ?</b></summary><p>Le volant a du jeu, accroche à certains angles ou craque quand vous tournez. Une rotule, le cardan ou la crémaillère peut donner les mêmes signes : seul un contrôle en atelier tranche. Dans tous ces cas, arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Peut-on rouler avec une colonne de direction usée ?</b></summary><p>Non. Le volant peut se bloquer ou ne plus commander les roues. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture jusqu'à un atelier, même si le jeu est léger.</p></details>
<details><summary><b>Quel bruit fait une colonne de direction usée ?</b></summary><p>Un craquement, un claquement ou un frottement près du volant quand vous tournez. Ne cherchez pas à le reproduire en roulant. Arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Peut-on changer seulement le cardan de la colonne de direction ?</b></summary><p>Oui, sur certaines voitures. Sur d'autres, il se change avec l'arbre intermédiaire ou avec la colonne. C'est un travail d'atelier, car l'axe doit rester en position pour ne pas abîmer le contacteur du coussin gonflable. Si le cardan a du jeu ou accroche, ne roulez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Quelle différence entre l'axe et la colonne de direction ?</b></summary><p>L'axe de direction est l'arbre qui tourne avec le volant. La colonne est l'ensemble : l'axe, le tube qui le guide, les fixations et souvent l'antivol ou le réglage du volant.</p></details>
<details><summary><b>Peut-on changer une colonne de direction soi-même ?</b></summary><p>Non. Le coussin gonflable peut se déclencher et tuer, même batterie débranchée, et seul un professionnel formé peut y toucher. La voiture ne roule qu'après le contrôle des serrages, des voyants et de la position du volant. Si la direction a un défaut, faites remorquer la voiture jusqu'à l'atelier.</p></details>
<details><summary><b>Faut-il un réglage après le changement de la colonne ?</b></summary><p>Oui, si le constructeur le prévoit. L'atelier réalise les réglages et étalonnages prescrits pour ce véhicule. Si l'un d'eux manque ou a échoué, si le volant est de travers ou si un voyant reste allumé, ne roulez pas : faites contrôler sur place ou faites transporter la voiture.</p></details>
<details><summary><b>Tous les combien changer la colonne de direction ?</b></summary><p>Il n'y a ni durée ni kilométrage fixe. Elle se change quand l'atelier constate un défaut. Jeu, même léger, point dur, bruit ou voyant : arrêtez-vous en lieu sûr, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Que faut-il changer en même temps que la colonne ?</b></summary><p>Les vis et écrous que le constructeur demande de remplacer. Le cardan, la <a href="/blog-pieces-auto/conseils/rotule-de-direction">rotule de direction</a> et la <a href="/blog-pieces-auto/conseils/cremailliere-de-direction">crémaillère</a> se contrôlent, puis se changent seulement s'ils ont un défaut. Avec du jeu, même léger, la voiture ne roule pas.</p></details>
<details><summary><b>Faut-il changer la colonne après un accident ?</b></summary><p>L'atelier le décide après contrôle. De nombreuses colonnes sont faites pour s'enfoncer lors d'un choc, et le dommage ne se voit pas toujours depuis le siège. Ne roulez pas avant ce contrôle : faites remorquer la voiture.</p></details>$qy_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qy_colonne_direction_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qy_colonne_direction_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QY colonne_direction_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  -- Titre NULL au départ : contrôlé en clair, en plus de l'empreinte.
  IF EXISTS (SELECT 1 FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN ('conseil-1211-S6-20260301') AND c.sgc_title IS NOT NULL) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3 : titre NULL attendu différent ; rien n''est écrit';
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qy_colonne_direction_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qy_colonne_direction_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_r3)) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3 : une autre colonne a changé';
  END IF;
END
$qy_colonne_direction_r3$;
