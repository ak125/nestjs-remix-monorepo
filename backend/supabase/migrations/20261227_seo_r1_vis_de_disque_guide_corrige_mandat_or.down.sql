-- =============================================================================
-- Retour arrière : 20261227_seo_r1_vis_de_disque_guide_corrige_mandat_or.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet ce qui était servi avant ce mandat.
-- GARDE : seulement si les champs sont ceux du mandat OR ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $or_r1_retour$
DECLARE
  c_guide_avant constant text := '9a61fd5a58944d5de34945cdc670f714';
  c_guide_apres constant text := '0093dbdf796984b58190470814887d25';
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54' FOR UPDATE;

  IF v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OR vis_de_disque R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (retour) : guide (%) inattendu ; rien n''est écrit', v_guide;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Vis de disque au meilleur prix',
    r1s_safe_table_rows = $or_txt$[{"element": "Compatibilité Vis de disque avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$or_txt$::jsonb,
    r1s_faq = $or_txt$[{"a": "Elles maintiennent le disque en place pendant le montage. Une fois la roue serrée, les écrous de roue assurent", "q": "Les vis de disque sont-elles indispensables ?"}, {"a": "Dégrippant, chaleur localisée, embout à frapper. En dernier recours : perçage et extraction. Prévoyez des vis", "q": "Comment retirer une vis grippée ?"}, {"a": "Selon constructeur : certains préconisent du frein-filet (Loctite bleu), d''autres de la graisse cuivrée. Consultez", "q": "Faut-il graisser ou freiner les vis ?"}, {"a": "Forcer une vis Torx/Allen grippée sans outil → tête foirée. Oublier de nettoyer l'empreinte → l'embout ripe.", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Vis déjà arrondie/rouillée → prévoir vis neuves + embout neuf + dégrippant. Si elle casse : extraction/perçage", "q": "Comment faire un diagnostic rapide ?"}]$or_txt$::jsonb,
    r1s_micro_seo_block = $or_txt$<p>Le Vis de disque fixer le disque de frein sur le moyeu de roue. Pièce essentielle du système, son fonctionnement implique : fixer, maintenir, bloquer.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-de-freinage-voisine (Verifier la référence exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage.).</p>
<p>Équipementiers reconnus pour cette gamme : Brembo, ATE, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Vis grippee impossible a devisser ; Tete de vis arrondie ou endommagee ; Vis rouillee visible à travers la jante. Identifiez le Vis de disque adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$or_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '54';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54') THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (retour) : une autre colonne a changé';
  END IF;
END
$or_r1_retour$;
