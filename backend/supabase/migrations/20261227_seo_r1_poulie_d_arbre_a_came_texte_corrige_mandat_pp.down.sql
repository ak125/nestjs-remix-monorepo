-- =============================================================================
-- Retour arrière : 20261227_seo_r1_poulie_d_arbre_a_came_texte_corrige_mandat_pp.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PP ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pp_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['9f4e35cdcf3a95880e6806c778406170'];
  c_apres   constant text := 'b301f1345a3d03460b47ba0bc39eea3c';
  c_guide_avant constant text := '4e10682158ef636937b61bc36a5d27ca';
  c_guide_apres constant text := '5a2ca0c259dc2973bb2dad6c3bdd46f6';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PP poulie_arbre_a_came R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pp_txt$<h2>Poulie d'arbre à cames : variantes et montages</h2>
<p>Selon votre véhicule, le montage se décline en plusieurs versions : dimensions, position et spécifications varient d'un véhicule à l'autre — <a href="/reference-auto/poulie-d-arbre-a-came">en savoir plus sur poulie d'arbre à cames</a>.</p>

<h2>Pourquoi sélectionner votre véhicule ?</h2>
<ul>
<li>Un même modèle peut avoir plusieurs montages selon la motorisation et la finition</li>
<li>Une pièce incompatible ne pourra pas être montée ou ne fonctionnera pas correctement</li>
<li>Le sélecteur affiche uniquement les références compatibles</li>
</ul>

<h2>Trouvez votre véhicule rapidement</h2>
<p>Sélectionnez marque → modèle → motorisation. En cas de doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d'identifier la motorisation.</p>
<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/poulie-d-arbre-a-came">Guide d'achat poulie d'arbre à cames : comment choisir la bonne référence</a></p>
<p>🚨 <a href="/diagnostic-auto/bruit-poulie-d-arbre-a-came">Bruit Poulie d'arbre à cames : causes et diagnostic</a></p>$pp_txt$,
    sg_title = 'Poulie d''arbre à came : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Poulie d''arbre à cames : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '91' AND g.sg_pg_id = '1067';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Poulie d''arbre à came au meilleur prix',
    r1s_safe_table_rows = $pp_txt$[{"element": "Compatibilité Poulie d'arbre à came avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$pp_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pp_txt$[{"a": "Privilégiez l'OE ou le kit distribution complet. C'est une pièce critique pour le calage moteur.", "q": "Poulie d'arbre à came OE ou adaptable ?"}, {"a": "Bruit de claquement moteur, calage distribution décalé, perte de puissance, moteur qui cale.", "q": "Comment savoir si ma poulie d'arbre à came est HS ?"}, {"a": "À chaque remplacement du kit de distribution (80 000 à 120 000 km selon véhicule). Jamais seule.", "q": "Tous les combien changer la poulie d'arbre à came ?"}, {"a": "Déconseillé sans expérience. Nécessite de caler la distribution. Erreur = destruction moteur.", "q": "Peut-on changer la poulie d'arbre à came soi-même ?"}, {"a": "Ne jamais réutiliser une poulie usée. Respecter les repères de calage. Serrer au couple exact.", "q": "Quelle erreur éviter avec la poulie d'arbre à came ?"}]$pp_txt$::jsonb,
    r1s_micro_seo_block = $pp_txt$<p>Le Poulie d'arbre à came entrainer l'arbre a cames en synchronisation avec le vilebrequin. Pièce essentielle du système, son fonctionnement implique : entrainer, synchroniser, transmettre.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Bruit de claquement au niveau de la culasse ; Perte de puissance progressive ; Moteur qui cale au ralenti. Identifiez le Poulie d'arbre à came adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pp_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Calage moteur précis',
    r1s_arg4_content = 'La poulie d''arbre à came synchronise la distribution. Son remplacement doit être fait avec le kit complet pour garantir le calage.'
   WHERE s.r1s_pg_id = '1067';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067') THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (retour) : une autre colonne a changé';
  END IF;
END
$pp_r1_retour$;
