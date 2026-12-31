-- =============================================================================
-- Retour arrière : 20261227_seo_r1_interrupteur_des_feux_de_freins_texte_corrige_mandat_oo.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $oo_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['2223160f716b2f75560e3c75553c4db8'];
  c_apres   constant text := '46b22954ee7b6ceeb227d3e38bc32fc3';
  c_guide_avant constant text := '957c474c82f565c3bcd7e5437b2afae2';
  c_guide_apres constant text := '8cae5f68456cb6fa8b2d97d886cb02e1';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OO contacteur_de_feux_stop R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oo_txt$<h2>Interrupteur des feux de freins : le stop qui s'allume quand vous freinez</h2>
<p>L'interrupteur des feux de freins (ou contacteur de stop) est un capteur fixé derrière la pédale de frein qui <strong>allume les feux stop</strong> quand vous appuyez sur la pédale. Sur les véhicules modernes, il informe aussi le calculateur moteur (coupure de l'injection au freinage) et l'ESP. Un interrupteur défaillant provoque des feux stop allumés en permanence, éteints au freinage, ou un démarrage impossible (véhicule qui ne reconnaît pas l'appui pédale de frein).</p>
<h2>Interrupteur feux de freins prix : de 8 € à 21 €</h2>
<p>Remplacement très simple (10 min, clip derrière la pédale). Pas d'outil spécial. Si les feux stop restent allumés → le contacteur colle en position fermée → risque de vider la batterie.</p>
<p><a href="/reference-auto/interrupteur-des-feux-de-freins">Fiche technique</a></p>$oo_txt$,
    sg_title = 'Interrupteur des feux de freins : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Interrupteur des feux de freins : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Interrupteur feux de freins : prix | AutoMecanik',
    sg_descrip_draft = 'Interrupteur feux de freins. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '84' AND g.sg_pg_id = '806';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Interrupteur des feux de freins au meilleur prix',
    r1s_safe_table_rows = $oo_txt$[{"element": "Compatibilité Interrupteur des feux de freins avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$oo_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $oo_txt$[{"a": "Les interrupteurs adaptables fonctionnent bien pour un usage standard. L'OE est recommandé sur véhicules récents", "q": "Interrupteur feux stop OE ou adaptable ?"}, {"a": "Feux stop qui restent allumés en permanence, ou qui ne s'allument plus du tout. Le régulateur de vitesse peut", "q": "Comment savoir si mon interrupteur de feux stop est HS ?"}, {"a": "Oui avec un multimètre. Vérifiez la continuité quand la pédale est enfoncée. Ou observez les feux stop pendant", "q": "Peut-on tester l'interrupteur de feux stop ?"}, {"a": "Oui, très simple. Accès sous le tableau de bord, derrière la pédale de frein. Quart de tour pour déverrouiller.", "q": "Peut-on changer l'interrupteur de feux stop soi-même ?"}, {"a": "Vérifier le réglage après montage (feux doivent s'allumer dès le début de course pédale). Attention au sens de", "q": "Quelle erreur éviter avec l'interrupteur de feux stop ?"}]$oo_txt$::jsonb,
    r1s_micro_seo_block = $oo_txt$<p>Le Interrupteur des feux de freins détecté l'appui sur la pedale de frein pour activer les feux stop. Pièce essentielle du système, son fonctionnement implique : détecter, signaler, activer.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-de-freinage-voisine (Verifier la référence exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage.).</p>
<p>Équipementiers reconnus pour cette gamme : Brembo, ATE, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Feux stop qui restent allumes moteur eteint ; Feux stop qui ne s allument plus du tout ; Regulateur de vitesse qui ne fonctionne plus. Identifiez le Interrupteur des feux de freins adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$oo_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'L''interrupteur de feux stop est spécifique à chaque véhicule et à sa pédale de frein. Sélectionnez votre modèle pour obtenir la référence exacte.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nos interrupteurs sont neufs et compatibles avec l''électronique de votre véhicule. Ils garantissent un allumage fiable des feux stop et le bon fonctionnement du régulateur de vitesse.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'L''interrupteur de feux stop coûte entre 10 € et 30 €. Une pièce peu coûteuse mais essentielle pour la sécurité des usagers derrière vous.',
    r1s_arg4_title = 'Vérifiez le réglage',
    r1s_arg4_content = $oo_txt$Certains contacteurs sont auto-ajustables, d'autres nécessitent un réglage précis. Un mauvais réglage = feux stop permanents ou jamais allumés. Consultez la procédure constructeur pour votre véhicule.$oo_txt$
   WHERE s.r1s_pg_id = '806';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806') THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (retour) : une autre colonne a changé';
  END IF;
END
$oo_r1_retour$;
