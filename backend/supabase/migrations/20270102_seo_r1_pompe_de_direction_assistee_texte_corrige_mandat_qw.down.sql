-- =============================================================================
-- Retour arrière : 20270102_seo_r1_pompe_de_direction_assistee_texte_corrige_mandat_qw.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte corrigé par les groupes 49 et 51, sans le bloc « Pompe de direction prix », et le guide servi avant.
-- DANGER — le guide n'était pas dans ces lots : ce retour rétablit des conseils dangereux sur l'ouverture du circuit
-- sous pression (« Oui, opération accessible », durites à débrancher). Ne pas réexposer ce guide. Préparer une
-- correction sûre avant toute remise en ligne. Ces textes gardent des kilométrages, des marques et leurs prix.
-- Le retour remet les textes à l'octet. La date de mise à jour du guide, elle, change : il ne garantit
-- donc pas l'identité de toute la ligne.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QW ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qw_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['0745f2ef8c4cd01597f916c535481bf3'];
  c_apres   constant text := 'e3ab1491c0e704d43c2108a8409bebdc';
  c_guide_avant constant text := '5a8f71aa1f2214d41b2ec4e7a8d3eba3';
  c_guide_apres constant text := '4773d578f1b7155c4a50088812cba2da';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QW pompe_direction R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qw_txt$<h2>Pompe de direction assistée : l'effort réduit pour braquer</h2>
<p>La pompe de direction assistée fournit la <strong>pression hydraulique</strong> nécessaire pour réduire l'effort au volant. Entraînée par la courroie d'accessoire, elle met sous pression l'huile de direction (ATF ou fluide spécifique) qui agit sur le piston de la crémaillère. Les véhicules récents utilisent une direction assistée électrique (EPAS) sans pompe hydraulique.</p>
<p>Une pompe défaillante rend la <strong>direction très dure</strong>, surtout à basse vitesse et en manœuvre. Un gémissement qui varie avec le braquage indique un problème de pompe ou un niveau d'huile bas.</p>

<h2>Pompe de direction assistée : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la pompe est spécifique (débit, pression, fixation, poulie)</li>
<li><strong>Type</strong> : à palettes (la majorité), à engrenages (utilitaires) — non interchangeables</li>
<li><strong>Avec ou sans poulie</strong> : certaines pompes sont vendues sans poulie (réutiliser l'ancienne)</li>
</ul>

<h2>Marques : TRW, Bosch, Febi</h2>
<ul>
<li><strong>OE/OES (250-467 €)</strong> : TRW (ZF) — leader mondial de la direction. Bosch — gamme OE complète.</li>
<li><strong>Équipementier (150-300 €)</strong> : Febi, Meyle — pièces adaptables fiables.</li>
<li><strong>Échange standard (100-250 €)</strong> : pompe reconditionnée. Bon compromis sur les références coûteuses.</li>
</ul>

<h2>Commander votre pompe de direction — en stock</h2>
<ul>
<li><a href="/pieces/cremailliere-de-direction">Crémaillère de direction</a> — à faire contrôler par un atelier si vous soupçonnez une fuite</li>
<li><a href="/reference-auto/pompe-de-direction-assistee">Fiche technique pompe de direction</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Direction qui durcit en braquant : pompe ou crémaillère ?</summary>
<p>Direction dure + gémissement = pompe (manque de pression). Direction dure + fuite d'huile sur la crémaillère = joints de crémaillère. Un niveau bas peut causer les deux symptômes. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</p>
</details>$qw_txt$,
    sg_title = 'Pompe de direction assistée : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Pompe de direction assistée : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '8' AND g.sg_pg_id = '12';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Pompe de direction assistée au meilleur prix',
    r1s_safe_table_rows = $qw_txt$[{"icon": null, "element": "Montage / version véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation"}, {"icon": null, "element": "Référence OE constructeur", "howToCheck": "Comparer avec la fiche produit"}, {"icon": null, "element": "Type / technologie", "howToCheck": "Vérifier la compatibilité"}, {"icon": null, "element": "Pieces associees recommandees", "howToCheck": "Commander groupe si usure simultanee"}, {"icon": null, "element": "Consigne / échange standard", "howToCheck": "Vérifier les conditions de retour"}, {"icon": null, "element": "Connectique / fixation", "howToCheck": "Vérifier le nombre de broches et le type de connecteur"}]$qw_txt$::jsonb,
    r1s_family_cross_sell_intro = 'Découvrez notre gamme de pièces pour votre véhicule',
    r1s_faq = $qw_txt$[{"a": "L'échange standard est économique et fiable. Vérifiez la compatibilité exacte (nombre de gorges poulie, type de", "q": "Pompe de direction assistée OE ou échange standard ?"}, {"a": "Bruit de grognement ou sifflement au volant, direction dure surtout en manœuvre, mousse dans le bocal de liquide.", "q": "Comment savoir si ma pompe de direction assistée est HS ?"}, {"a": "Entre 150 000 et 250 000 km. Changer le liquide tous les 100 000 km prolonge sa durée de vie.", "q": "Tous les combien changer la pompe de direction assistée ?"}, {"a": "Oui, opération accessible. Détendre la courroie, débrancher les durites, déposer la pompe. Purge obligatoire après.", "q": "Peut-on changer la pompe de direction assistée soi-même ?"}, {"a": "Ne pas rouler sans liquide (détruit la pompe en quelques minutes). Bien purger le circuit après remplacement.", "q": "Quelle erreur éviter avec la pompe de direction assistée ?"}]$qw_txt$::jsonb,
    r1s_micro_seo_block = $qw_txt$<p>Le Pompe de direction assistée fournir la pression hydraulique pour assister l'effort de braquage - Reduit l'effort au volant. Pièce essentielle du système, son fonctionnement implique : assister, fournir la pression, alimenter.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Lemforder, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Bruit grognement gemissement tournant volant ; Direction dure en man uvre a basse vitesse ; Sifflement aigu au demarrage qui s attenue. Identifiez le Pompe de direction assistée adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qw_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '12';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12') THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (retour) : une autre colonne a changé';
  END IF;
END
$qw_r1_retour$;
