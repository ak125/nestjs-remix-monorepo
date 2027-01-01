-- =============================================================================
-- Migration : contacteur de feux stop (gamme 806), texte servi de la page conseils R3 corrigé (mandat OO)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 806, 10 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title, meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
-- =============================================================================
-- POURQUOI : sens de rotation donné comme universel, références et valeurs sans deux sources, réponses
--    coupées, pièces inventées (« détecter », « signaler », « activer »), données internes affichables,
--    nom de catalogue au lieu du mot des clients (« contacteur de feux stop »).
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« selon HELLA », « selon Stellantis »).
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_interrupteur_des_feux_de_freins_texte_corrige_mandat_oo.down.sql, à la main.

DO $oo_contacteur_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_contacteur_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_contacteur_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('conseil-806-S5-1771439218255', '806', 'S5', 'f404a2d35832441f010899155b0af9ae', NULL, '1676183c37736337b27170e12acf024a',
     'Erreurs à éviter avec le contacteur de feux stop :',
     $oo_txt$<ol>
<li><strong>Accuser le contacteur trop vite</strong> — une ampoule ou un fusible grillé donne aussi des feux éteints → contrôlez-les d'abord.</li>
<li><strong>Appuyer sur la pédale pendant le montage</strong> — le réglage du contacteur peut être faussé → laissez-la au repos, sauf indication contraire de la notice.</li>
<li><strong>Essayer le contacteur neuf à la main</strong> — selon HELLA, un modèle à réglage automatique ne doit pas être actionné avant le montage → essayez-le une fois en place.</li>
<li><strong>Remettre un contacteur déjà démonté</strong> — selon Stellantis, il se remplace si sa tige n'a plus la longueur d'une neuve → comparez les deux.</li>
<li><strong>Négliger le réglage</strong> — les feux stop peuvent rester allumés ou ne plus s'allumer → suivez la valeur de la notice.</li>
<li><strong>Rebrancher un connecteur sale ou oxydé</strong> — le courant passe mal → nettoyez-le contact coupé, ou remplacez-le.</li>
<li><strong>Laisser des feux stop allumés moteur éteint</strong> — la batterie se vide et les autres conducteurs sont trompés → réparez avant de reprendre la route.</li>
</ol>$oo_txt$),
    ('474', '806', 'S1', '9b58d2a6a91ab4d41e0d76f2afd41fe1', NULL, 'a6115be64fedd510903a89f0bbbff63c',
     'Rôle et emplacement du contacteur de feux stop :',
     $oo_txt$<p>Le <b>contacteur de feux stop</b> est un petit interrupteur électrique commandé par la pédale de frein. Quand vous appuyez, il allume les feux stop et prévient ainsi les voitures qui vous suivent. On l'appelle aussi contacteur de pédale de frein, interrupteur de frein, interrupteur des feux de freins ou, parfois, capteur de feu stop.</p>
<p><b>Où se trouve-t-il ?</b> Le plus souvent sous le tableau de bord, contre le bras de la pédale de frein. L'emplacement exact change selon la voiture, et un cache peut le masquer.</p>
<p>Il existe deux familles. Le contacteur mécanique suit le mouvement de la pédale. Le contacteur hydraulique réagit à la pression du liquide dans le circuit de frein.</p>
<p><b>Le schéma du circuit, en mots :</b> le courant passe par un fusible, puis par le contacteur, puis par les ampoules. Sur beaucoup de voitures récentes, un calculateur se place entre le contacteur et les feux.</p>
<p>Son signal ne sert pas qu'aux feux. Le régulateur de vitesse et l'<a href="/blog-pieces-auto/conseils/capteur-abs">ABS</a> l'utilisent. Avec une boîte automatique, le levier ne quitte la position P que si vous appuyez sur le frein.</p>
<p>Ne le confondez pas avec l'ampoule de feu stop, qui éclaire, ni avec le contacteur d'embrayage, placé près d'une autre pédale.</p>$oo_txt$),
    ('475', '806', 'S2', '0b2507de23206c7c4d08b1585166c51b', NULL, 'b621892a1dcdf4f8c1131bbc0188a650',
     'Quand changer le contacteur de feux stop :',
     $oo_txt$<p>Changez le contacteur de feux stop quand les feux ne suivent plus la pédale de frein et que les ampoules, le fusible et le câblage sont hors de cause. Voici les signes d'un contacteur de frein HS :</p>
<ul>
<li><b>Feux stop toujours allumés</b> : ils restent allumés pédale relâchée, parfois même moteur éteint. La batterie peut alors se vider.</li>
<li><b>Feux stop éteints</b> : aucun ne s'allume quand vous freinez.</li>
<li><b>Feux stop en retard</b> : ils s'allument après l'appui sur la pédale.</li>
<li><b>Régulateur de vitesse</b> : il ne se met plus en marche, ou il ne se coupe plus quand vous freinez.</li>
<li><b>Boîte automatique</b> : le levier reste bloqué sur P, ou il en sort sans appui sur le frein.</li>
<li><b>Démarrage par bouton</b> : sur certains modèles, le moteur refuse de démarrer.</li>
<li><b>Voyant</b> : selon la voiture, un voyant ABS, ESP ou antipatinage s'allume au tableau de bord.</li>
<li><b>Odeur de brûlé près de la pédale</b> : le contacteur peut chauffer et son plastique fondre. Coupez le contact et faites contrôler le circuit avant de rouler.</li>
</ul>
<p>Un seul feu stop éteint vient plutôt de l'ampoule ou de sa douille : voyez nos <a href="/blog-pieces-auto/conseils/feu-arriere">conseils sur le feu arrière</a>. Si aucun ne s'allume, contrôlez le fusible, le câblage et le contacteur.</p>
<p><b>Ne roulez pas avec des feux stop en panne.</b> Éteints, ils n'avertissent plus personne de votre freinage. Allumés en permanence, ils trompent ceux qui vous suivent. Dans les deux cas, le risque de choc par l'arrière augmente.</p>$oo_txt$),
    ('conseil-806-S3-1771509130284', '806', 'S3', 'f99b2f894440a4b6000ee1f744abd7a2', NULL, '195d7a42c806a22b700a23d519222e3e',
     'Comment choisir votre contacteur de feux stop :',
     $oo_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Forme et dimensions</b> : le nouveau contacteur doit être identique à l'ancien, fixation comprise.</li>
<li><b>Connecteur</b> : la prise et le nombre de broches doivent être les mêmes que sur votre voiture.</li>
<li><b>Type</b> : mécanique ou hydraulique, reprenez celui de votre voiture. L'un ne remplace pas l'autre.</li>
<li><b>Réglage</b> : certains contacteurs se règlent seuls au montage, d'autres se règlent à la main. La notice de votre voiture le précise.</li>
</ul>
<p>Avant d'acheter, contrôlez les ampoules et le fusible des feux stop : la panne peut venir de là.</p>$oo_txt$),
    ('476', '806', 'S4_DEPOSE', '10426209a1c69d8e99834b1b750edd96', NULL, 'b0d5050dd7338528a136b05fe872eeec',
     'Démontage du contacteur de feux stop :',
     $oo_txt$<p>Pour changer un contacteur de feux stop, suivez d'abord la notice de votre voiture : l'emplacement, le sens de rotation et le réglage changent d'un modèle à l'autre. Les étapes ci-dessous concernent un contacteur mécanique fixé près de la pédale. Un contacteur hydraulique est monté sur le circuit de frein : confiez-le à un professionnel, et ne roulez pas avec une fuite de liquide de frein.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le contact.</li>
<li>Débranchez la batterie, en commençant par la borne négative.</li>
<li>Retirez le cache sous le volant s'il y en a un, puis repérez le contacteur près de la pédale de frein.</li>
<li>Appuyez sur le verrou du connecteur électrique et débranchez-le.</li>
<li>Laissez la pédale de frein au repos : n'appuyez pas dessus et ne la soulevez pas avant la fin du remontage, sauf si la notice le demande.</li>
<li>Tournez le contacteur dans le sens indiqué par la notice, souvent d'environ 45°, puis sortez-le de son support.</li>
<li>Comparez l'ancien contacteur et le nouveau : même forme, même fixation, même connecteur.</li>
</ol>$oo_txt$),
    ('477', '806', 'S4_REPOSE', '4aef76009179b229c8b0c38dde157857', NULL, '4424d896c1d90f04a82486f89ee6bf47',
     'Remontage du contacteur de feux stop :',
     $oo_txt$<p>Le remontage se fait pédale de frein au repos, sauf si la notice de votre voiture demande autre chose. Sur un contacteur à réglage automatique, c'est la position de la pédale qui donne le bon réglage.</p>
<ol>
<li>Placez le nouveau contacteur dans son support. S'il se règle seul, n'appuyez pas sur son poussoir avant le montage, selon HELLA.</li>
<li>Tournez-le dans le sens inverse du démontage jusqu'au déclic, puis vérifiez qu'il est bien verrouillé.</li>
<li>S'il ne se règle pas seul, réglez le jeu avec la pédale à la valeur donnée par la notice.</li>
<li>Rebranchez chaque connecteur à sa place, jusqu'au verrouillage.</li>
<li>Rebranchez la batterie, en commençant par la borne positive.</li>
<li>Mettez le contact et appuyez plusieurs fois sur la pédale pendant qu'une deuxième personne regarde les feux stop. Ils doivent s'allumer à l'appui et s'éteindre dès que vous relâchez.</li>
<li>Remettez le cache.</li>
</ol>
<p>Si les feux restent allumés ou ne s'allument pas, reprenez le montage et le réglage avant de rouler. Si un voyant reste affiché, faites lire les codes défaut.</p>$oo_txt$),
    ('conseil-806-S6', '806', 'S6', 'e696eb8c865bff52497e09f2e9c20293', NULL, 'bceaf2cbb51636344d161d9580d0ed94',
     'Vérifications après remplacement du contacteur de feux stop',
     $oo_txt$<p>Contrôlez tous les feux stop avant de rouler, avec l'aide d'une deuxième personne placée derrière la voiture :</p>
<ul>
<li><b>À l'appui</b> : le feu gauche, le feu droit et le troisième feu, si la voiture en a un, s'allument ensemble et sans retard.</li>
<li><b>Au relâchement</b> : ils s'éteignent tous aussitôt.</li>
<li><b>Moteur éteint</b> : aucun feu stop ne reste allumé quand personne ne touche la pédale.</li>
<li><b>Boîte automatique</b> : le levier ne sort de P que si vous appuyez sur le frein.</li>
<li><b>Tableau de bord</b> : aucun voyant ABS, ESP ou antipatinage ne reste affiché.</li>
<li><b>Régulateur de vitesse</b> : une fois les feux contrôlés, essayez-le sur une route dégagée. Il doit se couper dès que vous touchez la pédale de frein. Sinon, ne l'utilisez plus et faites contrôler le contacteur.</li>
</ul>
<p>Si un feu manque ou reste allumé, ne prenez pas la route.</p>$oo_txt$),
    ('conseil-806-S7-1771439218293', '806', 'S7', '1f25238b6328a0139f450e01265fef6c', NULL, '6edb5a96f96fdcf86f700d0d15a09a4d',
     'Pièces à contrôler et à remplacer avec le contacteur de feux stop',
     $oo_txt$<p>Le contacteur se change seul : il n'y en a pas un par côté. Profitez-en pour contrôler ce qui l'entoure :</p>
<ul>
<li><strong><a href="/pieces/ampoule-feu-stop-111.html">Ampoule de feu stop</a></strong> : si un seul feu reste éteint, c'est elle qu'il faut regarder en premier.</li>
<li><strong><a href="/pieces/feu-arriere-290.html">Feu arrière</a></strong> : une douille ou un connecteur oxydé peut couper le feu stop d'un côté.</li>
<li><strong><a href="/pieces/batterie-1.html">Batterie</a></strong> : si les feux sont restés allumés moteur éteint, elle a pu se vider. Contrôlez sa charge.</li>
</ul>
<p>Regardez aussi la petite butée en caoutchouc de la pédale, présente sur certains modèles. Si elle est cassée ou tombée, elle n'appuie plus sur le contacteur et les feux restent allumés, même avec un contacteur neuf.</p>$oo_txt$),
    ('conseil-806-S8-1771509130323', '806', 'S8', '77f6eebf3c0e44266f3d444c703ebe51', NULL, '4f0ad32cfc2cdfa0b2108bc1574a9d5a',
     'Questions fréquentes sur le contacteur de feux stop :',
     $oo_txt$<details><summary><b>Peut-on réparer un contacteur de feux stop ?</b></summary><p>Non, un contacteur de feux stop en panne se remplace. En revanche, un contacteur mal réglé se règle selon la notice, et un connecteur oxydé se nettoie. Contrôlez ces deux points avant de changer la pièce.</p></details>
<details><summary><b>Comment savoir si le contacteur de frein est HS ?</b></summary><p>Les feux stop ne suivent plus la pédale : ils restent allumés ou ne s'allument plus. Contrôlez d'abord les ampoules et le fusible, puis le contacteur. Au multimètre, la mesure doit changer entre pédale relâchée et pédale appuyée. Si elle reste la même, le contacteur est en panne.</p></details>
<details><summary><b>Peut-on rouler avec un contacteur de feux stop en panne ?</b></summary><p>Non, ne roulez pas : les conducteurs qui vous suivent ne savent plus quand vous freinez, et le risque de collision augmente. Faites réparer la voiture avant de reprendre la route.</p></details>
<details><summary><b>Que se passe-t-il si on attend ?</b></summary><p>Vous risquez un choc par l'arrière, une amende et l'immobilisation de la voiture. Des feux stop restés allumés peuvent aussi vider la batterie.</p></details>
<details><summary><b>Peut-on changer un contacteur de feux stop soi-même ?</b></summary><p>Oui, si le contacteur est mécanique et facile à atteindre, en suivant la notice de la voiture. HELLA réserve toutefois ce montage à du personnel qualifié. Au moindre doute, confiez-le à un garage : des feux stop mal réglés mettent en danger ceux qui vous suivent.</p></details>
<details><summary><b>Quel voyant s'allume quand un feu stop est en panne ?</b></summary><p>Cela dépend de la voiture : un message sur les feux ou un voyant ABS, ESP ou antipatinage peut s'afficher. Dans tous les cas, contrôlez les feux stop de l'extérieur, avec l'aide d'une deuxième personne.</p></details>$oo_txt$),
    ('conseil-806-META-20260321', '806', 'META', 'a0e35b7dd758cdf4a0f80a7465ae5203', 'cb2b41bd9add3c7708e996bb51c65108', 'b203966b27f13943d9d5eea934f981b8',
     'Consulter aussi nos conseils sur les feux et les freins :',
     $oo_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/feu-arriere">Changer un feu arrière</a></b>.<br>
-&nbsp;<b><a href="/blog-pieces-auto/conseils/capteur-abs">Comprendre le capteur ABS</a></b>.<br>
-&nbsp;<b><a href="/blog-pieces-auto/conseils/servo-frein">Changer un servo-frein</a></b>.<br>
-&nbsp;<b><a href="/blog-pieces-auto/conseils/maitre-cylindre-de-frein">Changer un maître-cylindre de frein</a></b>.<br>
-&nbsp;<b><a href="/blog-pieces-auto/conseils/plaquette-de-frein">Changer les plaquettes de frein</a></b>.<br>$oo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_contacteur_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 277 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_contacteur_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277 AND p.skp_pg_id = 806;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'f9f3bd8f2d761cf3dda4a02df299014d' THEN
    RAISE NOTICE 'mandat OO contacteur_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '7b469db8ac2d21e62cbf9471158c5fa9' THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '7b469db8ac2d21e62cbf9471158c5fa9' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_contacteur_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_contacteur_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_r3)) THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Contacteur de feux stop HS : symptômes, test et changement'::text,
           'meta_description', 'Feux stop toujours allumés ou éteints : reconnaître un contacteur de frein en panne, le changer pédale au repos et contrôler les feux avant de rouler.'::text)
   WHERE p.skp_id = 277 AND p.skp_pg_id = 806
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '7b469db8ac2d21e62cbf9471158c5fa9';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277)
     OR 'f9f3bd8f2d761cf3dda4a02df299014d' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277) THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oo_contacteur_r3$;
