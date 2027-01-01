-- =============================================================================
-- Retour arrière : 20270102_seo_r1_faisceau_d_allumage_texte_corrige_mandat_qo.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qo_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['333904b30bf81ad2049f60d0611216af'];
  c_apres   constant text := 'aac79e4ad67e75e5f560b46b2ebd76ba';
  c_guide_avant constant text := '53ef5dad92ae8bd197a26e9dafba48d5';
  c_guide_apres constant text := 'b0058d8089725a348b9f41596496196b';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QO faisceau_allumage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qo_txt$<h2>Faisceau d'allumage : la haute tension jusqu'aux bougies</h2>
<p>Le faisceau d'allumage (fils de bougies) transporte la haute tension (15 000 à 40 000V) de la bobine ou du distributeur jusqu'aux bougies d'allumage. Composé de fils isolés en silicone haute résistance, chaque fil est calibré en résistance (1 à 5 kΩ/m) pour limiter les interférences radio. Un faisceau défaillant provoque des <strong>ratés d'allumage</strong>, surtout par temps humide.</p>

<h2>Faisceau d'allumage prix : de 15 € à 80 € (jeu complet)</h2>
<p>Remplacement par jeu complet recommandé. Vérifier les <a href="/pieces/bougie-d-allumage">bougies</a> et la <a href="/pieces/bobine-d-allumage">bobine</a> en même temps. Remplacement simple (15-30 min).</p>
<p><a href="/reference-auto/faisceau-d-allumage">Fiche technique</a></p>$qo_txt$,
    sg_title = 'Faisceau d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Faisceau d''allumage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '80' AND g.sg_pg_id = '685';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Faisceau d''allumage au meilleur prix',
    r1s_safe_table_rows = $qo_txt$[{"element": "Compatibilité Faisceau d'allumage avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Bosch et Valeo en premium"}]$qo_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qo_txt$[{"a": "Les faisceaux OES (NGK, Bosch, Beru) sont fiables. Vérifiez la longueur et le type de connecteur. Évitez les copies", "q": "Faisceau d'allumage OE ou adaptable ?"}, {"a": "Ratés moteur à l'accélération, difficulté au démarrage, consommation excessive, arc électrique visible dans le", "q": "Comment savoir si mes faisceaux d'allumage sont HS ?"}, {"a": "Entre 60 000 et 100 000 km selon qualité. À vérifier si ratés moteur ou lors du changement des bougies.", "q": "Tous les combien changer les faisceaux d'allumage ?"}, {"a": "Oui, opération simple. Débrancher un par un pour ne pas mélanger l'ordre. Clipser fermement sur la bougie. 15", "q": "Peut-on changer les faisceaux d'allumage soi-même ?"}, {"a": "Ne pas tirer sur le câble mais sur le capuchon. Respecter l'ordre de branchement. Vérifier l'absence de fissures", "q": "Quelle erreur éviter avec les faisceaux d'allumage ?"}]$qo_txt$::jsonb,
    r1s_micro_seo_block = $qo_txt$<p>Le Faisceau d'allumage transmettre la haute tension de la bobine aux bougies d'allumage sans perte. Pièce essentielle du système, son fonctionnement implique : transmettre, conduire, acheminer.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Bosch, Valeo.</p>
<p>Cas d'usage typiques justifiant un remplacement : Rates moteur a l'accélération ou au ralenti ; Demarrage difficile surtout par temps humide ; Consommation de carburant anormalement elevee. Identifiez le Faisceau d'allumage adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qo_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Changer le jeu complet',
    r1s_arg4_content = 'Les faisceaux d''allumage vieillissent ensemble. Remplacez tous les câbles en même temps pour éviter les ratés et garantir une étincelle homogène sur tous les cylindres.'
   WHERE s.r1s_pg_id = '685';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685') THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (retour) : une autre colonne a changé';
  END IF;
END
$qo_r1_retour$;
