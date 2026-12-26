-- =============================================================================
-- Migration : guide affiché de la page gamme R1, cinq filtres et disque de frein (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_r1_gamme_slots, gammes 7, 8, 9, 82, 416, 424, 6 lignes :
--               r1s_hero_subtitle, r1s_safe_table_rows, r1s_family_cross_sell_intro (7 et 82).
--               Aucun DDL, aucun DELETE. r1s_h1_override et adresses de page inchangés.
-- =============================================================================
-- POURQUOI : « au meilleur prix » sans preuve, mots de métier (« spin-on », « OEM », « média »),
--    lignes copiées d'un filtre à l'autre, « Mann Filter et Mahle/Knecht en premium », accents manquants,
--    normes d'huile sans source, intro de l'huile qui annonce des pièces absentes de la liste.
-- TEXTE : points à vérifier courts, repris des fiches WIKI et des textes corrigés de __seo_gamme.
-- CACHE : ces champs ne sont pas dans __gamme_page_cache ; invalidate_r1_caches n'est pas appelée.
--    Le nouveau texte apparaît quand le cache Redis de la réponse (1 heure) expire.
-- EFFET DU DÉCLENCHEUR : deux champs non affichés des gammes 7 et 82 (r1s_arg1_content et
--    r1s_arg2_content) reçoivent leurs accents : « références », « à temps ». Rien d'autre.
-- GARDE : chaque ligne est tenue par sa clé et le md5 de ses trois champs. État d'origine, ou état
--    d'origine aux accents du déclencheur près (82 : « qualité ») : écrite ; déjà corrigée : rien à faire ;
--    tout autre état : arrêt, rien n'est écrit. Passe avant ou après la migration du grand titre de la 82.
-- RETOUR : 20261226_seo_r1_guide_affiche_mandat_nu.down.sql, à la main.

DO $nu_guide_affiche_aller$
DECLARE
  v_total  constant integer := 6;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des trois champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  -- md5_accents : le même texte de départ une fois passé par le déclencheur d'accents.
  CREATE TEMP TABLE nu_guide_affiche_aller (pg_id text PRIMARY KEY, md5_avant text, md5_accents text, md5_apres text, hero text, lignes jsonb, famille text) ON COMMIT DROP;
  INSERT INTO nu_guide_affiche_aller (pg_id, md5_avant, md5_accents, md5_apres, hero, lignes, famille) VALUES
    ('7', 'a26db7be194d9607442f29af1668e904', 'a26db7be194d9607442f29af1668e904', '5d4cbdf1169081086abda960774fe03c',
     'Choisissez votre véhicule pour voir les filtres à huile prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Type de filtre',
         'howToCheck', 'À visser ou à cartouche : celui que demande votre moteur.'),
       jsonb_build_object('element', 'Joint',
         'howToCheck', 'Regardez sur la fiche du produit s''il est fourni avec le filtre.'),
       jsonb_build_object('element', 'Pièce recherchée',
         'howToCheck', 'Filtre à huile du moteur. Les filtres à air, à carburant et de boîte auto sont d''autres pièces.')),
     'Les autres filtres de votre voiture : filtre à air, filtre à carburant, filtre d''habitacle et filtre de boîte auto.'),
    ('8', 'c9e1dcc5ccf835f02bcfe9c4f6ab6ac5', 'c9e1dcc5ccf835f02bcfe9c4f6ab6ac5', '1724feeda46ca26c1d7c5868cde95105',
     'Choisissez votre véhicule pour voir les filtres à air prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Forme',
         'howToCheck', 'Plat ou rond : celle du boîtier de votre voiture.'),
       jsonb_build_object('element', 'Dimensions',
         'howToCheck', 'Comparez la longueur, la largeur et la hauteur, en millimètres, avec celles de la fiche du produit.'),
       jsonb_build_object('element', 'Moteur',
         'howToCheck', 'Diesel ou essence : prenez le filtre prévu pour le vôtre.'),
       jsonb_build_object('element', 'Pièce recherchée',
         'howToCheck', 'Filtre à air du moteur. Le filtre d''habitacle, ou filtre à pollen, est une autre pièce.')),
     ''),
    ('9', '3945490b71ccbcb578fd54c7e492e7fb', '3945490b71ccbcb578fd54c7e492e7fb', 'd0592a4fcb2fb5e15ddbcbe71a91c4c6',
     'Choisissez votre véhicule pour voir les filtres à carburant prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Carburant',
         'howToCheck', 'Diesel ou essence : celui de votre moteur.'),
       jsonb_build_object('element', 'Contenu',
         'howToCheck', 'Filtre complet avec son boîtier, ou élément filtrant seul.'),
       jsonb_build_object('element', 'Joints',
         'howToCheck', 'Regardez sur la fiche du produit s''ils sont fournis.')),
     ''),
    ('82', 'fc41f536bd796dbf0c3f35d375ce6518', '36c09fa4fd6a51f0877655547310cc53', '24bb7b39026b7c757ea4f791e7a3dc11',
     'Choisissez votre véhicule pour voir les disques de frein avant et arrière prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Essieu',
         'howToCheck', 'Avant ou arrière : celui où vous changez les disques.'),
       jsonb_build_object('element', 'Type de disque',
         'howToCheck', 'Plein ou ventilé : celui que le constructeur a prévu.'),
       jsonb_build_object('element', 'Dimensions',
         'howToCheck', 'Comparez le diamètre et la hauteur de l''ancien disque avec ceux de la fiche du produit.'),
       jsonb_build_object('element', 'Piste ABS',
         'howToCheck', 'Regardez si votre voiture demande un disque avec l''anneau lu par le capteur de l''ABS.'),
       jsonb_build_object('element', 'Quantité',
         'howToCheck', 'Deux disques par essieu : regardez si le produit en contient un ou deux.'),
       jsonb_build_object('element', 'Homologation',
         'howToCheck', 'Choisissez un disque homologué ECE R90 et prévu pour votre voiture.')),
     'Les autres pièces de freinage : plaquettes, étriers, flexibles et capteurs ABS.'),
    ('416', '83a246dfff6cdcc4da9b04c40af16926', '83a246dfff6cdcc4da9b04c40af16926', '7e9654f8ffccea90d1c70bf9ac4a83c6',
     'Choisissez votre véhicule pour voir les filtres de boîte auto prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Type de boîte',
         'howToCheck', 'Comparez celui de votre voiture avec celui de la fiche du produit.'),
       jsonb_build_object('element', 'Contenu',
         'howToCheck', 'Filtre seul, ou kit avec des joints et parfois l''huile.'),
       jsonb_build_object('element', 'Pièce recherchée',
         'howToCheck', 'Filtre de la boîte automatique. Le filtre à huile du moteur est une autre pièce.')),
     ''),
    ('424', 'e89b669856c9dd79aea34e99a982f126', 'e89b669856c9dd79aea34e99a982f126', '6a96e88563e6c7dd839e6d35807a4c70',
     'Choisissez votre véhicule pour voir les filtres d''habitacle prévus pour lui.',
     jsonb_build_array(
       jsonb_build_object('element', 'Type de filtre',
         'howToCheck', 'Classique ou à charbon actif, selon votre besoin.'),
       jsonb_build_object('element', 'Dimensions',
         'howToCheck', 'Comparez la longueur, la largeur et la hauteur, en millimètres, avec celles de la fiche du produit.'),
       jsonb_build_object('element', 'Pièce recherchée',
         'howToCheck', 'Filtre d''habitacle, ou filtre à pollen. Le filtre à air du moteur est une autre pièce.')),
     '');

  PERFORM 1 FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_aller t ON g.r1s_pg_id = t.pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) IN (t.md5_avant, t.md5_accents)),
         count(*) FILTER (WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_guide_affiche_aller t JOIN public.__seo_r1_gamme_slots g ON g.r1s_pg_id = t.pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU guide_affiche (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  -- Autres colonnes : inchangées, sauf les accents que le déclencheur de la table remet dans
  -- r1s_arg1_content et r1s_arg2_content (7 et 82, non affichés).
  SELECT jsonb_object_agg(g.r1s_pg_id, to_jsonb(g) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object('r1s_arg1_content', public.restore_french_accents(g.r1s_arg1_content), 'r1s_arg2_content', public.restore_french_accents(g.r1s_arg2_content))) INTO v_reste
    FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_aller t ON g.r1s_pg_id = t.pg_id;

  UPDATE public.__seo_r1_gamme_slots g
     SET r1s_hero_subtitle = t.hero, r1s_safe_table_rows = t.lignes, r1s_family_cross_sell_intro = t.famille
    FROM nu_guide_affiche_aller t
   WHERE g.r1s_pg_id = t.pg_id AND md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) IN (t.md5_avant, t.md5_accents);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_guide_affiche_aller t JOIN public.__seo_r1_gamme_slots g ON g.r1s_pg_id = t.pg_id WHERE md5(coalesce(g.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(g.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(g.r1s_family_cross_sell_intro, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.r1s_pg_id, to_jsonb(g) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at') FROM public.__seo_r1_gamme_slots g JOIN nu_guide_affiche_aller t ON g.r1s_pg_id = t.pg_id) THEN
    RAISE EXCEPTION 'mandat NU guide_affiche (aller) : une autre colonne a changé';
  END IF;
END
$nu_guide_affiche_aller$;
