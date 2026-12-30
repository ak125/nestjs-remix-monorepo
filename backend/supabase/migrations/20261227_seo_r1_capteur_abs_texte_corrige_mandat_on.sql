-- =============================================================================
-- Migration : capteur ABS, texte servi de la page gamme R1 corrigé (mandat ON)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 412, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 412, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, nombre de références, pourcentages et durées sans source, conseil faux sur la
--    panne (tout l'antiblocage s'arrête, pas une seule roue), liens sans numéro ; guide qui promet
--    « au meilleur prix ».
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources dans le rapport du mandat ON.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_capteur_abs_texte_corrige_mandat_on.down.sql, à la main.
-- =============================================================================

DO $on_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['df128f818c347c9482e0c5f159378584'];
  c_apres   constant text := '393569d56a01fee092a187fc2a3f95ce';
  c_guide_avant constant text := '05c4b96052ca97d4f72b1a4b16ae1b1e';
  c_guide_apres constant text := '8d4527e27c59dff946216f5ea707d892';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '54' AND g.sg_pg_id = '412' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '412' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat ON capteur_abs R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $on_txt$<h2>Rôle</h2>
<p>Un capteur ABS surveille la vitesse d'une roue et l'envoie au calculateur. L'ABS s'en sert pour empêcher les roues de se bloquer au freinage. L'ESP et l'antipatinage (ASR) utilisent la même information.</p>
<p>Avec un capteur en panne, la voiture freine encore, mais sans antiblocage. Faites-la contrôler sans attendre.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le capteur de roue ABS change selon la voiture, et souvent selon la roue. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les capteurs ABS prévus pour ce véhicule s'affichent.</li>
<li><strong>La place de la roue</strong> : capteur ABS de roue avant ou arrière, côté gauche ou droit. Lisez la place indiquée sur le produit : un capteur ABS avant gauche ne va pas forcément à droite.</li>
<li><strong>Le connecteur</strong> : il doit avoir les mêmes broches et la même forme que celui de votre voiture.</li>
<li><strong>La longueur du câble</strong> : comparez-la avec celle du capteur d'origine quand le produit l'indique.</li>
<li><strong>La tête et la fixation</strong> : leur forme doit être la même que sur le capteur d'origine.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de capteurs ABS</h2>
<ul>
<li><strong>Capteur actif</strong> : il a besoin d'une alimentation électrique. Il mesure aussi les vitesses très basses.</li>
<li><strong>Capteur passif</strong> : il produit lui-même son signal, sans alimentation, quand une roue dentée tourne devant lui.</li>
<li><strong>Capteur intégré au roulement</strong> : sur certaines voitures, il ne se vend pas seul. Il faut alors un <a href="/pieces/roulement-de-roue-655.html">roulement de roue</a> avec capteur.</li>
</ul>
<p>Gardez toujours le type prévu pour votre voiture.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/capteur-abs">définition du capteur ABS</a>.</p>

<h2>Quel est le prix d'un capteur ABS ?</h2>
<p>Le prix dépend du véhicule, de la place de la roue, du type de capteur et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez un seul capteur si le diagnostic désigne une seule roue. Avant de comparer deux prix, regardez si le câble et le connecteur sont fournis.</p>
<p>Pour un changement en garage, le diagnostic et la main-d'œuvre s'ajoutent au prix de la pièce. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le capteur ABS</h2>
<p>Selon votre véhicule, vous trouverez notamment des capteurs ABS ATE, Blue Print, Bosch, Delphi, Facet, Febi, NK, NPS, SNR, Textar, TRW ou VDO. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Diagnostic</strong> : lisez d'abord les codes défaut. Un voyant ABS ne prouve pas que le capteur est en panne : le câble, le connecteur ou la cible peuvent aussi être en cause.</li>
<li><strong>Bonne roue</strong> : le code défaut indique la roue concernée. Commandez le capteur de cette roue.</li>
<li><strong>Roulement</strong> : la cible du capteur est parfois intégrée au <a href="/pieces/roulement-de-roue-655.html">roulement de roue</a>. S'il a du jeu, un capteur neuf ne suffit pas.</li>
<li><strong>Voyant de frein rouge</strong> : s'il s'allume avec le voyant ABS, arrêtez-vous dès que possible en lieu sûr et ne repartez pas. Le freinage lui-même peut être touché.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour trouver la panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/capteur-abs">conseils sur le capteur ABS et ESP</a>.</p>

<h2>Commander votre capteur ABS</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour, sous 14 jours, sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le capteur ABS</h2>
<h3>Qu'est-ce qui fait varier le prix d'un capteur ABS ?</h3>
<p>Le véhicule, la place de la roue, le type de capteur et la marque. Comparez toujours des capteurs prévus pour la même roue.</p>
<h3>Actif ou passif : quel capteur ABS commander ?</h3>
<p>Le même type que celui d'origine. Avec votre véhicule sélectionné, seuls les capteurs prévus pour lui s'affichent.</p>
<h3>Faut-il acheter un ou deux capteurs ABS ?</h3>
<p>Un seul suffit si le diagnostic désigne une seule roue. Rien n'oblige à changer aussi le capteur de l'autre côté s'il fonctionne.</p>
<h3>Capteur ABS avant gauche ou avant droit : est-ce la même pièce ?</h3>
<p>Pas toujours. Lisez la place indiquée sur le produit et comparez le connecteur et la longueur du câble avec ceux de votre capteur.</p>
$on_txt$,
    sg_title = 'Capteur ABS : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Capteur ABS : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Capteur ABS : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Capteur ABS. Sélectionnez votre véhicule pour la référence compatible. Expédié sous 24-48h.'
   WHERE g.sg_id = '54' AND g.sg_pg_id = '412';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les capteurs ABS prévus pour lui.',
    r1s_safe_table_rows = $on_txt$[{"element": "Place de la roue", "howToCheck": "Avant ou arrière, gauche ou droite : lisez la place indiquée sur le produit."}, {"element": "Type de capteur", "howToCheck": "Actif ou passif : reprenez celui prévu pour votre voiture."}, {"element": "Connecteur", "howToCheck": "Comparez ses broches et sa forme avec celles de votre capteur."}, {"element": "Longueur du câble", "howToCheck": "Comparez-la avec celle du capteur d'origine quand le produit l'indique."}, {"element": "Tête et fixation", "howToCheck": "Leur forme doit être la même que sur le capteur d'origine."}, {"element": "Roulement de roue", "howToCheck": "Sur certaines voitures, le capteur est intégré au roulement."}]$on_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '412';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '54' AND g.sg_pg_id = '412' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '412' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '54' AND g.sg_pg_id = '412')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '412') THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (aller) : une autre colonne a changé';
  END IF;
END
$on_r1_aller$;
