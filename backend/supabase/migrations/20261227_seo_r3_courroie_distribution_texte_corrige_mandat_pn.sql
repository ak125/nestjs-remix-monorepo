-- =============================================================================
-- Migration : courroie de distribution (gamme 306), texte servi de la page conseils R3 corrigé (mandat PN)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 306, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne vide S2_DIAG et la ligne META ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, kilométrages, régimes et durées sans deux sources, classement de marques,
--    phrase interne (« 4 identifiées »), réponses coupées, pièces liées sans raison, liens sans numéro,
--    fautes d'accord, moteur mis en marche sans consigne de sécurité.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la migration de la page gamme.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_courroie_distribution_texte_corrige_mandat_pn.down.sql, à la main.

DO $oo_courroie_distribution_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_courroie_distribution_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_courroie_distribution_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('234', '306', 'S1', '148df0c37f0bc8acaf8b1d00d0b4c446', '114bbf84b49ee2831a28a405396a7017',
     'Rôle et emplacement de la courroie de distribution :',
     $pn_txt$<p>La <b>courroie de distribution</b> est la courroie crantée du moteur : elle fait tourner l'<a href="/blog-pieces-auto/conseils/arbre-a-came">arbre à cames</a> au rythme du vilebrequin. Les soupapes s'ouvrent et se ferment ainsi au bon moment, sans toucher les pistons.</p>
<p><b>Où se trouve la courroie de distribution ?</b> Elle se trouve sur un côté du moteur, derrière un carter en plastique ou en métal. On ne la voit donc pas en ouvrant le capot.</p>
<p><b>Comment fonctionne-t-elle ?</b> Une roue dentée fixée au vilebrequin entraîne la courroie. Un <a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">galet tendeur</a> la garde tendue et, selon le moteur, un <a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">galet enrouleur</a> la guide. Elle peut aussi faire tourner la <a href="/blog-pieces-auto/conseils/pompe-a-eau">pompe à eau</a> et, sur certains moteurs diesel, la <a href="/pieces/pompe-a-injection-3904.html">pompe à injection</a>.</p>
<p><b>Courroie de distribution ou courroie d'accessoire ?</b> Ce sont deux courroies différentes. La <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a> est visible sur le côté du moteur et entraîne l'alternateur ou la climatisation. « Courroie moteur » peut désigner l'une ou l'autre : seule la courroie de distribution commande les soupapes.</p>
<p><b>Chaîne ou courroie : comment savoir ?</b> Regardez le carnet d'entretien : s'il donne une échéance pour changer la courroie de distribution, votre moteur en a une. Sinon, un garage peut le vérifier avec le code du moteur. La chaîne remplit le même rôle, mais elle est en métal et tourne dans l'huile du moteur.</p>
<p><b>Courroie sèche ou courroie dans l'huile ?</b> La plupart des courroies de distribution tournent à sec, et l'huile les abîme. Certains moteurs, dont des trois cylindres Ford, Peugeot et Citroën, ont une courroie faite pour tourner dans l'huile. L'huile du moteur doit alors être exactement celle que demande la notice, sinon la courroie se dégrade.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/courroie-de-distribution">définition de la courroie de distribution</a>.</p>$pn_txt$),
    ('236', '306', 'S2', '17717da368129f1363fba5a846c75647', '2a3135e467fa85303a49ff170087a22e',
     'Quand changer la courroie de distribution :',
     $pn_txt$<p>On change la courroie de distribution à l'échéance inscrite dans le carnet d'entretien, avant qu'elle casse. Elle peut casser sans prévenir : ne remettez pas ce travail à plus tard.</p>
<p><b>Quand changer la courroie de distribution, essence ou diesel ?</b> L'échéance dépend du moteur, essence ou diesel : seul le carnet de votre voiture donne la bonne. Elle est écrite en kilomètres et en années, et c'est la première atteinte qui compte. Une voiture qui roule peu est donc concernée, car le caoutchouc vieillit même à l'arrêt.</p>
<p><b>Combien de temps dure une courroie de distribution ?</b> Elle dure au plus le temps indiqué par le carnet d'entretien. Une fuite d'huile ou un galet abîmé peut l'user plus vite. Sur une voiture d'occasion, demandez la facture du dernier changement. Si elle manque, demandez à un garage s'il faut changer la courroie.</p>
<p><b>Comment savoir si la courroie de distribution est à changer ?</b> Vérifiez d'abord son échéance, car une courroie usée ne donne pas toujours de signe. Ces signes doivent aussi vous alerter :</p>
<ul>
<li><b>Échéance dépassée</b>, en kilomètres ou en années.</li>
<li><b>Courroie abîmée</b> : dos craquelé, dents usées ou bords effilochés, visibles une fois le carter ouvert.</li>
<li><b>Bruit du côté de la distribution</b> : claquement, sifflement ou grincement.</li>
<li><b>Moteur irrégulier</b> : démarrage difficile, ratés ou calages.</li>
<li><b>Fuite près de la courroie</b> : huile, ou liquide de refroidissement qui vient de la pompe à eau.</li>
<li><b>Jeu dans le galet tendeur</b>, constaté au contrôle.</li>
</ul>
<p>Une autre pièce peut donner les mêmes signes. Faites contrôler la distribution sans attendre.</p>
<p><b>Peut-on rouler avec une courroie de distribution usée ?</b> Non : elle peut casser à tout moment et arrêter le moteur pendant que vous roulez. Si elle est craquelée, effilochée ou bruyante, ne prenez plus la route avant un contrôle.</p>
<p><b>Que se passe-t-il si la courroie de distribution casse ?</b> Le moteur s'arrête d'un coup et, sur beaucoup de moteurs, les pistons heurtent les soupapes. C'est la casse moteur. Le même choc peut se produire si la courroie saute des dents.</p>
<p>Dans ce cas, allumez les feux de détresse et garez-vous à l'abri. La pédale de frein peut devenir dure : appuyez plus fort et prévoyez une distance d'arrêt plus longue. Une fois la voiture arrêtée, coupez le contact. Ne redémarrez pas, même pour un essai, et faites remorquer la voiture.</p>$pn_txt$),
    ('conseil-306-S3-1771439208605', '306', 'S3', '38616583eaa0ed30882612d86f77ad77', '7ebb6d605d60902c48311a828851d7eb',
     'Comment choisir votre courroie de distribution :',
     $pn_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Un même modèle peut avoir une courroie différente selon le moteur. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Dimensions</b> : le nombre de dents, la largeur et la forme des dents doivent être les mêmes que sur l'ancienne courroie. Une différence peut dérégler le moteur et le casser.</li>
<li><b>Courroie sèche ou dans l'huile</b> : l'une ne remplace pas l'autre. Prenez le type prévu pour votre moteur.</li>
<li><b>Courroie seule ou kit</b> : les galets s'usent avec la courroie. Le <a href="/blog-pieces-auto/conseils/kit-de-distribution">kit de distribution</a> réunit la courroie et les galets, parfois la pompe à eau. Lisez la fiche du produit pour savoir ce qu'il contient.</li>
<li><b>Pièces neuves</b> : ne prévoyez pas de remonter l'ancienne courroie ni les anciens galets.</li>
<li><b>La bonne pièce</b> : ne commandez pas une courroie d'accessoire ni une chaîne de distribution à la place.</li>
</ul>
<p>Comparez ensuite les <a href="/pieces/courroie-de-distribution-306.html">courroies de distribution compatibles avec votre véhicule</a>.</p>$pn_txt$),
    ('237', '306', 'S4_DEPOSE', '91a3c3310d49d34a9b418d09c7d09672', '1096fc0e64577089a6e96417f3aeef45',
     'Démontage de la courroie de distribution :',
     $pn_txt$<p>Pour démonter une courroie de distribution, on place le moteur sur ses repères de calage, on détend la courroie, puis on la retire. Une seule dent de décalage au remontage peut casser le moteur.</p>
<p><b>Confiez ce travail à un garage</b> si vous n'avez pas la notice de votre moteur, ses outils de calage, une clé dynamométrique et l'habitude de la mécanique. La notice passe avant les étapes ci-dessous, car leur ordre change d'un moteur à l'autre.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et retirez la clé. Laissez refroidir complètement le moteur.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Calez les roues qui restent au sol et desserrez un peu les vis de la roue à retirer. Levez la voiture aux points prévus par la notice, puis posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Photographiez le trajet de la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a>. Détendez-la lentement avec l'outil prévu, puis retirez-la.</li>
<li>S'il faut retirer le <a href="/pieces/support-moteur-247.html">support moteur</a>, soutenez d'abord le moteur par-dessous, avec un cric et une cale de bois. Il ne doit pas pouvoir bouger. Sans ce matériel, arrêtez-vous là et confiez la suite à un garage.</li>
<li>Retirez la <a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a>. Pour desserrer sa vis, retenez-la avec l'outil de blocage prévu, jamais avec les outils de calage : ils peuvent casser.</li>
<li>Retirez les carters de distribution. Cherchez une fuite d'huile ou de liquide de refroidissement.</li>
<li>Tournez le moteur lentement, à la main, par le vilebrequin et dans son sens normal, jusqu'aux repères de calage. Posez les outils de calage du constructeur.</li>
<li>Photographiez le trajet de la courroie autour de chaque poulie.</li>
<li>Desserrez le galet tendeur. S'il est à ressort, relâchez-le lentement avec l'outil prévu : il peut revenir d'un coup et blesser la main.</li>
<li>Retirez la courroie, puis le galet tendeur et le galet enrouleur. À partir de là, ne tournez plus ni le vilebrequin ni l'arbre à cames : les pistons peuvent heurter les soupapes.</li>
<li>Si la courroie entraîne la pompe à eau, changez-la aussi. Moteur froid, videz le liquide de refroidissement dans un bac propre, puis retirez la pompe. N'ouvrez jamais le circuit à chaud : le liquide peut jaillir et vous brûler. Il est toxique : gardez-le loin des enfants et des animaux.</li>
</ol>$pn_txt$),
    ('238', '306', 'S4_REPOSE', '210f5041e5d114970c954dc4cd074402', 'e938472b111e74a6f815189dbc1e3975',
     'Remontage de la courroie de distribution :',
     $pn_txt$<p>Le remontage se fait moteur froid, contact coupé et moteur placé sur ses repères, avec une courroie et des galets neufs. Si un repère n'est pas en face, on recommence : on ne démarre pas.</p>
<ol>
<li>Comparez la courroie neuve avec l'ancienne : nombre de dents, largeur et forme des dents doivent être les mêmes.</li>
<li>Faites réparer toute fuite d'huile ou de liquide. Essuyez les poulies et les surfaces d'appui des galets. Ne mettez ni huile, ni graisse, ni produit nettoyant sur la courroie. Si elle est faite pour tourner dans l'huile, suivez sa notice.</li>
<li>Si la courroie entraîne la pompe à eau, montez la pompe neuve avec un joint neuf. Tournez-la à la main : elle ne doit ni accrocher ni avoir de jeu.</li>
<li>Montez les galets neufs, avec des vis neuves si la notice le demande. Serrez le galet enrouleur au couple de la notice, avec une clé dynamométrique.</li>
<li>Vérifiez que les repères du vilebrequin et de l'arbre à cames sont en face et que les outils de calage sont en place.</li>
<li>Posez la courroie sur les poulies dans l'ordre de la notice, flèche dans le sens de rotation du moteur. Ne la pliez pas, ne la retournez pas, ne la tordez pas et ne la forcez pas avec un tournevis.</li>
<li>Réglez la tension comme l'indique la notice, puis serrez le galet tendeur au couple qu'elle donne. Un tendeur automatique et un galet réglé à la main ne se règlent pas de la même façon.</li>
<li>Retirez tous les outils de calage. Faites faire deux tours complets au vilebrequin, lentement, à la main et dans son sens normal. Si vous sentez une résistance, arrêtez : ne forcez pas.</li>
<li>Contrôlez de nouveau les repères et la tension. S'ils ne sont pas bons, retirez la courroie et reprenez le calage.</li>
<li>Remontez les carters, le support moteur et la poulie de vilebrequin. Retenez la poulie avec son outil de blocage, jamais avec les outils de calage, et serrez au couple de la notice.</li>
<li>Remontez la courroie d'accessoire, les protections et la roue. Remettez la voiture au sol, puis serrez les vis de roue au couple de la notice.</li>
<li>Remplissez et purgez le circuit de refroidissement s'il a été ouvert.</li>
<li>Rebranchez la batterie, en commençant par la borne positive.</li>
</ol>
<p>Passez ensuite aux vérifications avant de démarrer.</p>$pn_txt$),
    ('conseil-306-S5-1771439208648', '306', 'S5', 'a2e940bbb8cccfbd2817843ca1451c23', '829dcac0e91a521c7e178a021c1015ee',
     'Erreurs à éviter avec la courroie de distribution :',
     $pn_txt$<p>Une erreur sur la distribution peut casser le moteur dès le premier démarrage. Voici celles à éviter :</p>
<ul>
<li><b>Changer la courroie sans les galets</b> : un galet usé peut faire casser une courroie neuve. Changez aussi la pompe à eau si la courroie l'entraîne.</li>
<li><b>Remonter une courroie qui a déjà servi</b>, même pour un essai : montez toujours une courroie neuve.</li>
<li><b>Tourner le moteur sans courroie</b> : les pistons peuvent heurter les soupapes. Ne tournez ni le vilebrequin ni l'arbre à cames, sauf si la notice le demande.</li>
<li><b>Se servir des outils de calage pour bloquer le moteur</b> : ils gardent une position, ils ne servent pas à desserrer ou à serrer une vis.</li>
<li><b>Plier, retourner ou forcer la courroie</b> : ses fils intérieurs peuvent casser, et elle peut céder plus tard, en roulant.</li>
<li><b>Huiler ou graisser une courroie sèche</b> : l'huile et la graisse l'abîment.</li>
<li><b>Régler la tension au jugé</b> : trop tendue, la courroie use les galets et la pompe à eau. Trop lâche, elle peut sauter des dents.</li>
<li><b>Oublier les deux tours à la main</b> : ils montrent une erreur de calage avant que le démarreur casse le moteur.</li>
<li><b>Démarrer sans les carters</b> : une courroie ou une poulie en mouvement peut attraper les doigts, les cheveux ou un vêtement.</li>
<li><b>Redémarrer après une rupture</b> : chaque essai peut aggraver les dégâts.</li>
</ul>$pn_txt$),
    ('conseil-306-S6-20260301', '306', 'S6', '3840f0202f948108847f601f076a5c67', 'e92a8c09f9c1a9167395b316039d7336',
     'Vérifications après le changement de la courroie de distribution',
     $pn_txt$<p>Contrôlez le calage, les niveaux et les bruits avant de reprendre la route, dans cet ordre :</p>
<ul>
<li><b>Avant de démarrer</b> : les outils de calage sont retirés, le moteur a fait deux tours à la main et tous les repères sont en face.</li>
<li><b>Galets</b> : leurs vis sont serrées au couple de la notice et le tendeur est à la position qu'elle indique.</li>
<li><b>Protections</b> : tous les carters sont remontés. Ne démarrez jamais le moteur sans eux.</li>
<li><b>Niveaux</b> : contrôlez l'huile à la jauge, entre MIN et MAX, et le liquide de refroidissement, moteur froid.</li>
<li><b>Démarrage</b> : dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin des courroies, des poulies et du ventilateur.</li>
<li><b>Bruit</b> : si le moteur claque, siffle ou tourne mal, coupez-le aussitôt et ne le redémarrez pas. Faites contrôler le calage.</li>
<li><b>Fuites</b> : après quelques minutes, coupez le moteur et cherchez du liquide sous la pompe à eau, sans rien ouvrir. Si elle fuit, ne roulez pas.</li>
<li><b>Voyant moteur</b> : s'il s'allume, faites lire les codes de défaut avant de rouler.</li>
<li><b>Premier trajet</b> : roulez doucement et restez près de chez vous. Arrêtez-vous si un bruit apparaît. Si la notice prévoit un nouveau contrôle de la tension, faites-le.</li>
<li><b>Carnet</b> : notez la date et le kilométrage du changement, et gardez la facture. Ils servent à calculer la prochaine échéance.</li>
</ul>$pn_txt$),
    ('conseil-306-S_GARAGE-1775149366260', '306', 'S_GARAGE', 'dbf76089db4f813609ab66f6dfeed21c', '89cbd2d6279c9a5950f587d7ab9890ae',
     'Quand confier la courroie de distribution à un garage :',
     $pn_txt$<p>Dans la plupart des cas, confiez le changement de la courroie de distribution à un garage : il faut des outils de calage propres au moteur, et une erreur peut le casser. Faites-le toujours si :</p>
<ul>
<li>vous n'avez pas la notice, les outils de calage ou la clé dynamométrique ;</li>
<li>il faut retirer un support du moteur et vous ne pouvez pas soutenir le moteur ;</li>
<li>la courroie tourne dans l'huile ou entraîne la pompe à injection ;</li>
<li>la courroie a cassé ou a sauté des dents : le garage doit chercher les dégâts avant de remonter une courroie ;</li>
<li>les repères ne sont toujours pas en face après un nouveau calage.</li>
</ul>
<p>Demandez un devis qui détaille la courroie, les galets, la pompe à eau et la main-d'œuvre.</p>$pn_txt$),
    ('conseil-306-S7-1771439208715', '306', 'S7', '4bde21ddf3c0e35ec50307f2ce6f307c', '53942ec47cf95b01e58328a323a5ae19',
     'Pièces à contrôler et à remplacer avec la courroie de distribution',
     $pn_txt$<p>Atteindre la courroie de distribution demande beaucoup de démontage. Ces pièces se changent ou se contrôlent en même temps :</p>
<ul>
<li><a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">Galet tendeur de distribution</a> : il se change avec la courroie. S'il se bloque ou perd sa tension, la courroie neuve peut casser ou sauter des dents.</li>
<li><a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">Galet enrouleur de distribution</a> : il se change aussi, car son roulement s'use en même temps que la courroie.</li>
<li><a href="/pieces/kit-de-distribution-307.html">Kit de distribution</a> : il réunit la courroie et les galets prévus pour aller ensemble.</li>
<li><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a> : si la courroie l'entraîne, changez-la en même temps. Une pompe qui fuit ou se bloque abîme la courroie, et il faudrait tout démonter de nouveau.</li>
<li><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a> : elle est retirée pour atteindre la distribution. Changez-la si elle est craquelée ou effilochée.</li>
<li><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur</a> et <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur de courroie d'accessoire</a> : ils sont accessibles une fois leur courroie retirée. Changez-les s'ils ont du jeu ou un point dur.</li>
<li><a href="/pieces/poulie-d-arbre-a-came-1067.html">Poulie d'arbre à cames</a> : regardez ses dents. Des dents usées abîment la courroie neuve.</li>
<li><a href="/pieces/poulie-vilebrequin-3213.html">Poulie de vilebrequin</a> : elle est démontée. Contrôlez sa partie en caoutchouc, qui peut se fendre ou se décoller.</li>
<li><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bagues d'étanchéité du moteur</a> : changez celle qui fuit, car l'huile abîme une courroie sèche.</li>
</ul>$pn_txt$),
    ('conseil-306-S8-1771439208766', '306', 'S8', 'd88606fe3603728b27fd61acac43dc87', '824757587913931974a05dd37f7f32c4',
     'Questions fréquentes sur la courroie de distribution :',
     $pn_txt$<p><b>Faut-il changer les galets et la pompe à eau en même temps que la courroie de distribution ?</b> Oui pour les galets : ils s'usent avec la courroie et peuvent la faire casser. Changez aussi la pompe à eau si la courroie l'entraîne, car il faut le même démontage pour l'atteindre.</p>
<p><b>Peut-on changer soi-même une courroie de distribution ?</b> Ce n'est pas conseillé sans expérience ni outils de calage. Une seule dent de décalage peut casser le moteur : dans le doute, confiez le travail à un garage.</p>
<p><b>Courroie de distribution cassée : que faire ?</b> Garez-vous à l'abri, puis coupez le contact une fois la voiture arrêtée. Ne redémarrez pas et faites remorquer la voiture. Un garage doit contrôler les soupapes et les pistons avant de monter une courroie neuve.</p>
<p><b>Peut-on remonter une courroie de distribution déjà utilisée ?</b> Non, même si elle semble intacte. Le tendeur se règle pour une courroie neuve.</p>
<p><b>En quoi consiste l'entretien de la courroie de distribution ?</b> Il consiste à la changer à l'échéance du carnet d'entretien et à faire réparer les fuites qui peuvent l'atteindre. Une courroie sèche ne se graisse jamais.</p>
<p><b>Quel est le couple de serrage des galets de distribution ?</b> Il est donné par la notice de votre moteur et change d'un moteur à l'autre. Ne reprenez pas la valeur d'une autre voiture.</p>
<p><b>Courroie crantée et courroie de distribution : est-ce la même chose ?</b> Oui, sur une voiture, on appelle souvent ainsi la courroie de distribution, à cause de ses dents. La courroie d'accessoire a des rainures dans le sens de la longueur.</p>$pn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_courroie_distribution_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_courroie_distribution_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PN courroie_distribution_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_distribution_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_courroie_distribution_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_courroie_distribution_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_distribution_r3)) THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3 : une autre colonne a changé';
  END IF;
END
$oo_courroie_distribution_r3$;
