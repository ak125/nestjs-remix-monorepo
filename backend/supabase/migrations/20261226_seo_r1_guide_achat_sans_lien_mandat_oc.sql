-- =============================================================================
-- Migration : pages gammes R1, retirer la mention « guide d'achat » restée sans lien (mandat OC)
-- =============================================================================
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme (sg_content), 17 lignes. Aucun DDL, aucun DELETE. Titres,
--    descriptions et brouillons inchangés.
-- POURQUOI : le serveur retire tout lien vers /blog-pieces-auto/guide-achat/ quand la page
--    conseils est déjà liée. Le client lisait donc « Notre guide d'achat… » sans lien.
-- TEXTE : la phrase ou l'élément de liste qui ne servait qu'au guide est retiré ; les gammes 7, 8
--    et 82 gardent « consultez la définition… » avec son lien. Rien d'autre. Gamme 402 exclue.
-- GARDE : chaque ligne est tenue par sa gamme et le md5 de son texte. Les 17 au texte d'origine :
--    corrigées. Toutes déjà corrigées : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ACCENTS : le déclencheur de la table ne change aucun mot de ces 17 textes.
-- RETOUR : 20261226_seo_r1_guide_achat_sans_lien_mandat_oc.down.sql, à la main.

DO $oc_guide_r1$
DECLARE
  v_total  constant integer := 17;
  v_lignes integer;
  v_avant  integer;
  v_apres  integer;
  v_reste  jsonb;
