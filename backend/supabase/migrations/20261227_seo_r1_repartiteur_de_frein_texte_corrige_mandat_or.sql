-- =============================================================================
-- Migration : répartiteur de frein, texte servi de la page gamme R1 corrigé (mandat OR)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 73, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 73, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page sans prix, sans marques ni précautions, avec un lien vers un guide d'achat retiré ;
--    guide qui promet « au meilleur prix » et cite des marques absentes de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI repartiteur-de-frein
--    et ses captures en portent la plupart. Une précaution à une seule source est attribuée. Rapport du mandat OR.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_repartiteur_de_frein_texte_corrige_mandat_or.down.sql, à la main.
-- =============================================================================

DO $or_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := '51dabc71fc87e96053138793a74fc01c';
  c_apres   constant text := 'a930c2fb5cd3ba9789c62bdfd6fe824a';
  c_guide_avant constant text := '5d003e2b7c937c386879516c39e86049';
  c_guide_apres constant text := '7e2a115ec9019a8b58f18030ae054a64';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '16' AND g.sg_pg_id = '73' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '73' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OR repartiteur_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat OR repartiteur_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $or_txt$<h2>Rôle</h2>
<p>Le répartiteur de frein, aussi appelé correcteur de freinage, adapte la force de freinage entre l'avant et l'arrière de la voiture. Quand vous freinez, le poids passe vers l'avant et les roues arrière adhèrent moins. Le répartiteur limite alors la pression du liquide de frein envoyée à l'arrière.</p>
<p>Il est relié aux tuyaux de frein. Ne roulez pas avec une fuite de liquide de frein : faites contrôler la voiture sans attendre.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le répartiteur change selon la voiture et son système de freinage. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les répartiteurs de frein prévus pour ce véhicule s'affichent.</li>
<li><strong>Avec ou sans ABS</strong> : sur beaucoup de voitures avec ABS, la répartition du freinage est électronique. Il n'y a alors pas de répartiteur à commander. Regardez dans la notice de votre voiture, ou demandez à un garage.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Les raccords</strong> : leur nombre et leur filetage doivent être les mêmes que sur votre répartiteur d'origine.</li>
<li><strong>Les fixations</strong> : comparez aussi la forme de la pièce et ses points de fixation avec les photos du produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de répartiteurs de frein</h2>
<ul>
<li><strong>Commandé par la charge</strong> : il est relié à la suspension arrière. Plus la voiture est chargée, plus il laisse passer de pression vers les freins arrière.</li>
<li><strong>Commandé par la pression</strong> : il n'est pas relié à la suspension. Il limite la pression à l'arrière quand vous freinez fort.</li>
<li><strong>Intégré au cylindre de roue</strong> : sur certaines voitures à freins à tambour, un régulateur se trouve dans le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/repartiteur-de-frein">définition du répartiteur de frein</a>.</p>

<h2>Quel est le prix d'un répartiteur de frein ?</h2>
<p>Le prix dépend du véhicule, du type de répartiteur et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez ce que contient la boîte. Comptez aussi le liquide de frein neuf pour la purge.</p>
<p>Pour un changement en garage, la main-d'œuvre, la purge du circuit et le réglage éventuel s'ajoutent au prix de la pièce. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le répartiteur de frein</h2>
<p>Selon votre véhicule, vous trouverez notamment des répartiteurs de frein ATE, Blue Print, Bosch, Delphi, Ferodo, NK, NPS ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Fuite</strong> : si le niveau du liquide de frein baisse vite, ne roulez pas. Faites chercher la fuite avant de commander : elle peut venir d'une autre pièce du circuit.</li>
<li><strong>Roue arrière qui se bloque</strong> : la voiture peut déraper. Ne roulez plus et faites contrôler les freins.</li>
<li><strong>Réglage</strong> : regardez dans la notice si la pièce neuve en demande un. Il se fait seulement avec la méthode du constructeur.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire après le montage. Prévoyez du liquide de frein neuf, du type demandé par le constructeur. Avec l'ABS, un appareil de diagnostic peut être nécessaire.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Avant de reprendre la route</strong> : la pédale de frein doit être ferme. Si elle reste molle, ne roulez pas.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>

<h2>Commander votre répartiteur de frein</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le répartiteur de frein</h2>
<h3>Répartiteur et correcteur de freinage : est-ce la même pièce ?</h3>
<p>Oui, les deux noms désignent la même pièce. On lit aussi « compensateur ».</p>
<h3>Ma voiture a l'ABS : a-t-elle un répartiteur de frein ?</h3>
<p>Souvent non : sur beaucoup de voitures avec ABS, la répartition est électronique. La notice de votre voiture ou un garage vous le confirmera.</p>
<h3>Qu'est-ce qui fait varier le prix d'un répartiteur de frein ?</h3>
<p>Le véhicule, le type de répartiteur et la marque. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>
$or_txt$,
    sg_title = 'Répartiteur de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Répartiteur de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '16' AND g.sg_pg_id = '73';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR repartiteur_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les répartiteurs de frein prévus pour lui.',
    r1s_safe_table_rows = $or_txt$[{"element": "Avec ou sans ABS", "howToCheck": "Regardez dans la notice si la répartition du freinage est électronique. Dans ce cas, il n'y a pas de répartiteur à commander."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Raccords", "howToCheck": "Leur nombre et leur filetage doivent être les mêmes que sur le répartiteur d'origine."}, {"element": "Fixations", "howToCheck": "Comparez la forme de la pièce et ses points de fixation avec les photos du produit."}, {"element": "Type de répartiteur", "howToCheck": "Regardez si le vôtre est relié à la suspension arrière, et reprenez le même montage."}, {"element": "Réglage", "howToCheck": "Regardez dans la notice du constructeur si la pièce neuve en demande un."}]$or_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '73';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR repartiteur_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '16' AND g.sg_pg_id = '73' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '73' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OR repartiteur_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '16' AND g.sg_pg_id = '73')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '73') THEN
    RAISE EXCEPTION 'mandat OR repartiteur_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$or_r1_aller$;
