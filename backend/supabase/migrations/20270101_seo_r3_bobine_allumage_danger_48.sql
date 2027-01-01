-- =============================================================================
-- Migration : Bobine d'allumage, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 689, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027, avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r3_bobine_allumage_danger_48.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bobine_allumage_danger_48$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bobine_allumage_danger_48 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bobine_allumage_danger_48 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-689-S7-1771439200332', 'S7', 'e3e9c1b38e148efa2b2fcd9ee24caef1', 'bd745f06cab73c29f4d75de4eb334954', 1,
     $sec_txt$Contact coupé, échangez la bobine avec celle d'un autre cylindre. Si le raté reste au même cylindre, faites contrôler l'injecteur.$sec_txt$,
     $sec_txt$Ne touchez pas à l'allumage. En cas de ratés, ne roulez pas. Faites dépanner la voiture et faites contrôler en atelier la bobine, la bougie et l'injecteur.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_allumage_danger_48) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bobine_allumage_danger_48 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bobine_allumage_danger_48 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_allumage_danger_48 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bobine_allumage_danger_48 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_allumage_danger_48 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '689' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_allumage_danger_48 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_bobine_allumage_danger_48$;