BEGIN
  -- Empreintes : md5 du texte seul. Deux valeurs quand le déclencheur d'accents réécrit un mot.
  CREATE TEMP TABLE oc_guide_r1 (pg_id text PRIMARY KEY, md5_avant text[], md5_apres text[], place integer, ancien text, nouveau text) ON COMMIT DROP;
  INSERT INTO oc_guide_r1 (pg_id, md5_avant, md5_apres, place, ancien, nouveau) VALUES
    ('2', ARRAY['95e550091c96ee857f0608f2b7339a6d'], ARRAY['ba26dbc9bbee816fc2501f1f8c0f0905'], 3850,
     ' Notre <a href="/blog-pieces-auto/guide-achat/demarreur">guide d''achat démarreur</a> détaille les critères.',
     ''),
    ('7', ARRAY['f3768d85f9e58b31c329442f75e0b2d9'], ARRAY['89b81492f93b0fd7f99b16bb8f4baea4'], 1372,
     'consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-huile">guide d''achat du filtre à huile</a> et la ',
     'consultez la '),
    ('8', ARRAY['390e1ae2fedcbe011cb9fe98b4aef7ee'], ARRAY['fadf8394e34ce9a400b2268cea6460d4'], 1124,
     'consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-air">guide d''achat du filtre à air</a> et la ',
     'consultez la '),
    ('10', ARRAY['2b977267a9c6daa019ceb382faae49bb'], ARRAY['9f8e14d7b2db0458687628c7ac778661'], 3853,
     '<li><a href="/blog-pieces-auto/guide-achat/courroie-d-accessoire">Guide d''achat courroie d''accessoire</a></li>' || chr(10),
     ''),
    ('13', ARRAY['9c8acec6f3029a8131b03daca943a418'], ARRAY['476743857ce7d0341cd81e96a8a23bf4'], 5013,
     ' Consultez notre <a href="/blog-pieces-auto/guide-achat/cardan">guide d''achat cardan</a>.',
     ''),
    ('82', ARRAY['e985db8f25d02002a4cc70e273675eb3'], ARRAY['8c3dd551a2a66518afa316877775d1a4'], 1873,
     'consultez notre <a href="/blog-pieces-auto/guide-achat/disque-de-frein">guide d''achat du disque de frein</a> et la ',
     'consultez la '),
    ('123', ARRAY['3452ad29dee95842c8f4d01e49cc77af'], ARRAY['80aaa38eb79c9b91e7cc708142d8a621'], 877,
     ' · <a href="/blog-pieces-auto/guide-achat/tambour-de-frein">Guide d''achat</a>',
     ''),
    ('158', ARRAY['fa91538be52855efa8de48b8fc15833c'], ARRAY['58ac3ce8006fee90a62466070559dcaa'], 2764,
     '<li><a href="/blog-pieces-auto/guide-achat/corps-papillon">Guide d''achat boîtier papillon</a></li>' || chr(10),
     ''),
    ('188', ARRAY['55754b470d0c2fa5a707206447e754d1'], ARRAY['38b5f2759e11afe3f9bbb62ad6fb4851'], 4378,
     ' Notre <a href="/blog-pieces-auto/guide-achat/ressort-de-suspension">guide d''achat ressort de suspension</a> détaille les critères.',
     ''),
    ('247', ARRAY['b5e854098316069e325b4126ac4b8785'], ARRAY['66f3ef88a7672faab0158f780c83aae2'], 4880,
     '<li><a href="/blog-pieces-auto/guide-achat/support-moteur">Guide d''achat support moteur</a> — critères de choix détaillés</li>' || chr(10),
     ''),
    ('273', ARRAY['570d02e9866b3d5bd0e11489a8cf8105'], ARRAY['8583ff4583ac6a36ac1ec1958baf102d'], 6039,
     ' Consultez notre <a href="/blog-pieces-auto/guide-achat/bras-de-suspension">guide d''achat bras de suspension</a> pour approfondir.',
     ''),
    ('307', ARRAY['cdfbf2cc1847dc39a0cf31890bf81cbc'], ARRAY['0705499085976e81ac36492de8e44866'], 3344,
     '<li><a href="/blog-pieces-auto/guide-achat/kit-de-distribution">Guide d''achat kit de distribution</a></li>' || chr(10),
     ''),
    ('475', ARRAY['c00741ab340b1d8511a2cb66fe6895f5'], ARRAY['a3b50814efbba0d418f39ac288037e18'], 3764,
     '<li><a href="/blog-pieces-auto/guide-achat/durite-de-refroidissement">Guide d''achat durite de refroidissement</a></li>' || chr(10),
     ''),
    ('479', ARRAY['e0858a85cbde2df5052d6da8cba3fda0'], ARRAY['3d8f0e9d37708aa5f095fac39e13c0b7'], 4302,
     ' Notre <a href="/blog-pieces-auto/guide-achat/kit-d-embrayage">guide d''achat kit d''embrayage</a> détaille les critères de choix.',
     ''),
    ('655', ARRAY['7ef0caa3ab0436712b9ffc6af482125e'], ARRAY['e967e028c5e493e54df1894726f202d6'], 2222,
     '<li><a href="/blog-pieces-auto/guide-achat/roulement-de-roue">Guide d''achat roulement de roue</a></li>' || chr(10),
     ''),
    ('689', ARRAY['20b3abb31a5d8cd5afd1cc1ed06e5780'], ARRAY['fae7eb3675471419761d5d216042e0cd'], 2164,
     '<li><a href="/blog-pieces-auto/guide-achat/bobine-d-allumage">Guide d''achat bobine d''allumage</a></li>' || chr(10),
     ''),
    ('1145', ARRAY['aa7a23a23360d0dc620d0f5f8a798624'], ARRAY['3530132c076a94c74224e3ceab8c8fe5'], 1205,
     ' · <a href="/blog-pieces-auto/guide-achat/vanne-egr">Guide d''achat</a>',
     '');

  PERFORM 1 FROM public.__seo_gamme c JOIN oc_guide_r1 t ON c.sg_pg_id = t.pg_id FOR UPDATE OF c;

  SELECT count(*),
         count(*) FILTER (WHERE md5(coalesce(c.sg_content, '')) = ANY (t.md5_avant)),
         count(*) FILTER (WHERE md5(coalesce(c.sg_content, '')) = ANY (t.md5_apres))
    INTO v_lignes, v_avant, v_apres
    FROM oc_guide_r1 t JOIN public.__seo_gamme c ON c.sg_pg_id = t.pg_id;

  IF v_lignes = v_total AND v_apres = v_total THEN
    RAISE NOTICE 'mandat OC oc_guide_r1 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> v_total OR v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r1 : % ligne(s) trouvée(s), % au texte attendu sur % ; rien n''est écrit', v_lignes, v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sg_id, to_jsonb(c) - 'sg_content') INTO v_reste
    FROM public.__seo_gamme c JOIN oc_guide_r1 t ON c.sg_pg_id = t.pg_id;

  UPDATE public.__seo_gamme c
     SET sg_content = left(c.sg_content, t.place - 1) || t.nouveau || substr(c.sg_content, t.place + length(t.ancien))
    FROM oc_guide_r1 t
   WHERE c.sg_pg_id = t.pg_id
     AND md5(coalesce(c.sg_content, '')) = ANY (t.md5_avant)
     AND substr(c.sg_content, t.place, length(t.ancien)) = t.ancien;
  GET DIAGNOSTICS v_lignes = ROW_COUNT;
  IF v_lignes <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r1 : % ligne(s) écrite(s) au lieu de % ; rien n''est écrit', v_lignes, v_total;
  END IF;

  -- Relecture : texte attendu, autres colonnes identiques.
  SELECT count(*) INTO v_apres
    FROM oc_guide_r1 t JOIN public.__seo_gamme c ON c.sg_pg_id = t.pg_id
   WHERE md5(coalesce(c.sg_content, '')) = ANY (t.md5_apres);
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r1 : % texte(s) relu(s) conforme(s) sur % ; rien n''est écrit', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sg_id, to_jsonb(c) - 'sg_content')
       FROM public.__seo_gamme c JOIN oc_guide_r1 t ON c.sg_pg_id = t.pg_id) THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r1 : une autre colonne a changé ; rien n''est écrit';
  END IF;
END
$oc_guide_r1$;
