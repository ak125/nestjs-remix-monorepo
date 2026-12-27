-- =============================================================================
-- Migration : trois grands titres de pages conseils (R3)
-- Date      : 2026-12-28
-- Scope     : public.__blog_advice, colonne ba_h1, 3 lignes. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : ces trois grands titres sont en capitales et mal construits.
-- GARDE : chaque ligne est tenue par sa gamme et son texte exact ; sinon erreur, rien n'est écrit.
-- RETOUR : 20261228_seo_r3_grands_titres_capitales.down.sql, à la main.

DO $h1_r3$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_rows  integer;
BEGIN
  CREATE TEMP TABLE h1_r3 (pg_id text PRIMARY KEY, avant text, apres text) ON COMMIT DROP;
  INSERT INTO h1_r3 (pg_id, avant, apres) VALUES
    ('48', 'SYMPTÔMES BUTÉE D''EMBRAYAGE HS', 'Symptômes d''une butée d''embrayage HS'),
    ('247', 'SYMPTÔMES SUPPORT MOTEUR ET BOÎTE VITESSE HS', 'Symptômes d''un support moteur ou de boîte de vitesses HS'),
    ('478', 'CHANGEMENT DU CÂBLE D''EMBRAYAGE HS', 'Changer un câble d''embrayage HS');
  SELECT count(*) FILTER (WHERE a.ba_h1 = t.avant), count(*) FILTER (WHERE a.ba_h1 = t.apres)
    INTO v_avant, v_apres
    FROM h1_r3 t JOIN public.__blog_advice a ON a.ba_pg_id::text = t.pg_id;
  IF v_apres = v_total THEN
    RAISE NOTICE 'grands titres R3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'grands titres R3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  UPDATE public.__blog_advice a SET ba_h1 = t.apres
    FROM h1_r3 t WHERE a.ba_pg_id::text = t.pg_id AND a.ba_h1 = t.avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'grands titres R3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;
END
$h1_r3$;
