-- =============================================================================
-- Migration : bougie de préchauffage (gamme 243), texte servi de la page gamme R1 corrigé (mandat QM)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 243, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 243, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : « au meilleur prix », marques citées, prix en euros,
--    conseil de démontage moteur chaud, réponses coupées, noms de code, mots sans accents.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat QM.
-- ORDRE : seule, avant ou après la R3, les textes Google et le grand titre.
-- GARDE : md5 des trois textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_bougie_de_prechauffage_texte_corrige_mandat_qm.down.sql, à la main.
-- =============================================================================

DO $qm_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['dbdb41258f5d596366d6e0c107fc2354'];
  c_apres   constant text := 'd3a66427e01700f76d8ce65cc1939ef6';
  c_guide_avant constant text := '90ab600ad8ffba74a74549dc6d258fa9';
  c_guide_apres constant text := 'b483d6879ad4cbee69dc91c16a4419dc';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QM bougie_prechauffage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qm_txt$<h2>Rôle</h2>
<p>La bougie de préchauffage est la bougie des moteurs diesel. Elle chauffe l'air dans le moteur avant le démarrage, pour que le gazole s'enflamme même par temps froid. Comptez généralement une bougie par cylindre.</p>
<p>Ne la confondez pas avec la bougie d'allumage, qui produit une étincelle dans un moteur à essence. L'une ne remplace jamais l'autre : vérifiez que votre voiture roule au gazole avant de commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La bonne bougie dépend du moteur. Deux bougies qui se ressemblent peuvent avoir une longueur, un filetage ou une tension différents.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur : HDi, dCi ou TDI, avec sa cylindrée. Vérifiez ensuite la référence du moteur, le type, la tension et les dimensions sur la fiche du produit.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs moteurs. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>La tension</strong> : elle doit être celle prévue pour votre moteur. Une bougie faite pour une autre tension peut griller.</li>
<li><strong>La longueur et le filetage</strong> : ils doivent être les mêmes que ceux de la bougie d'origine. Comparez-les quand le produit les indique.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de bougies de préchauffage</h2>
<ul>
<li><strong>Bougie métallique</strong> : une résistance chauffe à l'intérieur d'un tube en métal.</li>
<li><strong>Bougie céramique</strong> : son bout en céramique chauffe plus vite et supporte une température plus élevée.</li>
<li><strong>Bougie avec post-chauffage</strong> : elle continue de chauffer après le démarrage, pour réduire les fumées. Si votre moteur utilise cette fonction, la bougie neuve doit l'avoir aussi.</li>
</ul>
<p>Gardez le type prévu pour votre moteur. Pour en savoir plus, lisez la <a href="/reference-auto/bougie-de-prechauffage">définition de la bougie de préchauffage</a>.</p>

<h2>Quel est le prix d'une bougie de préchauffage ?</h2>
<p>Le prix dépend du véhicule, du type de bougie et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le prix est celui d'une seule bougie ou d'un jeu complet. Un moteur à quatre cylindres a le plus souvent quatre bougies.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix des pièces. Elle augmente si les bougies sont difficiles à atteindre ou bloquées. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de bougies de préchauffage</h2>
<p>Les marques proposées s'affichent après le choix de votre véhicule. Elles changent d'un moteur à l'autre. Vérifiez d'abord que la référence convient, puis comparez les marques et les prix.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Cause de la panne</strong> : faites contrôler les bougies avant d'acheter. Le boîtier de préchauffage ou le câblage peuvent donner les mêmes signes.</li>
<li><strong>Jeu complet</strong> : mieux vaut changer toutes les bougies en même temps. Quand l'une ne marche plus, les autres ont souvent le même âge.</li>
<li><strong>Boîtier de préchauffage</strong> : faites contrôler le <a href="/pieces/boitier-de-prechauffage-1750.html">boîtier de préchauffage</a> avant de monter des bougies neuves. S'il les alimente mal, il peut les griller.</li>
<li><strong>Bougie bloquée</strong> : arrêtez-vous sans forcer, elle peut casser dans la culasse. Confiez le démontage à un atelier. Si elle casse ou si un morceau manque, ne démarrez pas le moteur.</li>
<li><strong>Chaleur</strong> : le bout d'une bougie alimentée peut atteindre 1 000 °C. Ne branchez jamais une bougie démontée directement sur une batterie pour l'essayer. Elle peut vous brûler et enflammer les matériaux proches. Laissez-la refroidir avant de la toucher.</li>
</ul>
<p>Pour reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/bougie-de-prechauffage">conseils sur la bougie de préchauffage</a>.</p>

