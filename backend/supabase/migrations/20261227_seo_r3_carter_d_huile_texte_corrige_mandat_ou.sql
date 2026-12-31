-- =============================================================================
-- Migration : carter d'huile (gamme 592), texte servi de la page conseils R3 corrigé (mandat OU)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 592, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, contenances, filetages, durées et prix sans deux sources, réponses coupées,
--    liens internes affichés en clair, renvoi à une section absente, S7 sans raisons,
--    fautes d'accord, moteur mis en marche sans consigne de sécurité.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_carter_d_huile_texte_corrige_mandat_ou.down.sql, à la main.

DO $oo_carter_huile_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_carter_huile_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_carter_huile_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('416', '592', 'S1', '314e4f00c6b6b8019652756218d33ae5', '33b9751133afd0676849ccfc95bda4f0',
     'Rôle et emplacement du carter d''huile :',
     $ou_txt$<p>Le <b>carter d'huile</b> est la cuve fixée sous le moteur : il garde en réserve l'huile qui lubrifie les pièces en mouvement. La <a href="/pieces/pompe-a-huile-596.html">pompe à huile</a> y puise l'huile et l'envoie dans le moteur, à travers le <a href="/blog-pieces-auto/conseils/filtre-a-huile">filtre à huile</a>. L'huile redescend ensuite dans le carter par gravité.</p>
<p><b>Où se trouve le carter d'huile ?</b> Il se trouve tout en bas du moteur, vissé sous le bloc. Une protection placée sous la voiture peut le cacher. Il porte le bouchon de vidange, qui sert à vider l'huile, et parfois le capteur de niveau d'huile.</p>
<p><b>Un carter, qu'est-ce que c'est ?</b> En mécanique, un carter est une enveloppe qui protège des pièces et retient souvent leur huile. Une voiture en a plusieurs : le carter du moteur, celui de la boîte de vitesses et le carter d'huile. Cette page parle du carter d'huile moteur.</p>
<p>Le filtre à huile a son propre support, aussi appelé carter de filtre à huile : c'est une autre pièce, qui peut fuir elle aussi.</p>
<p>Le carter d'huile est le plus souvent en acier ou en aluminium, parfois en plastique. Un joint ou un cordon de pâte à joint le rend étanche contre le bloc moteur. Pour en savoir plus, lisez la <a href="/reference-auto/carter-d-huile">définition du carter d'huile</a>.</p>$ou_txt$),
    ('418', '592', 'S2', '9866d2bb738515bf489ac27658db9442', '5b271b527c577a19ad2b1c709e3665c5',
     'Quand changer le carter d''huile :',
     $ou_txt$<p>Changez le carter d'huile s'il est percé, fissuré ou trop déformé pour rester étanche, ou si le filetage du bouchon de vidange est abîmé et ne peut pas être réparé. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Tache d'huile sous la voiture</b> : posez un carton clair sous le moteur, voiture à l'arrêt, pour repérer d'où tombent les gouttes.</li>
<li><b>Niveau d'huile qui baisse</b> : contrôlez-le à la jauge, moteur arrêté et voiture à plat.</li>
<li><b>Témoin de niveau d'huile allumé</b> : l'huile manque peut-être à cause d'une fuite. Contrôlez le niveau avant de rouler.</li>
<li><b>Odeur de brûlé ou fumée</b> : de l'huile peut couler sur l'échappement chaud et prendre feu. Arrêtez-vous et coupez le moteur.</li>
<li><b>Bosse, fissure ou trace de choc</b> : faites contrôler le carter après tout choc sous la voiture. Une bosse profonde peut gêner l'arrivée de l'huile à la pompe.</li>
<li><b>Huile autour du bouchon de vidange</b> : le joint du bouchon ou le filetage peut être en cause.</li>
</ul>
<p>Une fuite ne vient pas toujours du carter lui-même. Le joint de carter, le joint du bouchon ou le support du filtre à huile peuvent donner la même tache. Nettoyez la zone, moteur froid, puis cherchez d'où l'huile revient.</p>
<p><b>Voyant rouge de pression d'huile allumé : que faire ?</b> Arrêtez-vous dès que vous pouvez le faire en sécurité et coupez aussitôt le moteur. Contrôlez ensuite le niveau d'huile. Ne repartez pas avec ce voyant allumé : faites remorquer la voiture.</p>
<p><b>Peut-on rouler avec un carter d'huile fendu ou qui fuit ?</b> Non, faites remorquer la voiture si le carter est fendu, percé ou s'il coule. L'huile peut se vider rapidement et le moteur casser. Pour un simple suintement, contrôlez le niveau et faites l'appoint avant tout déplacement, même court, puis faites réparer sans délai.</p>
<p><b>Que risque-t-on si on attend ?</b> On risque la casse du moteur : quand l'huile manque, les pièces ne sont plus lubrifiées. L'huile qui tombe sur l'échappement chaud peut aussi prendre feu.</p>
<p><b>Combien de temps dure un carter d'huile ?</b> Il n'a pas de durée fixée : il est prévu pour durer aussi longtemps que le moteur. Un choc ou la rouille peuvent obliger à le changer plus tôt.</p>$ou_txt$),
    ('conseil-592-S3-1771439202756', '592', 'S3', '05805b38f6d75c7fa3ca28a9b008ae84', '93e0b0ebe18cf7f511f2229d2b78df16',
     'Comment choisir votre carter d''huile :',
     $ou_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Un même modèle peut avoir un carter différent selon le moteur. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Forme et contenance</b> : la profondeur, le contour et les trous de fixation doivent être les mêmes que sur l'ancien carter.</li>
<li><b>Matière</b> : reprenez celle d'origine. Ne passez pas de l'aluminium à l'acier sans vérifier que le carter et son joint sont prévus pour votre moteur.</li>
<li><b>Joint</b> : selon le moteur, c'est un joint séparé ou de la pâte à joint. Prenez celui que demande la notice.</li>
<li><b>Bouchon de vidange</b> : comparez sa place, son diamètre et son pas de vis. Regardez s'il est fourni.</li>
<li><b>Capteur de niveau d'huile</b> : si votre carter en porte un, le nouveau doit avoir le même logement. Sinon, le capteur ne peut pas être remonté.</li>
<li><b>Protection sous le moteur</b> : si elle se fixe sur le carter, vérifiez que les points de fixation sont au même endroit.</li>
</ul>
<p>Comparez l'ancien et le nouveau carter avant le montage. Vous pouvez aussi voir les <a href="/pieces/carter-d-huile-592.html">carters d'huile prévus pour votre véhicule</a>.</p>$ou_txt$),
    ('419', '592', 'S4_DEPOSE', '00490fbb588cd01cc1316a3e44e586a2', '2fd13ee55c4f40ff558cfb4eddb66faf',
     'Démontage du carter d''huile :',
     $ou_txt$<p>Pour changer un carter d'huile, on vide l'huile, on démonte l'ancien carter, on nettoie les surfaces, puis on remonte le nouveau avec un joint neuf. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<p>L'accès change beaucoup d'une voiture à l'autre. S'il faut démonter une partie de l'échappement ou un arbre de transmission, ou soutenir le moteur, confiez le travail à un professionnel.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et calez les roues.</li>
<li>Laissez refroidir le moteur et l'échappement. L'huile coule mieux tiède, mais chaude, elle brûle la peau.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Levez la voiture aux points prévus par la notice et posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la protection sous le moteur, si la voiture en a une.</li>
<li>Placez un bac assez grand sous le bouchon de vidange. Dévissez le bouchon, laissez couler toute l'huile, puis revissez-le.</li>
<li>Débranchez le connecteur du <a href="/pieces/capteur-niveau-d-huile-moteur-1289.html">capteur de niveau d'huile</a>, s'il est monté sur le carter.</li>
<li>Desserrez les vis du carter peu à peu, en croix. Notez la place de chaque vis : leur longueur peut changer.</li>
<li>Soutenez le carter avant de retirer les dernières vis. Gardez le bac dessous : il reste de l'huile au fond.</li>
<li>Décollez le carter sans rayer ni tordre les surfaces de joint, puis retirez l'ancien joint.</li>
<li>Regardez la crépine, le petit filtre placé à l'entrée de la pompe à huile. Bouchée ou tordue, elle prive le moteur d'huile : faites-la nettoyer ou changer.</li>
</ol>
<p>Versez l'huile usagée dans un bidon fermé, sans la mélanger à un autre produit. Gardez-la loin des enfants et des animaux, puis portez-la en déchetterie avec l'ancien filtre. Ne la jetez jamais dans la nature ni à l'égout. Si l'huile touche la peau, lavez-la à l'eau et au savon.</p>$ou_txt$),
    ('420', '592', 'S4_REPOSE', '3fbb5bb2ccf9387cf6713911b919787b', '7ca161e7e56985f8ccd4a128611722cc',
     'Remontage du carter d''huile :',
     $ou_txt$<p>Le remontage se fait contact coupé et batterie débranchée, avec la même protection : gants, lunettes, voiture sur chandelles.</p>
<ol>
<li>Comparez le nouveau carter avec l'ancien : forme, trous de fixation, bouchon de vidange et logement du capteur.</li>
<li>Nettoyez la surface du bloc et celle du carter avec un grattoir en plastique, puis dégraissez-les. Il ne doit rester ni ancien joint, ni huile. Un dégraissant en aérosol s'enflamme facilement : utilisez-le moteur froid, loin de toute flamme.</li>
<li>Posez un joint neuf, jamais l'ancien. Si le moteur demande de la pâte à joint, respectez l'épaisseur indiquée : le surplus peut boucher la crépine.</li>
<li>Présentez le carter et vissez toutes les vis à la main. Changez les vis de fixation que la notice demande de remplacer et celles qui sont abîmées.</li>
<li>Serrez peu à peu, dans l'ordre et au couple de la notice, avec une clé dynamométrique.</li>
<li>Contrôlez le filetage du bouchon de vidange, changez le bouchon s'il est abîmé, puis montez-le avec un joint neuf, au couple de la notice.</li>
<li>Rebranchez le capteur de niveau d'huile et montez un <a href="/pieces/filtre-a-huile-7.html">filtre à huile neuf</a>.</li>
<li>Avec de la pâte à joint, attendez le temps de prise indiqué par le fabricant avant de verser l'huile.</li>
<li>Reposez la voiture au sol, à plat. Versez l'huile demandée par la notice, dans la bonne quantité, puis contrôlez le niveau à la jauge.</li>
<li>Rebranchez la batterie, en commençant par la borne positive. Passez ensuite aux vérifications avant de remettre la protection sous le moteur.</li>
</ol>$ou_txt$),
    ('conseil-592-S5-1771439202803', '592', 'S5', '295d93addd8c88d744db398659e9069b', 'd7b0e5b5a9b08286165d88d624453c2c',
     'Erreurs à éviter avec le carter d''huile :',
     $ou_txt$<ol>
<li><strong>Laisser des restes de joint</strong> — le nouveau joint porte mal et l'huile fuit → nettoyez et dégraissez les deux surfaces, sans les rayer.</li>
<li><strong>Trop serrer les vis</strong> — le carter ou son joint se déforme et la fuite revient → serrez en croix, peu à peu, au couple de la notice.</li>
<li><strong>Serrer à la clé à choc</strong> — elle peut abîmer le filetage ou fendre le carter → finissez à la clé dynamométrique.</li>
<li><strong>Garder l'ancien joint du bouchon de vidange</strong> — écrasé, il peut laisser couler l'huile → mettez un joint neuf à chaque vidange.</li>
<li><strong>Mettre trop de pâte à joint</strong> — le surplus peut tomber dans l'huile et boucher la crépine → suivez l'épaisseur indiquée.</li>
<li><strong>Ne pas regarder le carter après un choc</strong> — une fissure ou une bosse peut fuir peu à peu → faites-le contrôler, et changez-le s'il n'est plus étanche.</li>
<li><strong>Rouler avec un niveau d'huile trop bas</strong> — le moteur peut casser → arrêtez-vous, faites l'appoint et faites réparer la fuite sans délai.</li>
<li><strong>Verser un produit anti-fuite dans un carter fissuré</strong> — il ne répare pas la fissure et peut boucher le circuit d'huile → faites réparer ou changer le carter.</li>
</ol>$ou_txt$),
    ('conseil-592-S6-20260301', '592', 'S6', 'e147152a779ecee21f6fa9082ba77b99', 'd9d3a4404a865f96b1300a41d4b0a2e1',
     'Vérifications après le changement du carter d''huile',
     $ou_txt$<p>Contrôlez l'étanchéité et le niveau d'huile avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Serrage</b> : avant de reposer la voiture au sol, vérifiez que toutes les vis du carter et le bouchon de vidange sont serrés au couple de la notice.</li>
<li><b>Démarrage</b> : voiture au sol, dans un endroit aéré, faites tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, coupez aussitôt le moteur.</li>
<li><b>Fuites</b> : coupez le moteur et regardez si des gouttes tombent. Aucune trace d'huile ne doit apparaître autour du carter ni du bouchon.</li>
<li><b>Niveau</b> : laissez l'huile redescendre, puis contrôlez la jauge. Le niveau doit être entre MIN et MAX.</li>
<li><b>Protection sous le moteur</b> : remettez-la moteur coupé et refroidi, voiture sur chandelles.</li>
<li><b>Premier trajet</b> : roulez un peu à basse vitesse, puis garez-vous sur un sol propre. Il ne doit pas y avoir de tache sous le moteur.</li>
</ol>
<p>Si de l'huile coule, coupez le moteur et faites reprendre le montage avant de rouler.</p>$ou_txt$),
    ('421', '592', 'S7', '042fe0787ba4b6e48445dc17d2a675b5', 'a0dd735d765f8c4e2518269bf7e0ca2f',
     'Pièces à contrôler et à remplacer avec le carter d''huile',
     $ou_txt$<p>Les accessoires du carter d'huile se changent ou se contrôlent en même temps, car le moteur est déjà vidangé :</p>
<ul>
<li><strong><a href="/pieces/joint-de-carter-d-huile-455.html">Joint de carter d'huile</a></strong> : il se change à chaque démontage. L'ancien ne garantit plus l'étanchéité.</li>
<li><strong><a href="/pieces/bouchon-de-vidange-593.html">Bouchon de vidange</a></strong> : son joint se change, et le bouchon aussi si son filetage est abîmé.</li>
<li><strong><a href="/pieces/filtre-a-huile-7.html">Filtre à huile</a></strong> : il se change avec l'huile, puisqu'il faut vider le moteur.</li>
<li><strong><a href="/pieces/capteur-niveau-d-huile-moteur-1289.html">Capteur de niveau d'huile</a></strong> : s'il est fixé sur le carter, contrôlez son connecteur et son joint.</li>
<li><strong><a href="/pieces/pompe-a-huile-596.html">Pompe à huile</a></strong> : le carter démonté laisse voir sa crépine. Contrôlez-la, surtout après un choc.</li>
</ul>$ou_txt$),
    ('conseil-592-S8-1771439202841', '592', 'S8', '358bb736b9d0ae345a337b0020550f4a', '3ab9befccd05bf52f048ea4df86b5bc8',
     'Questions fréquentes sur le carter d''huile :',
     $ou_txt$<details><summary><b>Peut-on changer un carter d'huile soi-même ?</b></summary><p>Oui, si l'accès est simple et si vous avez des chandelles, une clé dynamométrique et la notice de votre voiture. Le travail reste délicat : un joint mal posé peut vider le moteur de son huile. Au moindre doute, confiez-le à un professionnel.</p></details>
<details><summary><b>Faut-il changer le joint de carter d'huile en même temps ?</b></summary><p>Oui, un joint neuf est obligatoire à chaque démontage du carter. Selon le moteur, c'est un joint séparé ou de la pâte à joint. Si seul le joint fuit et que le carter est intact, le joint suffit.</p></details>
<details><summary><b>Peut-on réparer un carter d'huile fissuré ?</b></summary><p>Non, pas durablement avec une colle ou une pâte posée de l'extérieur : la fuite peut revenir. Montrez le carter à un professionnel avant de rouler. S'il est fendu, percé ou trop déformé, il faut en général le changer.</p></details>
<details><summary><b>Comment serrer les boulons du carter d'huile ?</b></summary><p>Vissez-les d'abord tous à la main, puis serrez-les peu à peu, dans l'ordre et au couple de la notice. Remettez chaque boulon à sa place, car leur longueur peut changer. Utilisez une clé dynamométrique, pas une clé à choc.</p></details>
<details><summary><b>Quel est le prix d'un carter d'huile ?</b></summary><p>Le prix dépend du véhicule, de la matière et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. Comptez aussi le joint, l'huile et le filtre et, en garage, la main-d'œuvre, qui varie selon l'accès.</p></details>$ou_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_carter_huile_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_carter_huile_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OU carter_huile_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_carter_huile_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_carter_huile_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_carter_huile_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_carter_huile_r3)) THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3 : une autre colonne a changé';
  END IF;
END
$oo_carter_huile_r3$;
