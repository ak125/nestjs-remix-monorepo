-- =============================================================================
-- Migration : joint de cache culbuteurs (gamme 321), texte servi de la page gamme R1 corrigé (mandat OW)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 321, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 321, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », prix en euros, durées sans source, marques absentes de la
--    vente (Victor Reinz, Ajusa, Ridex), réponses coupées, noms de code affichés, lien sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat OW.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_joint_de_cache_culbuteurs_texte_corrige_mandat_ow.down.sql, à la main.
-- =============================================================================

DO $ow_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['329fa0fa35311972c664ff567de83fc0'];
  c_apres   constant text := '5411aa40f75f78b002fcd835365a91a0';
  c_guide_avant constant text := '33750f470ddf4806730ca549f54927fe';
  c_guide_apres constant text := '4fcd09bf585beab3a7ddaed602c37ef9';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OW joint_de_cache_culbuteurs R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ow_txt$<h2>Rôle</h2>
<p>Le joint de cache culbuteurs retient l'huile entre le haut de la culasse et le couvercle qui la ferme. Vous le verrez aussi sous les noms de joint cache culbuteur, joint culbuteur ou joint de couvre-culasse : c'est la même pièce.</p>
<p>Son contour suit celui du couvercle. Un joint prévu pour un autre moteur ne tombe pas au bon endroit et laisse passer l'huile : partez donc de votre voiture.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le joint change selon le moteur, même sur deux voitures du même modèle.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les joints prévus pour ce véhicule s'affichent.</li>
<li><strong>Le contour</strong> : comparez la forme et la place des trous avec celles de l'ancien joint.</li>
<li><strong>Le nombre de caches</strong> : un moteur en V a en général deux caches culbuteurs. Vérifiez si la référence contient un joint ou deux.</li>
<li><strong>Les joints de puits de bougie</strong> : certains moteurs en ont besoin. Lisez dans la fiche du produit s'ils sont fournis.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de joints de cache culbuteurs</h2>
<ul>
<li><strong>Joint en caoutchouc</strong> : moulé à la forme du cache, il se place le plus souvent dans une gorge.</li>
<li><strong>Joint en silicone</strong> : il est souple et supporte bien la chaleur.</li>
<li><strong>Joint en liège</strong> : il est plat et se pose entre les deux surfaces.</li>
<li><strong>Jeu de joints</strong> : il réunit le joint du cache et, selon le moteur, les joints de puits de bougie ou ceux des vis.</li>
</ul>
<p>Reprenez la matière prévue pour votre moteur. Certains moteurs n'ont pas de joint séparé, mais un cordon de pâte à joint : la notice le précise. Pour en savoir plus, lisez la <a href="/reference-auto/joint-de-cache-culbuteurs">définition du joint de cache culbuteurs</a>.</p>

<h2>Quel est le prix d'un joint de cache culbuteurs ?</h2>
<p>Le prix dépend du véhicule, du contenu du jeu de joints et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix de la pièce. Elle varie selon le garage et l'accès au cache. Demandez un devis qui sépare la pièce et la main-d'œuvre.</p>

<h2>Les marques de joints de cache culbuteurs en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des joints de cache culbuteurs Blue Print, Corteco, Elring, Febi, NPS, Payen ou Sasic. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Joint de culasse</strong> : ne le confondez pas avec le joint de cache culbuteurs. Le <a href="/pieces/joint-de-culasse-318.html">joint de culasse</a> se place plus bas, entre la culasse et le bloc moteur.</li>
<li><strong>État du cache</strong> : s'il est fissuré ou déformé, un joint neuf ne suffit pas. Regardez-le avant de commander.</li>
<li><strong>Pâte à joint</strong> : elle ne remplace pas le joint. Prenez-en seulement si la notice en demande, car le surplus peut boucher les passages d'huile.</li>
<li><strong>Huile sur l'échappement</strong> : elle peut prendre feu. Ne roulez pas avec une odeur de brûlé ou de la fumée sous le capot, faites remorquer la voiture.</li>
<li><strong>Montage</strong> : il se fait contact coupé, batterie débranchée, moteur et échappement froids, avec des gants et des lunettes. Rien ne doit tomber dans le moteur ouvert.</li>
<li><strong>Serrage</strong> : suivez l'ordre et le couple de la notice, avec une clé dynamométrique. Trop serré, le joint se fend.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si une pièce du circuit de carburant gêne l'accès.</li>
</ul>
<p>Pour reconnaître une fuite et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">conseils sur le joint de cache culbuteurs</a>.</p>

