-- =============================================================================
-- Retour arrière : 20261227_seo_r1_kit_de_chaine_de_distribution_texte_corrige_mandat_pq.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PQ ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pq_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['db6310928da93cc9c661483d54372b96'];
  c_apres   constant text := '8b02ecb870fb520f00f955563d78d7f6';
  c_guide_avant constant text := '7c50dbcbb8d4b8e4e875c87768b4b589';
  c_guide_apres constant text := 'ac4004a94b2e73f9aee983ef8bd8fd68';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PQ kit_chaine_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pq_txt$<h2>Kit de chaîne de distribution : la synchronisation moteur en version durable</h2>
<p>Le kit de chaîne de distribution remplace la courroie par une <strong>chaîne métallique</strong> pour synchroniser vilebrequin et arbres à cames. Conçue pour durer la vie du moteur, la chaîne peut néanmoins <strong>s'allonger avec le temps</strong> (usure des maillons), provoquant un décalage de calage, un claquement à froid et potentiellement une casse moteur.</p>
<p>Un kit complet comprend : chaîne(s), tendeur hydraulique, patin(s) de guidage et rails. Sur les moteurs modernes (TSI, TDI, EB), la chaîne est souvent positionnée côté boîte (accès difficile = main-d'œuvre élevée).</p>

<h2>Kit chaîne de distribution : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le kit est spécifique au moteur (nombre de chaînes, nombre de maillons, type de tendeur)</li>
<li><strong>Kit complet</strong> : chaîne + tendeur + patins — ne jamais remplacer la chaîne seule</li>
</ul>

<h2>Marques : INA, Febi, SKF</h2>
<ul>
<li><strong>OE/OES (80-160 €)</strong> : INA (Schaeffler) — fournisseur OE VAG, BMW. Chaîne et tendeur calibrés ensemble.</li>
<li><strong>Équipementier (50-120 €)</strong> : Febi, SKF — kits complets de qualité.</li>
<li><strong>Adaptable (11-80 €)</strong> : Ridex — attention à la qualité du tendeur hydraulique.</li>
</ul>

<h2>Kit chaîne prix : de 11 € à 160 €</h2>
<p>La pièce est abordable mais la <strong>main-d'œuvre est très élevée</strong> (6 à 12h sur les moteurs avec chaîne côté boîte). Budget total posé : 800 à 2500 € selon le véhicule. Intervenir dès les premiers bruits de chaîne évite la casse moteur.</p>

<h2>Commander votre kit de chaîne en stock</h2>
<ul>
<li><a href="/pieces/kit-de-distribution">Kit courroie de distribution</a> — alternative si votre moteur a une courroie</li>
<li><a href="/reference-auto/kit-de-chaine-de-distribution">Fiche technique kit de chaîne</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Chaîne de distribution qui claque à froid : urgent ?</summary>
<p>Oui. Le claquement à froid indique un tendeur de chaîne fatigué ou une chaîne allongée. Risque de saut de dent au démarrage suivant → calage décalé → casse moteur sur moteur à interférence. À traiter sans attendre.</p>
</details>$pq_txt$,
    sg_title = 'Kit de chaîne de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Kit de chaîne de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Kit chaîne de distribution : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Kit chaîne de distribution. Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '106' AND g.sg_pg_id = '1389';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Kit de chaîne de distribution au meilleur prix',
    r1s_safe_table_rows = $pq_txt$[{"element": "Compatibilité Kit de chaîne de distribution avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$pq_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pq_txt$[{"a": "Privilégiez l'OE ou OES (INA) ou adaptables (Febi, Swag). La chaîne est une pièce critique.", "q": "Kit chaîne OE ou adaptable : que choisir ?"}, {"a": "Claquement métallique à froid au démarrage, voyant moteur allumé, perte de puissance, moteur qui cale.", "q": "Comment savoir si ma chaîne de distribution est usée ?"}, {"a": "Entre 150 000 et 250 000 km selon moteur. Certains moteurs (TSI, N47) ont des chaînes fragiles à changer plus", "q": "Tous les combien changer le kit de chaîne ?"}, {"a": "Opération très complexe (10-15h). Nécessite outils de calage spécifiques. Réservé aux mécaniciens expérimentés.", "q": "Peut-on changer le kit de chaîne soi-même ?"}, {"a": "Ne jamais réutiliser les tendeurs. Respecter scrupuleusement le calage. Vérifier l'état des guides en plastique.", "q": "Quelle erreur éviter avec le kit de chaîne ?"}]$pq_txt$::jsonb,
    r1s_micro_seo_block = $pq_txt$<p>Le Kit de chaîne de distribution ensemble complet de distribution par chaîne. Pièce essentielle du système, son fonctionnement implique : synchroniser, entrainer, guider.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Bruit de cliquetis au demarrage a froid ; Claquement métallique cote distribution ; Voyant moteur avec codes calage p0016 p0017. Identifiez le Kit de chaîne de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pq_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '1389';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389') THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$pq_r1_retour$;
