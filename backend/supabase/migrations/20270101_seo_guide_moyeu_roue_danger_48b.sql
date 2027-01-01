-- =============================================================================
-- Migration : Moyeu de roue, guide d'achat, une réponse du guide seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_purchase_guide, gamme 653, 1 ligne(s), colonne sgpg_faq.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027, avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_guide_moyeu_roue_danger_48b.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_guide_moyeu_roue_danger_48b$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_guide_moyeu_roue_danger_48b (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_guide_moyeu_roue_danger_48b (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('85', 'R1', 'b8aee4fd1b3c1a54806862bf4c1f6223', '6fc183c6c3ff3f78557ee058ee2b6b8a', 1,
     $sec_txt$En cas de jeu anormal de la roue ou de degradation mesurable, il faut controler rapidement avant panne secondaire.$sec_txt$,
     $sec_txt$Si une roue a du jeu ou semble mal tenue, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgpg_faq::text) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgpg_faq::text) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_guide_moyeu_roue_danger_48b) t
    JOIN public.__seo_gamme_purchase_guide c ON c.sgpg_id::text = t.id AND c.sgpg_pg_id::text = '653';
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_guide_moyeu_roue_danger_48b : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_guide_moyeu_roue_danger_48b : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_guide_moyeu_roue_danger_48b LOOP
    SELECT c.sgpg_faq::text INTO STRICT v_texte FROM public.__seo_gamme_purchase_guide c
      WHERE c.sgpg_id::text = r.id AND c.sgpg_pg_id::text = '653' AND md5(c.sgpg_faq::text) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_guide_moyeu_roue_danger_48b WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_guide_moyeu_roue_danger_48b : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_purchase_guide SET sgpg_faq = v_texte::jsonb
      WHERE sgpg_id::text = r.id AND sgpg_pg_id::text = '653' AND md5(sgpg_faq::text) = r.md5_avant
      RETURNING md5(sgpg_faq::text) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_guide_moyeu_roue_danger_48b : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_guide_moyeu_roue_danger_48b$;