<h2>Commander vos bougies de préchauffage</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous pouvez retourner une pièce sous 14 jours, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la bougie de préchauffage</h2>
<h3>Combien de bougies de préchauffage faut-il acheter ?</h3>
<p>Une par cylindre le plus souvent, donc quatre pour un moteur à quatre cylindres. Regardez sur le produit combien de bougies contient la boîte.</p>
<h3>Bougie métallique ou céramique : que choisir ?</h3>
<p>Celle prévue pour votre moteur. Gardez le type de la bougie d'origine, même si l'autre chauffe plus vite.</p>
<h3>Qu'est-ce qui fait varier le prix d'une bougie de préchauffage ?</h3>
<p>Le véhicule, le type de bougie et la marque. Comparez des boîtes qui contiennent le même nombre de bougies.</p>
<h3>Bougie diesel et bougie d'allumage : est-ce la même pièce ?</h3>
<p>Non. La bougie diesel chauffe l'air du moteur, la bougie d'allumage produit une étincelle dans un moteur à essence.</p>
$qm_txt$,
    sg_title = 'Bougie de préchauffage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bougie de préchauffage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '29' AND g.sg_pg_id = '243';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence de la bougie de préchauffage sur la fiche du produit.',
    r1s_safe_table_rows = $qm_txt$[{"element": "Carburant", "howToCheck": "Vérifiez que votre voiture roule au gazole. Un moteur à essence n'a pas de bougie de préchauffage."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Type de bougie", "howToCheck": "Métallique ou céramique, avec ou sans post-chauffage : gardez le type prévu pour votre moteur."}, {"element": "Tension, longueur et filetage", "howToCheck": "Ils doivent être les mêmes que ceux de la bougie d'origine."}, {"element": "Quantité", "howToCheck": "Comptez généralement une bougie par cylindre et regardez combien en contient la boîte."}, {"element": "Pièce voisine", "howToCheck": "Faites contrôler le boîtier de préchauffage avant de monter des bougies neuves."}]$qm_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qm_txt$[{"a": "Comptez généralement une bougie par cylindre, donc quatre pour un moteur à quatre cylindres. Regardez combien de bougies contient la boîte.", "q": "Combien de bougies de préchauffage faut-il acheter ?"}, {"a": "Sélectionnez votre véhicule : marque, modèle, année et motorisation exacte. Vérifiez ensuite la référence du moteur, le type, la tension et les dimensions sur la fiche du produit.", "q": "Comment trouver la bonne bougie de préchauffage ?"}, {"a": "Oui, c'est préférable. Quand l'une ne marche plus, les autres ont souvent le même âge.", "q": "Faut-il changer toutes les bougies de préchauffage en même temps ?"}, {"a": "C'est délicat : il faut la notice et une clé dynamométrique. Coupez le contact, retirez la clé, laissez refroidir le moteur et débranchez la batterie selon la notice. Si une bougie résiste, arrêtez-vous sans forcer et confiez la voiture à un atelier. Si elle casse ou si un morceau manque, ne démarrez pas le moteur.", "q": "Peut-on changer les bougies de préchauffage soi-même ?"}, {"a": "Non. La bougie diesel chauffe l'air du moteur, la bougie d'allumage produit une étincelle dans un moteur à essence.", "q": "Bougie diesel et bougie d'allumage : est-ce la même pièce ?"}]$qm_txt$::jsonb,
    r1s_micro_seo_block = $qm_txt$<p>La bougie de préchauffage diesel aide le moteur à démarrer par temps froid. Sélectionnez la marque, le modèle, l'année et la motorisation de votre voiture, puis vérifiez la référence du moteur, le type, la tension et les dimensions sur la fiche du produit.</p>
<p>Comptez généralement une bougie par cylindre. Ne la confondez pas avec la bougie d'allumage d'un moteur à essence.</p>$qm_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la référence sur la fiche du produit.',
    r1s_arg2_title = 'Cause à chercher',
    r1s_arg2_content = 'Faites contrôler les bougies et leur boîtier avant de commander.',
    r1s_arg3_title = 'Bonne quantité',
    r1s_arg3_content = 'Comptez généralement une bougie par cylindre et regardez combien en contient la boîte.',
    r1s_arg4_title = 'Montage délicat',
    r1s_arg4_content = 'Si une bougie résiste, arrêtez-vous sans forcer : elle peut casser dans la culasse.'
   WHERE s.r1s_pg_id = '243';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243') THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (aller) : une autre colonne a changé';
  END IF;
END
$qm_r1_aller$;
