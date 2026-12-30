-- =============================================================================
-- Migration : agrégat de freinage (bloc ABS), texte servi de la page gamme R1 corrigé (mandat OQ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 415, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 415, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : accents absents, marques absentes de la vente, noms de code dans le guide, lien vers le guide
--    d'achat et vers une page de diagnostic qui revient au même endroit, sujets manquants (types, prix,
--    marques, précautions) ; guide qui promet « au meilleur prix ».
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources dans le rapport du mandat OQ.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_agregat_de_freinage_texte_corrige_mandat_oq.down.sql, à la main.
-- =============================================================================

DO $oq_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['32c011b12747647ef3f72250f52cd74d'];
  c_apres   constant text := '768a5d978aef8f9e44cb0609473d068a';
  c_guide_avant constant text := 'f185382979d6e3b90424d4e3c3f958dd';
  c_guide_apres constant text := '51bc6b5993509739774fe77e56634a37';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_micro_seo_block', public.restore_french_accents(s.r1s_micro_seo_block),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_arg1_content', public.restore_french_accents(s.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(s.r1s_arg2_content),
           'r1s_arg3_content', public.restore_french_accents(s.r1s_arg3_content),
           'r1s_arg4_content', public.restore_french_accents(s.r1s_arg4_content)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OQ agregat_de_freinage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oq_txt$<h2>Rôle</h2>
<p>Le bloc ABS, ou groupe hydraulique ABS, est vendu ici sous son nom de catalogue : agrégat de freinage. Relié aux conduites de frein, il module la pression de chaque roue pendant un freinage fort. Une voiture n'en a qu'un, pour les quatre roues.</p>
<p>Ne le confondez pas avec le <a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre de frein</a>, le <a href="/pieces/servo-frein-74.html">servofrein</a> ou le <a href="/pieces/capteur-abs-412.html">capteur ABS</a> : ce sont d'autres pièces. Vérifiez bien laquelle vous devez commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Un même modèle de voiture peut avoir reçu des blocs ABS différents. Partez donc toujours du véhicule, puis comparez la pièce.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les agrégats de freinage prévus pour ce véhicule s'affichent.</li>
<li><strong>La référence</strong> : comparez celle du produit avec celle de la pièce d'origine. Une pièce qui lui ressemble ne suffit pas.</li>
<li><strong>L'équipement</strong> : ABS seul, ou ABS avec ESP. Le bloc n'est pas le même.</li>
<li><strong>Les raccords</strong> : leur nombre, leur place et leur filetage doivent correspondre aux conduites de frein de votre voiture.</li>
<li><strong>Le connecteur</strong> : il doit avoir la même forme et les mêmes broches que celui d'origine.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de blocs ABS</h2>
<ul>
<li><strong>Bloc pour ABS seul</strong> : il sert à l'antiblocage des roues.</li>
<li><strong>Bloc pour ABS et ESP</strong> : il a des électrovannes en plus, car il peut aussi freiner une roue pour aider la voiture à garder sa trajectoire.</li>
<li><strong>Avec ou sans calculateur</strong> : le calculateur ABS est en général fixé sur le bloc. Regardez la photo et la description pour savoir s'il est fourni.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/agregat-de-freinage">définition de l'agrégat de freinage</a>.</p>

<h2>Quel est le prix d'un bloc ABS ?</h2>
<p>Le prix dépend du véhicule, du type de bloc et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le calculateur est fourni. Comptez aussi le liquide de frein neuf pour la purge.</p>
<p>Pour un changement en garage, la main-d'œuvre, la purge du circuit et, selon le véhicule, le codage du calculateur s'ajoutent au prix de la pièce. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le bloc ABS</h2>
<p>Selon votre véhicule, vous trouverez notamment des agrégats de freinage ATE, Bosch ou Febi. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Bon diagnostic</strong> : faites lire les codes défaut avant de commander. Un capteur, un câble, un fusible ou une batterie faible peuvent être en cause à la place du bloc.</li>
<li><strong>Codage</strong> : selon le véhicule, le calculateur neuf doit être codé avec un appareil de diagnostic. Demandez à l'atelier s'il peut le faire.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire après le montage, sur toutes les roues. Prévoyez assez de liquide de frein neuf, du type demandé par le constructeur.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Bloc neuf</strong> : laissez-le dans son emballage, avec ses bouchons, jusqu'au montage. Ne montez pas un bloc qui a reçu un choc.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel.</li>
</ul>
<p>Pour vérifier la panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/agregat-de-freinage">conseils sur le bloc ABS</a>.</p>

<h2>Commander votre bloc ABS</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour un retour : les conditions sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le bloc ABS</h2>
<h3>Bloc ABS, groupe hydraulique ABS et agrégat de freinage : est-ce la même pièce ?</h3>
<p>Oui. Ce sont trois noms pour le bloc hydraulique de l'ABS. Le nom « agrégat de freinage » est surtout utilisé dans les catalogues de pièces.</p>
<h3>Faut-il acheter un ou deux blocs ABS ?</h3>
<p>Un seul. Le même bloc sert pour les freins avant et pour les freins arrière.</p>
<h3>Le bloc ABS est-il vendu avec son calculateur ?</h3>
<p>Cela dépend de la référence. Regardez la photo et la description du produit avant de commander.</p>
<h3>Un bloc ABS neuf est-il livré déjà rempli de liquide ?</h3>
<p>Certains le sont. La purge du circuit reste obligatoire après le montage.</p>
<h3>Qu'est-ce qui fait varier le prix d'un bloc ABS ?</h3>
<p>Le véhicule, le type de bloc et la marque. Comparez toujours des produits qui contiennent les mêmes pièces.</p>$oq_txt$,
    sg_title = 'Agrégat de freinage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Agrégat de freinage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '55' AND g.sg_pg_id = '415';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les blocs ABS prévus pour lui.',
    r1s_safe_table_rows = $oq_txt$[{"element": "Pièce à commander", "howToCheck": "Vérifiez qu'il s'agit bien du bloc hydraulique, et non d'un capteur ABS, du maître-cylindre ou du servofrein."}, {"element": "Équipement", "howToCheck": "Regardez si votre voiture a l'ABS seul, ou l'ABS et l'ESP."}, {"element": "Référence", "howToCheck": "Comparez celle du produit avec celle de la pièce d'origine."}, {"element": "Raccords", "howToCheck": "Comptez les conduites branchées sur votre bloc, et comparez leur place avec la photo du produit."}, {"element": "Connecteur", "howToCheck": "Il doit avoir la même forme et les mêmes broches que celui d'origine."}, {"element": "Calculateur", "howToCheck": "Regardez s'il est fourni avec le bloc, et s'il faut le coder sur votre véhicule."}]$oq_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '415';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415') THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (aller) : une autre colonne a changé';
  END IF;
END
$oq_r1_aller$;
