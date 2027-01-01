-- =============================================================================
-- Retour arrière : 20261227_seo_r1_galet_enrouleur_accessoire_texte_corrige_mandat_pl.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PL ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pl_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['01728f38c59da90057bc7e5881fbe4e9'];
  c_apres   constant text := '2803281aece18c315febfea7cd60071c';
  c_guide_avant constant text := 'b9c8d6fa1d125637885bab74cd4ca083';
  c_guide_apres constant text := 'cd2ad2e5ddff753e0755b490f33405e9';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PL galet_enrouleur R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pl_txt$<h2>Galet enrouleur de courroie d'accessoire : le guidage de la courroie</h2>
<p>Le galet enrouleur guide le trajet de la courroie d'accessoire en maintenant son contact avec les différentes poulies (alternateur, climatisation, direction). Contrairement au galet tendeur qui ajuste la tension, l'enrouleur maintient simplement la courroie sur sa trajectoire. Son roulement à billes s'use avec le temps et le kilométrage.</p>

<h2>Galet enrouleur : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le galet est spécifique (diamètre, gorge lisse ou striée, fixation)</li>
<li><strong>Remplacement groupé</strong> : toujours remplacer avec la courroie et le galet tendeur (kit complet)</li>
</ul>

<h2>Marques : SKF, INA, Gates</h2>
<ul>
<li><strong>OE/OES (30-94 €)</strong> : SKF, INA (Schaeffler) — roulement étanche haute qualité.</li>
<li><strong>Équipementier (22-60 €)</strong> : Gates, Dayco.</li>
<li><strong>Adaptable (15-35 €)</strong> : Ridex.</li>
</ul>

<h2>Galet enrouleur prix : de 15 € à 94 €</h2>
<p>Un galet qui grogne détruit la courroie neuve. Remplacez toujours le <a href="/pieces/galet-tendeur-de-courroie-d-accessoire">galet tendeur</a> et la <a href="/pieces/courroie-d-accessoire">courroie</a> en même temps.</p>

<h2>Questions fréquentes</h2>
<details><summary>Galet enrouleur ou tendeur : quelle différence ?</summary>
<p>Le tendeur ajuste automatiquement la tension (ressort ou vérin). L'enrouleur guide simplement la courroie (pas de tension). Les deux ont un roulement qui s'use. Remplacement groupé recommandé.</p>
</details>$pl_txt$,
    sg_title = 'Galet enrouleur de courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet enrouleur de courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet enrouleur courroie accessoire : prix | AutoMecanik',
    sg_descrip_draft = 'Galet enrouleur courroie d''accessoire. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '44' AND g.sg_pg_id = '312';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Galet enrouleur de courroie d''accessoire au meilleur prix',
    r1s_safe_table_rows = $pl_txt$[{"element": "Compatibilité Galet enrouleur de courroie d'accessoire avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$pl_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pl_txt$[{"a": "Les galets OES (SKF, INA, Gates) sont fiables. Vérifiez le diamètre et le type de roulement.", "q": "Galet enrouleur OE ou adaptable ?"}, {"a": "Sifflement ou grondement au niveau de la courroie, jeu perceptible à la main, roulement rugueux.", "q": "Comment savoir si mon galet enrouleur est HS ?"}, {"a": "À chaque changement de courroie d'accessoire (60 000 à 100 000 km). Ne jamais réutiliser un ancien galet.", "q": "Tous les combien changer le galet enrouleur ?"}, {"a": "Oui, opération accessible. Détendre la courroie, dévisser le galet, monter le neuf. 30 min à 1h.", "q": "Peut-on changer le galet enrouleur soi-même ?"}, {"a": "Ne pas oublier de vérifier le tendeur aussi. Respecter le cheminement de la courroie. Vérifier l'alignement.", "q": "Quelle erreur éviter avec le galet enrouleur ?"}]$pl_txt$::jsonb,
    r1s_micro_seo_block = $pl_txt$<p>Le Galet enrouleur de courroie d'accessoire guide la courroie d'accessoire. Pièce essentielle du système, son fonctionnement implique : guider, enrouler, maintenir.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Courroie d accessoire visiblement usee ou fissuree ; Sifflement ou grondement au niveau de la courroie ; Perceptible faisant tourner galet main. Identifiez le Galet enrouleur de courroie d'accessoire adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pl_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Guidage de la courroie',
    r1s_arg4_content = 'L''enrouleur guide la courroie dans son circuit. S''il gripe ou a du jeu, la courroie peut dérailler ou s''user prématurément d''un côté.'
   WHERE s.r1s_pg_id = '312';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312') THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (retour) : une autre colonne a changé';
  END IF;
END
$pl_r1_retour$;
