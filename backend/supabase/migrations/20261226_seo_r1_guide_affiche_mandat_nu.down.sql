-- Retour arrière du mandat NU, guide affiché (7, 8, 9, 82, 416, 424) : remet les textes d'origine.
-- Seules différences, aux accents du déclencheur près : sous-titre de la 82 (« qualité »), et
-- r1s_arg1_content et r1s_arg2_content (7 et 82, non affichés). À passer à la main seulement.
-- S'arrête sans rien écrire si une ligne a changé depuis.

DO $nu_guide_affiche_retour$
DECLARE
  v_total  constant integer := 6;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des trois champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  -- md5_accents : le même texte de départ une fois passé par le déclencheur d'accents.
  CREATE TEMP TABLE nu_guide_affiche_retour (pg_id text PRIMARY KEY, md5_avant text, md5_accents text, md5_apres text, hero text, lignes jsonb, famille text) ON COMMIT DROP;
  INSERT INTO nu_guide_affiche_retour (pg_id, md5_avant, md5_accents, md5_apres, hero, lignes, famille) VALUES
    ('7', '5d4cbdf1169081086abda960774fe03c', '5d4cbdf1169081086abda960774fe03c', 'a26db7be194d9607442f29af1668e904',
     'Trouvez votre Filtre à huile au meilleur prix',
     jsonb_build_array(
       jsonb_build_object('element', 'Type de filtre',
         'howToCheck', 'Vissant (spin-on) ou cartouche — vérifiez la référence OEM de votre véhicule'),
       jsonb_build_object('element', 'Marque et motorisation',
         'howToCheck', 'Saisissez marque, modèle et motorisation dans le sélecteur pour filtrer les références compatibles'),
       jsonb_build_object('element', 'Compatibilité huile longlife',
         'howToCheck', 'Moteurs VW/BMW longlife : vérifiez l''approbation VW 502.00 ou BMW LL-01 sur la fiche produit'),
       jsonb_build_object('element', 'Présence clapet anti-retour',
         'howToCheck', 'Certains moteurs modernes l''exigent — consultez la fiche technique du véhicule'),
       jsonb_build_object('element', 'Ne pas confondre avec',
         'howToCheck', 'Filtre à air, filtre à carburant, filtre à huile de boîte automatique — ce sont des pièces distinctes')),
     'Complétez votre entretien moteur : retrouvez également nos huiles moteur, joints de vidange carter et filtres à air compatibles avec votre véhicule.'),
    ('8', '1724feeda46ca26c1d7c5868cde95105', '1724feeda46ca26c1d7c5868cde95105', 'c9e1dcc5ccf835f02bcfe9c4f6ab6ac5',
     'Trouvez votre Filtre à air au meilleur prix',
     jsonb_build_array(
       jsonb_build_object('element', 'Dimensions du filtre (L x l x H en mm)',
         'howToCheck', 'Vérifier longueur, largeur et hauteur en mm — les dimensions exactes garantissent l''étanchéité dans la boîte à air'),
       jsonb_build_object('element', 'Type de média filtrant',
         'howToCheck', 'Papier plissé pour usage standard, coton lavable ou sport (K&N, BMC) si préconisé — vérifier la compatibilité avec la boîte à air'),
       jsonb_build_object('element', 'Référence OE ou équivalence constructeur',
         'howToCheck', 'Commander par référence OE ou en sélectionnant marque, modèle et motorisation du véhicule'),
       jsonb_build_object('element', 'Forme du filtre (panneau, cylindrique, conique)',
         'howToCheck', 'Identifier la forme requise par votre boîte à air avant de sélectionner — les formes ne sont pas interchangeables')),
     ''),
    ('9', 'd0592a4fcb2fb5e15ddbcbe71a91c4c6', 'd0592a4fcb2fb5e15ddbcbe71a91c4c6', '3945490b71ccbcb578fd54c7e492e7fb',
     'Trouvez votre Filtre à carburant au meilleur prix',
     jsonb_build_array(
       jsonb_build_object('element', 'Compatibilité Filtre à carburant avec votre véhicule',
         'howToCheck', 'Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur'),
       jsonb_build_object('element', 'Équipementiers',
         'howToCheck', 'Mann Filter et Mahle/Knecht en premium'),
       jsonb_build_object('element', 'Pièces associées recommandées',
         'howToCheck', 'Vérifier également : filtre-a-air et filtre-a-huile (usure souvent simultanée)'),
       jsonb_build_object('element', 'Distinction avec autre filtre',
         'howToCheck', 'Chaque filtre a un rôle spécifique (air, huile, habitacle, carburant, boîte). Vérifier le type exact avant commande.')),
     ''),
    ('82', '24bb7b39026b7c757ea4f791e7a3dc11', '24bb7b39026b7c757ea4f791e7a3dc11', '36c09fa4fd6a51f0877655547310cc53',
     'Bien choisir son disque de frein : type, qualité et compatibilite',
     jsonb_build_array(
       jsonb_build_object('element', 'Essieu (avant ou arrière)',
         'howToCheck', 'Vérifiez l''essieu concerné via le sélecteur véhicule — avant et arrière ne sont pas interchangeables'),
       jsonb_build_object('element', 'Type de disque (plein ou ventilé)',
         'howToCheck', 'Confirmez le type d''origine via la référence constructeur ou le sélecteur véhicule'),
       jsonb_build_object('element', 'Diamètre et épaisseur',
         'howToCheck', 'Lisez les cotes gravées sur le disque existant ou consultez la fiche véhicule'),
       jsonb_build_object('element', 'Bague ABS intégrée',
         'howToCheck', 'Vérifiez si votre véhicule nécessite un disque avec bague ABS selon la fiche technique'),
       jsonb_build_object('element', 'Remplacement par paire',
         'howToCheck', 'Toujours sélectionner 2 disques identiques pour le même essieu — jamais un seul'),
       jsonb_build_object('element', 'Compatibilité norme ECE R90',
         'howToCheck', 'Vérifiez que la référence sélectionnée mentionne la conformité ECE R90 sur la fiche produit')),
     'Complétez votre révision freinage : découvrez nos plaquettes de frein, étriers de frein et flexibles de frein compatibles avec votre véhicule.'),
    ('416', '7e9654f8ffccea90d1c70bf9ac4a83c6', '7e9654f8ffccea90d1c70bf9ac4a83c6', '83a246dfff6cdcc4da9b04c40af16926',
     'Trouvez votre Filtre de boîte auto au meilleur prix',
     jsonb_build_array(
       jsonb_build_object('element', 'Compatibilité Filtre de boîte auto avec votre véhicule',
         'howToCheck', 'Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur'),
       jsonb_build_object('element', 'Équipementiers',
         'howToCheck', 'Mann Filter et Mahle/Knecht en premium'),
       jsonb_build_object('element', 'Pièces associées recommandées',
         'howToCheck', 'Vérifier également : filtre-a-air et filtre-a-huile (usure souvent simultanée)'),
       jsonb_build_object('element', 'Distinction avec autre filtre',
         'howToCheck', 'Chaque filtre a un rôle spécifique (air, huile, habitacle, carburant, boîte). Vérifier le type exact avant commande.')),
     ''),
    ('424', '6a96e88563e6c7dd839e6d35807a4c70', '6a96e88563e6c7dd839e6d35807a4c70', 'e89b669856c9dd79aea34e99a982f126',
     'Trouvez votre Filtre d''habitacle au meilleur prix',
     jsonb_build_array(
       jsonb_build_object('element', 'Compatibilité Filtre d''habitacle avec votre véhicule',
         'howToCheck', 'Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur'),
       jsonb_build_object('element', 'Équipementiers',
         'howToCheck', 'Mann Filter et Mahle/Knecht en premium'),
       jsonb_build_object('element', 'Pièces associées recommandées',
         'howToCheck', 'Vérifier également : filtre-a-air et filtre-a-huile (usure souvent simultanée)'),
       jsonb_build_object('element', 'Distinction avec autre filtre',
         'howToCheck', 'Chaque filtre a un rôle spécifique (air, huile, habitacle, carburant, boîte). Vérifier le type exact avant commande.')),
     '');

  PERFORM 1 FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_retour t ON g.r1s_pg_id = t.pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) IN (t.md5_avant, t.md5_accents)),
         count(*) FILTER (WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_guide_affiche_retour t JOIN public.__seo_r1_gamme_slots g ON g.r1s_pg_id = t.pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU guide_affiche (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  -- Autres colonnes : inchangées, sauf les accents que le déclencheur de la table remet dans
  -- r1s_arg1_content et r1s_arg2_content (7 et 82, non affichés).
  SELECT jsonb_object_agg(g.r1s_pg_id, to_jsonb(g) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object('r1s_arg1_content', public.restore_french_accents(g.r1s_arg1_content), 'r1s_arg2_content', public.restore_french_accents(g.r1s_arg2_content))) INTO v_reste
    FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_retour t ON g.r1s_pg_id = t.pg_id;

  UPDATE public.__seo_r1_gamme_slots g
     SET r1s_hero_subtitle = t.hero, r1s_safe_table_rows = t.lignes, r1s_family_cross_sell_intro = t.famille
    FROM nu_guide_affiche_retour t
   WHERE g.r1s_pg_id = t.pg_id AND md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) IN (t.md5_avant, t.md5_accents);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_guide_affiche_retour t JOIN public.__seo_r1_gamme_slots g ON g.r1s_pg_id = t.pg_id WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.r1s_pg_id, to_jsonb(g) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at') FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_retour t ON g.r1s_pg_id = t.pg_id) THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (retour) : une autre colonne a changé';
  END IF;
END
$nu_guide_affiche_retour$;
