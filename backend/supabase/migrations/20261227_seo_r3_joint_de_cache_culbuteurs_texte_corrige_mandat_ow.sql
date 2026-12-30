-- =============================================================================
-- Migration : joint de cache culbuteurs (gamme 321), texte servi de la page conseils R3 corrigé (mandat OW)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 321, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne vide S2_DIAG et la ligne META ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, températures, durées et kilométrages sans deux sources, renvoi à un diagnostic vidé,
--    phrases internes, tableaux de symptômes sans cause réelle, pièces sans rapport en S7, réponses creuses
--    ou coupées, joint retiré au tournevis, fautes d'accord.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_joint_de_cache_culbuteurs_texte_corrige_mandat_ow.down.sql, à la main.

DO $oo_joint_cache_culbuteurs_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_joint_cache_culbuteurs_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_joint_cache_culbuteurs_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('274', '321', 'S1', '17cc32773f752f773ef38daf4346f30a', '3c4eb6d4dcff52e756e1802df001d3f0',
     'Rôle et emplacement du joint de cache culbuteurs :',
     $ow_txt$<p>Le <b>joint de cache culbuteurs</b> rend étanche le couvercle posé en haut du moteur : il empêche l'huile de couler dehors. Ce couvercle, le cache culbuteurs, ferme le dessus de la culasse. Il protège les pièces qui ouvrent les soupapes, comme l'<a href="/blog-pieces-auto/conseils/arbre-a-came">arbre à cames</a> et les <a href="/pieces/culbuteur-432.html">culbuteurs</a>.</p>
<p><b>Où se trouve le joint de cache culbuteurs ?</b> Il se trouve en haut du moteur, entre la culasse et son couvercle. Un cache moteur en plastique peut le masquer. Un moteur en V a en général deux caches culbuteurs, donc deux joints.</p>
<p><b>Joint culbuteur ou joint de couvre-culasse : est-ce la même pièce ?</b> Oui, c'est la même pièce. On dit aussi joint de cache culbuteur, joint couvre-culasse ou joint de cache soupapes. Cache culbuteurs, couvre-culbuteurs et couvre-culasse sont trois noms du même couvercle.</p>
<p><b>Quelle différence avec le joint de culasse ?</b> Le <a href="/blog-pieces-auto/conseils/joint-de-culasse">joint de culasse</a> est placé plus bas, entre la culasse et le bloc moteur. Il retient aussi les gaz de combustion et le liquide de refroidissement. Pour le changer, il faut démonter la culasse, pas seulement son couvercle.</p>
<p>Selon le moteur, le joint de cache culbuteurs est en caoutchouc, en silicone ou en liège. Certains moteurs n'ont pas de joint séparé : de la pâte à joint le remplace. Pour en savoir plus, lisez la <a href="/reference-auto/joint-de-cache-culbuteurs">définition du joint de cache culbuteurs</a>.</p>$ow_txt$),
    ('275', '321', 'S2', 'ee575cea2046c03531de9d46b60a733f', '244f5cd246bf6afaa3160e588eaf3fed',
     'Quand changer le joint de cache culbuteurs : les symptômes',
     $ow_txt$<p>Changez le joint de cache culbuteurs dès qu'il laisse passer de l'huile, ou s'il est dur, fendu ou écrasé quand vous retirez le cache. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Traces d'huile en haut du moteur</b> : l'huile suinte au bord du cache, puis coule le long du moteur.</li>
<li><b>Odeur de brûlé ou fumée sous le capot</b> : l'huile tombe sur l'échappement chaud et peut prendre feu. Arrêtez-vous en sécurité et coupez le moteur.</li>
<li><b>Niveau d'huile qui baisse</b> : contrôlez-le à la jauge, moteur arrêté et voiture à plat.</li>
<li><b>Tache d'huile sous la voiture</b> : l'huile partie du haut du moteur peut couler jusqu'au sol.</li>
<li><b>Ratés du moteur</b> : l'huile peut remplir les puits de bougie, les trous où sont logées les bougies. Elle abîme alors la <a href="/blog-pieces-auto/conseils/bobine-d-allumage">bobine d'allumage</a> et la bougie.</li>
</ul>
<p>Une fuite ne vient pas toujours de ce joint. Un cache fissuré ou déformé, le bouchon de remplissage d'huile ou un autre joint peuvent laisser des traces au même endroit. Nettoyez la zone, moteur froid, puis cherchez d'où l'huile revient.</p>
<p><b>Peut-on rouler avec un joint de cache culbuteurs qui fuit ?</b> Non, si l'huile atteint l'échappement, si vous sentez une odeur de brûlé ou si vous voyez de la fumée : elle peut prendre feu. Faites remorquer la voiture. Pour un simple suintement, contrôlez le niveau et faites l'appoint avant tout déplacement, même court, puis faites changer le joint sans délai.</p>
<p><b>Que risque-t-on si on attend ?</b> On risque un feu sous le capot et la casse du moteur. L'huile qui coule peut s'enflammer sur l'échappement chaud. Elle peut aussi abîmer les bobines d'allumage et l'alternateur. Si le niveau descend trop bas, les pièces du moteur ne sont plus lubrifiées.</p>
<p><b>Voyant rouge de pression d'huile allumé : que faire ?</b> Arrêtez-vous dès que vous pouvez le faire en sécurité et coupez aussitôt le moteur. Contrôlez ensuite le niveau d'huile. Ne repartez pas avec ce voyant allumé : faites remorquer la voiture.</p>
<p><b>Combien de temps dure un joint de cache culbuteurs ?</b> Il n'a pas de durée fixée. La chaleur du moteur le durcit peu à peu, puis il se fend ou laisse passer l'huile. Regardez le tour du cache chaque fois que vous contrôlez le niveau d'huile.</p>$ow_txt$),
    ('conseil-321-S3-1771509136648', '321', 'S3', 'e8eb879074ab594c9ec98e22507fc952', '8e55648b468649090f38895035702eff',
     'Comment choisir votre joint de cache culbuteurs :',
     $ow_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Un même modèle peut avoir un joint différent selon le moteur. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Forme</b> : le contour et la place des trous doivent être les mêmes que sur l'ancien joint.</li>
<li><b>Matière</b> : reprenez celle qui est prévue pour votre moteur. Le joint reste au contact de l'huile et de la chaleur.</li>
<li><b>Nombre de joints</b> : un moteur en V a en général deux caches culbuteurs. Vérifiez si la référence contient un joint ou deux.</li>
<li><b>Joints de puits de bougie</b> : si votre moteur en a, regardez s'ils sont fournis. Sinon, commandez-les en même temps.</li>
<li><b>Vis et rondelles</b> : regardez si elles sont fournies avec leurs petits joints. Changez celles qui sont abîmées ou que la notice demande de remplacer.</li>
<li><b>Cache culbuteurs</b> : s'il est fissuré ou déformé, un joint neuf ne suffit pas. Il faut aussi changer le cache.</li>
<li><b>Pâte à joint</b> : n'en achetez que si la notice de votre moteur en demande, et prenez celle qu'elle indique.</li>
</ul>
<p>Comparez l'ancien et le nouveau joint avant le montage. Vous pouvez aussi voir les <a href="/pieces/joint-de-cache-culbuteurs-321.html">joints de cache culbuteurs prévus pour votre véhicule</a>.</p>$ow_txt$),
    ('276', '321', 'S4_DEPOSE', '5fc2262578c5f6a7072b50f44ccbbd13', '3a641acc3f66e9fb385c98dc3b0b115a',
     'Démontage du joint de cache culbuteurs :',
     $ow_txt$<p>Pour changer un joint de cache culbuteurs, on retire le cache, on nettoie les surfaces, puis on remonte le cache avec un joint neuf. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<p>L'accès change beaucoup d'une voiture à l'autre. Sur certains moteurs, une pompe ou un tuyau de carburant gêne le passage. Le carburant y est sous pression et peut vous blesser : confiez alors le travail à un professionnel.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le contact.</li>
<li>Laissez refroidir complètement le moteur et l'échappement : chauds, ils brûlent la peau.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Retirez le cache moteur en plastique, si la voiture en a un. Nettoyez le tour du cache culbuteurs avant de l'ouvrir : la saleté ne doit pas tomber dans le moteur.</li>
<li>Repérez, puis débranchez les tuyaux et les connecteurs qui gênent. Tirez sur la prise, jamais sur les fils.</li>
<li>Retirez les <a href="/pieces/bobine-d-allumage-689.html">bobines d'allumage</a> avec douceur, si elles sont montées sur le cache. Repérez leur place.</li>
<li>S'il y a de l'huile dans les puits de bougie, absorbez-la avec un chiffon propre avant de dévisser une bougie. Elle ne doit pas couler dans le moteur.</li>
<li>Desserrez les vis du cache peu à peu, dans l'ordre de la notice. Notez la place de chaque vis : leur longueur peut changer.</li>
<li>Soulevez le cache bien droit. S'il colle, tapez doucement sur le côté avec un maillet en caoutchouc. Ne faites pas levier avec un tournevis : il raye la culasse et le cache.</li>
<li>Retirez l'ancien joint et, si le moteur en a, les joints de puits de bougie. Aucun morceau de joint, aucune vis ni aucune saleté ne doit tomber dans le moteur ouvert.</li>
<li>Regardez le cache à la lumière. S'il est fissuré ou déformé, changez-le.</li>
</ol>
<p>Selon le constructeur GM, n'utilisez pas de nettoyant pour freins pour enlever l'huile tombée sur l'échappement : il peut mettre le feu au moteur.</p>
<p>Versez l'huile récupérée dans un bidon fermé, loin des enfants et des animaux, puis portez-la en déchetterie. Ne la jetez jamais dans la nature ni à l'égout. Si l'huile touche la peau, lavez-la à l'eau et au savon.</p>$ow_txt$),
    ('277', '321', 'S4_REPOSE', '1738f239e5a5ebb88909f0b2a31a68ae', '7a845b811caf7057d8644eaae750e446',
     'Remontage du joint de cache culbuteurs :',
     $ow_txt$<p>Le remontage se fait moteur froid, contact coupé et batterie débranchée, avec des gants et des lunettes.</p>
<ol>
<li>Comparez le joint neuf avec l'ancien : contour, trous et joints de puits de bougie.</li>
<li>Nettoyez la surface de la culasse et celle du cache avec un grattoir en plastique, puis dégraissez-les. Elles doivent être propres et sèches, sans reste d'ancien joint. Un dégraissant en aérosol s'enflamme facilement : utilisez-le moteur froid, loin de toute flamme.</li>
<li>Nettoyez la gorge du cache, la rainure qui reçoit le joint. Placez-y le joint neuf, sans le tordre ni le plier. Posez aussi les joints de puits de bougie neufs.</li>
<li>Ne mettez de la pâte à joint qu'aux endroits indiqués par la notice, et en petite quantité. Le surplus peut boucher les passages d'huile.</li>
<li>Reposez le cache bien droit, sans le faire glisser : le joint doit rester dans sa gorge.</li>
<li>Vissez d'abord toutes les vis à la main, chacune à sa place.</li>
<li>Serrez peu à peu, dans l'ordre et au couple de la notice, avec une clé dynamométrique. En général, on part du centre pour aller vers les bords.</li>
<li>Remontez les bobines d'allumage, puis rebranchez les connecteurs et les tuyaux.</li>
<li>Avec de la pâte à joint, attendez le temps de prise indiqué par le fabricant avant de démarrer.</li>
<li>Rebranchez la batterie, en commençant par la borne positive. Passez ensuite aux vérifications avant de remettre le cache moteur.</li>
</ol>$ow_txt$),
    ('conseil-321-S5-1771439218549', '321', 'S5', 'f6fd6e0809c394a98b21346a2c2745fa', '03905b4deb73d84e8ae52ddfe1885db5',
     'Erreurs à éviter avec le joint de cache culbuteurs :',
     $ow_txt$<ol>
<li><strong>Ouvrir un moteur encore chaud</strong> — l'huile et le métal brûlent la peau → attendez que le moteur et l'échappement soient froids.</li>
<li><strong>Laisser des restes de joint ou d'huile</strong> — le joint neuf porte mal et la fuite revient → nettoyez et dégraissez les deux surfaces.</li>
<li><strong>Gratter avec un outil en métal</strong> — il raye l'aluminium, et l'huile passe par la rayure → prenez un grattoir en plastique.</li>
<li><strong>Laisser tomber une saleté dans le moteur ouvert</strong> — elle peut abîmer les pièces en mouvement → nettoyez avant d'ouvrir et retirez tout ce qui tombe.</li>
<li><strong>Trop serrer les vis</strong> — le joint s'écrase ou se fend, et le cache se déforme → respectez le couple de la notice.</li>
<li><strong>Serrer les vis dans le désordre</strong> — le joint est mal écrasé et l'huile passe → suivez l'ordre de la notice, en plusieurs fois.</li>
<li><strong>Serrer à la clé à choc</strong> — elle peut abîmer le filetage ou fendre le cache → finissez à la clé dynamométrique.</li>
<li><strong>Remplacer le joint par de la pâte à joint</strong> — le surplus peut boucher les passages d'huile → n'en mettez que là où la notice le demande.</li>
<li><strong>Garder les vieux joints de puits de bougie</strong> — l'huile peut revenir sur les bobines et les bougies → changez-les en même temps.</li>
<li><strong>Laisser durer une petite fuite</strong> — l'huile peut atteindre l'échappement et prendre feu → faites changer le joint sans délai.</li>
</ol>$ow_txt$),
    ('conseil-321-S6', '321', 'S6', '7aa250034dd1901297a8a779bc256fc1', 'f8915de705066d4e8d63f864a40b95af',
     'Vérifications après le changement du joint de cache culbuteurs',
     $ow_txt$<p>Contrôlez l'étanchéité et le niveau d'huile avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Avant de démarrer</b> : vérifiez que les connecteurs, les tuyaux et le bouchon de remplissage sont en place.</li>
<li><b>Niveau d'huile</b> : contrôlez-le à la jauge, voiture à plat. Il doit être entre MIN et MAX.</li>
<li><b>Démarrage</b> : dans un endroit aéré, faites tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, coupez aussitôt le moteur.</li>
<li><b>Fuites</b> : laissez le moteur chauffer, puis regardez tout le tour du cache sans rien toucher. Aucune trace d'huile ne doit apparaître.</li>
<li><b>Odeur de brûlé ou fumée</b> : coupez le moteur et cherchez d'où vient l'huile avant de repartir.</li>
<li><b>Premier trajet</b> : remettez le cache moteur, moteur coupé et refroidi, puis roulez un peu à basse vitesse. Au retour, regardez de nouveau le tour du cache et contrôlez le niveau.</li>
</ol>
<p>Si l'huile coule encore, coupez le moteur et faites reprendre le montage. Ne serrez pas les vis plus fort que le couple de la notice : le joint peut se fendre.</p>$ow_txt$),
    ('conseil-321-S_GARAGE-1775901516038', '321', 'S_GARAGE', '0d8e9d9e5ae251e4fa2ffbb9ac47e8c3', '876bcc260eb92e7258928068cc116ee8',
     'Quand confier le changement du joint de cache culbuteurs à un professionnel :',
     $ow_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- une pompe ou un tuyau de carburant doit être démonté<br>- vous n'avez pas la notice, l'ordre de serrage ou une clé dynamométrique<br>- le cache est fissuré ou déformé, ou une vis est cassée<br>- de l'huile a coulé sur l'échappement ou sur l'alternateur<br>- de l'huile coule encore après la pose du joint neuf<br>- le moteur a des ratés ou le voyant de pression d'huile s'allume</div>$ow_txt$),
    ('conseil-321-S7-1771439218601', '321', 'S7', '772e1eb9ac79e1ee0d8c1c412e5b3e4f', '81d390f8e345f7c782496c578b1df982',
     'Pièces à contrôler et à remplacer avec le joint de cache culbuteurs',
     $ow_txt$<p>Profitez du démontage pour contrôler les pièces que l'huile a pu toucher et celles que le cache recouvre :</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : si de l'huile a rempli leur puits, contrôlez-les et changez celles qui sont abîmées.</li>
<li><strong><a href="/pieces/bobine-d-allumage-689.html">Bobines d'allumage</a></strong> : l'huile peut abîmer leur isolant. Changez celles qui provoquent des ratés.</li>
<li><strong><a href="/pieces/culbuteur-432.html">Culbuteurs</a></strong> : cache retiré, ils sont visibles sur les moteurs qui en ont. Cherchez des traces d'usure.</li>
<li><strong><a href="/pieces/arbre-a-came-566.html">Arbre à cames</a></strong> : il est souvent visible lui aussi. S'il porte des marques, montrez-le à un professionnel.</li>
</ul>
<p>Changez aussi les joints de puits de bougie et les petits joints des vis, s'ils existent sur votre moteur : ils vieillissent comme le joint principal.</p>$ow_txt$),
    ('conseil-321-S8-1771509136707', '321', 'S8', 'ee99f010d995dbfcea3a7dd59e68022f', 'b54b356c32c328ae43acf9424d0bd315',
     'Questions fréquentes sur le joint de cache culbuteurs :',
     $ow_txt$<details><summary><b>Peut-on changer un joint de cache culbuteurs soi-même ?</b></summary><p>Oui, si l'accès est simple et si vous avez la notice, une clé dynamométrique et de l'expérience en mécanique. Le travail reste délicat : une saleté dans le moteur ou un joint mal posé peuvent coûter cher. Au moindre doute, confiez-le à un professionnel.</p></details>
<details><summary><b>Quel est le couple de serrage du joint de cache culbuteurs ?</b></summary><p>Le bon couple est celui de la notice de votre moteur : aucune valeur ne convient à toutes les voitures. Serrez les vis en plusieurs fois, dans l'ordre indiqué, avec une clé dynamométrique. Trop serré, le joint se fend. Pas assez serré, il fuit.</p></details>
<details><summary><b>Faut-il mettre de la pâte à joint sur un joint de cache culbuteurs ?</b></summary><p>Non, sauf aux endroits précis que la notice indique. Le surplus peut boucher les passages d'huile. Certains moteurs n'ont pas de joint séparé : ils demandent alors la pâte prévue par le constructeur.</p></details>
<details><summary><b>Quel est le meilleur joint de couvre-culasse ?</b></summary><p>Le meilleur est celui qui est prévu pour votre moteur : même contour, même matière et joints de puits de bougie fournis s'il en faut. Une marque connue ne remplace pas cette vérification.</p></details>
<details><summary><b>Où trouver le joint de cache-culbuteurs pour ma voiture ?</b></summary><p>Choisissez votre véhicule sur la page des <a href="/pieces/joint-de-cache-culbuteurs-321.html">joints de cache culbuteurs</a> : seules les références prévues pour lui s'affichent. Pour une voiture récente, gardez la carte grise à portée de main, car le moteur exact compte.</p></details>
<details><summary><b>Quel est le prix d'un changement de joint de cache culbuteurs ?</b></summary><p>Le prix dépend du véhicule, du contenu du jeu de joints et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute et varie selon l'accès au cache : demandez un devis qui sépare la pièce et la main-d'œuvre.</p></details>$ow_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_joint_cache_culbuteurs_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OW joint_cache_culbuteurs_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_joint_cache_culbuteurs_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_joint_cache_culbuteurs_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3)) THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3 : une autre colonne a changé';
  END IF;
END
$oo_joint_cache_culbuteurs_r3$;
