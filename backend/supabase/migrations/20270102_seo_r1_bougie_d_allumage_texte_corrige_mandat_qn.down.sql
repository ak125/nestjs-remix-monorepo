-- =============================================================================
-- Retour arrière : 20270102_seo_r1_bougie_d_allumage_texte_corrige_mandat_qn.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QN ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qn_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['4e29c77f6e854980515629d5c009e570'];
  c_apres   constant text := 'e5c8726eef87b65d3775029f8e689f65';
  c_guide_avant constant text := '3441174d6e995a922a93dbde2d3b4919';
  c_guide_apres constant text := '7eda8d59d1bde53f581660608e099fb8';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QN bougie_allumage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qn_txt$<h2>Bougie d'allumage : l'étincelle qui enflamme le mélange</h2>
<p>La bougie d'allumage génère l'<strong>étincelle électrique</strong> qui enflamme le mélange air-carburant dans les moteurs essence. Chaque cylindre possède sa bougie (4 à 6 par moteur). L'écartement des électrodes, le type de matériau (nickel, platine, iridium) et l'indice thermique sont spécifiques au moteur. Des bougies usées augmentent la consommation, réduisent la puissance et polluent davantage.</p>

<h2>Bougie d'allumage prix : de 3 € à 15 € par bougie</h2>
<ul>
<li><strong>Nickel standard</strong> : 3 à 6 € — remplacement tous les 30 000 km</li>
<li><strong>Platine/Iridium</strong> : 8 à 15 € — remplacement tous les 60 000 à 100 000 km</li>
</ul>
<p>Remplacement par jeu complet. 15-30 min. Serrage au <strong>couple</strong> obligatoire (risque de casse dans la culasse). Marques : <strong>NGK, Denso, Bosch, Champion</strong>.</p>
<p><a href="/pieces/bobine-d-allumage">Bobine d'allumage</a> · <a href="/reference-auto/bougie-d-allumage">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Nickel, platine ou iridium : lequel choisir ?</summary>
<p>Respectez le type d'origine. Les bougies platine/iridium durent 2-3x plus longtemps mais coûtent 2-3x plus cher. Ne pas "downgrader" d'iridium vers nickel si le constructeur préconise l'iridium — l'intervalle de remplacement serait trop court.</p>
</details>$qn_txt$,
    sg_title = 'Bougie d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bougie d''allumage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '81' AND g.sg_pg_id = '686';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Bougie d''allumage au meilleur prix',
    r1s_safe_table_rows = $qn_txt$[{"element": "Type d'électrode (nickel, iridium, platine)", "howToCheck": "Respecter le type préconisé par le constructeur — iridium ou platine si long intervalle de révision"}, {"element": "Écartement de l'électrode", "howToCheck": "Vérifier l'écartement en mm indiqué dans les spécifications constructeur ou sur la référence OE"}, {"element": "Référence OE ou équivalence constructeur", "howToCheck": "Commander par référence OE ou en sélectionnant marque, modèle et année du véhicule"}, {"element": "Moteur essence uniquement", "howToCheck": "La bougie d'allumage est réservée aux moteurs essence — vérifier le type de motorisation avant de commander"}]$qn_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qn_txt$[{"a": "L'iridium dure 2x plus longtemps et offre une meilleure étincelle. Plus chère mais rentable sur la durée. Respectez", "q": "Bougie d'allumage standard ou iridium ?"}, {"a": "Démarrage difficile, ratés moteur, surconsommation, électrode usée ou encrassée visible au démontage, écartement", "q": "Comment savoir si mes bougies d'allumage sont usées ?"}, {"a": "Standard : 30 000 à 45 000 km. Iridium/Platine : 60 000 à 100 000 km. Vérifier l''écartement tous les 20 000", "q": "Tous les combien changer les bougies d'allumage ?"}, {"a": "Oui, avec une clé à bougie adaptée. Visser à la main d'abord pour éviter de foirer le filetage. Serrage au couple", "q": "Peut-on changer les bougies d'allumage soi-même ?"}, {"a": "Ne pas serrer trop fort (casse la porcelaine). Vérifier l'écartement avant montage. Ne pas mettre de graisse sur", "q": "Quelle erreur éviter avec les bougies d'allumage ?"}]$qn_txt$::jsonb,
    r1s_micro_seo_block = $qn_txt$<p>Pièce essentielle du système, son fonctionnement implique : produire une etincelle, enflammer, allumer le melange.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>Identifiez le Bougie d'allumage adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qn_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '686';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686') THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (retour) : une autre colonne a changé';
  END IF;
END
$qn_r1_retour$;
