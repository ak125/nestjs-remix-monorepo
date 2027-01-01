-- =============================================================================
-- Retour arrière : 20270102_seo_r1_bobine_d_allumage_texte_corrige_mandat_qp.sql
--              À la main, jamais automatique.
-- =============================================================================
-- ATTENTION : ce retour remet un passage DANGEREUX. L'ancien guide (r1s_faq, « Peut-on changer une bobine
-- d'allumage soi-même ? ») dit de débrancher, dévisser et sortir la bobine sans aucune protection.
-- Le texte remis est celui du lot de sécurité : l'échange de deux bobines n'y est plus. À ne passer qu'en dernier recours.
-- Remet le texte du lot de sécurité (groupe 48, suite R1) et le guide servi avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QP ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qp_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['607630ac276b94a9bc6787e2de02933f'];
  c_apres   constant text := '4d8a3eca0f1e7e3ab775375663f6988b';
  c_guide_avant constant text := 'f7a64aba669a9fbabfb1d858c6994940';
  c_guide_apres constant text := 'bff4c0e4e945203b7a69d3881e575f6c';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QP bobine_allumage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qp_txt$<h2>Bobine d'allumage : l'étincelle qui fait tourner le moteur</h2>
<p>La bobine d'allumage transforme les 12V de la batterie en <strong>15 000 à 40 000 volts</strong> nécessaires pour créer l'étincelle aux bougies. Sans cette haute tension, le mélange air-carburant ne s'enflamme pas et le cylindre reste inactif. Les moteurs modernes utilisent une <strong>bobine individuelle par cylindre</strong> (COP — Coil On Plug), tandis que les plus anciens utilisent une bobine unique avec distributeur ou un rail de bobines.</p>
<p>Une bobine défaillante provoque des <strong>ratés d'allumage</strong> (misfires) sur un ou plusieurs cylindres : perte de puissance, vibrations au ralenti, surconsommation et voyant moteur clignotant. Les codes défaut P0300-P0312 pointent vers un problème d'allumage.</p>

<h2>Bobine d'allumage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la bobine est spécifique au moteur (type, connecteur, résistance interne)</li>
<li><strong>Type</strong> : individuelle (COP, 1 par cylindre), rampe (2 ou 4 sorties), ou classique (1 sortie + distributeur)</li>
<li><strong>Connecteur</strong> : 2, 3 ou 4 broches — vérifier la compatibilité</li>
</ul>

<h2>Marques de bobine d'allumage : Bosch, NGK, Delphi</h2>
<ul>
<li><strong>Marques en vente</strong> : Bosch, NGK et Delphi.</li>
</ul>

<h2>Bobine d'allumage : les types</h2>
<ul>
<li><strong>Bobine individuelle (COP)</strong> — 4 à 6 par moteur</li>
<li><strong>Rampe de bobines</strong> — ensemble pour 4 cylindres</li>
<li><strong>Bobine classique</strong> — véhicules anciens à distributeur</li>
</ul>
<p>Quand une bobine individuelle lâche, il est recommandé de <strong>remplacer toutes les bobines</strong> du moteur si elles ont le même kilométrage : les autres sont probablement en fin de vie.</p>

<h2>Commander vos bobines d'allumage</h2>
<p>Sélectionnez votre véhicule pour les bobines compatibles. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/bougie-d-allumage">Bougie d'allumage</a> — à remplacer en même temps si usée</li>
<li><a href="/reference-auto/bobine-d-allumage">Fiche technique bobine d'allumage</a></li>
</ul>

<h2>Questions fréquentes sur les bobines d'allumage</h2>
<details><summary>Bobine d'allumage HS : quels symptômes ?</summary>
<p>Voyant moteur clignotant, perte de puissance sur un cylindre, vibrations au ralenti, difficulté de démarrage à froid. Le diagnostic OBD indique un code P030X (X = numéro du cylindre en raté).</p>
</details>
<details><summary>Faut-il changer toutes les bobines en même temps ?</summary>
<p>Pas obligatoire mais recommandé sur les bobines individuelles (COP) si elles ont toutes le même âge. Une bobine défaillante indique souvent que les autres approchent de leur fin de vie.</p>
</details>$qp_txt$,
    sg_title = 'Bobine d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bobine d''allumage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '82' AND g.sg_pg_id = '689';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Bobine d''allumage au meilleur prix',
    r1s_safe_table_rows = $qp_txt$[{"element": "Compatibilité Bobine d'allumage avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Bosch et Valeo en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : bougie-d-allumage et poulie-d-alternateur (usure souvent simultanée)"}, {"element": "Distinction avec pièce électrique voisine", "howToCheck": "Les pièces électriques ont des connecteurs spécifiques. Vérifier le nombre de broches et le voltage."}]$qp_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qp_txt$[{"a": "Privilégiez l'OE ou OES (Bosch, Denso, NGK). Les bobines bas de gamme ont une durée de vie réduite et peuvent", "q": "Bobine d'allumage OE ou adaptable ?"}, {"a": "Raté moteur localisé sur un cylindre, voyant moteur + code P030x, perte de puissance, test à l'ohmmètre hors tolérance.", "q": "Comment savoir si ma bobine d'allumage est HS ?"}, {"a": "Pas de périodicité fixe. Durée de vie 100 000 à 200 000 km. À remplacer uniquement en cas de défaut avéré (test", "q": "Tous les combien changer les bobines d'allumage ?"}, {"a": "Oui, opération simple sur bobines crayon. Débrancher le connecteur, dévisser la vis de fixation, extraire la bobine.", "q": "Peut-on changer une bobine d'allumage soi-même ?"}, {"a": "Ne pas changer toutes les bobines par précaution (inutile et coûteux). Vérifier l'état des bougies avant de remplacer", "q": "Quelle erreur éviter avec les bobines d'allumage ?"}]$qp_txt$::jsonb,
    r1s_micro_seo_block = $qp_txt$<p>Pièce essentielle du système, son fonctionnement implique : transformer la tension, amplifier, generer la haute tension.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>Identifiez le Bobine d'allumage adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qp_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '689';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689') THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (retour) : une autre colonne a changé';
  END IF;
END
$qp_r1_retour$;
