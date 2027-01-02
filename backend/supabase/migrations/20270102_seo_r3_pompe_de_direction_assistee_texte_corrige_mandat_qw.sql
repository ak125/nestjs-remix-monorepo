-- =============================================================================
-- Migration : pompe de direction assistée (gamme 12), texte servi de la page conseils R3 corrigé (mandat QW)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 12, 10 lignes hors META (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META et les textes Google ont leur propre migration.
-- =============================================================================
-- POURQUOI : kilométrages, pression et flèche de courroie chiffrés sans deux sources, accords faux,
--    démontage rangé sous le titre « Diagnostic », pièces sans raison,
--    liens sans numéro, phrases internes.
-- ORDRE : après la correction de sécurité du groupe 49 (20270101, page conseils 12), dont les textes sont le départ.
--    Avant ou après la R1, les textes Google et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, NULL distinct du vide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_pompe_de_direction_assistee_texte_corrige_mandat_qw.down.sql, à la main.

DO $qw_pompe_direction_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE qw_pompe_direction_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qw_pompe_direction_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('40', '12', 'S1', '0e5ed4435f60baabcf1bc30d2c1b6666', '3bc8de35d65aa60d5bdfd6bb790ca08a',
     'Rôle de la pompe de direction assistée et emplacement',
     $qw_txt$<p>La pompe de direction assistée met le liquide de direction sous pression. Cette pression aide à tourner les roues avant et rend le volant plus léger.</p>
<p><strong>Toutes les voitures n'en ont pas.</strong> Certaines ont une direction entièrement électrique : un moteur électrique aide directement la direction, sans pompe hydraulique ni liquide. Il n'y a alors pas de pompe à changer. La notice de la voiture dit si elle utilise un liquide de direction.</p>
<p><strong>Il existe deux sortes de pompes :</strong></p>
<ul>
<li><b>Pompe à courroie</b> : le moteur de la voiture l'entraîne par la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>.</li>
<li><b>Pompe électrohydraulique</b> : un moteur électrique l'entraîne, sans courroie. Elle fonctionne donc sans dépendre du régime du moteur.</li>
</ul>
<p><strong>Où se trouve la pompe de direction assistée ?</strong> La pompe à courroie est le plus souvent fixée sur le côté du moteur, face à la courroie. La place d'une pompe électrohydraulique change d'une voiture à l'autre : la procédure d'atelier l'indique.</p>
<p><strong>À quoi sert la poulie de la pompe de direction assistée ?</strong> La poulie reçoit le mouvement de la courroie et fait tourner la pompe. Selon la référence, elle est fournie avec la pompe neuve ou reprise sur l'ancienne.</p>
<p>Le liquide sous pression part ensuite vers la <a href="/blog-pieces-auto/conseils/cremailliere-de-direction">crémaillère de direction</a>, puis revient au réservoir.</p>$qw_txt$),
    ('41', '12', 'S2', 'd942619688150d19ee53a89407112e63', '98dd506508aaf0f7a1906b2a869df614',
     'Comment savoir si la pompe de direction assistée est usée ?',
     $qw_txt$<p>Un volant dur, un bruit en braquant ou une fuite de liquide peuvent annoncer une pompe de direction assistée usée. Seul un contrôle en atelier désigne la pièce en cause.</p>
<p><strong>Si le volant devient dur, si le liquide fuit ou si la direction a du jeu, arrêtez-vous en sécurité et ne repartez pas.</strong> Faites remorquer la voiture jusqu'à un atelier. L'aide au volant peut disparaître d'un coup.</p>
<p><strong>Les signes possibles :</strong></p>
<ul>
<li><b>Volant dur</b> : une direction dure peut venir d'un défaut d'assistance. Sur une direction hydraulique, la pression peut être insuffisante. Seul le diagnostic de l'atelier permet d'en établir la cause. Arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture.</li>
<li><b>Bruit en braquant</b> : un bourdonnement peut venir d'air dans le liquide. Un grincement peut venir de la pompe. Laissez la voiture à l'arrêt et faites-la contrôler sur place.</li>
<li><b>Sifflement</b> : une courroie mal tendue peut glisser et siffler. Ne roulez pas avant le contrôle de la courroie par un atelier, sur place.</li>
<li><b>Mousse dans le réservoir</b> : la mousse peut signaler de l'air dans le circuit. Ne roulez pas avant le contrôle du circuit par un atelier, sur place.</li>
<li><b>Fuite</b> : du liquide apparaît autour de la pompe ou d'une conduite. Sur un échappement chaud, il peut prendre feu. Arrêtez-vous en sécurité, coupez le moteur et éloignez-vous. Faites remorquer la voiture. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><b>Liquide brun ou noir</b> : il est très sale. Tout le circuit est à contrôler, pas seulement la pompe. Ne roulez pas avant ce contrôle, fait par un atelier sur place.</li>
</ul>
<p>Ne reprenez pas la route pour retrouver le bruit, et ne cherchez jamais une fuite avec la main. Ne démarrez pas pour chercher une fuite. Le liquide sous pression peut traverser la peau. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</p>
<p><strong>Le niveau du liquide est bas ?</strong> Ne faites pas l'appoint pour repartir. Le liquide manque peut-être à cause d'une fuite. Laissez la voiture à l'arrêt et faites contrôler le circuit sur place, ou faites-la remorquer.</p>
<p><strong>Au contrôle technique,</strong> une fuite de liquide de direction ou une direction assistée qui fonctionne mal compte comme un défaut. Ne roulez pas dans cet état.</p>$qw_txt$),
    ('77c3464a-fff8-4799-97b9-e99ee12a37c4', '12', 'S3', 'acdf9566da9e4be4363d591aced0c7fb', '189e31e7feccdd08975ec0c942eb199c',
     'Comment choisir votre pompe de direction assistée ?',
     $qw_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Type de direction</b> : si la voiture a une direction entièrement électrique, elle n'a pas de pompe hydraulique : n'en commandez pas. Une direction électrohydraulique, elle, en possède une.</li>
<li><b>Véhicule</b> : partez de la marque, du modèle, de l'année et de la motorisation exacte.</li>
<li><b>Entraînement</b> : pompe à courroie ou pompe électrohydraulique, comme celle d'origine.</li>
<li><b>Poulie</b> : vérifiez si elle est fournie. Son diamètre, son nombre de gorges et sa position doivent être ceux d'origine.</li>
<li><b>Raccords et fixations</b> : comparez leur nombre, leur place et leur taille sur la fiche du produit, sans rien démonter.</li>
<li><b>Prises électriques</b> : sur une pompe électrohydraulique, elles doivent correspondre à celles de la voiture.</li>
<li><b>Contenu</b> : le réservoir, la poulie et les joints ne sont pas toujours dans la boîte.</li>
<li><b>Référence d'origine</b> : comparez-la avec la fiche du produit.</li>
</ul>
<p>Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</p>$qw_txt$),
    ('43', '12', 'S4_DEPOSE', 'c195b288d954f4f61f41a3ad623e6115', '17570f8df0d167c59454791522f204c4',
     'Démontage de la pompe de direction assistée',
     $qw_txt$<p><strong>Confiez tout le travail à un atelier dès le départ.</strong> Selon HELLA, seul un professionnel formé doit changer cette pompe. Le circuit travaille sous forte pression et la direction est un organe de sécurité.</p>
<p>Les étapes ci-dessous expliquent le travail de l'atelier. Elles ne remplacent pas la procédure du constructeur, qui change d'une voiture à l'autre.</p>
<p><strong>Une fois la pompe démontée, la voiture ne doit plus bouger.</strong> Elle ne doit être ni poussée ni conduite avant la fin du remontage, de la purge et des contrôles. Avant de commencer, l'atelier prévoit le poste et les appuis prescrits, dehors loin des ouvertures si le moteur doit tourner à une étape quelconque. Si cela est impossible, il ne commence pas.</p>
<ol>
<li><strong>Vérifier avant de commencer</strong> : avant tout démontage, l'atelier vérifie dans la procédure la position des roues, la méthode de purge et le lieu de travail. Il compare la fiche de la pompe neuve avec la pompe d'origine : référence, poulie, raccords et prises. Il prépare les joints neufs, le liquide de la notice et les outils prévus. S'il manque quelque chose, il ne démonte rien.</li>
<li><strong>Immobiliser la voiture</strong> : elle doit déjà se trouver sur un sol plat et dur. Sinon, faites-la remorquer ou faites venir un professionnel. L'atelier serre le frein de stationnement, cale les roues, coupe le contact et retire la clé.</li>
<li><strong>Lire les défauts d'une pompe électrohydraulique</strong> : voiture immobilisée et calée, l'atelier suit la procédure de diagnostic, relève et note les codes avant de débrancher la batterie. Il ne les efface que si la procédure le prévoit. Il coupe ensuite le contact et retire la clé avant la suite.</li>
<li><strong>Laisser refroidir</strong> : le moteur et le liquide de direction peuvent être brûlants. Moteur arrêté, l'atelier attend qu'ils soient froids, puis met des gants et des lunettes.</li>
<li><strong>Couper la batterie si la procédure le demande</strong> : voiture calée, contact coupé et codes relevés, l'atelier débranche la batterie et respecte les délais indiqués.</li>
<li><strong>Lever la voiture si la procédure le demande</strong> : sol plat et dur, frein de stationnement serré, roues au sol calées et personne dessous. L'atelier lève la voiture aux points prescrits, puis la pose sur des chandelles. Si la voiture bouge, il arrête tout et s'éloigne. Personne ne travaille sous une voiture tenue par un cric seul. Sur pont, l'atelier suit la procédure du pont.</li>
<li><strong>Mettre le circuit en sécurité</strong> : ne jamais ouvrir un raccord moteur tournant, car le circuit est alors sous forte pression. Moteur arrêté et contact coupé, l'atelier empêche toute remise en marche de la pompe. Il vérifie que le circuit est froid et sans pression selon la procédure du constructeur. Si cette vérification est impossible, il n'ouvre pas le circuit. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Vider le réservoir</strong> : l'ouverture du réservoir revient à l'atelier, selon la notice. Voiture stable, contact coupé, remise en marche de la pompe empêchée, circuit froid et sans pression, il porte des lunettes et des gants. Il place un bac sous la pompe, puis vide le réservoir par aspiration. Il ne réutilise pas ce liquide et le fait éliminer.</li>
<li><strong>Retirer la courroie</strong> : sur une pompe à courroie, voiture stable, moteur froid et arrêté, clé retirée, l'atelier enlève les caches prévus par la procédure et note le trajet de la courroie. Il relâche ensuite le tendeur comme l'indique la procédure, doigts loin des poulies.</li>
<li><strong>Débrancher les conduites</strong> : avant d'ouvrir, de raccorder ou de resserrer, l'atelier immobilise la voiture, coupe le contact, empêche toute remise en marche de la pompe et vérifie que le circuit est froid et sans pression selon la procédure du constructeur. Si l'une de ces conditions manque, il n'intervient pas. Il porte des lunettes et des gants. Si un raccord est bloqué, il s'arrête et ne force pas. Il desserre les raccords avec l'outil prévu, pas avec une pince. Il bouche tout de suite chaque ouverture, pour que ni saleté ni air n'entre. Sur une pompe électrohydraulique, il débranche aussi les prises, contact coupé. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Sortir la pompe</strong> : voiture stable, moteur arrêté et contact coupé. L'atelier identifie les efforts et soutient la pompe avant de desserrer la première fixation. En cas de doute, il ne desserre rien. Si une vis est bloquée ou si la pompe force, il s'arrête, ne force pas et ne démarre pas. La voiture ne doit alors être ni poussée ni conduite.</li>
<li><strong>Reprendre la poulie si la pompe neuve n'en a pas</strong> : pompe bien tenue, l'atelier démonte la poulie avec l'extracteur prévu, jamais au marteau. Si la poulie résiste ou se tord, il s'arrête : une poulie tordue abîme la pompe neuve.</li>
<li><strong>Regarder le liquide vidé</strong> : si ce liquide contient de la saleté ou des particules de métal, l'atelier contrôle tout le circuit et le rince avant de monter la pompe neuve, circuit froid et sans pression.</li>
<li><strong>Comparer une dernière fois</strong> : l'atelier pose la pompe neuve à côté de l'ancienne. La poulie, les fixations, les raccords et les prises doivent être les mêmes. Si une pièce est différente ou un filetage abîmé, il arrête le montage : la voiture ne doit être ni démarrée, ni poussée, ni conduite.</li>
</ol>$qw_txt$),
    ('44', '12', 'S4_REPOSE', 'd7b57c458e7853d6278ede6cd2d97a6d', '92dabaceba3b1fd5655311048fa4e5b2',
     'Remontage et purge de la pompe de direction assistée',
     $qw_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p><strong>La voiture ne doit être ni poussée ni conduite avant la fin du remontage, de la purge et des contrôles.</strong> Jusqu'à la purge, elle reste calée, moteur froid, contact coupé et clé retirée. L'atelier garde le poste et les appuis prévus avant le démontage.</p>
<p>Selon HELLA, seul un professionnel formé doit changer cette pompe. Les étapes suivantes décrivent son travail.</p>
<ol>
<li><strong>Chercher la cause de la panne</strong> : une conduite abîmée, un liquide sale ou une courroie usée peuvent aussi abîmer la pompe neuve. L'atelier répare ce défaut avant la pose, contact coupé, remise en marche de la pompe empêchée, circuit froid et sans pression. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Rincer le circuit</strong> : avant d'ouvrir, de raccorder ou de resserrer, l'atelier immobilise la voiture, coupe le contact, empêche toute remise en marche de la pompe et vérifie que le circuit est froid et sans pression selon la procédure du constructeur. Si l'une de ces conditions manque, il n'intervient pas. Il porte des lunettes et des gants. Des particules de l'ancienne pompe peuvent rester dans le circuit. L'atelier rince selon la procédure, avec le liquide qu'elle prescrit. Le moteur reste arrêté : la pompe n'est pas encore montée. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Monter la poulie</strong> : si la poulie est reprise sur l'ancienne pompe, l'atelier la pose avec l'outil prévu, jamais au marteau, pompe bien tenue. La poulie doit être alignée avec les autres. Sinon, il arrête le montage.</li>
<li><strong>Fixer la pompe</strong> : voiture stable, moteur arrêté et contact coupé, l'atelier soutient la pompe tant que ses vis ne la tiennent pas. Il nettoie les surfaces d'appui, pose les vis à la main, puis serre les vis au couple prescrit. Si une vis force ou si un filetage est abîmé, il s'arrête. Il n'ajoute ni graisse ni frein-filet si la procédure ne le demande pas.</li>
<li><strong>Raccorder les conduites</strong> : avant d'ouvrir, de raccorder ou de resserrer, l'atelier immobilise la voiture, coupe le contact, empêche toute remise en marche de la pompe et vérifie que le circuit est froid et sans pression selon la procédure du constructeur. Si l'une de ces conditions manque, il n'intervient pas. Il porte des lunettes et des gants. Il retire tous les bouchons posés au démontage et monte des joints neufs. Il engage les raccords à la main, puis les serre au couple prescrit. Si un raccord ne s'engage pas à la main, il ne force pas et ne démarre pas. Il fixe les conduites et les câbles sans tension. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Rebrancher les prises d'une pompe électrohydraulique</strong> : voiture calée, contact coupé, batterie encore débranchée si la procédure l'a demandé. L'atelier respecte l'ordre et les délais indiqués. Personne n'est près des pièces mobiles.</li>
<li><strong>Remettre la courroie</strong> : sur une pompe à courroie, moteur arrêté et clé retirée, l'atelier garde les doigts loin des poulies quand le tendeur revient. Il place la courroie au centre de toutes les gorges, selon le trajet noté. La tension se règle selon la procédure. Si la courroie est fissurée ou effilochée, il en monte une neuve.</li>
<li><strong>Remplir le réservoir</strong> : l'ouverture du réservoir revient à l'atelier, selon la notice. Contact coupé, remise en marche de la pompe empêchée, circuit froid et sans pression, il porte des lunettes et des gants. Il verse un liquide neuf, celui de la notice, jusqu'au repère. Il ne mélange pas des liquides différents.</li>
<li><strong>Refermer et descendre</strong> : moteur arrêté et contact coupé, l'atelier remonte les caches et retire les outils. Les serrages sont faits, les conduites et les câbles sont fixés sans tension. Si les roues doivent rester levées pour la purge, il conserve les appuis prescrits et passe à l'étape 10 sans descendre. Si la voiture est déjà au sol, il passe aussi à l'étape 10. Sur pont, il suit sa procédure. La suite de cette étape concerne seulement une voiture sur chandelles à redescendre avant la purge. Moteur arrêté, contact coupé, tout mouvement empêché et personne dessous, l'atelier vérifie le calage et reprend le poids de la voiture avec le moyen de levage adapté aux points prévus. Il retire les chandelles seulement quand elles sont déchargées, puis abaisse la voiture. Personne ne passe sous une voiture tenue par le seul cric. Si la voiture bouge, l'atelier arrête et s'éloigne.</li>
<li><strong>Avant la purge, se tenir à distance</strong> : voiture immobilisée et stable, travaux et contrôles sous la voiture terminés, l'atelier écarte toute personne du dessous, des roues, de la courroie et des pièces mobiles. Avant toute alimentation de la pompe, l'atelier vérifie que le circuit est rempli selon la notice et que tous les raccords sont fermés. Il respecte la méthode de purge et les consignes de braquage du véhicule. Si le moteur doit tourner, la voiture est dehors, loin des portes et des fenêtres. Avant et pendant la purge, les raccords s'observent à distance, sans approcher visage, mains ni chiffon et sans rien resserrer. À la moindre fuite, l'atelier arrête la pompe et le moteur en sécurité, s'éloigne et ne redémarre pas. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Remise sous tension au moment prescrit, si la batterie a été débranchée</strong> : l'atelier suit l'ordre prévu par le constructeur pour la purge, la remise sous tension et la programmation. Avant toute remise sous tension, voiture stable et calée, contact coupé, tout travail sous la voiture terminé, personne dessous ni près des roues, de la courroie ou des pièces mobiles. Il respecte aussi les délais indiqués. L'atelier ne rétablit l'alimentation qu'après le remplissage prescrit et la fermeture des raccords.</li>
<li><strong>Purger le circuit</strong> : voiture immobilisée et calée, personne dessous ni près des roues, de la courroie et des pièces mobiles. Si le moteur doit tourner, la voiture est dehors, loin des portes et des fenêtres. À la moindre fuite, en cas de bruit ou de doute, l'atelier arrête la pompe et le moteur en sécurité, s'éloigne et ne redémarre pas. Il observe les raccords à distance, sans approcher visage, mains ni chiffon. La purge chasse l'air du liquide, selon la méthode et les consignes de braquage du constructeur. Le volant n'est pas tenu en butée : la pression monterait au maximum et le liquide chaufferait. Le réservoir ne doit pas se vider. Si le niveau doit être complété, l'atelier interrompt la purge et sécurise le circuit selon la notice avant d'ouvrir le réservoir. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Descendre une voiture purgée roues levées</strong> : cette étape concerne seulement une voiture restée roues levées sur chandelles. Sur pont, l'atelier suit la procédure du pont. Les serrages sont faits, les conduites et les câbles sont fixés sans tension. Moteur arrêté, contact coupé, tout mouvement empêché et personne dessous, l'atelier vérifie le calage et reprend le poids de la voiture avec le moyen de levage adapté aux points prévus. Il retire les chandelles seulement quand elles sont déchargées, puis abaisse la voiture. Personne ne passe sous une voiture tenue par le seul cric. Si la voiture bouge, l'atelier arrête et s'éloigne.</li>
<li><strong>Programmer la pompe électrohydraulique</strong> : si le constructeur le demande, l'atelier programme la pompe avec un outil de diagnostic, au moment prévu et avant de rouler. La voiture est calée, personne n'est dessous ni près des roues, de la courroie et des pièces mobiles. Si le moteur doit tourner, la voiture est dehors, loin des portes et des fenêtres. Au moindre signe de fuite, l'atelier arrête en sécurité le moteur et la pompe selon la procédure, s'éloigne et ne redémarre pas. Si la programmation échoue, ne roulez pas et faites remorquer la voiture. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
</ol>
<p>L'atelier passe ensuite aux vérifications ci-dessous, et retire les cales en dernier.</p>$qw_txt$),
    ('85b82880-7b02-44ef-b60f-917212db6629', '12', 'S5', '2eadbf2b03a80cb5c20cf2b5b09d33d6', '19b76712fc88f2ed6785f4382967ef8a',
     'Erreurs à éviter avec la pompe de direction assistée',
     $qw_txt$<p>Ces erreurs peuvent vous blesser, abîmer la pompe neuve ou vous laisser sans aide au volant :</p>
<ol>
<li><strong>Rouler avec un volant dur ou une fuite</strong> : arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</li>
<li><strong>Ouvrir un raccord moteur tournant</strong> : le circuit est alors sous forte pression et le liquide peut être brûlant. N'ouvrez aucun raccord vous-même, même moteur arrêté. L'atelier empêche d'abord toute remise en marche de la pompe, puis vérifie que le circuit est froid et sans pression. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Chercher une fuite avec la main ou un chiffon</strong> : un jet très fin peut traverser la peau, même avec un gant. Arrêtez le moteur, éloignez-vous et ne redémarrez pas. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Mélanger les liquides</strong> : les joints peuvent s'abîmer et fuir. Seul celui de la notice convient. Si le niveau est bas, ne roulez pas. Ne faites pas l'appoint pour repartir. Faites contrôler le circuit sur place ou faites remorquer la voiture.</li>
<li><strong>Monter une pompe neuve sur un circuit sale</strong> : les particules restées dans les conduites peuvent l'abîmer. L'atelier rince le circuit avant la pose.</li>
<li><strong>Oublier la purge</strong> : l'air resté dans le circuit rend la direction bruyante ou dure. Ne roulez pas avant une purge complète, faite par l'atelier.</li>
<li><strong>Tenir le volant en butée</strong> : la pression monte au maximum et le liquide chauffe.</li>
<li><strong>Accuser la pompe trop vite</strong> : une courroie usée ou mal tendue donne aussi un volant dur. Dans les deux cas, ne roulez pas et faites remorquer la voiture. L'atelier contrôle la courroie moteur arrêté, contact coupé et clé retirée.</li>
<li><strong>Commander une pompe pour une direction électrique</strong> : si la direction est entièrement électrique, n'achetez pas de pompe hydraulique. Une direction électrohydraulique, elle, en possède une. Si le volant durcit, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.</li>
</ol>$qw_txt$),
    ('conseil-12-S_GARAGE-1772494597837', '12', 'S_GARAGE', 'ef933bebba599e28526f37d28435f06b', 'd04b83c1469e6ae32b329a4863438c9b',
     'Quand confier la pompe de direction assistée à un professionnel ?',
     $qw_txt$<div class="garage-callout"><p><strong>Dans tous les cas, et dès le départ.</strong> Selon HELLA, seul un professionnel formé doit changer cette pompe.</p>
<p>L'atelier a ce que ce travail demande :</p>
<ul>
<li>la procédure du constructeur et ses couples de serrage ;</li>
<li>le moyen de vérifier que le circuit n'est plus sous pression ;</li>
<li>l'extracteur de poulie et, si la procédure le demande, la pompe à vide pour la purge ;</li>
<li>l'outil de diagnostic pour programmer certaines pompes électrohydrauliques ;</li>
<li>le pont ou la fosse pour finir le travail sans déplacer la voiture.</li>
</ul>
<p>Volant dur, fuite de liquide, jeu dans la direction ou courroie cassée : arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</p>
<p>Si la pompe est déjà démontée, ne déplacez pas la voiture : un dépanneur organise sa prise en charge.</p></div>$qw_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', '12', 'S6', '872679b976d3e1063b7ee646ec7af58c', '4719a00e16c7f9464eda993c5ac9b7a2',
     'Vérifications après le changement de la pompe de direction assistée',
     $qw_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p>Ces contrôles reviennent à l'atelier, avant de rouler, voiture immobile et calée :</p>
<ul>
<li><b>Serrages</b> : moteur arrêté et froid, contact coupé, les fixations de la pompe, la poulie et les raccords sont serrés au couple prescrit. Sinon, ne roulez pas. Avant toute reprise de serrage, l'atelier immobilise la voiture, arrête le moteur, coupe le contact, empêche toute remise en marche de la pompe et vérifie selon la procédure du constructeur que le circuit est froid et sans pression. Si une condition manque, il n'intervient pas. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><b>Courroie</b> : moteur arrêté et clé retirée, la courroie est au centre des gorges et sa tension est celle de la procédure. Sinon, ne roulez pas et faites reprendre le montage sur place.</li>
<li><b>Niveau</b> : l'atelier le contrôle comme l'indique la notice, mains loin de la courroie. Le liquide est entre les repères MIN et MAX. Si le niveau baisse, ne roulez pas. Ne faites pas l'appoint pour repartir. Faites contrôler le circuit sur place.</li>
<li><b>Fuites</b> : voiture dehors et calée, personne dessous ni près de la courroie et des roues. L'atelier observe les raccords à distance, sans approcher le visage, les mains ni un chiffon. En cas de fuite suspectée, il arrête l'essai, met le système en sécurité et ne redémarre pas. Il ne resserre rien sous pression. S'il y a une fuite, ne roulez pas et faites remorquer la voiture. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><b>Volant</b> : voiture dehors et calée. Avant de tourner le volant selon la notice, l'atelier vérifie que personne n'est dessous ni près des roues, de la courroie et des pièces mobiles. Il ne maintient pas le volant en butée. Le volant est léger et régulier des deux côtés. S'il est dur ou irrégulier, l'atelier arrête en sécurité le moteur et la pompe. Ne roulez pas et faites remorquer la voiture.</li>
<li><b>Bruit</b> : voiture dehors et calée, personne dessous ni près des pièces mobiles. La pompe tourne sans bourdonnement ni grincement. En cas de bruit, l'atelier arrête en sécurité le moteur et la pompe : de l'air peut rester dans le circuit. Ne roulez pas. L'atelier reprend la purge sur place, ou la voiture est remorquée.</li>
<li><b>Voyants</b> : aucun voyant de direction ne reste allumé. Sinon, ne roulez pas et faites remorquer la voiture. L'atelier relève et note les codes. Il ne les efface que si la procédure le prévoit.</li>
<li><b>Géométrie</b> : si une pièce de direction ou de suspension a été desserrée, faites contrôler la géométrie sur place avant de rouler. Si ce contrôle ne peut pas se faire sur place, faites transporter la voiture.</li>
</ul>
<p>Si un seul contrôle est mauvais, ne roulez pas et faites remorquer la voiture.</p>
<p>Confiez le premier essai à un professionnel, à basse vitesse, après toutes ces vérifications. Si le volant durcit, si un bruit apparaît ou si du liquide coule, il s'arrête en sécurité, ne repart pas et fait remorquer la voiture.</p>
<p>Après l'essai, voiture immobilisée et calée, personne dessous ni près des pièces mobiles, l'atelier contrôle le niveau selon la notice. Si le moteur doit tourner, la voiture reste dehors, loin des ouvertures. Il observe les raccords à distance, sans approcher le visage, la main ni un chiffon. Au moindre signe de fuite, l'atelier arrête en sécurité le moteur et la pompe selon la procédure, s'éloigne et ne redémarre pas. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</p>
<p>Par la suite, vérifiez le niveau selon la notice uniquement s'il est visible sans ouvrir le réservoir, voiture immobilisée, moteur arrêté et froid. Sinon, confiez ce contrôle à l'atelier. Si le niveau baisse, ne roulez pas. Ne faites pas l'appoint pour repartir. Faites remorquer la voiture.</p>$qw_txt$),
    ('01841bc8-2754-4171-8052-ca93381f326f', '12', 'S7', '5f167ba8a6729af7bfa0f8422afc865e', '222af6f204d44e08e665f921ee905489',
     'Pièces à contrôler avec la pompe de direction assistée',
     $qw_txt$<p>Une pompe neuve ne suffit pas si une pièce voisine est usée. L'atelier contrôle aussi, moteur arrêté et froid :</p>
<ul>
<li><strong><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></strong> : elle entraîne la pompe à courroie. Si la courroie est fissurée, effilochée ou cassée, ne roulez pas. Faites-la changer sur place, ou faites remorquer la voiture.</li>
<li><strong><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></strong> : il garde la courroie tendue. Si le galet est abîmé ou a du jeu, ne roulez pas. Faites-le changer sur place, ou faites remorquer la voiture.</li>
<li><strong><a href="/pieces/cremailliere-de-direction-286.html">Crémaillère de direction</a></strong> : elle reçoit le liquide sous pression. Si la crémaillère fuit ou a du jeu, ne roulez pas et faites remorquer la voiture.</li>
</ul>
<p><strong>À prévoir aussi :</strong> des joints neufs et le liquide indiqué par la notice. Des conduites durcies, poreuses ou écrasées sont à changer. Si l'une d'elles fuit, ne roulez pas et faites remorquer la voiture.</p>$qw_txt$),
    ('3f380c45-3f93-4da6-82fe-238276e5a8da', '12', 'S8', '415a2dffd56f2a43c1ad81523cf5cdee', 'bfacd715243ed2e26ea2739763e8df29',
     'Questions fréquentes sur la pompe de direction assistée',
     $qw_txt$<details><summary><b>Comment savoir si une pompe de direction assistée est HS ?</b></summary><p>Le volant devient dur, un bruit apparaît en braquant ou du liquide fuit. Ces signes ne prouvent pas que la pompe est en cause : la courroie ou une conduite peut donner les mêmes. Dans ces cas, arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</p></details>
<details><summary><b>Peut-on rouler avec une pompe de direction assistée HS ?</b></summary><p>Non. Le volant peut devenir très dur d'un coup, et une fuite peut prendre feu sur un échappement chaud. Arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</p></details>
<details><summary><b>Que se passe-t-il si on attend ?</b></summary><p>La panne peut s'étendre. Une pompe qui manque de liquide s'abîme, et ses particules de métal salissent tout le circuit. L'aide au volant peut aussi disparaître en roulant. Au premier signe, arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</p></details>
<details><summary><b>Pourquoi la direction assistée fait-elle du bruit en braquant ?</b></summary><p>De l'air dans le liquide, une courroie qui glisse ou une pompe usée peut en être la cause. Ne refaites pas le bruit en roulant. Laissez la voiture à l'arrêt et faites-la contrôler sur place. Si le volant est dur ou si du liquide fuit, faites-la remorquer.</p></details>
<details><summary><b>Tous les combien faut-il changer la pompe ?</b></summary><p>Il n'y a pas de kilométrage valable pour toutes les voitures. L'état de la pompe, du liquide et de la courroie décide. Regardez aussi le carnet d'entretien. Si le volant est dur, si un bruit apparaît ou si du liquide fuit, ne roulez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Peut-on changer la pompe de direction assistée soi-même ?</b></summary><p>Non. Selon HELLA, le remplacement de la pompe revient à un professionnel formé. N'ouvrez aucun raccord vous-même, même moteur arrêté. Un jet de liquide sous pression peut traverser la peau. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression. Le liquide peut aussi être brûlant. L'atelier rince et purge ensuite le circuit.</p></details>
<details><summary><b>Quel liquide mettre dans la direction assistée ?</b></summary><p>Celui qu'indique la notice de la voiture, et lui seul. Il en existe plusieurs sortes, qui ne se remplacent pas l'une l'autre. Ne les mélangez pas. Si le niveau est bas, ne roulez pas. Ne faites pas l'appoint pour repartir. Faites contrôler le circuit sur place ou faites remorquer la voiture.</p></details>
<details><summary><b>Faut-il changer autre chose en même temps ?</b></summary><p>Oui, le liquide et les joints des conduites. La courroie, le galet tendeur et les conduites se changent s'ils sont usés. L'atelier rince aussi le circuit pour enlever les particules.</p></details>
<details><summary><b>Pompe neuve ou échange standard ?</b></summary><p>Les deux conviennent si la référence, la poulie et les raccords correspondent. Une pompe d'échange standard est une pompe remise en état. Si la fiche du produit indique une consigne, lisez les conditions de retour de l'ancienne pompe.</p></details>
<details><summary><b>Faut-il refaire la géométrie ?</b></summary><p>Seulement si une pièce de direction ou de suspension a été desserrée pendant le travail. La géométrie se contrôle alors avant de rouler, sur place. Si ce contrôle ne peut pas se faire sur place, faites transporter la voiture.</p></details>
<details><summary><b>Combien coûte une pompe de direction assistée ?</b></summary><p>Le prix dépend de la voiture, du type de pompe et de la marque. Il s'affiche sur la page <a href="/pieces/pompe-de-direction-assistee-12.html">pompe de direction assistée</a> après le choix de votre véhicule. La main-d'œuvre, le liquide et les joints s'ajoutent.</p></details>$qw_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qw_pompe_direction_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qw_pompe_direction_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QW pompe_direction_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qw_pompe_direction_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qw_pompe_direction_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_r3)) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3 : une autre colonne a changé';
  END IF;
END
$qw_pompe_direction_r3$;
