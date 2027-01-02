-- =============================================================================
-- Migration : crémaillère de direction (gamme 286), texte servi de la page conseils R3 corrigé (mandat QX)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 286, 11 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META et les textes Google ont leur propre migration.
-- =============================================================================
-- POURQUOI : nom de la pièce mal écrit, kilométrages sans deux sources, même cause donnée au diagnostic pour des
--    signes différents, remplacement de la pompe prescrit dans tous les cas, extraits bruts d'un bulletin,
--    pièces voisines sans raison, phrases internes affichées.
-- ORDRE : APRÈS le lot de sécurité 20270101_seo_r3_cremaillere_direction_danger_49_v2. Sans lui, celle-ci s'arrête.
--    Ensuite, avant ou après la R1, les textes Google et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_cremailliere_de_direction_texte_corrige_mandat_qx.down.sql, à la main.

DO $qx_cremailliere_direction_r3$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1). NULL vaut chr(2) : il ne se confond pas avec un texte vide.
  CREATE TEMP TABLE qx_cremailliere_direction_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qx_cremailliere_direction_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('218', '286', 'S1', 'c5da16a14f3715f5cd16b573949c85ba', '72934361d4d43ad2f54eadc6e49e00dc',
     'La crémaillère de direction, c''est quoi ?',
     $qx_txt$<p>La crémaillère de direction est une barre dentée qui oriente les roues avant de la voiture quand vous tournez le volant. Un petit pignon, relié à la colonne de direction, fait glisser cette barre vers la gauche ou vers la droite.</p>
<p><strong>Où se trouve-t-elle dans la voiture ?</strong> La crémaillère est à l'avant, en travers, entre les deux roues. Selon le modèle, elle est fixée à la traverse, au berceau ou au tablier.</p>
<p><strong>À quoi est-elle reliée ?</strong> La crémaillère est reliée au volant par la <a href="/blog-pieces-auto/conseils/colonne-de-direction">colonne de direction</a>. À chaque bout, une barre de direction, appelée aussi biellette, relie la crémaillère à la <a href="/blog-pieces-auto/conseils/rotule-de-direction">rotule de direction</a> de la roue. Un soufflet en caoutchouc protège chaque extrémité.</p>
<p><strong>Vous cherchez un embout de crémaillère ?</strong> Deux pièces se trouvent à ses extrémités. La rotule axiale se visse dans la crémaillère, sous le soufflet. La rotule de direction se fixe côté roue. Aucune des deux n'est la crémaillère elle-même.</p>
<p><strong>Les types d'assistance</strong></p>
<ul>
<li><b>Crémaillère hydraulique</b> : une <a href="/blog-pieces-auto/conseils/pompe-de-direction-assistee">pompe de direction assistée</a> envoie du liquide sous pression pour aider à tourner les roues.</li>
<li><b>Crémaillère de direction électrique</b> : un moteur électrique et des capteurs aident à tourner le volant, sans liquide.</li>
<li><b>Assistance électro-hydraulique</b> : un moteur électrique entraîne la pompe qui met le liquide sous pression.</li>
<li><b>Crémaillère sans assistance</b> : seule la force de vos bras tourne les roues.</li>
</ul>
<p>Pour le sens exact des mots, voyez la <a href="/reference-auto/cremailliere-de-direction">définition de la crémaillère de direction</a>.</p>$qx_txt$),
    ('219', '286', 'S2', 'f066c4968f432e0d7c9b3386712f8a36', 'f3def048eebeb5d459050e08d5591fd2',
     'Quand changer la crémaillère de direction ?',
     $qx_txt$<p>Après diagnostic, l'atelier détermine si la crémaillère doit être remplacée. Il n'y a pas de kilométrage fixe : seul l'état de la pièce compte.</p>
<p><strong>Les signes à prendre au sérieux :</strong></p>
<ul>
<li><b>Liquide sous la voiture</b> : la crémaillère, un tuyau ou la pompe fuit peut-être. Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier. Ne cherchez pas la fuite vous-même. Ne faites pas l'appoint pour repartir.</li>
<li><b>Volant dur</b> : un volant dur peut signaler un défaut d'assistance ou un grippage. Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Jeu au volant</b> : même léger, il compte. Les roues répondent avec retard. Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Claquement ou grincement en tournant</b> : une pièce de la direction est peut-être desserrée ou usée. Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</li>
<li><b>Voyant de direction allumé</b> : si le voyant de direction reste allumé après le démarrage ou s'allume en roulant, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><b>Soufflet fendu</b> : l'eau et la saleté peuvent abîmer la crémaillère. Faites contrôler la direction sur place avant de repartir. Si ce contrôle est impossible ou si un doute subsiste, faites transporter la voiture.</li>
</ul>
<p><strong>Que se passe-t-il si vous attendez ?</strong> Le volant peut devenir beaucoup plus lourd d'un coup, et le jeu peut vous faire perdre le contrôle de la voiture. Fuite, volant dur, jeu, même léger, claquement ou voyant qui reste allumé : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</p>
<p><strong>Et au contrôle technique ?</strong> Au contrôle technique, le défaut d'étanchéité de la crémaillère seule est mineur sans gouttelettes et majeur avec formation de gouttelettes. Une fuite de liquide du système d'assistance relève aussi d'un contrôle distinct et constitue une défaillance majeure. En cas de fuite suspectée, ne roulez pas et faites remorquer la voiture.</p>$qx_txt$),
    ('conseil-286-S2_DIAG-1775229736465', '286', 'S2_DIAG', '642e609c8f9cccce9b47c43ed45af18c', '9e4380a644d8daad95a59d192dc72ee7',
     'Diagnostic : la crémaillère ou une autre pièce ?',
     $qx_txt$<table><thead><tr><th>Ce que vous remarquez</th><th>Pièces à contrôler</th><th>Que faire</th></tr></thead><tbody>
<tr><td>Liquide de direction sous la voiture, ou niveau qui baisse</td><td>Crémaillère, tuyaux, raccords, pompe</td><td>Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier. Ne cherchez pas la fuite vous-même et restez à distance. Ne faites pas l'appoint pour repartir. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</td></tr>
<tr><td>Liquide dans un soufflet</td><td>Joints à l'intérieur de la crémaillère</td><td>Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</td></tr>
<tr><td>Volant dur</td><td>Niveau du liquide, pompe, assistance électrique, rotules, puis crémaillère</td><td>Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</td></tr>
<tr><td>Jeu au volant, même léger</td><td>Rotules et barres de direction, colonne, puis crémaillère</td><td>Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</td></tr>
<tr><td>Claquement en braquant</td><td>Rotules, fixations de la crémaillère, colonne, puis crémaillère</td><td>Arrêtez-vous en sécurité et ne repartez pas : faites remorquer la voiture jusqu'à un atelier.</td></tr>
<tr><td>Voyant de direction allumé</td><td>Batterie, capteurs, assistance électrique</td><td>Si le voyant de direction reste allumé après le démarrage ou s'allume en roulant, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. L'atelier relève et note les codes avant de les effacer.</td></tr>
<tr><td>Soufflet fendu, direction normale</td><td>Soufflet, puis ce qu'il protège</td><td>Faites contrôler la direction sur place avant de repartir. Si ce contrôle est impossible ou si un doute subsiste, faites transporter la voiture.</td></tr>
<tr><td>Volant de travers après un changement de crémaillère</td><td>Montage, centrage de la crémaillère, géométrie</td><td>Ne roulez pas. Faites venir l'atelier sur place, ou faites transporter la voiture.</td></tr>
</tbody></table>
<p>Un signe oriente le contrôle, il ne désigne pas la pièce. L'atelier examine d'abord les soufflets, les rotules, les barres et la colonne.</p>$qx_txt$),
    ('776', '286', 'S3', '3c779e9bdb5c2c72d718824b760507b2', 'ffb9e22fae8501d091c34006bb159c7d',
     'Comment choisir votre crémaillère de direction ?',
     $qx_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : la marque, le modèle, l'année et la motorisation exacte.</li>
<li><b>Référence d'origine</b> : elle figure en général sur l'ancienne crémaillère. Ne passez pas sous la voiture pour la lire : demandez-la à l'atelier.</li>
<li><b>Type d'assistance</b> : hydraulique, électrique ou sans assistance. Une crémaillère ne remplace pas celle d'un autre type.</li>
<li><b>Fixations et longueur</b> : elles doivent être les mêmes que sur l'ancienne pièce.</li>
<li><b>Raccords</b> : comparez la fiche du produit avec les renseignements fournis par l'atelier, sans passer sous la voiture ni ouvrir de raccord.</li>
<li><b>Contenu</b> : regardez si les barres de direction, les rotules et les soufflets sont fournis.</li>
<li><b>Électronique</b> : certaines crémaillères électriques se programment après la pose, quand le constructeur le prévoit. Vérifiez avant l'achat que l'atelier peut le faire.</li>
</ul>
<p><strong>Un doute sur la référence ?</strong> Prenez la carte grise : le numéro d'identification du véhicule (VIN), en case E, aide à retrouver la bonne référence.</p>
<p><strong>La direction a déjà un défaut ?</strong> Jeu, même léger, volant dur, claquement ou fuite : ne roulez pas en attendant la pièce. Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</p>
<p>Les références se trouvent sur la <a href="/pieces/cremailliere-de-direction-286.html">page des crémaillères de direction</a>.</p>$qx_txt$),
    ('220', '286', 'S4_DEPOSE', 'da3172a5168c69d112efcfff50174d1b', '9b5784956a00c54477dd214d7e34f604',
     'Démontage de la crémaillère : ce que fait l''atelier',
     $qx_txt$<p><strong>Confiez ce travail à un atelier dès le départ.</strong> Selon le montage, l'atelier immobilise le volant pour protéger le contacteur tournant, met le circuit hydraulique hors pression avant de l'ouvrir ou programme l'assistance électrique. Il contrôle la géométrie avant de rouler. Les étapes ci-dessous vous aident à comprendre le travail. Ne les réalisez pas vous-même : elles ne remplacent pas la procédure de la voiture.</p>
<p><strong>La direction a déjà un défaut ?</strong> Jeu, même léger, volant dur, claquement ou fuite : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à l'atelier.</p>
<p><strong>La voiture reste sur place jusqu'au bout.</strong> Elle n'est ni conduite ni poussée avant la fin du remontage et le contrôle de la géométrie. Avant le démontage, l'atelier prévoit les appuis et l'ordre de remplissage, de mise sous tension et de purge propres au véhicule. Il prévoit aussi le pont ou la fosse et le banc de géométrie. Il vérifie la référence de la crémaillère neuve, les joints, les vis et écrous neufs, le liquide et l'appareil de programmation. S'il manque quelque chose, rien n'est démonté.</p>
<p><strong>Le moteur devra peut-être tourner.</strong> Avant les travaux, l'atelier prévoit comment réaliser les contrôles moteur tournant à l'extérieur, loin des portes et fenêtres, sans conduire ni pousser la voiture avant les vérifications requises. Si ces conditions ne sont pas réunies, il ne démarre pas.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ol>
<li><strong>L'atelier immobilise la voiture</strong> : la voiture doit déjà être immobilisée sur un sol plat et dur. Sinon, personne ne la conduit : elle est remorquée, ou un professionnel vient sur place. Le moteur est arrêté et froid. Le frein de stationnement est serré et des cales bloquent les roues arrière.</li>
<li><strong>L'atelier relève les défauts</strong> : la voiture est calée et le moteur reste arrêté. Sur une direction électrique, l'atelier note les codes avant de les effacer. Selon Elstock, l'atelier vérifie aussi l'état de la batterie.</li>
<li><strong>L'atelier bloque le volant</strong> : avant de désaccoupler la colonne, l'atelier immobilise le volant centré et suit la procédure de mise en sécurité du véhicule et de l'airbag, délai d'attente compris. Le volant reste immobilisé jusqu'à la fixation et au verrouillage de la colonne. Un volant qui tourne librement peut abîmer le contacteur du coussin gonflable. Le bloquer ne met pas le coussin gonflable hors service.</li>
<li><strong>L'atelier coupe le courant</strong> : la voiture est déjà calée. Le contact est coupé et la clé retirée. La batterie est débranchée si la procédure le demande. L'atelier respecte le délai d'attente du constructeur avant de toucher à la direction.</li>
<li><strong>L'atelier lève la voiture</strong> : la voiture est sur un sol plat et dur, frein de stationnement serré et roues arrière calées. Les écrous de roue sont débloqués au sol, sans être retirés. Si la voiture bouge, la levée s'arrête. La voiture est levée aux points prévus, personne dessous, puis posée sur des chandelles ou tenue par le pont. Sa stabilité est vérifiée avant de retirer les roues avant. Personne ne travaille sous une voiture tenue par un cric seul.</li>
<li><strong>L'atelier sépare les rotules</strong> : la voiture est stable et la barre de direction est soutenue. Au moindre doute, l'atelier s'arrête. Le mécanicien retire le verrouillage éventuel puis la fixation selon le montage. Un extracteur sépare la rotule du porte-fusée, sans coup de marteau. Si la rotule résiste, le mécanicien ne force pas.</li>
<li><strong>L'atelier sépare la colonne</strong> : la voiture est stable, le contact coupé et la colonne soutenue. Au moindre doute, l'atelier s'arrête. Après mise en sécurité du système de retenue et respect des délais du constructeur, l'atelier repère puis désaccouple la colonne, volant maintenu au centre jusqu'au réassemblage.</li>
<li><strong>L'atelier ouvre le circuit hydraulique</strong> : la voiture est stable, le moteur arrêté et le liquide froid. Le mécanicien porte des gants et des lunettes, et un bac est en place. Seul l'atelier intervient. Avant d'ouvrir ou de raccorder le circuit, il empêche toute remise en marche de la pompe, dépressurise le circuit et vérifie l'absence de pression selon la procédure du constructeur. En cas de doute, il n'ouvre aucun raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas. En cas de jet sous pression sur la peau, même si la marque est minuscule, appelez immédiatement les secours et signalez un risque d'injection de liquide hydraulique. Une simple salissure se lave à l'eau et au savon. Les raccords ouverts sont bouchés aussitôt.</li>
<li><strong>L'atelier examine le liquide récupéré</strong> : un peu du liquide déjà recueilli dans le bac est versé sur un chiffon blanc, loin des raccords. En présence de particules métalliques, l'atelier recherche la cause, remplace la pompe si la procédure du montage l'exige et rince le circuit avant la pose. La voiture reste immobilisée.</li>
<li><strong>L'atelier débranche les connecteurs</strong> : la voiture est stable, le contact coupé. La batterie est débranchée si la procédure le demande et le délai d'attente est respecté. Sur une direction électrique, les connecteurs sont alors débranchés, sans tirer sur les fils.</li>
<li><strong>L'atelier soutient, puis dévisse</strong> : la voiture est stable. Avant de toucher à la première vis, le mécanicien cherche ce que tiennent la crémaillère et le berceau, et soutient ces pièces. Au moindre doute, rien n'est desserré. Si le constructeur prévoit de descendre le berceau, le berceau reste soutenu jusqu'au remontage.</li>
<li><strong>L'atelier sort la crémaillère</strong> : la voiture est stable et la crémaillère est soutenue jusqu'à sa sortie. La crémaillère n'est jamais laissée pendue à un tuyau ou à un câble. Si elle coince, le mécanicien s'arrête et ne force pas. Les ouvertures sont protégées jusqu'au remontage.</li>
</ol>$qx_txt$),
    ('221', '286', 'S4_REPOSE', 'f5eecfe7efabd9501a3271b958598f25', 'a554517386e1fab49861dc8929157d62',
     'Remontage de la crémaillère : l''ordre du travail',
     $qx_txt$<p><strong>Les étapes suivantes décrivent le travail de l'atelier. Ne les réalisez pas vous-même.</strong> La voiture est toujours calée, stable sur ses chandelles ou sur le pont, contact coupé et volant bloqué. Elle n'est ni conduite ni poussée avant la fin du remontage. Elle ne roule pas avant le contrôle de la géométrie.</p>
<p>Chaque serrage suit le couple de la procédure. Les vis, écrous et joints à usage unique sont remplacés. Chaque goupille et chaque verrouillage retiré au démontage est remis. Filetage abîmé, pièce bloquée, jeu ou pièce manquante : l'atelier s'arrête et la voiture ne roule pas.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ol>
<li><strong>L'atelier compare les deux crémaillères</strong> : la stabilité de la voiture est vérifiée en premier. Le type d'assistance, la longueur, les fixations et les raccords doivent être identiques. En cas d'écart, la neuve n'est pas montée et la voiture ne roule pas.</li>
<li><strong>L'atelier contrôle les pièces voisines</strong> : la voiture est stable et le contact est coupé. Une rotule ou une barre de direction qui a du jeu, même léger, est remplacée, comme un soufflet fendu. La voiture ne roule pas tant que ce n'est pas fait.</li>
<li><strong>L'atelier nettoie le circuit</strong> : la voiture est stable et le liquide est froid. Le mécanicien porte des gants et des lunettes. Le moteur reste arrêté. L'atelier empêche toute remise en marche et vérifie l'absence de pression selon la procédure du véhicule. Au moindre doute, rien n'est ouvert. Sur une direction hydraulique, le circuit est ensuite rincé selon cette procédure, conduit de retour compris. L'atelier contrôle les flexibles et remplace ceux qui sont détériorés selon la procédure du véhicule.</li>
<li><strong>L'atelier centre la crémaillère</strong> : la crémaillère neuve est placée au milieu de sa course, selon la procédure. Le volant est toujours bloqué droit.</li>
<li><strong>L'atelier fixe la crémaillère</strong> : la voiture est stable. La crémaillère reste soutenue jusqu'à ce que toutes ses fixations soient en place, puis serrées au couple. Si le berceau a été descendu, le berceau est soutenu, remonté et serré selon la procédure. Au moindre doute, l'atelier s'arrête et la voiture ne roule pas.</li>
<li><strong>L'atelier raccorde la colonne</strong> : la voiture est stable, le contact coupé et le volant toujours bloqué au centre. Les repères pris au démontage sont alignés. La fixation est remise et serrée au couple, puis son verrouillage est remis. Le volant est libéré seulement une fois cette liaison serrée et verrouillée selon la procédure, avant tout braquage. Si la liaison a du jeu, la voiture ne roule pas.</li>
<li><strong>L'atelier rebranche le circuit et les connecteurs</strong> : la voiture est stable et le liquide est froid. Le contact est coupé, la batterie débranchée si la procédure le demande et le délai d'attente respecté. Le mécanicien porte des gants et des lunettes. Seul l'atelier intervient. Avant d'ouvrir ou de raccorder le circuit, il empêche toute remise en marche de la pompe, dépressurise le circuit et vérifie l'absence de pression selon la procédure du constructeur. En cas de doute, il n'ouvre aucun raccord. Les bouchons et protections sont retirés seulement après ces vérifications. L'atelier remplace les joints prescrits et remet le clapet à l'endroit prévu si le montage en comporte un. Les raccords sont serrés au couple. Flexibles et câbles sont fixés sans tension. Chaque connecteur électrique est verrouillé.</li>
<li><strong>L'atelier remonte les rotules</strong> : la voiture est stable et la barre de direction est soutenue. L'atelier fixe la rotule au porte-fusée, serre la fixation au couple prescrit et pose le verrouillage prévu, avec une goupille neuve si le montage l'exige. Les soufflets ne sont ni pincés ni vrillés. Si un filetage est abîmé ou si une rotule a du jeu, même léger, la voiture ne roule pas.</li>
<li><strong>L'atelier remplit le circuit</strong> : sur une direction hydraulique, le moteur est arrêté et le contact coupé. L'atelier suit l'ordre de remplissage, de remise sous tension et de purge prévu pour ce véhicule, avec les appuis prescrits. Il empêche tout démarrage de la pompe à sec. Avant toute alimentation de la pompe hydraulique, l'atelier remplit le circuit comme le prévoit le constructeur, avec le liquide prescrit.</li>
<li><strong>L'atelier remet les roues et descend la voiture</strong> : l'atelier respecte la position des roues prescrite pour la purge. Avant la descente, les fixations sont serrées au couple, les flexibles et câbles sont fixés sans tension, la direction n'a pas de jeu et les outils sont retirés. Sinon, la voiture ne descend pas. Les roues avant sont remises et leurs écrous préserrés. Si la voiture bouge, la manœuvre s'arrête. Si la purge exige les roues levées, l'atelier garde les appuis prescrits et reprend cette descente après la purge. Avant de descendre, il arrête le moteur, coupe le contact, empêche tout mouvement et vérifie que personne n'est dessous. Sur un pont, il suit la procédure du pont. Sur chandelles, il reprend la charge aux points prévus, juste assez pour libérer les chandelles, les retire sans se glisser dessous, puis abaisse la voiture. Il termine et vérifie le serrage des roues selon la procédure du véhicule.</li>
<li><strong>L'atelier rebranche la batterie</strong> : la voiture est calée, au sol ou sur les appuis prévus pour la purge. Le circuit d'une direction hydraulique est déjà rempli. L'atelier ne rebranche la batterie que si nécessaire, contact coupé, travaux et contrôles sous la voiture terminés et tout le monde dégagé. Il respecte le délai du constructeur. Au moindre doute, la batterie reste débranchée.</li>
<li><strong>L'atelier purge le circuit</strong> : sur une direction hydraulique, la voiture est calée, au sol ou sur les appuis prévus. Avant toute remise en service, les raccords sont fermés, le travail sous la voiture est terminé et chacun est à distance des roues et des pièces mobiles. Avant la remise en service, pendant la purge et avant tout braquage, personne ne se trouve dessous ni près des roues, de la courroie ou des pièces mobiles. Si la procédure exige de démarrer, l'atelier a prévu dès le départ un emplacement extérieur adapté, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. En cas de fuite, de bruit ou de doute, l'atelier arrête tout aussitôt et la voiture ne roule pas. La purge suit la procédure du véhicule. Selon Da Silva, il ne faut pas laisser tourner la pompe à sec. L'atelier surveille donc le niveau pendant toute la purge. Si les roues sont restées levées, l'atelier réalise maintenant la descente prévue à l'étape 10 avant de poursuivre.</li>
<li><strong>L'atelier cherche une fuite</strong> : l'atelier observe à distance, moteur arrêté, contact coupé et remise en marche empêchée. Il n'approche ni le visage, ni la main, ni un chiffon des raccords. Au moindre doute, il interrompt le contrôle et la voiture reste immobilisée. Restez à distance du jet. En cas de piqûre par un jet, appelez immédiatement les secours en signalant une injection de liquide sous pression, même si la plaie semble minime. Si la zone reste invisible, l'atelier arrête l'essai. Avant toute intervention sur les raccords, l'atelier immobilise la voiture, coupe le contact, empêche tout redémarrage de la pompe et vérifie que le circuit est froid et sans pression selon la procédure du constructeur. Au moindre doute, il n'intervient pas. Il rétablit les appuis et refait les contrôles avant toute remise en marche. Pour lever de nouveau la voiture : sol plat et dur, frein de stationnement serré, roues arrière calées, points prévus, chandelles ou pont, personne dessous. Avant de reprendre les contrôles au sol, l'atelier refait la descente sécurisée de l'étape 10 et rétablit l'alimentation selon la procédure du véhicule. Si du liquide fuit, la voiture ne roule pas.</li>
<li><strong>L'atelier programme l'assistance électrique</strong> : la voiture est au sol et calée, personne dessous ni près des roues. Si le moteur doit tourner, la voiture doit déjà être dehors, loin des portes et fenêtres. L'atelier vérifie si la procédure exige une programmation ou un étalonnage et les réalise si nécessaire. Si le voyant de direction reste allumé, la voiture ne roule pas.</li>
<li><strong>L'atelier contrôle la géométrie</strong> : ce contrôle se fait avant de rouler. Si le banc n'est pas sur place, la voiture est transportée. Le capteur d'angle du volant est ensuite étalonné si la procédure le demande.</li>
<li><strong>L'atelier finit par un essai</strong> : avant l'essai, la direction n'a ni jeu, ni fuite, ni voyant allumé. La géométrie est contrôlée et la pédale de frein est ferme. Sinon, la voiture ne roule pas. Selon Bosch, le professionnel réalise l'essai hors de la voie publique. Il roule à faible vitesse. Au premier défaut, il s'arrête et la voiture ne repart pas.</li>
</ol>$qx_txt$),
    ('777', '286', 'S5', '225bc283e6cbbb61480be22c901cbd89', '7253d24bf5c0b08f4de0729cc26db90f',
     'Erreurs à éviter avec une crémaillère de direction',
     $qx_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ul>
<li><b>Rouler en attendant la pièce</b> : jeu, même léger, volant dur, claquement ou fuite : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><b>Accuser la crémaillère trop vite</b> : une rotule, une barre ou la colonne peut donner les mêmes signes. Faites remorquer la voiture : le contrôle en atelier vient avant l'achat.</li>
<li><b>Se tromper d'assistance</b> : hydraulique et électrique ne s'échangent pas. Comparez la référence d'origine.</li>
<li><b>Laisser tourner le volant pendant le travail</b> : le contacteur du coussin gonflable peut s'abîmer. L'atelier immobilise le volant au centre avant de démonter, et le libère seulement une fois la colonne fixée et verrouillée.</li>
<li><b>Ouvrir un raccord sans vérifier la pression</b> : arrêter le moteur ne suffit pas. N'ouvrez aucun raccord vous-même. L'atelier empêche toute remise en marche et vérifie l'absence de pression selon la procédure du véhicule. En cas de jet sous pression sur la peau, même si la marque est minuscule, appelez immédiatement les secours et signalez un risque d'injection de liquide hydraulique.</li>
<li><b>Garder des flexibles abîmés</b> : l'intérieur des flexibles peut se défaire en petits morceaux de caoutchouc, qui abîment la crémaillère neuve. Sur le montage à deux flexibles décrit par Da Silva, l'équipementier demande de remplacer les deux si l'un est dur, raidi ou spongieux.</li>
<li><b>Oublier le rinçage</b> : des particules de métal dans le liquide peuvent venir d'une pompe usée. En présence de particules métalliques, l'atelier recherche la cause, remplace la pompe si la procédure du montage l'exige et rince le circuit avant la pose. La voiture reste immobilisée.</li>
<li><b>Laisser la pompe tourner à sec</b> : selon Da Silva, il ne faut pas laisser tourner la pompe à sec. L'atelier surveille le niveau pendant toute la purge, personne sous la voiture ni près des roues, de la courroie ou des pièces mobiles.</li>
<li><b>Frapper une rotule</b> : le marteau abîme le filetage et le cône. L'atelier utilise un extracteur et s'arrête si la rotule résiste.</li>
<li><b>Réutiliser un joint ou un écrou à usage unique</b> : le raccord peut fuir ou l'écrou se desserrer. Prévoyez des pièces neuves. En cas de fuite ou de jeu, même léger, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><b>Oublier la programmation</b> : l'atelier vérifie si la procédure exige une programmation ou un étalonnage et les réalise si nécessaire. Si le voyant de direction reste allumé après le démarrage ou s'allume en roulant, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><b>Rouler avant la géométrie</b> : changer la crémaillère peut dérégler les roues. Le contrôle se fait sur place, avant de rouler. Sinon, faites transporter la voiture.</li>
</ul>$qx_txt$),
    ('778', '286', 'S6', '987fc78767aa999207ec75715c4dc9c8', 'e7c306d20f6f97408749c75adb3126af',
     'Vérifications après le changement de la crémaillère',
     $qx_txt$<p><strong>Ne reprenez pas la voiture avant la fin de ces contrôles.</strong> L'atelier les fait à l'arrêt, puis vous les confirme. Un point ne va pas, ou vous avez un doute ? Ne roulez pas et faites remorquer la voiture.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ul>
<li><b>Fuite</b> : aucune trace autour des raccords, des flexibles et des soufflets. L'atelier observe à distance, moteur arrêté, contact coupé et remise en marche empêchée. Il n'approche ni le visage, ni la main, ni un chiffon des raccords. Au moindre doute, il interrompt le contrôle et la voiture reste immobilisée. Restez à distance du jet. En cas de piqûre par un jet, appelez immédiatement les secours en signalant une injection de liquide sous pression, même si la plaie semble minime. En cas de trace, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Niveau du liquide</b> : l'atelier le contrôle moteur arrêté et froid. Selon Elstock, sur un réservoir muni de ces repères, le niveau se situe entre le minimum et le maximum. Le liquide est celui que prévoit le constructeur. Sinon, ne faites pas l'appoint pour repartir : ne roulez pas et faites remorquer la voiture.</li>
<li><b>Purge</b> : sur une direction hydraulique, l'atelier confirme que la purge est terminée. Ne la refaites pas vous-même. Si le volant est dur ou si la direction fait du bruit, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Soufflets</b> : ils sont entiers, bien fixés et non vrillés. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Fixations</b> : l'atelier confirme que chaque vis et chaque écrou est serré au couple, et que chaque goupille ou verrouillage est remis. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Volant</b> : il n'a aucun jeu, ne claque pas et reste droit quand les roues sont droites. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Voyant</b> : l'atelier vérifie si la procédure exige une programmation ou un étalonnage et les réalise si nécessaire. Si le voyant de direction reste allumé après le démarrage ou s'allume en roulant, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><b>Roues et freins</b> : les écrous de roue sont serrés au couple et la pédale de frein est ferme. Sinon, ne roulez pas et faites remorquer la voiture.</li>
<li><b>Géométrie</b> : demandez le relevé. Ce contrôle est obligatoire avant de rouler : des roues mal réglées usent les pneus et font tirer la voiture d'un côté. Si le contrôle n'est pas fait, ne roulez pas et faites transporter la voiture.</li>
</ul>
<p><strong>L'essai vient en dernier.</strong> Selon Bosch, le professionnel réalise l'essai hors de la voie publique. Il le fait à faible vitesse, une fois tous ces points validés. Au premier défaut, il s'arrête et la voiture ne repart pas.</p>
<p><strong>Dans les semaines qui suivent,</strong> contrôlez le niveau du liquide, moteur arrêté et froid, comme l'indique la notice. Si le niveau baisse, si une tache apparaît sous la voiture, si le volant durcit ou s'il a du jeu, même léger, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas l'appoint pour repartir.</p>$qx_txt$),
    ('conseil-286-S_GARAGE-1772492740676', '286', 'S_GARAGE', '0ac403487a22ceb959001ff9ed1bfb24', '6ad0df89fd3b547b3fe5ae7fb3afa819',
     'Pourquoi confier la crémaillère à un atelier ?',
     $qx_txt$<div class="garage-callout"><p><strong>Le changement de la crémaillère de direction est un travail de professionnel :</strong></p>
<ul>
<li>Le volant doit rester bloqué pour ne pas abîmer le contacteur du coussin gonflable.</li>
<li>Une direction hydraulique garde du liquide sous pression : seul l'atelier intervient. N'ouvrez aucun raccord vous-même.</li>
<li>L'atelier vérifie si la procédure exige une programmation ou un étalonnage et les réalise si nécessaire.</li>
<li>Si le constructeur le prévoit, il faut soutenir et descendre le berceau, avec un pont et un support adaptés.</li>
<li>La géométrie se contrôle avant de rouler. Sinon, la voiture est transportée.</li>
</ul>
<p>Jeu, même léger, volant dur, claquement ou fuite : ne conduisez pas la voiture jusqu'à l'atelier, faites-la remorquer. Demandez un devis qui sépare la pièce, la main-d'œuvre, le liquide, la programmation et la géométrie.</p></div>$qx_txt$),
    ('779', '286', 'S7', 'e1f06737a873a811f9de418467f108a4', 'ae046c256777d1335b7506cce15b6aac',
     'Pièces à contrôler avec la crémaillère de direction',
     $qx_txt$<p>Ces pièces touchent la crémaillère ou partagent son circuit. L'atelier les contrôle pendant le travail, contact coupé, voiture stable sur ses chandelles ou sur le pont :</p>
<ul>
<li><strong><a href="/pieces/rotule-de-direction-2066.html">Rotule de direction</a></strong> : elle est séparée du porte-fusée pour sortir la crémaillère. Si la rotule a du jeu, même léger, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/barre-de-direction-285.html">Barre de direction</a></strong> : elle se visse au bout de la crémaillère. Certaines crémaillères sont livrées avec, d'autres sans. Si la barre a du jeu, même léger, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/soufflet-de-direction-191.html">Soufflet de direction</a></strong> : il protège le bout de la crémaillère. Un soufflet fendu laisse entrer l'eau et la saleté. Faites contrôler la direction sur place avant de repartir. Si ce contrôle est impossible ou si un doute subsiste, faites transporter la voiture.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : sur une direction hydraulique, une pompe usée peut envoyer du métal dans la crémaillère neuve. En présence de particules métalliques, l'atelier recherche la cause de la contamination et suit les prescriptions du constructeur pour le nettoyage du circuit et les pièces à remplacer, avant la pose. Fuite ou volant dur : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
<li><strong><a href="/pieces/colonne-de-direction-1211.html">Colonne de direction</a></strong> : ses articulations peuvent s'user et donner du jeu au volant. Un jeu, même léger, interdit de rouler : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
</ul>
<p><strong>À prévoir aussi :</strong> le liquide prescrit par le constructeur, des joints de raccord neufs, et les vis et écrous à usage unique que demande la procédure.</p>$qx_txt$),
    ('780', '286', 'S8', 'e959d29e4dd1a88e3797f9c17841b118', 'c475c72e9a4a0b78fcfe12c5970767b3',
     'Questions fréquentes sur la crémaillère de direction',
     $qx_txt$<details><summary><b>Comment savoir si la crémaillère de direction est à changer ?</b></summary><p>Seul un contrôle en atelier peut le dire. Une fuite, un volant dur, du jeu, même léger, ou un claquement doivent vous alerter, mais une rotule, la colonne ou la pompe peuvent donner les mêmes signes. Dans tous ces cas, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Est-il dangereux de rouler avec une crémaillère de direction usée ?</b></summary><p>Oui. Le volant peut durcir d'un coup ou les roues répondre avec retard, et vous pouvez perdre le contrôle. Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.</p></details>
<details><summary><b>Quel bruit fait une crémaillère de direction usée ?</b></summary><p>Souvent un claquement ou un grincement quand vous tournez le volant. Une rotule, la colonne ou une fixation desserrée peut faire le même bruit. N'essayez pas de le reproduire en roulant : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Crémaillère hydraulique ou électrique : quelle différence ?</b></summary><p>La crémaillère hydraulique reçoit du liquide sous pression envoyé par une pompe. La crémaillère de direction électrique est aidée par un moteur et des capteurs, sans liquide. L'une ne remplace pas l'autre.</p></details>
<details><summary><b>Combien de kilomètres dure une crémaillère de direction ?</b></summary><p>Il n'y a pas de kilométrage fixe. Consultez le plan d'entretien de votre véhicule. L'état de la direction se contrôle sans attendre un kilométrage donné. Fuite, volant dur, claquement ou jeu, même léger : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Peut-on réparer une crémaillère qui fuit ?</b></summary><p>L'atelier détermine la cause de la fuite et si la crémaillère est réparable ou doit être remplacée. En cas de fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne cherchez pas la fuite vous-même et ne faites pas l'appoint pour repartir. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</p></details>
<details><summary><b>Peut-on changer une crémaillère de direction soi-même ?</b></summary><p>Non, confiez ce travail à un atelier. Il touche au coussin gonflable, à un circuit sous pression ou à l'électronique de la direction, et la voiture ne doit pas rouler avant le contrôle de la géométrie. Si la direction est dure, claque, fuit ou a du jeu, même léger, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à l'atelier.</p></details>
<details><summary><b>Faut-il refaire la géométrie après le changement ?</b></summary><p>Oui, faites-la contrôler avant de rouler. Changer la crémaillère peut modifier l'alignement des roues. Si l'atelier n'a pas le banc, la voiture est transportée jusqu'à celui qui l'a.</p></details>
<details><summary><b>Faut-il régler une crémaillère électrique après la pose ?</b></summary><p>Oui, si le constructeur le prévoit. L'atelier vérifie si la procédure exige une programmation ou un étalonnage et les réalise si nécessaire. Si le voyant de direction reste allumé après le démarrage ou s'allume en roulant, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Que faut-il changer en même temps que la crémaillère ?</b></summary><p>Cela dépend du contrôle. L'atelier examine la <a href="/blog-pieces-auto/conseils/rotule-de-direction">rotule de direction</a>, les barres, les soufflets et, sur une direction hydraulique, la <a href="/blog-pieces-auto/conseils/pompe-de-direction-assistee">pompe</a> et les tuyaux. Une pièce de direction qui a du jeu, même léger, interdit de rouler : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</p></details>$qx_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qx_cremailliere_direction_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QX cremailliere_direction_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qx_cremailliere_direction_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qx_cremailliere_direction_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3)) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3 : une autre colonne a changé';
  END IF;
END
$qx_cremailliere_direction_r3$;
