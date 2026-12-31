-- =============================================================================
-- Migration : arbre à cames (gamme 566), texte servi de la page conseils R3 corrigé (mandat PI)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 566, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, durées et réglages sans deux sources (« 10 à 20 Nm », « 80 à 120 Nm », « 40 tours »),
--    cause fausse, ralenti conseillé après un arbre neuf, démontage sans consigne de sécurité,
--    S7 sans raisons, questions creuses, fautes d'accord.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_arbre_a_came_texte_corrige_mandat_pi.down.sql, à la main.

DO $oo_arbre_a_came_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_arbre_a_came_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_arbre_a_came_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('405', '566', 'S1', '8843921027f3de9b52d1622762dc8c4e', 'd1e17e8485b0670ae1bd3b002bd75afd',
     'Rôle et emplacement de l''arbre à cames :',
     $pi_txt$<p>L'<b>arbre à cames</b> est un arbre qui tourne dans le moteur et dont les bosses, appelées cames, ouvrent les soupapes au bon moment. Les soupapes laissent entrer l'air dans les cylindres, puis sortir les gaz brûlés. Des ressorts les referment.</p>
<p>On écrit aussi « arbre à came » : c'est la même pièce. Vous pouvez également lire « arbre de distribution ».</p>
<p><b>Où se trouve l'arbre à cames ?</b> Il se trouve le plus souvent en haut du moteur, dans la culasse, sous le <a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">cache culbuteurs</a> : on parle alors d'arbre à cames en tête. Sur certains moteurs anciens, il est plus bas, dans le bloc, et pousse les soupapes par des tiges et des culbuteurs.</p>
<p><b>Un ou deux arbres à cames ?</b> Les deux existent, selon le moteur. Avec un simple arbre à cames, la même pièce ouvre les soupapes d'admission et d'échappement. Avec un double arbre à cames, l'un commande l'admission et l'autre l'échappement. Certains moteurs en ont même quatre.</p>
<p><b>Quel est le lien entre l'arbre à cames, le vilebrequin et la distribution ?</b> Le vilebrequin entraîne l'arbre à cames par une courroie ou une chaîne : c'est la distribution. Le mouvement arrive à l'arbre par la <a href="/blog-pieces-auto/conseils/poulie-d-arbre-a-came">poulie d'arbre à cames</a> ou par un pignon. L'arbre à cames tourne deux fois moins vite que le vilebrequin. Leur position l'un par rapport à l'autre, le calage, doit rester exacte. Sinon, sur beaucoup de moteurs, les pistons peuvent heurter les soupapes.</p>
<p>Sur certains moteurs, un déphaseur décale un peu l'arbre à cames pendant la marche : c'est le calage variable. Pour en savoir plus, lisez la <a href="/reference-auto/arbre-a-came">définition de l'arbre à cames</a>.</p>$pi_txt$),
    ('406', '566', 'S2', 'fa6d1f4af47c7b91d77a4beab3aaf02c', '51a448991a65bff5901d823cd8b35a38',
     'Quand changer l''arbre à cames :',
     $pi_txt$<p>Changez l'arbre à cames si un contrôle montre qu'une came est creusée, que l'arbre est rayé ou qu'il est cassé. Ces symptômes doivent vous alerter, mais aucun ne suffit seul, car une autre pièce peut donner le même signe :</p>
<ul>
<li><b>Claquement en haut du moteur</b> : le jeu entre une came et son poussoir a peut-être augmenté. Un poussoir abîmé ou un manque d'huile donne un bruit semblable.</li>
<li><b>Perte de puissance</b> : une came usée ouvre moins la soupape, et le cylindre se remplit mal.</li>
<li><b>Ralenti irrégulier ou ratés</b> : un ou plusieurs cylindres travaillent moins bien que les autres.</li>
<li><b>Voyant moteur allumé</b> : le calage est peut-être décalé, ou le <a href="/pieces/capteur-d-arbre-a-cames-3946.html">capteur d'arbre à cames</a> est en panne. Faites lire les codes de défaut : ce voyant seul ne prouve pas que l'arbre est usé.</li>
</ul>
<p><b>Comment savoir si l'arbre à cames est usé ?</b> Il faut retirer le cache culbuteurs et regarder les cames : une came creusée ou rayée est usée. Un professionnel mesure aussi leur hauteur et la compare à la valeur du constructeur. Avant tout démontage, contrôlez le niveau d'huile à la jauge, moteur arrêté et voiture à plat.</p>
<p><b>Pourquoi un arbre à cames s'use-t-il ?</b> Le plus souvent, il manque d'huile : niveau trop bas, huile trop vieille ou passage d'huile bouché. Les pièces frottent alors métal contre métal.</p>
<p><b>Peut-on rouler avec un arbre à cames usé ?</b> Non, faites contrôler le moteur avant de reprendre la route : l'usure peut abîmer d'autres pièces. Si le moteur claque fort ou perd sa puissance d'un coup, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez-le et faites remorquer la voiture. Faites de même si le voyant rouge de pression d'huile s'allume.</p>
<p><b>Que risque-t-on si on attend ?</b> On risque la casse du moteur : si l'arbre à cames casse, il peut endommager les soupapes, les pistons et la culasse. Même sans casse, une came usée abîme son poussoir.</p>
<p><b>Que se passe-t-il si la chaîne ou la courroie de distribution casse ?</b> L'arbre à cames s'arrête et les soupapes restent en place, certaines ouvertes. Sur beaucoup de moteurs, les pistons les heurtent et les tordent. Coupez le contact et faites remorquer la voiture.</p>
<p><b>Combien de temps dure un arbre à cames ?</b> Il est prévu pour durer aussi longtemps que le moteur, sans date de changement. Des vidanges faites à temps, avec l'huile demandée par la notice, le protègent.</p>$pi_txt$),
    ('407', '566', 'S3', '54b795b98d9b24b2706cdf9e2b37e3a3', '07f6c66a969c71cb48f84975825bba4c',
     'Comment choisir votre arbre à cames :',
     $pi_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Admission ou échappement</b> : si votre moteur a deux arbres à cames, vérifiez lequel vous changez. Ce sont en général deux références différentes.</li>
<li><b>Cames et paliers</b> : leur nombre, leur forme et leur place doivent être les mêmes que sur l'ancien arbre.</li>
<li><b>Entraînement</b> : le bout de l'arbre doit recevoir la même poulie ou le même pignon, pour courroie ou pour chaîne.</li>
<li><b>Repère du capteur</b> : certains arbres portent une cible lue par le capteur d'arbre à cames. Elle doit être identique.</li>
<li><b>Calage variable</b> : si votre moteur a un déphaseur, le nouvel arbre doit être prévu pour lui.</li>
<li><b>Poussoirs</b> : regardez s'ils sont fournis, car ils se changent avec l'arbre.</li>
</ul>
<p>Comparez l'ancien et le nouvel arbre avant le montage. Vous pouvez aussi voir les <a href="/pieces/arbre-a-came-566.html">arbres à cames prévus pour votre véhicule</a>.</p>$pi_txt$),
    ('408', '566', 'S4_DEPOSE', '97aceaa3635e3bfca9e5feab2c90d89a', 'aec262c19becf31dcf306a6cb20e0b06',
     'Démontage de l''arbre à cames :',
     $pi_txt$<p>Pour changer un arbre à cames, on bloque le moteur sur ses repères de calage, on retire la courroie ou la chaîne de distribution, puis on démonte les paliers qui tiennent l'arbre. C'est un travail de professionnel : une erreur de calage peut casser le moteur.</p>
<p>Il faut les outils de calage prévus pour votre moteur, une clé dynamométrique et la notice de la voiture, qui passe avant les étapes ci-dessous. S'il faut soutenir le moteur ou ouvrir le circuit de carburant, ne le faites pas vous-même. Le carburant est sous pression : il peut vous blesser et prendre feu.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et calez les roues.</li>
<li>Laissez refroidir complètement le moteur et l'échappement : chauds, ils brûlent la peau.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>S'il faut lever la voiture, faites-le aux points prévus par la notice et posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez le cache moteur. Notez le passage de la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoires</a>, puis retirez-la.</li>
<li>Si la notice demande de vider le liquide de refroidissement, faites-le moteur froid, dans un bac propre. N'ouvrez jamais le circuit à chaud : le liquide peut jaillir et vous brûler. Il est toxique : gardez-le loin des enfants et des animaux.</li>
<li>Repérez, puis débranchez les connecteurs et les tuyaux d'air ou d'eau qui gênent. Tirez sur la prise, jamais sur les fils. Selon le moteur, il faut aussi retirer le capteur d'arbre à cames, la <a href="/pieces/pompe-a-vide-de-freinage-387.html">pompe à vide</a> ou la <a href="/pieces/vanne-egr-1145.html">vanne EGR</a>.</li>
<li>Nettoyez le tour du cache culbuteurs, desserrez ses vis peu à peu, puis soulevez-le. Rien ne doit tomber dans le moteur ouvert.</li>
<li>Tournez le moteur lentement, à la main et dans son sens normal, jusqu'aux repères de calage. Bloquez-le avec les outils prévus.</li>
<li>Détendez et retirez la courroie ou la chaîne de distribution, puis démontez la <a href="/pieces/poulie-d-arbre-a-came-1067.html">poulie d'arbre à cames</a> en la retenant avec l'outil adapté. Ensuite, ne tournez plus ni le vilebrequin ni l'arbre à cames, sauf si la notice le demande : les pistons peuvent heurter les soupapes.</li>
<li>Repérez la place et le sens de chaque chapeau de palier, la pièce vissée sur l'arbre. Desserrez leurs vis peu à peu, dans l'ordre de la notice : l'arbre doit rester bien à plat, sinon il peut se tordre ou casser.</li>
<li>Soulevez l'arbre à cames sans le cogner, puis retirez les poussoirs et les linguets. Rangez les pièces dans l'ordre.</li>
<li>Regardez les paliers et les logements des poussoirs. S'ils sont rayés ou creusés, faites contrôler la culasse avant de monter l'arbre neuf.</li>
</ol>
<p>Cherchez aussi pourquoi l'ancien arbre s'est abîmé. Si un passage d'huile est bouché, l'arbre neuf s'usera à son tour.</p>
<p>Versez l'huile récupérée dans un bidon fermé, loin des enfants et des animaux, puis portez-la en déchetterie. Ne la jetez jamais dans la nature ni à l'égout. Si l'huile touche la peau, lavez-la à l'eau et au savon.</p>$pi_txt$),
    ('409', '566', 'S4_REPOSE', '9efdcbd293b9f449403e51de0a781972', '40291c48416da9624b43e28dc97db8cc',
     'Remontage de l''arbre à cames :',
     $pi_txt$<p>Le remontage se fait moteur froid, contact coupé et batterie débranchée, avec des gants et des lunettes. L'arbre neuf se pose huilé, avec des poussoirs neufs, et le calage se contrôle avant tout démarrage.</p>
<ol>
<li>Comparez l'arbre neuf avec l'ancien : longueur, nombre et forme des cames, paliers, bout qui reçoit la poulie et repère du capteur.</li>
<li>Nettoyez les paliers et les passages d'huile. Aucune saleté ne doit rester dans la culasse.</li>
<li>Montez des <a href="/pieces/poussoir-de-soupape-1216.html">poussoirs neufs</a> avec l'arbre neuf. Une pièce usée abîme vite la pièce neuve qu'elle touche.</li>
<li>Huilez les paliers, les cames et les poussoirs avec de l'huile moteur propre ou avec le lubrifiant demandé par le fabricant. Un arbre monté à sec peut s'abîmer dès les premiers tours.</li>
<li>Vérifiez que le moteur est dans la position demandée par la notice, puis posez l'arbre à cames, repères bien placés.</li>
<li>Remettez chaque chapeau de palier à sa place et dans son sens. Serrez leurs vis peu à peu, dans l'ordre et au couple de la notice, avec une clé dynamométrique.</li>
<li>Posez une <a href="/pieces/bagues-d-etancheite-moteur-3874.html">bague d'étanchéité</a> neuve, bien droite, avec un outil à son diamètre. Ne tapez jamais directement dessus. Huilez sa lèvre, sauf si le fabricant demande de la monter à sec.</li>
<li>Remontez la poulie, puis la courroie ou la chaîne et son tendeur, repères de calage alignés. Réglez la tension et serrez la vis de la poulie comme l'indique la notice.</li>
<li>Avec des poussoirs hydrauliques, attendez le temps indiqué par la notice avant de tourner le moteur. Ils doivent se tasser, sinon les soupapes peuvent heurter les pistons.</li>
<li>Retirez tous les outils de calage. Faites faire deux tours complets au vilebrequin, lentement et à la main, puis contrôlez de nouveau les repères. S'ils ne sont plus en face, reprenez le calage.</li>
<li>Contrôlez le jeu aux soupapes, si votre moteur se règle.</li>
<li>Remontez le cache culbuteurs avec un <a href="/pieces/joint-de-cache-culbuteurs-321.html">joint neuf</a>. Ne mettez de la pâte à joint qu'aux endroits indiqués, puis laissez-la prendre le temps prévu.</li>
<li>Remontez le capteur d'arbre à cames, la courroie d'accessoires et les autres pièces retirées, dans l'ordre inverse du démontage.</li>
<li>Changez l'huile moteur et le <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a>. Refaites le niveau du liquide de refroidissement, moteur froid.</li>
<li>Rebranchez la batterie, en commençant par la borne positive.</li>
</ol>$pi_txt$),
    ('796', '566', 'S5', 'ad9f309409d7f476fef563ec2eb951b1', '5e6d0db3173fae73cfdf43379adb69fd',
     'Erreurs à éviter avec l''arbre à cames :',
     $pi_txt$<ol>
<li><strong>Décaler la distribution</strong> — le moteur perd de la puissance ou les soupapes heurtent les pistons → utilisez les outils de calage, puis contrôlez les repères après deux tours à la main.</li>
<li><strong>Tourner le vilebrequin quand la courroie ou la chaîne est retirée</strong> — un piston peut tordre une soupape → laissez le moteur bloqué, sauf consigne de la notice.</li>
<li><strong>Serrer ou desserrer les paliers d'un seul coup</strong> — l'arbre peut se tordre ou casser → avancez peu à peu, dans l'ordre de la notice.</li>
<li><strong>Garder les anciens poussoirs</strong> — usés, ils abîment vite l'arbre neuf → changez-les en même temps.</li>
<li><strong>Monter l'arbre à sec</strong> — les cames et les paliers se rayent dès le démarrage → huilez toutes les surfaces qui frottent.</li>
<li><strong>Démarrer trop tôt avec des poussoirs hydrauliques</strong> — les soupapes peuvent heurter les pistons → respectez l'attente indiquée par la notice.</li>
<li><strong>Remettre l'ancien joint de cache culbuteurs</strong> — l'huile risque de fuir → posez un joint neuf.</li>
<li><strong>Oublier le jeu aux soupapes</strong> — un arbre neuf peut le modifier → contrôlez-le sur les moteurs qui se règlent.</li>
<li><strong>Changer l'arbre sans chercher la cause</strong> — un manque d'huile usera aussi l'arbre neuf → contrôlez le circuit d'huile avant le montage.</li>
</ol>$pi_txt$),
    ('797', '566', 'S6', '758f2451b714650f593df4ed04d5f537', '20fd2cfa44252c5f877e5363109c3da0',
     'Vérifications après le changement de l''arbre à cames',
     $pi_txt$<p>Contrôlez le calage, l'huile et les fuites avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Avant de démarrer</b> : les outils de calage sont retirés, le moteur a fait deux tours à la main et les repères sont alignés.</li>
<li><b>Niveaux</b> : contrôlez l'huile à la jauge, entre MIN et MAX, et le liquide de refroidissement, moteur froid.</li>
<li><b>Démarrage</b> : dans un endroit aéré, gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur. Suivez la mise en route indiquée par le fabricant de l'arbre : pour certains arbres neufs, il ne faut pas laisser le moteur longtemps au ralenti.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, coupez aussitôt le moteur.</li>
<li><b>Bruit</b> : des poussoirs hydrauliques neufs peuvent claquer un court moment. Si le bruit continue ou devient fort, coupez le moteur.</li>
<li><b>Fuites</b> : coupez le moteur, puis regardez autour du cache culbuteurs et de la poulie. Aucune trace d'huile ne doit apparaître.</li>
<li><b>Voyant moteur</b> : s'il s'allume, faites lire les codes de défaut avant de rouler.</li>
<li><b>Premier trajet</b> : roulez un peu à basse vitesse, puis contrôlez de nouveau le niveau d'huile et les fuites.</li>
</ol>
<p>Si le moteur claque, a des ratés ou perd de l'huile, coupez-le et faites reprendre le montage avant de rouler.</p>$pi_txt$),
    ('798', '566', 'S7', 'e4aeff29c86bf4707f2fb1983e4d4294', '2d75e35123e9575bfe0a2b6fa2b8fa09',
     'Pièces à contrôler et à remplacer avec l''arbre à cames',
     $pi_txt$<p>Changer un arbre à cames oblige à ouvrir la distribution et le haut du moteur. Ces pièces se changent ou se contrôlent en même temps :</p>
<ul>
<li><strong><a href="/pieces/poussoir-de-soupape-1216.html">Poussoirs de soupape</a></strong> : ils se changent avec l'arbre, car ils frottent contre les cames. Usés, ils abîment vite un arbre neuf.</li>
<li><strong><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache culbuteurs</a></strong> : il se change, puisqu'il faut retirer le cache pour voir l'arbre.</li>
<li><strong><a href="/pieces/courroie-de-distribution-306.html">Courroie de distribution</a></strong> : elle est démontée. Changez-la si son échéance approche ou si elle a reçu de l'huile. Si votre moteur a une chaîne, contrôlez-la avec son tendeur.</li>
<li><strong><a href="/pieces/poulie-d-arbre-a-came-1067.html">Poulie d'arbre à cames</a></strong> : elle est retirée elle aussi. Regardez ses dents avant de la remonter.</li>
<li><strong><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bague d'étanchéité d'arbre à cames</a></strong> : elle se change, car une fuite d'huile à cet endroit peut atteindre la courroie.</li>
<li><strong><a href="/pieces/filtre-a-huile-7.html">Filtre à huile</a></strong> : il se change avec l'huile. Les particules laissées par l'ancien arbre abîmeraient les pièces neuves.</li>
<li><strong>Soupapes</strong> : après une casse de l'arbre ou de la distribution, faites vérifier qu'aucune n'est tordue.</li>
</ul>$pi_txt$),
    ('799', '566', 'S8', '63c39ea8c094bab3364c6596cb9a7a9d', 'ab1f780370ee59b5a1e015e1f4f56d2f',
     'Questions fréquentes sur l''arbre à cames :',
     $pi_txt$<details><summary><b>Peut-on changer un arbre à cames soi-même ?</b></summary><p>Non, sauf si vous avez déjà ouvert une distribution et si vous avez la notice et les outils de calage du moteur. Un mauvais calage peut casser le moteur au premier démarrage. Confiez ce travail à un professionnel.</p></details>
<details><summary><b>Faut-il changer les poussoirs avec l'arbre à cames ?</b></summary><p>Oui, un arbre neuf se monte avec des poussoirs neufs. Les anciens, déjà usés, abîmeraient vite les cames neuves.</p></details>
<details><summary><b>Peut-on régler un arbre à cames ?</b></summary><p>Oui, on règle son calage, c'est-à-dire sa position par rapport au vilebrequin. Il faut les outils prévus pour le moteur. Le jeu aux soupapes est un autre réglage, qui n'existe que sur certains moteurs.</p></details>
<details><summary><b>Arbre à cames ou capteur : lequel est en panne ?</b></summary><p>Les signes se ressemblent, il faut donc commencer par lire les codes de défaut. Faites contrôler le capteur et son connecteur avant de démonter le moteur.</p></details>
<details><summary><b>Quel est le prix d'un changement d'arbre à cames ?</b></summary><p>Le prix dépend du moteur, du nombre d'arbres à changer et de la marque. La main-d'œuvre compte beaucoup, car il faut ouvrir la distribution. Demandez un devis qui sépare l'arbre, les poussoirs, les joints, l'huile et la main-d'œuvre.</p></details>$pi_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_arbre_a_came_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_arbre_a_came_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PI arbre_a_came_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_arbre_a_came_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_arbre_a_came_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_arbre_a_came_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_arbre_a_came_r3)) THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3 : une autre colonne a changé';
  END IF;
END
$oo_arbre_a_came_r3$;
