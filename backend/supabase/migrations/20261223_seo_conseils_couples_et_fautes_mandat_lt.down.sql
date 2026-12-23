-- =============================================================================
-- Retour arrière de 20261223_seo_conseils_couples_et_fautes_mandat_lt.sql
-- Date      : 2026-12-23
-- Scope     : public.__seo_gamme_conseil (sgc_content), 3 lignes ;
--             public.__blog_advice (ba_content, ba_preview), 2 lignes.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- Ignoré par le moteur (README) : à lancer à la main, dans une transaction.
-- Rend les 7 md5 d'origine ; refuse si un texte a changé depuis l'aller.

DO $mandat_lt$
DECLARE
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  r        record;
BEGIN
  CREATE TEMP TABLE lt_textes (cible text, id text, champ text, md5_avant text, md5_apres text) ON COMMIT DROP;
  INSERT INTO lt_textes (cible, id, champ, md5_avant, md5_apres) VALUES
    ('conseil', '34', 'sgc_content', '6a004c1f34cc1608986109165cf5e74b', '7030a7942cfbc315f94245e781db7cbd'),
    ('conseil', 'conseil-7-S5-1771371936739', 'sgc_content', '28a2736fefe3d6283731301cc168a93d', '82e191ba4726a538cd43d245072836fd'),
    ('conseil', 'conseil-7-S8-1771509122681', 'sgc_content', '02bbf51c9b36348c0581bb262401d244', '9be3bc58aa936862087129c4518fdf26'),
    ('blog', '82', 'ba_content', 'bb2ed64118edd934f498c7ac87dbe636', '9796614dc121548c1b459334f1873567'),
    ('blog', '82', 'ba_preview', '91e3fba143ccfc11ed759a759db3b70d', 'ec798b735662c03fe9503f6bb6571a10'),
    ('blog', '87', 'ba_content', '5bc54893315c7b11354bdf816b6d770b', 'c16a1945e26d48553f1a67632324e79c'),
    ('blog', '87', 'ba_preview', '389282edeb0e16b2ab02f04bdf4c745f', '93eab7af498724c524ee8a98af85a1c1');

  CREATE TEMP TABLE lt_phrases (n integer, cible text, id text, champ text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO lt_phrases (n, cible, id, champ, avant, apres) VALUES
    (1, 'conseil', '34', 'sgc_content',
      'puis au couple indiqué par le constructeur',
      'puis au couple constructeur (généralement 18-25 Nm)'),
    (2, 'conseil', '34', 'sgc_content',
      'serrer au couple indiqué par le constructeur',
      'serrer au couple (20-30 Nm selon véhicule)'),
    (3, 'conseil', '34', 'sgc_content',
      'Serrer les colliers de durite selon les indications du constructeur.',
      'Serrer les colliers de durite à 3-5 Nm.'),
    (4, 'conseil', 'conseil-7-S5-1771371936739', 'sgc_content',
      'visser jusqu''au contact du joint, puis serrer selon l''indication portée sur le filtre ou son emballage',
      'serrer à la main puis d''un demi-tour à trois quarts de tour seulement'),
    (5, 'conseil', 'conseil-7-S8-1771509122681', 'sgc_content',
      'Visser jusqu''au contact du joint, puis serrer selon l''indication portée sur le filtre ou son emballage.',
      'Serrage à la main + 3/4 de tour.'),
    (6, 'blog', '82', 'ba_content',
      'ne peut plus assurer la lubrification du moteur ce qui peut amener',
      'ne va pas plus assurer la lubrification du moteur ce qui peux amener'),
    (7, 'blog', '82', 'ba_preview',
      'ne peut plus assurer la lubrification du moteur ce qui peut amener',
      'ne va pas plus assurer la lubrification du moteur ce qui peux amener'),
    (8, 'blog', '87', 'ba_content',
      'ne souffle plus correctement l''air dans l''habitacle',
      'ne va pas plus assurer de souffler l''air dans l''habitacle'),
    (9, 'blog', '87', 'ba_preview',
      'ne souffle plus correctement l''air dans l''habitacle',
      'ne va pas plus assurer de souffler l''air dans l''habitacle');

  PERFORM 1 FROM public.__seo_gamme_conseil
    WHERE sgc_id IN (SELECT id FROM lt_textes WHERE cible = 'conseil') FOR UPDATE;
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
      SELECT CASE l.champ WHEN 'ba_content' THEN b.ba_content ELSE b.ba_preview END
        FROM public.__blog_advice b
       WHERE l.cible = 'blog' AND b.ba_id = l.id
    ) t ON true;

  IF v_apres = 7 THEN
    RAISE NOTICE 'mandat LT : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_avant <> 7 THEN
    RAISE EXCEPTION 'mandat LT : textes modifiés depuis le relevé (% sur 7 au md5 attendu, % déjà faits)',
      v_avant, v_apres;
  END IF;

  FOR r IN SELECT * FROM lt_phrases ORDER BY n LOOP
    IF r.cible = 'conseil' THEN
      UPDATE public.__seo_gamme_conseil
         SET sgc_content = replace(sgc_content, r.avant, r.apres)
       WHERE sgc_id = r.id
         AND length(sgc_content) - length(replace(sgc_content, r.avant, '')) = length(r.avant);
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
      SELECT CASE l.champ WHEN 'ba_content' THEN b.ba_content ELSE b.ba_preview END
        FROM public.__blog_advice b
       WHERE l.cible = 'blog' AND b.ba_id = l.id
    ) t ON true;
  IF v_apres <> 7 THEN
    RAISE EXCEPTION 'mandat LT : % textes sur 7 au md5 attendu après écriture', v_apres;
  END IF;
END
$mandat_lt$;
