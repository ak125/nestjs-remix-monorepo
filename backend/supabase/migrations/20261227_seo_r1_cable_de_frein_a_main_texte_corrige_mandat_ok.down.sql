-- =============================================================================
-- Retour arrière : 20261227_seo_r1_cable_de_frein_a_main_texte_corrige_mandat_ok.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OK ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ok_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['9e098ee0024c7fa021cd17fa461de944'];
  c_apres   constant text := '0c01ad09ff423d0f7576e38ee35a9a8d';
  c_guide_avant constant text := 'e34df47ea8ee407280573c949e917e7f';
  c_guide_apres constant text := '889f13c8c10af222ce638e95ef8d0c70';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OK cable_de_frein_a_main R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ok_txt$<h2>Câble de frein à main : rôle, types et références compatibles</h2>
<p>Le <strong>câble de frein à main</strong> transmet la commande du frein de stationnement depuis le levier (ou la pédale) jusqu'aux mâchoires ou étriers arrière. C'est un câble métallique gainé qui doit coulisser librement dans sa gaine. Avec le temps, le câble s'oxyde, se grippe ou s'allonge — le frein de stationnement ne tient plus sur les pentes, ce qui représente un <strong>risque de sécurité</strong> et un motif de refus au contrôle technique.</p>
<p>Sur AutoMecanik, plus de <strong>52 000 références</strong> de câbles de frein à main sont disponibles. Sélectionnez votre véhicule pour afficher les pièces compatibles.</p>

<h2>Câble de frein à main : trouvez la référence compatible</h2>
<ul>
<li><strong>Position</strong> : câble principal (levier → répartiteur), câble secondaire gauche ou droit (répartiteur → roue)</li>
<li><strong>Longueur et type de fixation</strong> : spécifiques au véhicule et au type de frein arrière (tambour ou disque)</li>
<li><strong>Frein de parking intégré à l'étrier</strong> : certains véhicules récents utilisent un câble spécifique pour l'étrier arrière</li>
</ul>

<h2>Câble de frein à main prix : fourchettes</h2>
<ul>
<li><strong>Câble principal</strong> : 15 à 40 € — relie le levier au répartiteur</li>
<li><strong>Câble secondaire (par côté)</strong> : 10 à 30 € — relie le répartiteur à la roue</li>
</ul>
<p>Vérifiez aussi l'état des <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a> ou de l'<a href="/pieces/etrier-de-frein-78.html">étrier arrière</a>.</p>

<h2>Commander votre câble en stock</h2>
<p>Les délais de livraison sont indiqués sur la <a href="/legal/shipping">page Livraison</a>. Retours sous 14 jours.</p>

<h2>Questions fréquentes sur le câble de frein à main</h2>
<details><summary>Mon frein à main ne tient plus : câble ou mâchoires ?</summary>
<p>Si le levier monte très haut (plus de 7 clics) sans bloquer les roues, le câble est détendu ou grippé. Si les roues bloquent mais glissent, ce sont les mâchoires qui sont usées.</p>
</details>
<details><summary>Câble de frein à main : refus au contrôle technique ?</summary>
<p>Oui. Un frein de stationnement inefficace entraîne une contre-visite. Le câble doit être en bon état et correctement réglé.</p>
</details>$ok_txt$,
    sg_title = 'Câble de frein à main : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Câble de frein à main : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.',
    sg_title_draft = 'Câble de frein à main | 52 000+ références | AutoMecanik',
    sg_descrip_draft = 'Câble de frein à main dès 10€. 52 000+ références compatibles. Sélectionnez votre véhicule.'
   WHERE g.sg_id = '22' AND g.sg_pg_id = '124';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Câble de frein à main au meilleur prix',
    r1s_safe_table_rows = $ok_txt$[{"element": "Compatibilité Câble de frein à main avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$ok_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '124';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124') THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (retour) : une autre colonne a changé';
  END IF;
END
$ok_r1_retour$;
