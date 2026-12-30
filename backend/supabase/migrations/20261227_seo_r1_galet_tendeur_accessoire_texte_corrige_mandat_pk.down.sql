-- =============================================================================
-- Retour arrière : 20261227_seo_r1_galet_tendeur_accessoire_texte_corrige_mandat_pk.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PK ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pk_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['d641afbcc00736d7781cfe617b246e98'];
  c_apres   constant text := 'b2b5fd946c2d351bcdc71abd28763740';
  c_guide_avant constant text := '439dad78d049b560b39c27beebf4fe3f';
  c_guide_apres constant text := '7575ed64c1c2f2ca1999dc5754e3d04a';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PK galet_tendeur R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pk_txt$<h2>Galet tendeur de courroie d'accessoire : la tension juste pour la courroie</h2>
<p>Le galet tendeur maintient la <strong>tension optimale</strong> de la courroie d'accessoire tout au long de sa durée de vie. Équipé d'un ressort ou d'un vérin, il compense automatiquement l'allongement de la courroie. Sans tension correcte, la courroie patine (sifflement, perte de charge alternateur) ou se détend (risque de sortie de poulie).</p>

<h2>Galet tendeur : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le galet est spécifique au moteur (diamètre, type de fixation, ressort intégré ou non)</li>
<li><strong>Remplacement avec la courroie</strong> : toujours remplacer le galet tendeur en même temps que la courroie d'accessoire</li>
</ul>

<h2>Marques : SKF, INA, Gates</h2>
<ul>
<li><strong>OE/OES (30-84 €)</strong> : SKF, INA (Schaeffler) — roulement de précision, ressort calibré.</li>
<li><strong>Équipementier (20-50 €)</strong> : Gates, Dayco — pièces de qualité.</li>
<li><strong>Adaptable (15-30 €)</strong> : Ridex — roulement correct mais ressort parfois moins durable.</li>
</ul>

<h2>Galet tendeur prix : de 15 € à 84 €</h2>
<p>Pièce peu coûteuse mais critique. Un galet fatigué détruit la courroie neuve en quelques milliers de km. Remplacez toujours le <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur</a> en même temps. <a href="/pieces/courroie-d-accessoire">Courroie d'accessoire</a> — commander le kit complet.</p>

<h2>Questions fréquentes</h2>
<details><summary>Galet tendeur qui grogne : danger ?</summary>
<p>Un bruit de roulement en provenance du galet indique un roulement usé. Risque : blocage du galet → casse de la courroie → perte immédiate de l'alternateur, direction assistée et climatisation. Remplacement urgent.</p>
</details>$pk_txt$,
    sg_title = 'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet tendeur courroie accessoire : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Galet tendeur courroie d''accessoire. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '43' AND g.sg_pg_id = '310';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Galet tendeur de courroie d''accessoire au meilleur prix',
    r1s_safe_table_rows = $pk_txt$[{"element": "Type de tendeur", "howToCheck": "Tendeur automatique à ressort (véhicules modernes) ou tendeur manuel — vérifier via la référence OE de votre véhicule"}, {"element": "Compatibilité marque/modèle/année", "howToCheck": "Utiliser le sélecteur véhicule avec immatriculation pour confirmer la référence exacte"}, {"element": "Équipementier", "howToCheck": "Gates et Continental/Contitech en premium, SKF et INA en OES — choisir selon budget"}, {"element": "Position de montage", "howToCheck": "Vérifier que la référence correspond bien au galet tendeur (pas au galet enrouleur ou galet intermédiaire du même système)"}]$pk_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pk_txt$[{"a": "Vérifiez s'il bouge librement (ressort interne). Un tendeur bloqué ne compense plus l'usure de la courroie. Bruit", "q": "Comment savoir si le tendeur est HS ?"}, {"a": "Oui si la courroie est récente. Mais généralement, on change les deux ensemble car l'accès est le même.", "q": "Peut-on changer le galet sans la courroie ?"}, {"a": "La plupart des véhicules modernes ont un tendeur automatique à ressort. Les anciens ont un tendeur manuel à régler.", "q": "Tendeur manuel ou automatique ?"}, {"a": "Forcer sur un tendeur automatique. Mal positionner le tendeur au remontage. Ignorer le bruit de roulement.", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Tendeur qui ne bouge pas → ressort cassé ou galet grippé. Bruit de roulement → galet à changer. Courroie détendue", "q": "Comment faire un diagnostic rapide ?"}]$pk_txt$::jsonb,
    r1s_micro_seo_block = $pk_txt$<p>Le Galet tendeur de courroie d'accessoire maintient la tension de la courroie d'accessoire. Pièce essentielle du système, son fonctionnement implique : tendre, maintenir, guider.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Sifflement de la courroie ; Bruit de roulement cote accessoires ; Courroie qui patine temoin batterie. Identifiez le Galet tendeur de courroie d'accessoire adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pk_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '310';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310') THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (retour) : une autre colonne a changé';
  END IF;
END
$pk_r1_retour$;
