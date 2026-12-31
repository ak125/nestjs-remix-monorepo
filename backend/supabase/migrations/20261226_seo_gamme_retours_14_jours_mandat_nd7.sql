-- =============================================================================
-- Migration : retours sous 14 jours dans 12 textes de gammes (mandat ND, complément ND-7)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, 12 lignes, sg_content seulement. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI, décisions de Marwane du 24 déc. 2026 :
-- * question 167 : le délai de retour est de 14 jours, plus de 30 ;
-- * question 174 : une pièce montée n'est pas refusée d'office, on déduit la valeur
--   qu'elle a perdue. « pour toute pièce non montée » part donc aussi.
-- ORDRE : après tout le lot « plaquette, disque et conseils », dont ces deux migrations :
--   1. 20261226_seo_r1_plaquette_de_frein_texte_corrige_mandat_nx.sql, qui retire elle-même
--      l'ancien délai de la gamme 402 : cette gamme n'est donc pas ici ;
--   2. 20261226_seo_r1_guide_achat_sans_lien_mandat_oc.sql, qui change les gammes 2, 13, 188,
--      273 et 479 : leurs textes de départ sont ceux qu'elle laisse.
--   Lancée avant la seconde, cette migration s'arrête sans rien écrire.
--   Le même jour, dans l'ordre : pages légales, pages véhicules R8, puis celle-ci.
-- GARDE : chaque ligne est tenue par ses clés et le md5 de son texte. Une seule ligne
--   différente arrête tout, rien n'est écrit.
-- RETOUR : 20261226_seo_gamme_retours_14_jours_mandat_nd7.down.sql, à la main, avant tout
--   retour du lot « plaquette, disque et conseils ».

DO $nd7_gammes_aller$
DECLARE
  v_total  constant integer := 12;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Une phrase par ligne, présente une seule fois dans le texte de départ.
  CREATE TEMP TABLE nd7_gammes_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, avant text, apres text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nd7_gammes_aller (sg_id, sg_pg_id, md5_avant, md5_apres, avant, apres) VALUES
    ('2', '2', 'ba26dbc9bbee816fc2501f1f8c0f0905', '70d135e7d1a51f2fc9c86713a9607383', 'Retours sous 30 jours.', 'Retours sous 14 jours.'),
    ('3', '4', '7b3c47110947743e0e24fbcf41cdfb0e', 'f6abf5f08eabd135d2dd533c1103c592', 'Retours sous 30 jours pour toute pièce non montée.', 'Retours sous 14 jours.'),
    ('9', '13', '476743857ce7d0341cd81e96a8a23bf4', '07fe6562c9da4e538a3770603eced95b', 'Retours sous 30 jours.', 'Retours sous 14 jours.'),
    ('13', '50', 'a74f7efa69316c0e36d7cc911f47b0c8', '1d12eb498771c063535cf8d6f98adfdc', 'Retours sous 30 jours.', 'Retours sous 14 jours.'),
    ('18', '78', '4e2f31474eba0c011c37273b4e44d53f', '5cf58e3ece3c2c890a43741ef425c86c', 'Retours sous 30 jours pour toute pièce non montée.', 'Retours sous 14 jours.'),
    ('20', '83', 'bff36107e190b8c92602e54d95248ef9', 'd641a0d4fac0491dcac359acbc1c45d9', 'Retours 30 jours.', 'Retours sous 14 jours.'),
    ('22', '124', '82b462f71e4844e48dfae9b3bba04f83', '6110c1e10d5b150d5552929963eddb88', 'Retours 30 jours.', 'Retours sous 14 jours.'),
    ('25', '188', '38b5f2759e11afe3f9bbb62ad6fb4851', 'c230e0768dfeb56184e060c619ec1475', 'Retours sous 30 jours.', 'Retours sous 14 jours.'),
    ('33', '273', '8583ff4583ac6a36ac1ec1958baf102d', 'a3874db72fa9651aeed1dcb9fbca8d90', 'Retours sous 30 jours pour toute pièce non montée.', 'Retours sous 14 jours.'),
    ('66', '470', '8c6dbfe4036c2adbe47d03c465996467', '36a9baf0b62159f07b873ade564fa658', 'Retours 30 jours.', 'Retours sous 14 jours.'),
    ('70', '479', '3d8f0e9d37708aa5f095fac39e13c0b7', '02560e3cabd8485fc5046649d6e7762d', 'Retours sous 30 jours.', 'Retours sous 14 jours.'),
    ('90', '854', '84b880d3278eafa86d5e58bdcf93dd73', 'da96b7521582de0e2e81ba32bd1bdf63', 'Retours sous 30 jours.', 'Retours sous 14 jours.');

  -- Lignes tenues jusqu'à la fin : rien ne change entre la garde et l'écriture.
  PERFORM 1 FROM public.__seo_gamme g JOIN nd7_gammes_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(g.sg_content) = t.md5_avant),
         count(*) FILTER (WHERE md5(g.sg_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nd7_gammes_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat ND-7 gammes (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat ND-7 gammes (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') INTO v_reste
    FROM public.__seo_gamme g JOIN nd7_gammes_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = replace(g.sg_content, t.avant, t.apres)
    FROM nd7_gammes_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(g.sg_content) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat ND-7 gammes (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres
    FROM nd7_gammes_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id
   WHERE md5(g.sg_content) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat ND-7 gammes (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') FROM public.__seo_gamme g JOIN nd7_gammes_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat ND-7 gammes (aller) : une autre colonne a changé';
  END IF;
END
$nd7_gammes_aller$;