<h2>Commander votre joint de cache culbuteurs</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le joint de cache culbuteurs</h2>
<h3>Joint culbuteur ou joint couvre-culasse : que faut-il commander ?</h3>
<p>Commandez la même pièce : les deux noms désignent le joint du couvercle posé sur la culasse. Seul le joint de culasse est une pièce différente.</p>
<h3>Le joint de cache culbuteurs est-il vendu avec les joints de puits de bougie ?</h3>
<p>Cela dépend de la référence. Regardez le contenu dans la fiche du produit et commandez à part ce qui manque.</p>
<h3>Qu'est-ce qui fait varier le prix d'un joint de cache culbuteurs ?</h3>
<p>Le véhicule, le contenu du jeu de joints et la marque font varier le prix. En garage, le temps passé et l'accès au cache comptent aussi.</p>$ow_txt$,
    sg_title = 'Joint de cache culbuteurs : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Joint de cache culbuteurs : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Joint de cache-culbuteurs : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Joint de cache-culbuteurs. Elring. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '48' AND g.sg_pg_id = '321';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les joints de cache culbuteurs prévus pour lui.',
    r1s_safe_table_rows = $ow_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Contour", "howToCheck": "La forme et la place des trous doivent être les mêmes que sur l'ancien joint."}, {"element": "Nombre de joints", "howToCheck": "Un moteur en V a en général deux caches : vérifiez si la référence contient un joint ou deux."}, {"element": "Joints de puits de bougie", "howToCheck": "Regardez s'ils sont fournis, si votre moteur en a."}, {"element": "Cache culbuteurs", "howToCheck": "S'il est fissuré ou déformé, un joint neuf ne suffit pas."}, {"element": "Pâte à joint", "howToCheck": "N'en prenez que si la notice de votre moteur en demande."}]$ow_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ow_txt$[{"a": "Commandez la même pièce : les deux noms désignent le joint du couvercle posé sur la culasse. Seul le joint de culasse est une pièce différente.", "q": "Joint culbuteur ou joint couvre-culasse : que faut-il commander ?"}, {"a": "Cela dépend de la référence. Regardez le contenu dans la fiche du produit et commandez à part ce qui manque.", "q": "Le joint de cache culbuteurs est-il vendu avec les joints de puits de bougie ?"}, {"a": "Le véhicule, le contenu du jeu de joints et la marque font varier le prix. En garage, le temps passé et l'accès au cache comptent aussi.", "q": "Qu'est-ce qui fait varier le prix d'un joint de cache culbuteurs ?"}]$ow_txt$::jsonb,
    r1s_micro_seo_block = $ow_txt$<p>Le joint de cache culbuteurs se choisit d'après le moteur exact. Comparez ensuite son contour et la place des trous avec ceux de l'ancien joint.</p>
<p>Ne le confondez pas avec le joint de culasse, placé plus bas dans le moteur.</p>$ow_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les joints de cache culbuteurs prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Corteco, Elring, Febi, NPS, Payen ou Sasic, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Regardez le contenu',
    r1s_arg4_content = 'Selon la référence, les joints de puits de bougie sont fournis ou à commander à part.'
   WHERE s.r1s_pg_id = '321';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321') THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (aller) : une autre colonne a changé';
  END IF;
END
$ow_r1_aller$;
