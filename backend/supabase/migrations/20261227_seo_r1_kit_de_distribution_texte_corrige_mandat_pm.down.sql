-- =============================================================================
-- Retour arrière : 20261227_seo_r1_kit_de_distribution_texte_corrige_mandat_pm.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PM ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pm_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['d9438471e35e4022b7ca6e9267dbd6ca'];
  c_apres   constant text := '5227d6575c66489d4077823c3bd20c1e';
  c_guide_avant constant text := 'dd4194c089a7037d69ac8b0256c03d2f';
  c_guide_apres constant text := 'be770f29e700c802149026f86c00e674';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PM kit_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pm_txt$<h2>Kit de distribution : la pièce maîtresse de la synchronisation moteur</h2>
<p>Le kit de distribution assure la synchronisation entre le vilebrequin et les arbres à cames : il garantit que les soupapes s'ouvrent et se ferment au bon moment par rapport à la position des pistons. Un kit complet comprend la <strong>courroie de distribution</strong> (ou chaîne), le <strong>galet tendeur</strong>, le <strong>galet enrouleur</strong> et souvent la <strong>pompe à eau</strong> entraînée par la courroie.</p>
<p>La rupture de la courroie de distribution est l'une des pannes les plus graves : sur les moteurs à interférence (la grande majorité), les pistons percutent les soupapes et provoquent une <strong>casse moteur irréparable</strong>. Le remplacement préventif selon l'intervalle constructeur est impératif.</p>

<h2>Kit de distribution : trouvez la référence compatible</h2>
<p>Le kit de distribution est strictement spécifique au moteur. Un même modèle de véhicule peut utiliser des kits différents selon la motorisation (essence ou diesel), la puissance et l'année de fabrication.</p>
<ul>
<li><strong>Sélecteur véhicule</strong> : entrez marque → modèle → motorisation pour afficher les références compatibles</li>
<li><strong>Kit avec ou sans pompe à eau</strong> : si la pompe est entraînée par la courroie de distribution, la remplacer en même temps est fortement recommandé (accès unique)</li>
<li><strong>Nombre de dents</strong> : la courroie doit avoir le nombre exact de dents prévu par le constructeur</li>
</ul>

<h2>Marques de kit de distribution : Gates, Dayco, Contitech</h2>
<p>La distribution est un domaine critique où la qualité de la courroie et des galets conditionne la survie du moteur.</p>
<ul>
<li><strong>Marques en vente</strong> : Gates, Dayco et Contitech.</li>
</ul>

<h2>Kit de distribution : avec ou sans pompe à eau</h2>
<ul>
<li><strong>Kit courroie + galets</strong> — remplacement standard sans pompe à eau</li>
<li><strong>Kit courroie + galets + pompe à eau</strong> — remplacement complet recommandé</li>
</ul>
<p>Le remplacement demande l'accès au carter de distribution et le calage du moteur au PMH.</p>

<h2>Quand remplacer le kit de distribution ?</h2>
<p>L'intervalle de remplacement est fixé par le constructeur et varie selon le moteur :</p>
<ul>
<li><strong>60 000 à 120 000 km</strong> OU <strong>5 à 10 ans</strong> — le premier des deux seuils atteint</li>
<li>Le caoutchouc vieillit même si le véhicule roule peu — ne pas dépasser l'intervalle en années</li>
<li>Aucun signe visuel fiable d'usure : la courroie peut sembler intacte et casser au prochain démarrage</li>
<li>En cas de doute sur l'historique (véhicule d'occasion), <strong>remplacer immédiatement</strong></li>
</ul>

<h2>Commander votre kit de distribution</h2>
<p>Sélectionnez votre véhicule pour accéder aux kits de distribution compatibles. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/courroie-de-distribution">Courroie de distribution seule</a> — si galets déjà remplacés récemment</li>
<li><a href="/pieces/pompe-a-eau">Pompe à eau</a> — à inclure si entraînée par la courroie</li>
<li><a href="/pieces/galet-tendeur-de-courroie-de-distribution">Galet tendeur</a> — pièce critique du kit</li>
<li><a href="/reference-auto/kit-de-distribution">Fiche technique kit de distribution</a></li>
</ul>

<h2>Questions fréquentes sur le kit de distribution</h2>
<details><summary>Kit de distribution avec ou sans pompe à eau ?</summary>
<p>Si la pompe à eau est entraînée par la courroie de distribution (cas fréquent), remplacez-la en même temps. La dépose de la courroie donne accès à la pompe — autant la changer maintenant plutôt que de tout redémonter dans 30 000 km.</p>
</details>
<details><summary>Peut-on remplacer la courroie sans changer les galets ?</summary>
<p>Déconseillé. Un galet tendeur fatigué ne maintient pas la bonne tension et provoque un saut de dent (décalage de calage). Le kit complet est toujours recommandé : courroie + galet tendeur + galet enrouleur minimum.</p>
</details>
<details><summary>Courroie ou chaîne de distribution : quelle différence ?</summary>
<p>La courroie est en caoutchouc, silencieuse, avec un intervalle de remplacement fixe. La chaîne est en métal, dure normalement la vie du moteur mais peut s'allonger avec le temps (bruit de claquement à froid). Votre véhicule utilise l'un ou l'autre — consultez le carnet d'entretien.</p>
</details>$pm_txt$,
    sg_title = 'Kit de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Kit de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Kit de distribution : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Kit de distribution. Gates, Dayco. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '41' AND g.sg_pg_id = '307';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Kit de distribution au meilleur prix',
    r1s_safe_table_rows = $pm_txt$[{"element": "Compatibilité Kit de distribution avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et galet-tendeur-de-courroie-de-distribution (usure souvent simultanée)"}]$pm_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pm_txt$[{"a": "Courroie + galet tendeur + galet(s) enrouleur(s) + pompe à eau (selon kit). Certains kits incluent aussi les joints", "q": "Que contient un kit de distribution ?"}, {"a": "Avec pompe recommandé. La pompe est entraînée par la courroie. Si elle grippe, elle peut bloquer la courroie et", "q": "Kit avec ou sans pompe à eau ?"}, {"a": "Déconseillé sans expérience. Le calage de la distribution est critique. Une dent de décalage peut endommager le", "q": "Peut-on monter un kit soi-même ?"}, {"a": "Acheter un kit sans pompe à eau pour économiser. Mal caler le moteur au remontage. Ne pas contrôler le jeu des", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Kilométrage proche de l'échéance → kit complet. Bruit de roulement → galet suspect. Fuite liquide → pompe à eau.", "q": "Comment faire un diagnostic rapide ?"}]$pm_txt$::jsonb,
    r1s_micro_seo_block = $pm_txt$<p>Le Kit de distribution kit complet pour la distribution a chaine avec tous les composants (tendeur, patins, glissieres). Pièce essentielle du système, son fonctionnement implique : synchroniser, entrainer, guider.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Echeance kilometrique ou temps atteinte ; Bruit de roulement cote distribution galet ; Fuite de liquide de refroidissement pompe a eau. Identifiez le Kit de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pm_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Kit complet = économie à long terme',
    r1s_arg4_content = 'La main d''œuvre pour accéder à la distribution est importante. Changer courroie + galets + pompe ensemble évite de tout redémonter dans 2 ans si un galet lâche.'
   WHERE s.r1s_pg_id = '307';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307') THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$pm_r1_retour$;
