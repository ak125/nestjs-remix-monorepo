-- =============================================================================
-- Migration : Lève-vitre, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1561, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_leve_vitre_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_leve_vitre_lecture_entiere$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_leve_vitre_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_leve_vitre_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('616', 'S4_REPOSE', 'e5a097567f02b320740d6c19d08a30a7', 'f6757f08c59e2d25918e57fdd44c1741', 1,
     $sec_txt$ avant de visser les fixations définitives, pour pouvoir vérifier le sens de rotation sans démonter à nouveau. Tester brièvement les deux sens de commande (montée/descente) à ce stade.$sec_txt$,
     $sec_txt$ batterie débranchée. N'actionnez pas le mécanisme à ce stade.$sec_txt$),
    ('616', 'S4_REPOSE', 'e5a097567f02b320740d6c19d08a30a7', 'f6757f08c59e2d25918e57fdd44c1741', 2,
     $sec_txt$un mécanisme mal fixé génère des bruits de vibration et peut se désynchroniser.$sec_txt$,
     $sec_txt$un mécanisme mal fixé génère des bruits de vibration et peut se désynchroniser. Maintenez la vitre avec le dispositif prévu et fixez le mécanisme selon la notice avant de l'actionner. Pour chaque essai, gardez les mains hors de la portière et de la course de la vitre. Coupez l'alimentation selon la notice avant de reprendre le montage.$sec_txt$),
    ('616', 'S4_REPOSE', 'e5a097567f02b320740d6c19d08a30a7', 'f6757f08c59e2d25918e57fdd44c1741', 3,
     $sec_txt$Maintenir la vitre à la main pendant l'opération.$sec_txt$,
     $sec_txt$Maintenir la vitre avec le dispositif prévu pendant l'opération.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_leve_vitre_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1561' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_leve_vitre_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_leve_vitre_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_leve_vitre_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1561' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_leve_vitre_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_leve_vitre_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1561';
  END LOOP;
END
$sec_leve_vitre_lecture_entiere$;
