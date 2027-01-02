-- =============================================================================
-- Retour arrière : 20270102_seo_r1_colonne_de_direction_texte_corrige_mandat_qy.sql
--              À la main, jamais automatique.
-- =============================================================================
-- ATTENTION, ANCIEN TEXTE DANGEREUX : ce retour remet des réponses sur le jeu et les bruits de la direction sans
--    arrêt ni remorquage, et des promesses de compatibilité et de prix. À lancer seulement avec l'accord de Marwane.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QY ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qy_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['5cdd8e57bc9814090f5c0d1aea85a13e'];
  c_apres   constant text := 'dad0057db37532fa63ed7cdfc2fec0ee';
  c_guide_avant constant text := '7be27b89372a564ce5d8fac9c22d4668';
  c_guide_apres constant text := '84db1cc6fa46a2d3e9ab974f6946be73';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QY colonne_direction R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qy_txt$<h2>Colonne de direction : variantes et montages</h2>
<p>Selon votre véhicule, le montage se décline en plusieurs versions : dimensions, position et spécifications varient d'un véhicule à l'autre — <a href="/reference-auto/colonne-de-direction">en savoir plus sur colonne de direction</a>.</p>

<h2>Pourquoi sélectionner votre véhicule ?</h2>
<ul>
<li>Un même modèle peut avoir plusieurs montages selon la motorisation et la finition</li>
<li>Une pièce incompatible ne pourra pas être montée ou ne fonctionnera pas correctement</li>
<li>Le sélecteur affiche uniquement les références compatibles</li>
</ul>

<h2>Trouvez votre véhicule rapidement</h2>
<p>Sélectionnez marque → modèle → motorisation. En cas de doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d'identifier la motorisation.</p>
<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/colonne-de-direction">Guide d'achat colonne de direction : comment choisir la bonne référence</a></p>
<p>🚨 <a href="/diagnostic-auto/bruit-colonne-de-direction">Bruit Colonne de direction : causes et diagnostic</a></p>$qy_txt$,
    sg_title = 'Colonne de direction : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Colonne de direction : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '95' AND g.sg_pg_id = '1211';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Colonne de direction au meilleur prix',
    r1s_equipementiers_line = '',
    r1s_safe_table_rows = $qy_txt$[{"element": "Compatibilité Colonne de direction avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Lemforder et TRW en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : cremailliere-de-direction et rotule-de-direction (usure souvent simultanée)"}]$qy_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qy_txt$[{"a": "Privilégiez l'OE ou l'échange standard. C'est une pièce de sécurité critique. Les copies peuvent avoir des jeux", "q": "Colonne de direction OE ou adaptable ?"}, {"a": "Jeu vertical ou latéral du volant, craquements en tournant, bruits de frottement, direction assistée qui grogne.", "q": "Comment savoir si ma colonne de direction est usée ?"}, {"a": "Pas de périodicité fixe. Durée de vie très longue (200 000+ km). Remplacement uniquement en cas de défaut avéré.", "q": "Tous les combien changer la colonne de direction ?"}, {"a": "Déconseillé. Opération complexe impliquant l'airbag et l'électronique. Nécessite calibrage sur véhicules récents.", "q": "Peut-on changer la colonne de direction soi-même ?"}, {"a": "Ne pas toucher au système sans débrancher la batterie (airbag). Faire recalibrer l'angle volant après intervention.", "q": "Quelle erreur éviter avec la colonne de direction ?"}]$qy_txt$::jsonb,
    r1s_micro_seo_block = $qy_txt$<p>Le Colonne de direction relier le volant a la cremailliere - Transmet la rotation du conducteur au système de direction. Pièce essentielle du système, son fonctionnement implique : relier, transmettre, connecter.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Lemforder, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Jeu important du volant vertical ou lateral ; Craquements ou bruits secs en tournant le volant ; Volant qui ne revient pas seul apres un virage. Identifiez le Colonne de direction adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qy_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Pièce technique critique',
    r1s_arg4_content = 'La colonne de direction est une pièce de sécurité. En cas de jeu ou bruit suspect, faites contrôler rapidement. Le remplacement nécessite souvent un calibrage électronique.'
   WHERE s.r1s_pg_id = '1211';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211') THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (retour) : une autre colonne a changé';
  END IF;
END
$qy_r1_retour$;
