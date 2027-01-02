-- =============================================================================
-- Retour arrière : 20270102_seo_r1_cremailliere_de_direction_texte_corrige_mandat_qx.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Texte de la page : ce retour remet celui du lot de sécurité 49, avec son arrêt et son remorquage.
-- DANGER — le guide n'est pas dans ce lot : ses anciennes questions, coupées, reviennent sans arrêt ni remorquage.
--    Ne pas réexposer ces passages.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QX ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $qx_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['d6d2e715844a26367cef6c0d064f6cfe'];
  c_apres   constant text := '39ec6106fc1af1a832581b1fdf9c513b';
  c_guide_avant constant text := '0bf12e28d26c49b549f3e4ffeebb1734';
  c_guide_apres constant text := '4bdc3747d731221d81a214e5998dae1c';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QX cremailliere_direction R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qx_txt$<h2>Crémaillère de direction : le lien entre volant et roues</h2>
<p>La crémaillère de direction convertit le mouvement rotatif du volant en mouvement latéral des roues via les biellettes de direction. Assistée hydrauliquement ou électriquement, elle réduit l'effort nécessaire pour braquer. La crémaillère est une pièce de <strong>sécurité</strong> : un jeu dans la crémaillère se traduit par un volant imprécis et un allongement des distances de freinage en courbe.</p>

<h2>Crémaillère de direction : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la crémaillère est spécifique au modèle (direction assistée hydraulique, électrique ou mécanique)</li>
<li><strong>Type d'assistance</strong> : hydraulique (pompe + circuit), électrique (moteur intégré) ou mécanique (anciens véhicules)</li>
<li><strong>Avec ou sans biellettes</strong> : certaines crémaillères sont vendues avec les biellettes, d'autres nues</li>
</ul>

<h2>Marques de crémaillère : TRW, Febi, Moog</h2>
<ul>
<li><strong>Marques en vente</strong> : TRW, Febi et Moog.</li>
</ul>

<h2>Crémaillère : neuve ou en échange standard</h2>
<p>L'échange standard est une crémaillère reconditionnée. Après remplacement, le <strong>réglage de géométrie est obligatoire</strong>.</p>

