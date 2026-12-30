-- =============================================================================
-- Retour arrière : 20261227_seo_r1_courroie_distribution_texte_corrige_mandat_pn.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PN ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pn_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['5607a39638c5f85155d3a5881da24df6'];
  c_apres   constant text := '1b2b5bfd093db50114ca33e70789ac52';
  c_guide_avant constant text := 'bdd1f724578788b5d13e8b44eaf0721d';
  c_guide_apres constant text := 'db6e70051ca257539d4f422059b81780';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PN courroie_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pn_txt$<h2>Courroie de distribution : la synchronisation vitale du moteur</h2>
<p>La courroie de distribution synchronise la rotation du <strong>vilebrequin et des arbres à cames</strong> pour coordonner l'ouverture des soupapes avec le mouvement des pistons. En caoutchouc cranté haute résistance, elle tourne en permanence à la moitié du régime moteur. Sa rupture sur un moteur à interférence provoque la collision pistons/soupapes = <strong>casse moteur irréparable</strong>.</p>
<p>La courroie seule se remplace rarement — le <a href="/pieces/kit-de-distribution">kit de distribution complet</a> (courroie + galets + pompe à eau) est recommandé. Intervalle : <strong>60 000 à 120 000 km ou 5 à 10 ans</strong>.</p>

<h2>Courroie de distribution prix : de 19 € à 38 € (courroie seule)</h2>
<p>La courroie seule est peu coûteuse mais ne se change jamais isolément. Kit complet : 50-350 €. Main-d'œuvre : 3-6h (accès au carter de distribution, calage moteur). Budget total posé : 400-800 €.</p>
<p><a href="/pieces/kit-de-distribution">Kit de distribution</a> · <a href="/pieces/pompe-a-eau">Pompe à eau</a> · <a href="/reference-auto/courroie-de-distribution">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Courroie de distribution : tous les combien ?</summary>
<p>60 000 à 120 000 km OU 5 à 10 ans selon le constructeur (le premier des deux). Le caoutchouc vieillit même si le véhicule roule peu. En cas de doute sur l'historique (véhicule d'occasion) : remplacer immédiatement. Le coût du kit est dérisoire face à celui d'un moteur cassé.</p>
</details>$pn_txt$,
    sg_title = 'Courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Courroie de distribution : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Courroie de distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '40' AND g.sg_pg_id = '306';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Courroie de distribution au meilleur prix',
    r1s_safe_table_rows = $pn_txt$[{"element": "Type de distribution (courroie ou chaîne)", "howToCheck": "Verifier si votre moteur est equipe d une courroie caoutchouc ou d une chaine metal — les deux ne sont pas interchangeables"}, {"element": "Kit complet ou courroie seule", "howToCheck": "Verifier si les galets tendeurs et enrouleurs sont inclus — remplacer la courroie sans les galets expose a une casse prematuree"}, {"element": "Code moteur", "howToCheck": "Renseigner le code moteur (ex : 1.6 TDI CAYC) pour identifier la référence courroie exacte"}, {"element": "Motorisation (carburant et cylindrée)", "howToCheck": "Préciser cylindrée et carburant — la longueur et le profil de courroie diffèrent selon la motorisation"}]$pn_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pn_txt$[{"a": "Renseignez marque, modele, type moteur et annee, puis verifiez la reference exacte avant montage.", "q": "Comment choisir Courroie de distribution compatible avec mon vehicule ?"}, {"a": "En cas de aucun symptome visible courroie casse ou de degradation mesurable, il faut controler rapidement avant", "q": "Quand remplacer Courroie de distribution ?"}, {"a": "Le montage peut exiger controles de couple, alignement et references. En cas de doute, appliquez la procedure", "q": "Puis-je monter Courroie de distribution sans verification atelier ?"}]$pn_txt$::jsonb,
    r1s_micro_seo_block = $pn_txt$<p>Le Courroie de distribution kit complet pour la synchronisation de la distribution avec tous les composants necessaires. Pièce essentielle du système, son fonctionnement implique : synchroniser, entrainer, maintenir.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Motorisation de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : chaine-de-distribution (Courroie = caoutchouc à remplacer, Chaîne = métal plus durable), et de courroie-d-accessoire (Courroie distribution = synchronise moteur (CRITIQUE), Courroie accessoire = alternateur/clim (moins critique)).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Aucun symptome visible courroie casse ; Echeance kilometrique ou temps depassee ; Traces de craquelures sur la courroie si visible. Identifiez le Courroie de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pn_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '306';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306') THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$pn_r1_retour$;
