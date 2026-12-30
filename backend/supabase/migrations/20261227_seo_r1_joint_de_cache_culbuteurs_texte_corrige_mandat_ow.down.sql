-- =============================================================================
-- Retour arrière : 20261227_seo_r1_joint_de_cache_culbuteurs_texte_corrige_mandat_ow.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OW ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ow_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['5411aa40f75f78b002fcd835365a91a0'];
  c_apres   constant text := '329fa0fa35311972c664ff567de83fc0';
  c_guide_avant constant text := '4fcd09bf585beab3a7ddaed602c37ef9';
  c_guide_apres constant text := '33750f470ddf4806730ca549f54927fe';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OW joint_de_cache_culbuteurs R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ow_txt$<h2>Joint de cache-culbuteurs : l'étanchéité du haut moteur</h2>
<p>Le joint de cache-culbuteurs (ou joint de couvre-culasse) assure l'étanchéité entre le couvercle de culasse et la culasse. Il empêche les fuites d'huile moteur au niveau du haut moteur. Fabriqué en <strong>caoutchouc</strong>, <strong>liège-caoutchouc</strong> ou <strong>silicone</strong>, il se durcit et se fissure avec le temps et les cycles thermiques.</p>
<p>Une fuite au cache-culbuteurs est l'une des fuites d'huile les plus fréquentes sur les véhicules de plus de 8 ans. Visible par des traces d'huile sur le côté du moteur ou une odeur de brûlé (huile qui coule sur l'échappement).</p>

<h2>Joint de cache-culbuteurs : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le joint est spécifique au moteur (forme, épaisseur, matériau)</li>
<li><strong>Kit complet</strong> : certains kits incluent les joints de bougies (rondelles d'étanchéité des puits de bougie)</li>
</ul>

<h2>Marques : Elring, Victor Reinz, Ajusa</h2>
<ul>
<li><strong>OE/OES (15-53 €)</strong> : Elring, Victor Reinz (Dana) — les deux leaders mondiaux de la jointerie moteur.</li>
<li><strong>Équipementier (8-30 €)</strong> : Ajusa, Febi — qualité fiable.</li>
<li><strong>Adaptable (4-15 €)</strong> : Ridex — fonctionnel pour les joints simples.</li>
</ul>

<h2>Joint de cache-culbuteurs prix : de 4 € à 53 €</h2>
<p>Pièce peu coûteuse. Remplacement 30 min à 1h (dépose du couvercle). <strong>Nettoyer soigneusement</strong> les surfaces d'appui avant de poser le nouveau joint. Serrer au couple préconisé pour éviter la déformation du couvercle.</p>

<h2>Commander votre joint de cache-culbuteurs — en stock</h2>
<ul>
<li><a href="/pieces/joint-de-culasse">Joint de culasse</a> — à ne pas confondre (intervention beaucoup plus lourde)</li>
<li><a href="/reference-auto/joint-de-cache-culbuteurs">Fiche technique</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Fuite d'huile au cache-culbuteurs : grave ?</summary>
<p>Pas de danger immédiat mais l'huile coule sur l'échappement (odeur, risque à long terme), le niveau baisse et la saleté s'accumule. Pièce peu coûteuse (4-53 €), autant la remplacer rapidement.</p>
</details>$ow_txt$,
    sg_title = 'Joint de cache culbuteurs : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Joint de cache culbuteurs : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Joint de cache-culbuteurs : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Joint de cache-culbuteurs. Elring. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '48' AND g.sg_pg_id = '321';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Joint de cache culbuteurs au meilleur prix',
    r1s_safe_table_rows = $ow_txt$[{"element": "Compatibilité Joint de cache culbuteurs avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Elring et Victor Reinz en premium"}]$ow_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ow_txt$[{"a": "Les adaptables de qualité (Elring, Victor Reinz, Corteco) sont fiables. Vérifiez que le joint inclut les joints", "q": "Joint de cache culbuteurs OE ou adaptable ?"}, {"a": "Traces d'huile sur le côté du moteur, odeur d'huile brûlée, huile sur le collecteur d'échappement, suintement", "q": "Comment savoir si le joint de cache culbuteurs fuit ?"}, {"a": "Tous les 100 000 à 150 000 km en préventif, ou dès l'apparition d'une fuite. Le joint durcit avec le temps.", "q": "Tous les combien changer le joint de cache culbuteurs ?"}, {"a": "Oui, opération accessible. Déposer le couvre-culasse (quelques vis), nettoyer, poser le joint neuf. Compter 1", "q": "Peut-on changer le joint de cache culbuteurs soi-même ?"}, {"a": "Ne pas forcer le serrage. Respecter l'ordre et le couple de serrage. Vérifier l'état des joints de bougies si", "q": "Quelle erreur éviter avec le joint de cache culbuteurs ?"}]$ow_txt$::jsonb,
    r1s_micro_seo_block = $ow_txt$<p>Le Joint de cache culbuteurs assurer l'étanchéité du couvre-culasse pour eviter les fuites d'huile. Pièce essentielle du système, son fonctionnement implique : assurer l'étanchéité, empecher les fuites, separer les fluides.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Elring, Victor Reinz.</p>
<p>Cas d'usage typiques justifiant un remplacement : Traces d huile sur le cote du moteur ; Odeur d huile brulee au ralenti ; Huile fumante sur le collecteur d échappement. Identifiez le Joint de cache culbuteurs adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$ow_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Fuite fréquente et visible',
    r1s_arg4_content = 'C''est l''une des fuites les plus courantes sur les moteurs à kilométrage élevé. Le joint durcit avec le temps et la chaleur. Facile à remplacer sur la plupart des moteurs.'
   WHERE s.r1s_pg_id = '321';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '48' AND g.sg_pg_id = '321')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '321') THEN
    RAISE EXCEPTION 'mandat OW joint_de_cache_culbuteurs R1 (retour) : une autre colonne a changé';
  END IF;
END
$ow_r1_retour$;
