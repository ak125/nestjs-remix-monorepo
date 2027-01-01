-- =============================================================================
-- Retour arrière : 20261226_seo_r1_machoires_de_frein_texte_corrige_mandat_of.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OF ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $of_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['e5d45968921a38affc2fd1729abe02a4'];
  c_apres   constant text := 'a1d3c9246fa1d736a64fb21789ffca80';
  c_guide_avant constant text := '4101b9756000114ead874a39f5678d05';
  c_guide_apres constant text := '0b15cd5aac89664e7f40a66f6d888ac8';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OF machoires_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $of_txt$<h2>Mâchoires de frein voiture : rôle, types et références compatibles</h2>
<p>Les <strong>mâchoires de frein</strong> sont les garnitures de friction du système de freinage à tambour. Elles s'écartent sous la pression du cylindre de roue pour frotter contre la paroi interne du tambour et ralentir la roue. On les trouve principalement sur l'<strong>essieu arrière</strong> des citadines, berlines compactes et utilitaires légers.</p>
<p>Des mâchoires usées allongent la distance de freinage arrière et rendent le frein de stationnement inefficace — motif de refus au contrôle technique. Leur durée de vie est de <strong>60 000 à 100 000 km</strong>. Sur AutoMecanik, plus de <strong>48 000 références</strong> disponibles.</p>

<h2>Mâchoires de frein : trouvez la référence compatible</h2>
<ul>
<li><strong>Diamètre du tambour</strong> : 180, 200, 228, 254 mm — imposé par le constructeur</li>
<li><strong>Largeur de garniture</strong> : variable selon le véhicule</li>
<li><strong>Avec ou sans kit de montage</strong> : ressorts de rappel, clips, régleur automatique</li>
</ul>
<p>Sélectionnez votre véhicule pour les mâchoires <strong>100 % compatibles</strong>.</p>

<h2>Marques de mâchoires : TRW, Bosch, ATE, Ferodo</h2>
<ul>
<li><strong>TRW</strong> — Leader du freinage OE. Mâchoires pré-rodées, montage immédiat.</li>
<li><strong>Bosch</strong> — Qualité premium, garnitures sans amiante.</li>
<li><strong>ATE</strong> — Spécialiste allemand, tests de performance rigoureux.</li>
<li><strong>Ferodo</strong> — Inventeur de la garniture de frein. Gamme étendue.</li>
</ul>

<h2>Mâchoires de frein prix : fourchettes</h2>
<ul>
<li><strong>Jeu standard (4 mâchoires, 1 essieu)</strong> : 15 à 40 € — couvre la majorité des citadines</li>
<li><strong>Kit complet avec ressorts et régleur</strong> : 40 à 80 € — tout inclus pour le montage</li>
</ul>
<p>Vérifiez aussi le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a> et le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>. Un tambour rayé use les mâchoires neuves prématurément.</p>

<h2>Commander vos mâchoires en stock</h2>
<p>Les délais de livraison sont indiqués sur la <a href="/legal/shipping">page Livraison</a>. Toujours remplacer par jeu complet (4 mâchoires, 1 essieu).</p>

<h2>Questions fréquentes sur les mâchoires de frein</h2>
<details><summary>Mâchoires ou plaquettes : quelle différence ?</summary>
<p>Les mâchoires fonctionnent dans un tambour (freinage par expansion). Les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> fonctionnent avec un disque (freinage par pression). Les deux ne sont pas interchangeables.</p>
</details>
<details><summary>Mon frein à main ne tient plus : mâchoires ou câble ?</summary>
<p>Si le levier monte très haut sans bloquer : câble détendu. Si les roues bloquent mais glissent : mâchoires usées. Vérifiez aussi le régleur automatique du tambour.</p>
</details>
<details><summary>Tous les combien changer les mâchoires ?</summary>
<p>Entre 60 000 et 100 000 km. L'usure est plus lente que les plaquettes avant car l'arrière freine moins fort. Contrôle visuel au démontage du tambour recommandé.</p>
</details>$of_txt$,
    sg_title = 'Mâchoires de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Mâchoires de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.',
    sg_title_draft = 'Mâchoires de frein | TRW, Bosch, ATE | AutoMecanik',
    sg_descrip_draft = 'Mâchoires de frein dès 15€ le jeu. TRW, Bosch, ATE — 48 000+ références.'
   WHERE g.sg_id = '15' AND g.sg_pg_id = '70';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Mâchoires de frein au meilleur prix',
    r1s_safe_table_rows = $of_txt$[{"element": "Compatibilité Mâchoires de frein avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$of_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '70';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70') THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$of_r1_retour$;
