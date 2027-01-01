-- =============================================================================
-- Retour arrière : 20270102_seo_r1_bougie_de_prechauffage_texte_corrige_mandat_qm.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QM ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qm_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['d3a66427e01700f76d8ce65cc1939ef6'];
  c_apres   constant text := 'dbdb41258f5d596366d6e0c107fc2354';
  c_guide_avant constant text := 'b483d6879ad4cbee69dc91c16a4419dc';
  c_guide_apres constant text := '90ab600ad8ffba74a74549dc6d258fa9';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QM bougie_prechauffage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qm_txt$<h2>Bougie de préchauffage : le démarrage à froid du diesel</h2>
<p>La bougie de préchauffage chauffe la chambre de combustion des moteurs diesel pour faciliter l'<strong>allumage du gazole à froid</strong>. Chaque cylindre possède sa bougie (4 à 6 selon le moteur). Le voyant de préchauffage au tableau de bord s'allume quelques secondes avant le démarrage — ce temps permet aux bougies d'atteindre 800 à 1000°C.</p>
<p>Des bougies défaillantes rendent le <strong>démarrage difficile par temps froid</strong>, provoquent des ratés et une fumée blanche à l'échappement pendant les premières minutes. Sur les diesels modernes, elles restent actives après le démarrage pour réduire les émissions.</p>

<h2>Bougie de préchauffage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la bougie est spécifique (longueur, filetage, voltage, type de chauffage)</li>
<li><strong>Type</strong> : standard (10-30 sec), rapide (4-7 sec), ou céramique (<2 sec, véhicules récents)</li>
<li><strong>Remplacement par jeu complet</strong> : toujours remplacer les 4 (ou 6) bougies en même temps</li>
</ul>

<h2>Marques : Bosch, NGK, Denso</h2>
<ul>
<li><strong>OE/OES (15-23 €/pièce)</strong> : Bosch Duraterm, NGK — temps de chauffe certifié, résistance calibrée.</li>
<li><strong>Équipementier (10-18 €/pièce)</strong> : Beru, Delphi — qualité reconnue.</li>
<li><strong>Adaptable (8-12 €/pièce)</strong> : Ridex — fonctionnel, durée de vie parfois moindre.</li>
</ul>

<h2>Bougie de préchauffage prix : de 8 € à 23 € par pièce</h2>
<p>Soit 32 à 92 € pour un jeu de 4. Remplacement simple (15-30 min) sauf si la bougie est grippée dans la culasse (risque de casse — extraction spéciale en garage). Pensez à appliquer de la <strong>graisse cuivrée</strong> sur le filetage neuf pour faciliter le prochain remplacement.</p>

<h2>Commander vos bougies de préchauffage — en stock</h2>
<ul>
<li><a href="/pieces/bobine-d-allumage">Bobine d'allumage</a> — équivalent pour moteur essence</li>
<li><a href="/reference-auto/bougie-de-prechauffage">Fiche technique bougie de préchauffage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Voyant préchauffage qui clignote : bougies ou autre ?</summary>
<p>Un voyant qui clignote (au lieu de s'allumer fixe puis s'éteindre) signale un défaut moteur détecté par le calculateur, pas forcément les bougies. Diagnostic OBD nécessaire. Les codes P0380-P0384 concernent spécifiquement le circuit de préchauffage.</p>
</details>$qm_txt$,
    sg_title = 'Bougie de préchauffage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bougie de préchauffage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '29' AND g.sg_pg_id = '243';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Bougie de préchauffage au meilleur prix',
    r1s_safe_table_rows = $qm_txt$[{"element": "Compatibilité Bougie de préchauffage avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Bosch et Valeo en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : bougie-d-allumage et bobine-d-allumage (usure souvent simultanée)"}]$qm_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qm_txt$[{"a": "Les bougies OES (Beru, Bosch, NGK) sont de qualité équivalente à l''OE. Vérifiez le type : crayon standard, céramique", "q": "Bougie de préchauffage OE ou adaptable ?"}, {"a": "Démarrage difficile à froid, voyant préchauffage anormal, test à l'ohmmètre (résistance infinie = bougie HS),", "q": "Comment savoir si mes bougies de préchauffage sont HS ?"}, {"a": "Entre 80 000 et 120 000 km selon type. Les bougies céramique durent plus longtemps. À vérifier tous les 60 000", "q": "Tous les combien changer les bougies de préchauffage ?"}, {"a": "Oui mais attention au grippage. Démonter moteur chaud, utiliser un dégrippant, ne pas forcer. Risque de casse", "q": "Peut-on changer les bougies de préchauffage soi-même ?"}, {"a": "Ne jamais forcer une bougie grippée. Utiliser le bon couple de serrage. Changer les 4 même si une seule est HS.", "q": "Quelle erreur éviter avec les bougies de préchauffage ?"}]$qm_txt$::jsonb,
    r1s_micro_seo_block = $qm_txt$<p>Le Bougie de préchauffage chauffer la chambre de combustion a froid pour faciliter le demarrage diesel - N'agit qu'au demarrage. Pièce essentielle du système, son fonctionnement implique : chauffer, prechauffer, rechauffer.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Bosch, Valeo.</p>
<p>Cas d'usage typiques justifiant un remplacement : Demarrage long ou difficile par temps froid ; Voyant prechauffage allume plus reste ; Fumee blanche au demarrage qui persiste. Identifiez le Bougie de préchauffage adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qm_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '243';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '29' AND g.sg_pg_id = '243')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '243') THEN
    RAISE EXCEPTION 'mandat QM bougie_prechauffage R1 (retour) : une autre colonne a changé';
  END IF;
END
$qm_r1_retour$;
