-- =============================================================================
-- Migration : contacteur de feux de recul (gamme 807), texte servi de la page conseils R3 corrigé (mandat OT)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 807, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne vide S2_DIAG et la ligne META ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : feux de recul présentés comme « imposés par le Code de la Route » (faux : article R313-15,
--    « peut être muni »), couples et filetages sans deux sources, contacteurs « hydraulique » et
--    « pneumatique » sans source, critères de choix d'une ampoule, phrases internes (« 3 identifiées »),
--    suites de mots en guise de symptômes, S7 sans raisons, réponses creuses, fautes d'accord.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_contacteur_de_feu_de_recul_texte_corrige_mandat_ot.down.sql, à la main.

DO $oo_contacteur_recul_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_contacteur_recul_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_contacteur_recul_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('478', '807', 'S1', '3513f1cc9957bd4c5e88e1db0b9e689c', '8416722abaf5ae2261d6daaa98c69859',
     'Rôle et emplacement du contacteur de feux de recul :',
     $ot_txt$<p>Le <b>contacteur de feux de recul</b> est un petit interrupteur électrique commandé par la marche arrière. Quand vous la passez, il allume les feux de recul : ces feux blancs éclairent derrière la voiture et préviennent les autres que vous reculez. On l'appelle aussi contacteur de marche arrière, capteur de marche arrière, capteur de feux de recul ou, parfois, mano de feu de recul.</p>
<p><b>Où se trouve le contacteur de feux de recul ?</b> Avec une boîte manuelle, il est le plus souvent vissé dans le carter de la boîte de vitesses, sur le dessus ou sur le côté. Selon la voiture, on l'atteint par le compartiment moteur ou par le dessous. Le boîtier du filtre à air, la batterie ou une protection peuvent le cacher. L'emplacement exact dépend de la boîte de vitesses, pas seulement du modèle : cherchez-le dans la notice de réparation.</p>
<p>Avec une boîte automatique, la fonction est souvent intégrée à un capteur qui repère la position du levier. Il se trouve sur la boîte ou à la base du levier.</p>
<p><b>Comment fonctionne-t-il ?</b> Dans une boîte manuelle, une pièce mobile pousse la tige du contacteur quand la marche arrière s'engage. Le contact électrique se fait et les feux s'allument. Le corps vissé ferme aussi un trou du carter : un joint y retient l'huile de boîte.</p>
<p>Sur certaines voitures, son signal met aussi en marche la caméra de recul ou l'aide au stationnement.</p>
<p>Ne le confondez pas avec le radar de recul, dont les capteurs à ultrasons, logés dans le pare-chocs, repèrent les obstacles. Ne le confondez pas non plus avec le <a href="/blog-pieces-auto/conseils/interrupteur-des-feux-de-freins">contacteur de feux stop</a>, commandé par la pédale de frein.</p>$ot_txt$),
    ('479', '807', 'S2', 'f5e728841707aa10521dda7d31a59541', '5b8f2daeefeb449d4faa927b5b257e77',
     'Quand changer le contacteur de feux de recul :',
     $ot_txt$<p>Changez le contacteur de feux de recul quand les feux ne suivent plus la marche arrière et que les ampoules, le fusible et le câblage sont hors de cause. Voici les signes d'une panne :</p>
<ul>
<li><b>Feux de recul éteints</b> : aucun ne s'allume quand vous passez la marche arrière.</li>
<li><b>Feux de recul toujours allumés</b> : ils éclairent aussi au point mort ou en marche avant.</li>
<li><b>Feux qui clignotent ou marchent par moments</b> : le contact est usé, ou le connecteur est desserré ou oxydé.</li>
<li><b>Caméra ou aide au stationnement</b> : sur certaines voitures, elles ne se mettent plus en marche quand vous reculez.</li>
<li><b>Huile autour du contacteur</b> : son joint n'est plus étanche, ou la pièce est desserrée.</li>
</ul>
<p>Si un seul feu de recul reste éteint alors que l'autre marche, contrôlez d'abord son ampoule et sa douille. Certaines voitures n'ont toutefois qu'un seul feu de recul : voyez nos <a href="/blog-pieces-auto/conseils/feu-arriere">conseils sur le feu arrière</a>.</p>
<p>Une marche arrière difficile à passer ou un bruit dans la boîte peuvent venir d'un manque d'huile : faites contrôler la boîte de vitesses.</p>
<p><b>Reculez avec prudence tant que la panne dure.</b> Éteints, les feux de recul n'avertissent plus ceux qui sont derrière vous. Toujours allumés, ils les trompent. Dans les deux cas, le risque d'accident augmente.</p>$ot_txt$),
    ('conseil-807-S3-1771439242920', '807', 'S3', '41213008d9abebc0566d4746a21f9226', '8725c831e14a315b01b550a409f36de4',
     'Comment choisir votre contacteur de feux de recul :',
     $ot_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Boîte de vitesses</b> : relevez son type exact. Un même modèle peut avoir un contacteur différent selon la boîte, manuelle ou automatique.</li>
<li><b>Filetage</b> : le diamètre et le pas doivent être les mêmes que sur l'ancien contacteur.</li>
<li><b>Connecteur</b> : la prise et le nombre de broches doivent être les mêmes que sur votre voiture.</li>
<li><b>Joint</b> : regardez s'il est fourni avec le contacteur. Sinon, commandez celui que prévoit la notice.</li>
</ul>
<p>Avant d'acheter, contrôlez les ampoules et le fusible des feux de recul : la panne peut venir de là.</p>$ot_txt$),
    ('480', '807', 'S4_DEPOSE', '29fc44e87f0722df4c0ae8692299a53e', '26fb4f79ac48c252fbca0bbe7763e855',
     'Démontage du contacteur de feux de recul :',
     $ot_txt$<p>Pour changer un contacteur de feux de recul, suivez d'abord la notice de votre voiture : l'emplacement, l'outil et le joint changent d'une boîte de vitesses à l'autre. Les étapes ci-dessous concernent un contacteur vissé sur une boîte manuelle. Avec une boîte automatique, confiez le travail à un professionnel.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et calez les roues.</li>
<li>Laissez refroidir le moteur, la boîte de vitesses et l'échappement : le métal et l'huile chauds brûlent.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Si le contacteur s'atteint par le dessous, levez la voiture aux points prévus par la notice et posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>S'il s'atteint par le haut, retirez ce qui le cache, par exemple le boîtier du <a href="/pieces/filtre-a-air-8.html">filtre à air</a> ou la batterie.</li>
<li>Nettoyez autour du contacteur, pour qu'aucune saleté ne tombe dans la boîte.</li>
<li>Appuyez sur le verrou du connecteur et débranchez-le en tirant sur la prise, pas sur les fils.</li>
<li>Placez un bac sous le contacteur : un peu d'huile de boîte peut couler.</li>
<li>Dévissez le contacteur avec une clé à sa taille, dans le sens inverse des aiguilles d'une montre.</li>
<li>Comparez l'ancien contacteur et le neuf : même filetage, même forme, même connecteur, même type de joint.</li>
</ol>
<p>Gardez l'huile récupérée dans un bidon fermé, hors de portée des enfants et des animaux, puis portez-la en déchetterie. Ne la versez ni à l'égout ni dans la nature. Si elle touche votre peau, lavez-la à l'eau et au savon.</p>$ot_txt$),
    ('481', '807', 'S4_REPOSE', '176a130477fa253b0c4d1e06bf657653', 'ab34544a8adf9f50e11a630c13aba104',
     'Remontage du contacteur de feux de recul :',
     $ot_txt$<p>Le remontage se fait contact coupé et batterie débranchée, avec la même protection : gants, lunettes, voiture calée.</p>
<ol>
<li>Essuyez le logement du contacteur avec un chiffon propre.</li>
<li>Posez le joint neuf prévu par la notice. Certains modèles demandent un produit d'étanchéité sur le filetage. Ne remontez jamais un contacteur sans son étanchéité : si la boîte manque d'huile, elle s'use et peut s'abîmer.</li>
<li>Vissez le contacteur neuf à la main sur les premiers filets. S'il accroche, dévissez-le et recommencez, pour ne pas abîmer le carter.</li>
<li>Serrez-le au couple donné par la notice, sans forcer.</li>
<li>Rebranchez le connecteur jusqu'au verrouillage.</li>
<li>Remettez les pièces retirées, puis rebranchez la batterie en commençant par la borne positive.</li>
<li>Si beaucoup d'huile a coulé, contrôlez le niveau de la boîte et complétez avec l'huile prévue par la notice.</li>
<li>Si la voiture est sur chandelles, reposez-la au sol avant de contrôler les feux.</li>
</ol>$ot_txt$),
    ('conseil-807-S5-1771439206760', '807', 'S5', 'fbdb5330a497107e00590a86b39ffc1c', '5ca47774b4692a0520606d82dc969452',
     'Erreurs à éviter avec le contacteur de feux de recul :',
     $ot_txt$<ol>
<li><strong>Accuser le contacteur trop vite</strong> — une ampoule, un fusible ou un fil coupé donne la même panne → contrôlez-les d'abord.</li>
<li><strong>Commander sans comparer le filetage</strong> — le contacteur peut ne pas se visser, ou abîmer le carter → comparez le diamètre et le pas.</li>
<li><strong>Dévisser sans bac dessous</strong> — de l'huile de boîte peut couler → placez un bac, puis contrôlez le niveau si la perte est importante.</li>
<li><strong>Serrer trop fort ou pas assez</strong> — trop serré, le filetage s'abîme ; pas assez, l'huile fuit → respectez le couple de la notice.</li>
<li><strong>Rebrancher un connecteur sale ou oxydé</strong> — le courant passe mal → nettoyez-le contact coupé, ou remplacez-le.</li>
<li><strong>Travailler sous une voiture tenue par un cric seul</strong> — elle peut tomber → posez-la sur des chandelles et calez les roues.</li>
<li><strong>Confondre avec le contacteur de feux stop</strong> — il est commandé par la pédale de frein, pas par la marche arrière → vérifiez le nom de la pièce avant de commander.</li>
</ol>$ot_txt$),
    ('conseil-807-S6-20260301', '807', 'S6', 'e13ba2a91c541d806db4e7d87457c69a', '95ae5452af141960ed18b5ccaf12b4c5',
     'Vérifications après remplacement du contacteur de feux de recul',
     $ot_txt$<p>Contrôlez les feux de recul à l'arrêt, avant de reprendre la route, avec l'aide d'une deuxième personne. Elle se place sur le côté de la voiture, jamais derrière. Laissez les cales en place, serrez le frein de stationnement, mettez le contact sans démarrer le moteur et gardez le pied sur le frein :</p>
<ul>
<li><b>En marche arrière</b> : les feux de recul s'allument aussitôt, sans clignoter.</li>
<li><b>Au point mort et en marche avant</b> : ils s'éteignent.</li>
<li><b>Caméra et aide au stationnement</b> : si la voiture en a, elles se mettent en marche avec la marche arrière.</li>
<li><b>Étanchéité</b> : après un court trajet à basse vitesse, coupez le moteur et laissez-le refroidir. Il ne doit pas y avoir d'huile autour du contacteur.</li>
</ul>
<p>Si un feu manque ou reste allumé, contrôlez le connecteur, les ampoules et le fusible. Si de l'huile coule, faites réparer la fuite avant de rouler.</p>$ot_txt$),
    ('conseil-807-S_GARAGE-1775229738823', '807', 'S_GARAGE', '0b2fadc6f51dc95da7862dfd86cb7204', 'ca4505f055420325f2497d4ce38e4d27',
     'Quand confier le remplacement du contacteur de feux de recul à un professionnel :',
     $ot_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- votre voiture a une boîte automatique<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité<br>- le contacteur reste bloqué ou le filetage du carter est abîmé<br>- de l'huile coule encore après le montage du contacteur neuf<br>- les feux restent en panne alors que les ampoules, le fusible et le contacteur sont bons<br>- la marche arrière passe mal ou la boîte fait du bruit</div>$ot_txt$),
    ('conseil-807-S7-1771439206810', '807', 'S7', 'ec622fe6d0b4af1e8a03b7d8ea28c4e9', '1d9434c3f27bbb2b90d33d9430070042',
     'Pièces à contrôler et à remplacer avec le contacteur de feux de recul',
     $ot_txt$<p>Le contacteur se change seul : il commande tous les feux de recul de la voiture. Contrôlez aussi ce qui l'entoure :</p>
<ul>
<li><strong><a href="/pieces/ampoule-feu-de-recul-114.html">Ampoule de feu de recul</a></strong> : si un seul feu reste éteint, c'est elle qu'il faut regarder en premier.</li>
<li><strong><a href="/pieces/feu-arriere-290.html">Feu arrière</a></strong> : sur certaines voitures, il contient le feu de recul. Une douille ou un contact oxydé peut l'éteindre.</li>
<li><strong><a href="/pieces/feu-de-recul-292.html">Feu de recul</a></strong> : quand il est séparé du feu arrière, il se remplace si son boîtier ou sa douille est abîmé.</li>
</ul>$ot_txt$),
    ('conseil-807-S8-1771439242999', '807', 'S8', 'fc4444766faf2f30793b547ae3877a06', 'da00d2be8dc84cf46bdbf1c4014bba0b',
     'Questions fréquentes sur le contacteur de feux de recul :',
     $ot_txt$<details><summary><b>Peut-on réparer un contacteur de feux de recul ?</b></summary><p>Non, un contacteur de feux de recul en panne se remplace. En revanche, un connecteur oxydé se nettoie et un fil coupé se répare. Contrôlez ces deux points, les ampoules et le fusible avant de changer la pièce.</p></details>
<details><summary><b>Pourquoi un feu de recul ne fonctionne pas ?</b></summary><p>L'ampoule, le fusible, le câblage ou le contacteur peuvent être en cause. Commencez par l'ampoule et le fusible : ce sont les plus simples à contrôler. Si aucun feu de recul ne s'allume alors qu'ils sont bons, passez au câblage et au contacteur.</p></details>
<details><summary><b>Comment tester un contacteur de feux de recul ?</b></summary><p>Mesurez-le au multimètre, contact coupé, frein de stationnement serré et connecteur débranché. Entre ses deux bornes, le courant ne doit passer que lorsque la marche arrière est engagée. Si la mesure ne change pas, le contacteur ou la pièce qui le pousse dans la boîte est en cause. Certains modèles fonctionnent autrement : suivez la notice.</p></details>
<details><summary><b>Capteur, mano ou contacteur de marche arrière : est-ce la même pièce ?</b></summary><p>Oui, ces noms désignent d'habitude le contacteur de feux de recul. Le radar de recul est une autre pièce : ses capteurs, dans le pare-chocs, repèrent les obstacles et déclenchent un signal sonore.</p></details>
<details><summary><b>Peut-on rouler avec un contacteur de feux de recul en panne ?</b></summary><p>Oui, la voiture peut rouler : le Code de la route permet les feux de recul, il ne les impose pas. Reculez toutefois avec prudence, car personne n'est prévenu de votre manœuvre. Au contrôle technique, une ampoule de feu de recul grillée est une défaillance mineure. Un feu de recul qui reste allumé en marche avant est une défaillance majeure, avec contre-visite. En cas de fuite d'huile, faites réparer sans attendre.</p></details>
<details><summary><b>Que risque-t-on si on attend ?</b></summary><p>Vous risquez un accident en reculant : les autres ne voient pas que vous reculez, et vous voyez moins bien la nuit. Si le contacteur fuit, la boîte de vitesses perd son huile et peut s'abîmer.</p></details>
<details><summary><b>Peut-on changer un contacteur de feux de recul soi-même ?</b></summary><p>Oui, s'il est vissé sur une boîte manuelle et facile à atteindre, en suivant la notice de la voiture. Confiez-le à un garage si la voiture a une boîte automatique, ou si vous ne pouvez pas la lever et la caler en sécurité.</p></details>$ot_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_contacteur_recul_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_contacteur_recul_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OT contacteur_recul_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_recul_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_contacteur_recul_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_contacteur_recul_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_recul_r3)) THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3 : une autre colonne a changé';
  END IF;
END
$oo_contacteur_recul_r3$;
