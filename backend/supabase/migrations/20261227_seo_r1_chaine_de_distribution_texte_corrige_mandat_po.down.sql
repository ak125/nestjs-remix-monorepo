-- =============================================================================
-- Retour arrière : 20261227_seo_r1_chaine_de_distribution_texte_corrige_mandat_po.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet ce qui était servi avant ce mandat.
-- GARDE : seulement si les champs sont ceux du mandat PO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $po_r1_retour$
DECLARE
  c_avant   constant text := '9b0eeb9a3584d9f8104cf1d4b4db35b0';
  c_apres   constant text := '158d52417ccc0020f29b2c1326003ba6';
  c_guide_avant constant text := '818f8554828ec9f00a04b943f779d302';
  c_guide_apres constant text := '68d50b2ff389d85e2bc07ad4dea9fbb2';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO chaine_de_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Chaîne de distribution : la synchronisation moteur durable</h2>
<p>La chaîne de distribution remplace la courroie sur certains moteurs pour synchroniser le vilebrequin et les arbres à cames. En <strong>acier trempé</strong>, elle est conçue pour durer la vie du moteur mais peut s'<strong>allonger</strong> (usure des maillons) après 150 000-250 000 km. Un allongement provoque un décalage de calage, un claquement à froid et potentiellement un saut de dent.</p>
<h2>Chaîne de distribution prix : de 20 € à 100 € (chaîne seule)</h2>
<p>Ne jamais remplacer seule — toujours le <a href="/pieces/kit-de-chaine-de-distribution">kit complet</a> (chaîne + tendeur + patins). Main-d'œuvre élevée (6-12h si chaîne côté boîte). Marques : <strong>INA, Febi, SKF</strong>.</p>
<p><a href="/reference-auto/chaine-de-distribution">Fiche technique</a></p>$po_txt$,
    sg_title = 'Chaîne de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Chaîne de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Chaîne de distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Chaîne de distribution. Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '93' AND g.sg_pg_id = '1123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Chaîne de distribution au meilleur prix',
    r1s_safe_table_rows = $po_txt$[{"element": "Compatibilité Chaîne de distribution avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Oui, contrairement aux idées reçues, la chaîne s'use et s'allonge. Sur certains moteurs (VAG TSI/TDI, BMW N47),", "q": "La chaîne de distribution doit-elle être changée ?"}, {"a": "Pas de kilométrage fixe, mais contrôle recommandé vers 150 000-200 000 km. Si bruit métallique au démarrage ou", "q": "Quand remplacer la chaîne ?"}, {"a": "Risqué. Une chaîne allongée décale le calage, ce qui peut endommager le moteur. En cas de rupture, les dégâts", "q": "Peut-on rouler avec une chaîne usée ?"}, {"a": "Ignorer le bruit de cliquetis au démarrage (signe d'usure). Ne pas remplacer les tendeurs et guides avec la chaîne.", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Bruit métallique au démarrage à froid qui disparaît → chaîne allongée / tendeur faible. Bruit permanent → chaîne", "q": "Comment faire un diagnostic rapide ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le Chaîne de distribution synchroniser la rotation de l'arbre a cames avec le vilebrequin de manière durable. Pièce essentielle du système, son fonctionnement implique : synchroniser, entrainer, transmettre.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Bruit de cliquetis métallique au demarrage a froid ; Claquement qui disparait apres quelques secondes ; Voyant moteur allume codes calage. Identifiez le Chaîne de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$po_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Chaîne vs courroie',
    r1s_arg4_content = 'La chaîne est plus robuste que la courroie mais pas éternelle. Elle s''allonge avec l''usure, décalant le calage. Sur certains moteurs (TSI, TDI), elle est connue pour ses faiblesses.'
   WHERE s.r1s_pg_id = '1123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123') THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$po_r1_retour$;
