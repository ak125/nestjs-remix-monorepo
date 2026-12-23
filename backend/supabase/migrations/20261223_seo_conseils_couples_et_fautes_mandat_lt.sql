-- =============================================================================
-- Migration : serrages sans source (2 gammes) et 2 phrases fautives (mandat LT)
-- Date      : 2026-12-23
-- Scope     : public.__seo_gamme_conseil (sgc_content), 4 lignes :
--               pg 9 filtre à carburant S4_REPOSE, pg 7 filtre à huile S5, S6, S8 ;
--             public.__seo_gamme (sg_content), 1 ligne :
--               sg_id 4, page R1 du filtre à huile ;
--             public.__blog_advice (ba_content, ba_preview), 2 lignes :
--               82 carter d'huile, 87 pulseur d'air d'habitacle.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : P52, pas de chiffre technique sans sources concordantes.
-- Filtre à carburant : aucune capture RAW ne donne 18-25, 20-30 ni 3-5 Nm.
-- Filtre à huile, serrage : les sources divergent (Nissan Juke 2/3 de tour ; Filtron
-- 3/4 à 1 tour d'habitude, l'indication du filtre ou de l'emballage faisant référence).
-- Le texte renvoie donc à l'indication du constructeur ou du filtre.
-- Filtre à huile, suintement : aucune source ne donne un resserrage d'un quart de
-- tour ; le texte renvoie à un contrôle par un professionnel.
-- Les 2 lignes du blog : fautes de français seulement (complément LT-2).
-- GARDE : chaque texte est tenu par son md5. Les 9 à l'état d'origine : corrigés.
-- Les 9 déjà corrigés : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- Le md5 est relu après écriture, car des déclencheurs d'accents réécrivent ces
-- textes. Celui de __seo_gamme repasse aussi sur sg_title et sg_descrip : toute
-- autre colonne de cette ligne doit ressortir identique, sinon erreur.
-- EFFET ATTENDU : le déclencheur trg_gpc_invalidate_seo_gamme marque périmé le cache
-- de la gamme 7 (__gamme_page_cache, __seo_r1_related_blocks_cache) ; il se recalcule
-- à la lecture suivante.

DO $mandat_lt$
DECLARE
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_r1     jsonb;
  r        record;
BEGIN
  CREATE TEMP TABLE lt_textes (cible text, id text, champ text, md5_avant text, md5_apres text) ON COMMIT DROP;
  INSERT INTO lt_textes (cible, id, champ, md5_avant, md5_apres) VALUES
    ('conseil', '34', 'sgc_content', '7030a7942cfbc315f94245e781db7cbd', '6a004c1f34cc1608986109165cf5e74b'),
    ('conseil', 'conseil-7-S5-1771371936739', 'sgc_content', '82e191ba4726a538cd43d245072836fd', '28a2736fefe3d6283731301cc168a93d'),
    ('conseil', 'conseil-7-S8-1771509122681', 'sgc_content', '9be3bc58aa936862087129c4518fdf26', '02bbf51c9b36348c0581bb262401d244'),
    ('conseil', 'conseil-7-S6-1771938637895', 'sgc_content', '833567ccce93e272c983ade2b58d54d8', '43c2b4fb6d4be718b38c228504b0c0d7'),
    ('r1', '4', 'sg_content', '2aaf4b8d8cd3a16625afe7615531c377', '2d8d956ec60a46a91d83931f93f7acbe'),
    ('blog', '82', 'ba_content', '9796614dc121548c1b459334f1873567', 'bb2ed64118edd934f498c7ac87dbe636'),
    ('blog', '82', 'ba_preview', 'ec798b735662c03fe9503f6bb6571a10', '91e3fba143ccfc11ed759a759db3b70d'),
    ('blog', '87', 'ba_content', 'c16a1945e26d48553f1a67632324e79c', '5bc54893315c7b11354bdf816b6d770b'),
    ('blog', '87', 'ba_preview', '93eab7af498724c524ee8a98af85a1c1', '389282edeb0e16b2ab02f04bdf4c745f');

  CREATE TEMP TABLE lt_phrases (n integer, cible text, id text, champ text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO lt_phrases (n, cible, id, champ, avant, apres) VALUES
    (1, 'conseil', '34', 'sgc_content',
      'puis au couple constructeur (généralement 18-25 Nm)',
      'puis au couple indiqué par le constructeur'),
    (2, 'conseil', '34', 'sgc_content',
      'serrer au couple (20-30 Nm selon véhicule)',
      'serrer au couple indiqué par le constructeur'),
    (3, 'conseil', '34', 'sgc_content',
      'Serrer les colliers de durite à 3-5 Nm.',
      'Serrer les colliers de durite selon les indications du constructeur.'),
    (4, 'conseil', 'conseil-7-S5-1771371936739', 'sgc_content',
      'serrer à la main puis d''un demi-tour à trois quarts de tour seulement',
      'visser jusqu''au contact du joint, puis serrer selon l''indication portée sur le filtre ou son emballage'),
    (5, 'conseil', 'conseil-7-S8-1771509122681', 'sgc_content',
      'Serrage à la main + 3/4 de tour.',
      'Visser jusqu''au contact du joint, puis serrer selon l''indication portée sur le filtre ou son emballage.'),
    (6, 'conseil', 'conseil-7-S6-1771938637895', 'sgc_content',
      'Si suintement, resserrer d un quart de tour maximum.',
      'Si suintement, faire contrôler le joint et le serrage par un professionnel.'),
    (7, 'r1', '4', 'sg_content',
      'visser à la main + ¾ de tour',
      'visser jusqu''au contact du joint, puis serrer selon l''indication du filtre ou de son emballage'),
    (8, 'blog', '82', 'ba_content',
      'ne va pas plus assurer la lubrification du moteur ce qui peux amener',
      'ne peut plus assurer la lubrification du moteur ce qui peut amener'),
    (9, 'blog', '82', 'ba_preview',
      'ne va pas plus assurer la lubrification du moteur ce qui peux amener',
      'ne peut plus assurer la lubrification du moteur ce qui peut amener'),
    (10, 'blog', '87', 'ba_content',
      'ne va pas plus assurer de souffler l''air dans l''habitacle',
      'ne souffle plus correctement l''air dans l''habitacle'),
    (11, 'blog', '87', 'ba_preview',
      'ne va pas plus assurer de souffler l''air dans l''habitacle',
      'ne souffle plus correctement l''air dans l''habitacle');

  PERFORM 1 FROM public.__seo_gamme_conseil
    WHERE sgc_id IN (SELECT id FROM lt_textes WHERE cible = 'conseil') FOR UPDATE;
  PERFORM 1 FROM public.__seo_gamme
    WHERE sg_id IN (SELECT id FROM lt_textes WHERE cible = 'r1') FOR UPDATE;
  PERFORM 1 FROM public.__blog_advice
    WHERE ba_id IN (SELECT id FROM lt_textes WHERE cible = 'blog') FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(t.texte) = l.md5_avant),
         count(*) FILTER (WHERE md5(t.texte) = l.md5_apres)
    INTO v_avant, v_apres
    FROM lt_textes l
    JOIN LATERAL (
      SELECT c.sgc_content AS texte
        FROM public.__seo_gamme_conseil c
       WHERE l.cible = 'conseil' AND c.sgc_id = l.id
      UNION ALL
      SELECT g.sg_content
        FROM public.__seo_gamme g
       WHERE l.cible = 'r1' AND g.sg_id = l.id
      UNION ALL
      SELECT CASE l.champ WHEN 'ba_content' THEN b.ba_content ELSE b.ba_preview END
        FROM public.__blog_advice b
       WHERE l.cible = 'blog' AND b.ba_id = l.id
    ) t ON true;

  IF v_apres = 9 THEN
    RAISE NOTICE 'mandat LT : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_avant <> 9 THEN
    RAISE EXCEPTION 'mandat LT : textes modifiés depuis le relevé (% sur 9 au md5 attendu, % déjà faits)',
      v_avant, v_apres;
  END IF;

  SELECT to_jsonb(g) - 'sg_content' INTO v_r1 FROM public.__seo_gamme g WHERE g.sg_id = '4';

  FOR r IN SELECT * FROM lt_phrases ORDER BY n LOOP
    IF r.cible = 'conseil' THEN
      UPDATE public.__seo_gamme_conseil
         SET sgc_content = replace(sgc_content, r.avant, r.apres)
       WHERE sgc_id = r.id
         AND length(sgc_content) - length(replace(sgc_content, r.avant, '')) = length(r.avant);
    ELSIF r.cible = 'r1' THEN
      UPDATE public.__seo_gamme
         SET sg_content = replace(sg_content, r.avant, r.apres)
       WHERE sg_id = r.id
         AND length(sg_content) - length(replace(sg_content, r.avant, '')) = length(r.avant);
    ELSIF r.champ = 'ba_content' THEN
      UPDATE public.__blog_advice
         SET ba_content = replace(ba_content, r.avant, r.apres)
       WHERE ba_id = r.id
         AND length(ba_content) - length(replace(ba_content, r.avant, '')) = length(r.avant);
    ELSE
      UPDATE public.__blog_advice
         SET ba_preview = replace(ba_preview, r.avant, r.apres)
       WHERE ba_id = r.id
         AND length(ba_preview) - length(replace(ba_preview, r.avant, '')) = length(r.avant);
    END IF;
    GET DIAGNOSTICS v_rows = ROW_COUNT;
    IF v_rows <> 1 THEN
      RAISE EXCEPTION 'mandat LT : phrase % trouvée dans % ligne, 1 attendue', r.n, v_rows;
    END IF;
  END LOOP;

  SELECT count(*) FILTER (WHERE md5(t.texte) = l.md5_avant),
         count(*) FILTER (WHERE md5(t.texte) = l.md5_apres)
    INTO v_avant, v_apres
    FROM lt_textes l
    JOIN LATERAL (
      SELECT c.sgc_content AS texte
        FROM public.__seo_gamme_conseil c
       WHERE l.cible = 'conseil' AND c.sgc_id = l.id
      UNION ALL
      SELECT g.sg_content
        FROM public.__seo_gamme g
       WHERE l.cible = 'r1' AND g.sg_id = l.id
      UNION ALL
      SELECT CASE l.champ WHEN 'ba_content' THEN b.ba_content ELSE b.ba_preview END
        FROM public.__blog_advice b
       WHERE l.cible = 'blog' AND b.ba_id = l.id
    ) t ON true;
  IF v_apres <> 9 THEN
    RAISE EXCEPTION 'mandat LT : % textes sur 9 au md5 attendu après écriture', v_apres;
  END IF;
  IF (SELECT to_jsonb(g) - 'sg_content' FROM public.__seo_gamme g WHERE g.sg_id = '4') IS DISTINCT FROM v_r1 THEN
    RAISE EXCEPTION 'mandat LT : une autre colonne de __seo_gamme a changé (titre, description ou H1)';
  END IF;
END
$mandat_lt$;
