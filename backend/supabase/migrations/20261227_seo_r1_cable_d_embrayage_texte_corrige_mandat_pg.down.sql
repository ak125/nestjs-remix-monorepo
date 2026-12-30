-- =============================================================================
-- Retour arrière : 20261227_seo_r1_cable_d_embrayage_texte_corrige_mandat_pg.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PG ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pg_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['0e316884473a9c0906744ad73bc20fba'];
  c_apres   constant text := 'd3dc8262f06373fcc919b0719b7c681e';
  c_guide_avant constant text := 'c909a685f0aa0c99a45d99749302441e';
  c_guide_apres constant text := '349437daf038945ca6d7cef5ef93c58f';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PG cable_embrayage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pg_txt$<h2>Câble d'embrayage : la commande mécanique de la pédale</h2>
<p>Le câble d'embrayage relie la pédale d'embrayage à la fourchette de débrayage sur la boîte de vitesses. Quand vous appuyez sur la pédale, le câble tire la fourchette qui pousse la butée. C'est le système de commande le plus simple, utilisé sur les véhicules sans commande hydraulique (citadines, véhicules anciens).</p>
<p>Un câble usé ou grippé rend la pédale <strong>dure ou irrégulière</strong>. Un câble cassé = impossibilité totale de débrayer (immobilisation). Le câble s'étire avec le temps, nécessitant un réglage de garde périodique.</p>

<h2>Câble d'embrayage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le câble est spécifique (longueur, embouts, réglage auto ou manuel)</li>
<li><strong>Type</strong> : à réglage automatique (rattrapeur intégré) ou manuel (vis de réglage)</li>
</ul>

<h2>Câble d'embrayage prix : de 8 € à 102 €</h2>
<ul>
<li><strong>Câble standard</strong> : 8 à 40 € — la majorité des citadines</li>
<li><strong>Câble avec rattrapeur automatique</strong> : 30 à 102 € — mécanisme d'auto-réglage intégré</li>
</ul>
<p>Remplacement 30 min à 1h. Après pose, <strong>régler la garde</strong> (jeu de la pédale en haut de course). Le réglage incorrect provoque un embrayage qui patine ou qui broute.</p>

<h2>Commander votre câble d'embrayage — en stock</h2>
<ul>
<li><a href="/pieces/kit-d-embrayage">Kit d'embrayage</a> — si le problème va au-delà du câble</li>
<li><a href="/reference-auto/cable-d-embrayage">Fiche technique câble d'embrayage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Pédale d'embrayage dure : câble ou autre ?</summary>
<p>Sur véhicule à câble : câble grippé, effiloché ou mal réglé. Lubrifier d'abord le câble (spray silicone dans la gaine). Si ça ne s'améliore pas : remplacement. Sur véhicule hydraulique : pas de câble, vérifier émetteur/récepteur.</p>
</details>$pg_txt$,
    sg_title = 'Câble d''embrayage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Câble d''embrayage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Câble d''embrayage : prix, compatibilité | AutoMecanik',
    sg_descrip_draft = 'Câble d''embrayage. Sélectionnez votre véhicule pour la référence compatible. Expédié sous 24-48h.'
   WHERE g.sg_id = '69' AND g.sg_pg_id = '478';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Câble d''embrayage au meilleur prix',
    r1s_safe_table_rows = $pg_txt$[{"element": "Compatibilité Câble d'embrayage avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "LuK et Sachs en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : kit-d-embrayage et butee-d-embrayage (usure souvent simultanée)"}, {"element": "Distinction avec pièce d'embrayage voisine", "howToCheck": "Le système d'embrayage comporte plusieurs pièces (disque, mécanisme, butée, émetteur, récepteur). Vérifier laquelle est défectueuse."}]$pg_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pg_txt$[{"a": "Les câbles OES (Cofle, TRW) sont fiables. Vérifiez la longueur exacte et le type d'embouts (rotule, chape). Un", "q": "Câble d'embrayage OE ou adaptable ?"}, {"a": "Pédale dure ou point de patinage très haut, craquement en appuyant sur la pédale, câble effiloché visible, embrayage", "q": "Comment savoir si mon câble d'embrayage est usé ?"}, {"a": "Contrôle du jeu tous les 30 000 km. Le câble s'étire naturellement. Quand le réglage est en butée, il faut le", "q": "Tous les combien régler le câble d'embrayage ?"}, {"a": "Oui, opération accessible. Déconnecter côté pédale et côté fourchette, passer le nouveau câble, régler le jeu.", "q": "Peut-on changer le câble d'embrayage soi-même ?"}, {"a": "Ne pas forcer si le câble est coincé. Graisser les gaines. Vérifier l'état de la fourchette et de la rotule. Bien", "q": "Quelle erreur éviter avec le câble d'embrayage ?"}]$pg_txt$::jsonb,
    r1s_micro_seo_block = $pg_txt$<p>Le Câble d'embrayage transmettre l'effort mécanique de la pédale vers la fourchette. Pièce essentielle du système, son fonctionnement implique : transmettre l'effort, tirer, pousser.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-d-embrayage-voisine (Le système d embrayage comporte plusieurs pieces (disque, mecanisme, butee, emetteur, recepteur). Verifier laquelle est defectueuse.).</p>
<p>Équipementiers reconnus pour cette gamme : LuK, Sachs.</p>
<p>Cas d'usage typiques justifiant un remplacement : Pedale d embrayage dure ou difficile a enfoncer ; Point de patinage tres haut ou tres bas ; Craquement ou grincement en appuyant sur la pedale. Identifiez le Câble d'embrayage adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pg_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '478';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478') THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (retour) : une autre colonne a changé';
  END IF;
END
$pg_r1_retour$;
