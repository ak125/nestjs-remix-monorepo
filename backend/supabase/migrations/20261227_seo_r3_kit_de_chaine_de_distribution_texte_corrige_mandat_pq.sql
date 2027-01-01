-- =============================================================================
-- Migration : kit de chaîne de distribution (gamme 1389), texte servi de la page conseils R3 corrigé (mandat PQ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 1389, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : kilométrages, heures, jeux, pressions et durées chiffrés sans deux sources, moteurs nommés sans preuve,
--    codes de panne, liens internes affichés en clair, renvois à une section absente, bloc de questions creuses,
--    fumée bleue attribuée à tort à la chaîne, accords et titres fautifs.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_kit_de_chaine_de_distribution_texte_corrige_mandat_pq.down.sql, à la main.

DO $oo_kit_chaine_distribution_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_kit_chaine_distribution_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_kit_chaine_distribution_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('598', '1389', 'S1', 'e10a9fe59356ad672fc13ae946f23ba6', NULL, '51319a3385bdd94a25c93921658fcaf2',
     'Rôle et contenu du kit de chaîne de distribution :',
     $pq_txt$<p>Le <b>kit de chaîne de distribution</b> réunit la chaîne de distribution, son tendeur et ses guides. Il permet de changer en une fois ces pièces, qui travaillent ensemble à l'intérieur du moteur.</p>
<p>La chaîne est en acier. Elle relie le vilebrequin à l'arbre à cames : les soupapes s'ouvrent et se ferment ainsi au bon moment par rapport aux pistons.</p>
<p><b>Que contient un kit de chaîne de distribution ?</b> Son contenu change selon le moteur et le fabricant :</p>
<ul>
<li><b>La chaîne</b> : ses maillons s'engagent sur les dents des pignons. Certains moteurs en ont plusieurs.</li>
<li><b>Le tendeur</b> : il garde la chaîne tendue. Il est souvent hydraulique : la pression de l'huile du moteur le pousse contre la chaîne.</li>
<li><b>Les guides, aussi appelés patins ou glissières</b> : ils tiennent la chaîne sur son trajet.</li>
<li><b>Les pignons</b> : ces roues dentées sont montées sur le vilebrequin et sur l'arbre à cames. Ils sont dans certains kits seulement.</li>
<li><b>Les joints et les vis</b> : ils sont fournis avec certains kits.</li>
</ul>
<p><b>Où se trouve la chaîne de distribution sur une voiture ?</b> Elle est à l'intérieur du moteur, derrière un carter fermé, et elle tourne dans l'huile. Sur certains moteurs, elle est du côté de la boîte de vitesses : il faut alors retirer la boîte pour l'atteindre.</p>
<p><b>Chaîne ou courroie de distribution : comment savoir ?</b> Regardez le carnet d'entretien. S'il donne une échéance pour changer la courroie de distribution, le moteur a une courroie. S'il n'en parle pas, le moteur a souvent une chaîne : faites-le confirmer avec le code moteur. Un moteur à courroie demande un <a href="/blog-pieces-auto/conseils/kit-de-distribution">kit de distribution</a>, avec d'autres pièces.</p>
<p><b>Que se passe-t-il si la chaîne saute ou casse ?</b> Le moteur tourne mal ou s'arrête. Sur beaucoup de moteurs, les pistons peuvent alors toucher les soupapes et les abîmer.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/kit-de-chaine-de-distribution">définition du kit de chaîne de distribution</a>.</p>$pq_txt$),
    ('600', '1389', 'S2', '4c316fa498576a9427d91ba5f013a7a2', '0ce45942ce9e7ed364d522c18d5ce494', '27e59eb103b98694abb0ca3596f454a6',
     'Quand changer le kit de chaîne de distribution :',
     $pq_txt$<p>Changez le kit de chaîne de distribution quand un contrôle montre que la chaîne s'est allongée, ou que le tendeur ou les guides sont usés. Le plus souvent, le constructeur ne fixe pas d'échéance : suivez le carnet d'entretien et restez attentif aux bruits du moteur.</p>
<p>Faites contrôler la distribution sans attendre si vous remarquez l'un de ces signes :</p>
<ul>
<li><b>Cliquetis métallique au démarrage à froid</b> : la chaîne peut battre le temps que la pression d'huile pousse le tendeur. Si le bruit revient à chaque démarrage ou dure plus longtemps, la chaîne, le tendeur ou les guides peuvent être usés.</li>
<li><b>Claquement permanent, à froid comme à chaud</b> : le tendeur peut être en bout de course, ou un guide usé ou cassé.</li>
<li><b>Voyant moteur allumé</b> : le calculateur peut avoir détecté un décalage entre le vilebrequin et l'arbre à cames.</li>
<li><b>Démarrage difficile, ralenti instable, à-coups ou perte de puissance</b> : la chaîne de distribution peut être décalée.</li>
<li><b>Particules métalliques dans l'huile à la vidange</b> : une pièce du moteur s'use, et la chaîne peut en être la cause.</li>
</ul>
<p>Un bruit seul ne prouve pas que la chaîne est usée : d'autres pièces font un bruit proche. Faites chercher la cause avant de commander un kit.</p>
<p><b>Qu'est-ce qui use une chaîne de distribution ?</b> Surtout le manque d'huile ou une huile trop vieille. Contrôlez le niveau, faites les vidanges à l'échéance du carnet d'entretien et prenez l'huile demandée par le constructeur. Une chaîne peut s'user : elle n'est pas garantie pour toute la vie du moteur.</p>
<p><b>Si le voyant rouge de pression d'huile s'allume</b>, arrêtez-vous dès que possible à l'abri et coupez le moteur. Ne redémarrez pas avant d'avoir trouvé la cause.</p>
<p><b>Si la chaîne a sauté ou cassé</b>, allumez les feux de détresse et garez-vous à l'abri. La pédale de frein peut devenir dure : appuyez plus fort. Une fois la voiture arrêtée, coupez le contact. Ne redémarrez pas, même pour un essai : vous pourriez aggraver les dégâts. Faites remorquer la voiture.</p>$pq_txt$),
    ('conseil-1389-S3-1771439220116', '1389', 'S3', '00d8fd61c1c30a53e02665fb5ee0eae5', NULL, '7e9dc804039b6f32e90302d243817ace',
     'Comment choisir votre kit de chaîne de distribution :',
     $pq_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et motorisation exacte</b> : choisissez la marque, le modèle, l'année et le moteur. Un même modèle peut avoir plusieurs moteurs, donc plusieurs kits. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Code moteur</b> : il désigne votre moteur précis. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><b>Chaîne ou courroie</b> : vérifiez que votre moteur a bien une chaîne de distribution.</li>
<li><b>Contenu du kit</b> : lisez dans la fiche du produit s'il contient le tendeur, tous les guides, les pignons, les joints et les vis.</li>
<li><b>Dimensions de la chaîne</b> : comparez sa largeur et son nombre de maillons quand la fiche les donne.</li>
<li><b>Calage variable</b> : si un pignon d'arbre à cames est à calage variable, faites-le contrôler. Usé, il peut faire du bruit ou allumer le voyant moteur, même avec une chaîne neuve.</li>
<li><b>Pression d'huile</b> : faites contrôler la pompe à huile et le filtre si la chaîne a manqué d'huile. Un kit neuf ne corrige pas une pression trop basse.</li>
</ul>
<p><b>Comment vérifier qu'un kit correspond bien à la motorisation exacte ?</b> Partez du véhicule et du code moteur, puis comparez les pièces reçues avec les anciennes avant le montage. Le nom du modèle seul ne suffit pas.</p>
<p><b>Kit complet ou <a href="/pieces/chaine-de-distribution-1123.html">chaîne de distribution</a> seule ?</b> Prenez de préférence le kit complet : un tendeur ou des guides usés ne tiendraient pas bien une chaîne neuve.</p>$pq_txt$),
    ('601', '1389', 'S4_DEPOSE', '8648bfe011c25e99a8de0badee30c420', NULL, 'f4d32648d7b480bb8e822bdea5deb758',
     'Démontage du kit de chaîne de distribution :',
     $pq_txt$<p>Pour changer une chaîne de distribution, on ouvre le carter, on cale le moteur avec ses outils de blocage, on bloque le tendeur, puis on retire la chaîne et ses guides. La notice de votre moteur passe avant les étapes ci-dessous. Sans cette notice ni les outils de calage, ne commencez pas.</p>
<p>Confiez ce travail à un professionnel si la chaîne est du côté de la boîte de vitesses, si elle a sauté ou cassé, ou si vous n'avez pas de quoi lever la voiture et soutenir le moteur en sécurité.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et retirez la clé. Le moteur ou son ventilateur ne doit pas pouvoir démarrer.</li>
<li>Laissez refroidir le moteur complètement. Débranchez la batterie comme le demande la notice, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Calez les roues, desserrez un peu les vis de la roue à retirer, puis levez la voiture aux points prévus par la notice. Posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Placez un bac sous le bouchon de vidange et videz l'huile du moteur.</li>
<li>Si la pompe à eau doit être retirée, videz aussi le circuit de refroidissement, moteur froid. Récupérez le liquide dans un autre bac. Il est toxique : gardez-le loin des enfants et des animaux.</li>
<li>Photographiez le trajet de la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>. Relâchez son tendeur lentement, avec l'outil prévu, puis retirez-la avec les pièces qui gênent l'accès.</li>
<li>S'il faut démonter un <a href="/blog-pieces-auto/conseils/support-moteur">support moteur</a>, soutenez d'abord le moteur, par exemple avec un cric et une cale de bois. Il ne doit pas pouvoir bouger.</li>
<li>Desserrez la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a> avec l'outil de maintien prévu. Ne bloquez jamais le moteur avec les outils de calage pour cette vis : ils peuvent casser.</li>
<li>Retirez les vis du carter de distribution en notant leur place, puis décollez-le sans rayer les surfaces de joint.</li>
<li>Tournez le moteur à la main, dans son sens de rotation, par la vis du vilebrequin. Amenez-le au point de calage de la notice, puis photographiez les repères de la chaîne et des pignons.</li>
<li>Mettez en place les outils de blocage prévus pour ce moteur. Des traits de peinture ne les remplacent pas.</li>
<li>Repoussez le piston du tendeur comme l'indique la notice et bloquez-le avec sa goupille. Allez-y doucement : son ressort peut se détendre d'un coup. Retirez ensuite le tendeur.</li>
<li>Desserrez les vis des pignons à changer avec l'outil de maintien prévu. Retirez enfin la chaîne, ces pignons et les guides.</li>
</ol>
<p>Une fois la chaîne retirée, ne tournez plus ni le vilebrequin ni l'arbre à cames : les soupapes pourraient toucher les pistons.</p>
<p><b>Un guide est cassé ?</b> Cherchez tous ses morceaux dans le <a href="/blog-pieces-auto/conseils/carter-d-huile">carter d'huile</a>, la crépine de la pompe à huile et le filtre. Ils pourraient empêcher l'huile de passer.</p>
<p>Versez l'huile usagée dans un bidon fermé, puis portez-la en déchetterie avec l'ancien filtre. Ne la jetez jamais dans la nature ni à l'égout.</p>$pq_txt$),
    ('602', '1389', 'S4_REPOSE', '7d43747bea7b6b5d6fb921f5c5494ba1', '15f6584f5d98188a9a052950a75c3cc8', '3c0c29efaf9332bbfacf46f623a3f01d',
     'Remontage du kit de chaîne de distribution :',
     $pq_txt$<p>Remontez toutes les pièces du kit dans l'ordre de la notice, puis contrôlez le calage avant de refermer le carter. Serrez chaque vis au couple indiqué pour votre moteur, avec une clé dynamométrique.</p>
<ol>
<li>Comparez les pièces neuves avec les anciennes : largeur et nombre de maillons de la chaîne, forme des guides, du tendeur et des pignons. Si une pièce diffère, ne la montez pas.</li>
<li>Nettoyez le carter d'huile et la crépine. Vérifiez que les passages d'huile de la chaîne et du tendeur ne sont pas bouchés. Aucun morceau d'ancien guide ne doit rester dans le moteur.</li>
<li>Montez les guides neufs. Ne réutilisez ni les anciens guides ni l'ancien tendeur.</li>
<li>Huilez légèrement la chaîne, les pignons et les guides avec le produit indiqué par la notice.</li>
<li>Vérifiez que les outils de blocage sont en place et que rien n'a bougé.</li>
<li>Posez la chaîne avec les pignons. Placez les maillons repères, souvent colorés, en face des repères des pignons.</li>
<li>Montez le tendeur neuf avec sa goupille, puis serrez ses vis. Retirez ensuite la goupille : le tendeur vient appuyer sur la chaîne.</li>
<li>Serrez les vis des pignons en les tenant avec l'outil de maintien prévu, jamais avec les outils de calage. Montez des vis neuves si la notice le demande.</li>
<li>Retirez tous les outils de blocage.</li>
<li>Tournez le moteur à la main de deux tours complets, dans son sens de rotation, par la vis du vilebrequin. Si vous sentez une résistance anormale, arrêtez et cherchez la cause.</li>
<li>Contrôlez de nouveau le calage comme l'indique la notice. Les outils de blocage doivent se remettre sans forcer. Sinon, reprenez la pose de la chaîne.</li>
<li>Retirez encore une fois les outils de blocage. Nettoyez les surfaces de joint, puis remontez le carter de distribution avec un joint neuf ou la pâte à joint demandée. Serrez ses vis peu à peu, dans l'ordre de la notice.</li>
<li>Remontez la poulie de vilebrequin et changez sa vis si la notice le demande. Si la <a href="/blog-pieces-auto/conseils/pompe-a-eau">pompe à eau</a> a été retirée, remontez-la avec un joint neuf.</li>
<li>Remontez le support moteur, la courroie d'accessoire et les protections. Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue au couple indiqué.</li>
<li>Montez un <a href="/blog-pieces-auto/conseils/filtre-a-huile">filtre à huile</a> neuf et un joint de bouchon de vidange neuf. Versez l'huile demandée par le constructeur, puis contrôlez le niveau.</li>
<li>Si le circuit de refroidissement a été vidé, remplissez-le avec le liquide prévu par le constructeur, puis purgez l'air comme l'indique la notice.</li>
<li>Rebranchez la batterie, borne positive d'abord.</li>
</ol>$pq_txt$),
    ('conseil-1389-S5-1771439220160', '1389', 'S5', 'a83a967d092a4850f5a21aab68fd3e0f', NULL, 'aefd796d4fc5313cf3e663b97ba106b0',
     'Erreurs à éviter avec le kit de chaîne de distribution :',
     $pq_txt$<p>Ces erreurs peuvent abîmer le moteur ou vous blesser :</p>
<ol>
<li><b>Attendre alors que le moteur cliquette au démarrage</b> : une chaîne détendue peut sauter sur un pignon et décaler la distribution → faites contrôler la distribution dès que le bruit revient.</li>
<li><b>Changer la chaîne seule</b> : un tendeur ou des guides usés ne tiennent pas bien la chaîne neuve → montez toutes les pièces du kit.</li>
<li><b>Travailler sans les outils de calage</b> : un décalage peut faire toucher les pistons et les soupapes → utilisez les outils de blocage prévus pour votre moteur.</li>
<li><b>Bloquer le moteur avec les outils de calage pour desserrer une vis</b> : ils peuvent casser → prenez l'outil de maintien prévu.</li>
<li><b>Tourner le moteur une fois la chaîne retirée</b> : les pistons peuvent toucher les soupapes → laissez le vilebrequin et l'arbre à cames en place jusqu'à la pose de la chaîne neuve.</li>
<li><b>Oublier la goupille du tendeur</b> : il reste bloqué et la chaîne n'est pas tendue → retirez-la après avoir posé la chaîne et serré le tendeur.</li>
<li><b>Laisser des morceaux de guide dans le moteur</b> : ils peuvent boucher la crépine et priver le moteur d'huile → nettoyez le carter d'huile et la crépine.</li>
<li><b>Monter un kit neuf sans chercher un manque d'huile</b> : la nouvelle chaîne s'userait à son tour → faites contrôler la pression d'huile, la pompe et le filtre.</li>
<li><b>Démarrer sans contrôler le calage</b> : le moteur peut être abîmé dès le démarrage → faites d'abord deux tours complets à la main, dans son sens de rotation, puis vérifiez les repères.</li>
<li><b>Oublier un outil de blocage</b> : il casse au démarrage et peut abîmer le moteur → comptez vos outils avant de rebrancher la batterie.</li>
<li><b>Démarrer sans les carters</b> : vos mains, vos cheveux ou vos vêtements peuvent être happés → remontez tous les carters avant de démarrer.</li>
<li><b>Ouvrir le circuit de refroidissement moteur chaud</b> : le liquide brûlant peut jaillir → attendez que le moteur soit froid.</li>
</ol>$pq_txt$),
    ('conseil-1389-S6', '1389', 'S6', '88263f39efb8697bd34023b3500bf783', NULL, '01d76d8650b1f5e30adf722f3a518fd5',
     'Vérifications après le changement du kit de chaîne de distribution',
     $pq_txt$<p>Contrôlez le calage et les niveaux avant de démarrer, puis le bruit et les fuites, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : le calage a été contrôlé après deux tours à la main, les carters sont remontés et aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Niveaux</b> : l'huile est entre les repères MIN et MAX, et le liquide de refroidissement est au bon niveau.</li>
<li><b>Circuit d'huile</b> : si la notice demande une méthode pour remettre l'huile sous pression avant le démarrage, suivez-la.</li>
<li><b>Démarrage</b> : dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, coupez aussitôt le moteur.</li>
<li><b>Bruit</b> : un cognement bref peut s'entendre au premier démarrage, le temps que l'huile remplisse le tendeur. S'il continue, coupez le moteur et reprenez le contrôle de la chaîne et du tendeur.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage. S'il reste allumé, coupez le moteur et faites lire les codes de panne.</li>
<li><b>Fuites</b> : pendant que le moteur chauffe, regardez autour du carter de distribution et sous la voiture, sans approcher les mains des pièces qui tournent. Si de l'huile ou du liquide coule, coupez le moteur.</li>
<li><b>Moteur refroidi</b> : contrôlez de nouveau les niveaux et complétez si besoin. N'ouvrez jamais le bouchon du circuit de refroidissement à chaud.</li>
<li><b>Roue</b> : vérifiez que ses vis sont serrées au couple indiqué.</li>
<li><b>Carnet d'entretien</b> : notez la date, le kilométrage et les pièces changées.</li>
</ol>
<p>Terminez par un court essai sur route. Au moindre bruit anormal, arrêtez-vous à l'abri, coupez le moteur et faites contrôler la distribution.</p>$pq_txt$),
    ('conseil-1389-S7-1771439220207', '1389', 'S7', 'b500151731bd76eb4b9a2d8a5ed1b453', NULL, '46bd6b5669e9d258c4d7a9846f151c8d',
     'Pièces à contrôler et à remplacer avec le kit de chaîne de distribution',
     $pq_txt$<p>Contrôlez ces pièces pendant que la distribution est ouverte, moteur arrêté et clé retirée.</p>
<ul>
<li><b><a href="/pieces/filtre-a-huile-7.html">Filtre à huile</a></b> : montez-en un neuf avec l'huile neuve. L'ancien peut contenir des morceaux de guide ou des particules métalliques.</li>
<li><b><a href="/pieces/joint-carter-de-distribution-568.html">Joint de carter de distribution</a></b> : il faut un joint neuf, ou la pâte à joint demandée par la notice, pour refermer le carter sans fuite d'huile.</li>
<li><b>Pignon d'arbre à cames</b> : changez-le si ses dents sont usées. S'il est à calage variable, faites aussi contrôler son mécanisme.</li>
<li><b><a href="/pieces/pompe-a-huile-596.html">Pompe à huile</a></b> : contrôlez-la, avec sa crépine : la chaîne et son tendeur ont besoin d'une bonne pression d'huile.</li>
<li><b><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bagues d'étanchéité du moteur</a></b> : celle du vilebrequin est souvent dans le carter de distribution. Changez-la pendant qu'il est démonté.</li>
<li><b><a href="/pieces/poulie-vilebrequin-3213.html">Poulie de vilebrequin</a></b> : elle est retirée pour ouvrir le carter. Changez-la si elle est abîmée ou déformée.</li>
<li><b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></b> : il faut souvent la retirer pour atteindre la distribution. Changez-la si elle est fissurée ou effilochée.</li>
<li><b><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></b> : si elle doit être retirée pour ouvrir le carter, remontez-la avec un joint neuf. Changez-la si elle fuit ou a du jeu.</li>
</ul>$pq_txt$),
    ('conseil-1389-S8-1771439220251', '1389', 'S8', 'bc46cadde37a6b5b3127aa6975ecbad3', NULL, '87c0298ede4946e073b92f64923af635',
     'Questions fréquentes sur le kit de chaîne de distribution :',
     $pq_txt$<details><summary><b>C'est quoi, un kit de chaîne de distribution ?</b></summary><p>C'est un ensemble qui réunit la chaîne de distribution, son tendeur et ses guides. Certains kits contiennent aussi les pignons, des joints et des vis.</p></details>
<details><summary><b>Comment savoir si la chaîne de distribution est à changer ?</b></summary><p>Un cliquetis métallique qui revient au démarrage à froid est le signe le plus courant. Un voyant moteur, des à-coups ou une perte de puissance peuvent s'y ajouter. Seul un contrôle permet de décider, car d'autres pièces font un bruit proche.</p></details>
<details><summary><b>Quels sont les symptômes d'une chaîne de distribution décalée ?</b></summary><p>Le moteur démarre mal, tourne de façon instable au ralenti, a des ratés ou perd de la puissance. Le voyant moteur peut s'allumer. Coupez le moteur et faites contrôler le calage : rouler ainsi peut l'abîmer.</p></details>
<details><summary><b>Peut-on rouler avec une chaîne de distribution qui fait du bruit ?</b></summary><p>Non, mieux vaut ne pas rouler avant un contrôle. Une chaîne détendue peut sauter sur un pignon, et les pistons peuvent alors toucher les soupapes.</p></details>
<details><summary><b>Combien de temps dure une chaîne de distribution ?</b></summary><p>Aucune durée ne vaut pour tous les moteurs. Elle dépend du moteur, de l'huile et des vidanges. Suivez le carnet d'entretien : le plus souvent, il ne donne pas d'échéance pour la chaîne.</p></details>
<details><summary><b>Quelle est la différence entre une chaîne et une courroie de distribution ?</b></summary><p>La chaîne est en acier et tourne dans l'huile, à l'intérieur du moteur. La <a href="/blog-pieces-auto/conseils/courroie-de-distribution">courroie de distribution</a> est en caoutchouc renforcé et se change à l'échéance fixée par le constructeur. Les deux font le même travail.</p></details>
<details><summary><b>Faut-il changer le tendeur, les guides et les pignons en même temps que la chaîne ?</b></summary><p>Oui pour le tendeur et les guides : ils travaillent avec la chaîne et s'usent aussi. Montez également les pignons quand le kit les contient, et changez toujours un pignon aux dents usées.</p></details>
<details><summary><b>L'écart de prix entre un kit d'entrée de gamme et un kit d'origine est-il justifié ?</b></summary><p>Il peut l'être si le contenu ou la garantie changent. Comparez la liste des pièces (tendeur, guides, pignons, joints), la marque et la garantie. Le prix seul ne dit pas si le kit est complet.</p></details>
<details><summary><b>Où trouver le schéma de calage de la distribution, pour un N47 ou un autre moteur ?</b></summary><p>Dans la notice de réparation du constructeur, pour votre code moteur exact. Elle donne les repères de la chaîne, les outils de blocage et les couples de serrage. N'utilisez pas le schéma d'un moteur voisin : les repères peuvent changer.</p></details>
<details><summary><b>Peut-on changer une chaîne de distribution soi-même ?</b></summary><p>Seulement avec de l'expérience, la notice du moteur, ses outils de calage et une clé dynamométrique. Sinon, confiez-le à un professionnel : un mauvais calage peut abîmer le moteur dès le démarrage.</p></details>$pq_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_kit_chaine_distribution_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PQ kit_chaine_distribution_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_kit_chaine_distribution_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_kit_chaine_distribution_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3)) THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3 : une autre colonne a changé';
  END IF;
END
$oo_kit_chaine_distribution_r3$;
