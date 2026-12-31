-- =============================================================================
-- Retour arrière : 20261227_seo_r1_capteur_abs_texte_corrige_mandat_on.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat ON ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $on_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['393569d56a01fee092a187fc2a3f95ce'];
  c_apres   constant text := 'df128f818c347c9482e0c5f159378584';
  c_guide_avant constant text := '8d4527e27c59dff946216f5ea707d892';
  c_guide_apres constant text := '05c4b96052ca97d4f72b1a4b16ae1b1e';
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
    RAISE NOTICE 'mandat ON capteur_abs R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $on_txt$<h2>Capteur ABS : la détection anti-blocage pour chaque roue</h2>
<p>Le capteur ABS (capteur de vitesse de roue) mesure la <strong>vitesse de rotation</strong> de chaque roue et transmet l'information au calculateur ABS/ESP. En cas de blocage détecté, le système relâche et réapplique la pression de freinage jusqu'à 15 fois par seconde pour maintenir l'adhérence. Chaque roue possède son propre capteur (4 au total).</p>
<p>Un capteur HS allume le <strong>voyant ABS</strong> (et souvent ESP) au tableau de bord. L'ABS est alors désactivé sur la roue concernée — le freinage reste fonctionnel mais sans assistance anti-blocage.</p>

<h2>Capteur ABS : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : filtrez parmi <strong>43 000 références</strong></li>
<li><strong>Position</strong> : avant gauche/droit, arrière gauche/droit — chaque capteur a sa longueur de câble</li>
<li><strong>Type</strong> : inductif (2 fils) ou actif/magnétorésistif (2-3 fils) — non interchangeables</li>
</ul>

<h2>Capteur ABS prix : de 15 € à 115 €</h2>
<p>Remplacement 30 min par capteur. Après pose, <strong>effacer le code défaut</strong> avec une valise OBD pour éteindre le voyant. Vérifier aussi le <a href="/pieces/roulement-de-roue">roulement de roue</a> (bague ABS intégrée sur certains véhicules).</p>
<p><a href="/reference-auto/capteur-abs">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Voyant ABS allumé : toujours le capteur ?</summary>
<p>Dans 60-70% des cas oui (capteur encrassé, câble coupé, entrefer trop grand). Autres causes : bague magnétique du roulement endommagée, calculateur ABS défaillant, connecteur oxydé. Diagnostic OBD pour identifier le capteur concerné.</p>
</details>$on_txt$,
    sg_title = 'Capteur ABS : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Capteur ABS : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Capteur ABS : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Capteur ABS. Sélectionnez votre véhicule pour la référence compatible. Expédié sous 24-48h.'
   WHERE g.sg_id = '54' AND g.sg_pg_id = '412';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Capteur ABS au meilleur prix',
    r1s_safe_table_rows = $on_txt$[{"element": "Position de la roue", "howToCheck": "Préciser la position exacte : avant gauche, avant droit, arrière gauche ou arrière droit"}, {"element": "Nombre de broches du connecteur", "howToCheck": "Compter les broches du connecteur d'origine — généralement 2 ou 3 broches selon le véhicule"}, {"element": "Longueur de câble", "howToCheck": "Vérifier la longueur du câble en cm — une longueur incorrecte empêche la connexion correcte"}, {"element": "Type de fixation", "howToCheck": "Identifier le type de fixation (vis, clip, bride) selon le modèle de véhicule"}]$on_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '412';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '54' AND g.sg_pg_id = '412' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '412' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '54' AND g.sg_pg_id = '412')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '412') THEN
    RAISE EXCEPTION 'mandat ON capteur_abs R1 (retour) : une autre colonne a changé';
  END IF;
END
$on_r1_retour$;
