-- =============================================================================
-- Migration : carter d'huile (gamme 592), texte servi de la page gamme R1 corrigé (mandat OU)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 592, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 592, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », « 40 % moins cher », prix en euros,
--    classement de marques, marques absentes de la vente, réponses coupées, nom de code affiché, liens morts.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat OU.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_carter_d_huile_texte_corrige_mandat_ou.down.sql, à la main.
-- =============================================================================

DO $ou_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['e71f22cb4e66c7685766de285dee3309'];
  c_apres   constant text := 'b48e1b9764d7b2b6957cbf96df3e7b84';
  c_guide_avant constant text := '8082a16d0f246ef4454808963e038183';
  c_guide_apres constant text := 'ec211f3ac5893ac775f889e5fe5cb3e1';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OU carter_huile R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ou_txt$<h2>Rôle</h2>
<p>Le carter d'huile ferme le moteur par le dessous et retient l'huile moteur. Il reçoit le bouchon de vidange et, sur certaines voitures, le capteur de niveau d'huile.</p>
<p>Sa forme suit celle du moteur. Une référence prévue pour un autre moteur peut ne pas se fixer sur le bloc ou ne pas être étanche. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un carter d'huile différent si leur moteur n'est pas le même. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les carters d'huile prévus pour ce véhicule s'affichent.</li>
<li><strong>La forme</strong> : comparez la profondeur, le contour et la place des trous de fixation avec ceux de l'ancien carter.</li>
<li><strong>Le bouchon de vidange</strong> : sa place, son diamètre et son pas de vis doivent correspondre.</li>
<li><strong>Le capteur de niveau d'huile</strong> : si votre carter en porte un, le nouveau doit avoir le même logement.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de carters d'huile</h2>
<ul>
<li><strong>En acier ou en aluminium</strong> : ce sont les deux matières les plus courantes.</li>
<li><strong>En plastique</strong> : certains moteurs en ont un.</li>
<li><strong>Avec ou sans logement de capteur</strong> : le capteur de niveau d'huile se fixe parfois sur le carter.</li>
<li><strong>Avec un joint séparé ou de la pâte à joint</strong> : c'est le moteur qui décide. Regardez dans la fiche du produit si le joint est fourni.</li>
</ul>
<p>Reprenez la même matière et le même type de joint que sur votre voiture. Pour en savoir plus, lisez la <a href="/reference-auto/carter-d-huile">définition du carter d'huile</a>.</p>
<p>Le mot « carter » seul désigne aussi d'autres enveloppes, comme celle de la boîte de vitesses. Cette page concerne le carter d'huile moteur.</p>

<h2>Quel est le prix d'un carter d'huile ?</h2>
<p>Le prix dépend du véhicule, de la matière du carter et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi le joint, l'huile moteur et le filtre à huile. En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès au carter. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de carters d'huile en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des carters d'huile Febi ou NPS. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Joints neufs</strong> : ne remontez jamais les anciens. Prévoyez un <a href="/pieces/joint-de-carter-d-huile-455.html">joint de carter d'huile</a>, ou la pâte à joint demandée par la notice, et un joint pour le bouchon. Changez aussi le <a href="/pieces/bouchon-de-vidange-593.html">bouchon de vidange</a> si son filetage est abîmé.</li>
<li><strong>Huile et filtre</strong> : le moteur doit être vidangé avant le démontage. Prévoyez de l'huile neuve du type demandé par la notice et un <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a>.</li>
<li><strong>Carter percé</strong> : ne roulez pas avec, même pour aller au garage. Coupez le moteur et faites remorquer la voiture.</li>
<li><strong>Montage</strong> : il se fait contact coupé, roues calées, échappement froid, avec des gants et des lunettes. L'huile chaude brûle. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Huile usagée</strong> : récupérez-la dans un bidon fermé, loin des enfants et des animaux, puis portez-la en déchetterie. Ne la versez jamais dans la nature ni dans une évacuation.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si le carter est difficile à atteindre.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître une fuite et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/carter-d-huile">conseils sur le carter d'huile</a>.</p>

<h2>Commander votre carter d'huile</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le carter d'huile</h2>
<h3>Le joint est-il fourni avec le carter d'huile ?</h3>
<p>Pas toujours : regardez la fiche du produit avant de commander. S'il n'est pas fourni, ajoutez à votre panier le joint ou la pâte à joint prévus par la notice de votre voiture.</p>
<h3>Carter d'huile ou protection sous le moteur : que faut-il commander ?</h3>
<p>Commandez le carter d'huile pour la cuve vissée sous le moteur, celle qui porte le bouchon de vidange. La protection sous le moteur est une autre pièce : c'est un cache placé dessous, qui ne contient pas d'huile.</p>
<h3>Qu'est-ce qui fait varier le prix d'un carter d'huile ?</h3>
<p>Le véhicule, la matière et la marque font varier le prix. Le joint, l'huile, le filtre et la main-d'œuvre d'un garage s'y ajoutent.</p>$ou_txt$,
    sg_title = 'Carter d''huile : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Carter d''huile : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Carter d''huile : prix | AutoMecanik',
    sg_descrip_draft = 'Carter d''huile. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '75' AND g.sg_pg_id = '592';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les carters d''huile prévus pour lui.',
    r1s_safe_table_rows = $ou_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Forme et fixations", "howToCheck": "La profondeur, le contour et les trous de vis doivent être les mêmes que sur l'ancien carter."}, {"element": "Matière", "howToCheck": "Reprenez celle de votre carter : acier, aluminium ou plastique."}, {"element": "Bouchon de vidange", "howToCheck": "Comparez sa place, son diamètre et son pas de vis."}, {"element": "Capteur de niveau d'huile", "howToCheck": "Si votre carter en porte un, le nouveau doit avoir le même logement."}, {"element": "Joint", "howToCheck": "Regardez s'il est fourni, sinon commandez celui que demande la notice."}]$ou_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ou_txt$[{"a": "Pas toujours : regardez la fiche du produit avant de commander. S'il n'est pas fourni, ajoutez à votre panier le joint ou la pâte à joint prévus par la notice de votre voiture.", "q": "Le joint est-il fourni avec le carter d'huile ?"}, {"a": "Commandez le carter d'huile pour la cuve vissée sous le moteur, celle qui porte le bouchon de vidange. La protection sous le moteur est une autre pièce : c'est un cache placé dessous, qui ne contient pas d'huile.", "q": "Carter d'huile ou protection sous le moteur : que faut-il commander ?"}, {"a": "Le véhicule, la matière et la marque font varier le prix. Le joint, l'huile, le filtre et la main-d'œuvre d'un garage s'y ajoutent.", "q": "Qu'est-ce qui fait varier le prix d'un carter d'huile ?"}]$ou_txt$::jsonb,
    r1s_micro_seo_block = $ou_txt$<p>Le carter d'huile se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite la forme, le bouchon de vidange et le logement du capteur avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le carter de la boîte de vitesses ni avec la protection placée sous le moteur.</p>$ou_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les carters d''huile prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Febi ou NPS, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez au joint',
    r1s_arg4_content = 'Le carter d''huile se remonte avec un joint neuf, et le bouchon de vidange aussi.'
   WHERE s.r1s_pg_id = '592';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592') THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (aller) : une autre colonne a changé';
  END IF;
END
$ou_r1_aller$;
