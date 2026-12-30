-- =============================================================================
-- Retour arrière : 20261227_seo_r1_flexible_de_frein_texte_corrige_mandat_oj.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OJ ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $oj_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['6ea30689c93c6d210a32400faf05efe0'];
  c_apres   constant text := 'c722b1d0198ff519cd100e0052982dbb';
  c_guide_avant constant text := '59d55b139305e134ed870f295b0518d6';
  c_guide_apres constant text := '25a7e06c1052e6f18af2ce55fd40f2b8';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_micro_seo_block', public.restore_french_accents(s.r1s_micro_seo_block),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_arg1_content', public.restore_french_accents(s.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(s.r1s_arg2_content),
           'r1s_arg3_content', public.restore_french_accents(s.r1s_arg3_content),
           'r1s_arg4_content', public.restore_french_accents(s.r1s_arg4_content)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OJ flexible_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oj_txt$<h2>Flexible de frein voiture : rôle, types et références compatibles</h2>
<p>Le <strong>flexible de frein</strong> est le tuyau souple en caoutchouc renforcé qui transmet la pression hydraulique du circuit de frein rigide vers l'étrier ou le cylindre de roue. Il permet aux roues de bouger (suspension, direction) tout en maintenant l'étanchéité du circuit sous haute pression (jusqu'à 150 bars). C'est un élément de <strong>sécurité critique</strong> — un flexible éclaté provoque une perte de freinage immédiate.</p>
<p>Avec le temps, le caoutchouc vieillit : le flexible gonfle sous pression (effet "éponge" qui ramollit la pédale), se fissure ou se bouche (provoquant le grippage de l'étrier). Durée de vie : <strong>100 000 à 150 000 km</strong> ou 8-10 ans. Sur AutoMecanik, plus de <strong>55 000 références</strong> disponibles.</p>

<h2>Flexible de frein : trouvez la référence compatible</h2>
<ul>
<li><strong>Position</strong> : avant gauche, avant droit, arrière gauche, arrière droit — longueurs et raccords différents</li>
<li><strong>Raccords</strong> : filetage mâle/femelle, type banjo — spécifiques au véhicule</li>
<li><strong>Longueur</strong> : imposée par l'architecture de la suspension et du circuit de frein</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher les flexibles <strong>100 % compatibles</strong>.</p>

<h2>Marques de flexibles de frein : ATE, TRW, Bosch</h2>
<ul>
<li><strong>ATE</strong> — Spécialiste du circuit de frein OE. Flexibles testés en fatigue et pression.</li>
<li><strong>TRW</strong> — Leader mondial du freinage. Gamme complète avec raccords pré-montés.</li>
<li><strong>Bosch</strong> — Qualité premium, couverture étendue du parc européen.</li>
</ul>

<h2>Flexible de frein prix : fourchettes</h2>
<ul>
<li><strong>Flexible standard</strong> : 8 à 25 € l'unité — caoutchouc renforcé, raccords acier</li>
<li><strong>Flexible tressé inox (sport)</strong> : 25 à 60 € — ne gonfle pas sous pression, pédale plus ferme</li>
</ul>
<p>Vérifiez aussi l'état des <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a>, <a href="/pieces/disque-de-frein-82.html">disques</a> et <a href="/pieces/etrier-de-frein-78.html">étrier</a>. Une purge du <a href="/pieces/liquide-de-frein">liquide de frein</a> est obligatoire après remplacement du flexible.</p>

<h2>Commander vos flexibles en stock</h2>
<p>Les délais de livraison sont indiqués sur la <a href="/legal/shipping">page Livraison</a>. Retours sous 14 jours. Toujours purger le circuit après remplacement.</p>

<h2>Questions fréquentes sur le flexible de frein</h2>
<details><summary>Comment savoir si un flexible de frein est HS ?</summary>
<p>Pédale de frein molle ou spongieuse, fuite de liquide visible au niveau de la roue, véhicule qui tire d'un côté au freinage (flexible bouché), craquelures visibles sur le caoutchouc.</p>
</details>
<details><summary>Faut-il changer les 4 flexibles en même temps ?</summary>
<p>Pas obligatoire. Remplacez celui qui est défaillant. Mais si le véhicule a plus de 150 000 km ou 10 ans, remplacez-les tous — ils ont la même usure.</p>
</details>
<details><summary>Flexible tressé inox : utile ou gadget ?</summary>
<p>Utile pour la conduite sportive : la pédale est plus ferme car le flexible ne gonfle pas. Pour un usage quotidien, le flexible caoutchouc standard suffit.</p>
</details>$oj_txt$,
    sg_title = 'Flexible de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Flexible de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.',
    sg_title_draft = 'Flexible de frein | ATE, TRW, Bosch | AutoMecanik',
    sg_descrip_draft = 'Flexible de frein dès 8€. ATE, TRW, Bosch — 55 000+ références compatibles.'
   WHERE g.sg_id = '20' AND g.sg_pg_id = '83';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Flexible de frein au meilleur prix',
    r1s_safe_table_rows = $oj_txt$[{"element": "Compatibilité Flexible de frein avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$oj_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '83';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83') THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$oj_r1_retour$;