<h2>Commander votre crémaillère</h2>
<p>Sélectionnez votre véhicule. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/rotule-de-direction">Rotule de direction</a> — souvent remplacée en même temps</li>
<li><a href="/pieces/pompe-de-direction-assistee">Pompe de direction assistée</a> — à faire contrôler par un atelier si vous soupçonnez une fuite</li>
<li><a href="/pieces/soufflet-de-direction">Soufflet de direction</a> — protège la crémaillère</li>
<li><a href="/reference-auto/cremailliere-de-direction">Fiche technique crémaillère</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Crémaillère qui fuit : réparable ?</summary>
<p>Sur les crémaillères hydrauliques, une fuite au niveau des joints peut parfois être réparée (kit de joints). Mais si le pignon ou la crémaillère sont usés (jeu mécanique), le remplacement complet est nécessaire. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p>
</details>
<details><summary>Volant dur ou qui vibre : crémaillère ou autre cause ?</summary>
<p>Plusieurs causes possibles : niveau d'huile de direction bas, pompe de direction assistée fatiguée, rotules usées, ou crémaillère elle-même. Un diagnostic en garage permet d'isoler la pièce responsable. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p>
</details>$qx_txt$,
    sg_title = 'Crémaillière de direction : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Crémaillière de direction : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '37' AND g.sg_pg_id = '286';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Crémaillière de direction au meilleur prix',
    r1s_equipementiers_line = 'Les équipementiers tels que ZF, TRW et Lemförde proposent des crémaillères de direction de haute qualité',
    r1s_safe_table_rows = $qx_txt$[{"icon": null, "element": "Montage / version véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation"}, {"icon": null, "element": "Référence OE constructeur", "howToCheck": "Comparer avec la fiche produit"}, {"icon": null, "element": "Type / technologie", "howToCheck": "Vérifier la compatibilité (hydraulique/électrique/mécanique)"}, {"icon": null, "element": "Pieces associees recommandees", "howToCheck": "Commander groupe si usure simultanee"}, {"icon": null, "element": "Consigne / échange standard", "howToCheck": "Vérifier les conditions de retour"}, {"icon": null, "element": "Dimensions exactes", "howToCheck": "Mesurer l'ancienne pièce ou vérifier la fiche technique"}]$qx_txt$::jsonb,
    r1s_family_cross_sell_intro = 'Découvrez nos autres produits de direction pour votre véhicule',
    r1s_faq = $qx_txt$[{"a": "Vérifiez d'abord le type d'assistance (hydraulique, électrique ou mécanique), puis la référence OEM constructeur.", "q": "Comment choisir la crémaillère de direction compatible avec mon véhicule ?"}, {"a": "Durée de vie moyenne : 150 000 km. Remplacer dès l''apparition de fuites de liquide, de direction dure intermittente,", "q": "Quand remplacer la crémaillère de direction ?"}, {"a": "Oui, c'est obligatoire. Un remplacement de crémaillère modifie systématiquement le parallélisme. Sans réglage", "q": "Faut-il refaire la géométrie après remplacement de la crémaillère ?"}, {"a": "La crémaillère hydraulique utilise une pompe et du liquide sous pression. La crémaillère électrique intègre un", "q": "Quelle différence entre crémaillère hydraulique et électrique ?"}, {"a": "C''est dangereux. Une crémaillère défectueuse compromet la direction du véhicule : perte d''assistance, jeu au", "q": "Peut-on rouler avec une crémaillère de direction défectueuse ?"}]$qx_txt$::jsonb,
    r1s_micro_seo_block = $qx_txt$<p>Le Crémaillière de direction la crémaillère de direction est le composant central du train avant qui convertit la rotation du volant en translation latérale (mouvement linéaire) via un mécanisme pignon-crémaillère dentée. Elle assure la liaison entre la colonne de direction et les roues directrices, conditionnant la précision de trajectoire et la sécurité du véhicule. Elle s'insère dans un ensemble comprenant les rotules axiales, les biellettes et les soufflets protecteurs. On distingue trois familles : crémaillère non assistée (rare, sur voitures légères anciennes), crémaillère assistée hydrauliquement (pompe + circuits huile) et crémaillère à assistance électrique (moteur électromécanique intégré, EPS). La durée de vie moyenne est de 150 000 km, conditionnée à l'intégrité des soufflets et joints.. Pièce essentielle du système, son fonctionnement implique : diriger, guider, transmettre, pignon-crémaillère, translation latérale.</p>
<p>Critères de sélection : Type d''assistance : Identifier si le véhicule est équipé d''une direction sans assistance (rare), hydraulique (DA/HPS) ; Référence OEM constructeur : Vérifier la référence constructeur sur l''ancienne pièce ou dans le catalogue technique. ; Cotes de fixation et filetage des rotules : Contrôler le taraudage des rotules (ex. M14x1,50), la longueur totale de ; Pièce OE / Équivalent OE / Adaptable / Reconditionnée : OE (TRW/ZF, Lemförder, Bosch, JTEKT, Delphi) = qualité garantie, ; Compatibilité ABS/ESP : Sur certaines crémaillères électriques, le capteur de couple ou d''angle de braquage est intégré..</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Lemforder, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Fuite liquide direction visible sous le véhicule ; Direction dure ou assistance intermittente ; Jeu excessif dans le volant. Identifiez le Crémaillière de direction adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$qx_txt$,
    r1s_arg1_title = 'Compatibilité vérifiée',
    r1s_arg1_content = 'Sélection guidée par véhicule, type d''assistance et références OEM.',
    r1s_arg2_title = 'Priorité sécurité',
    r1s_arg2_content = 'Un remplacement à temps évite la casse de la pompe DA et l''usure prématurée des pneus.',
    r1s_arg3_title = 'Décision rapide',
    r1s_arg3_content = 'Le guide structure les 6 critères à vérifier avant commande.',
    r1s_arg4_title = 'Montage maîtrisé',
    r1s_arg4_content = 'La vérification des pièces associées (rotules, soufflets, biellettes) réduit les retours atelier.'
   WHERE s.r1s_pg_id = '286';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286') THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (retour) : une autre colonne a changé';
  END IF;
END
$qx_r1_retour$;
