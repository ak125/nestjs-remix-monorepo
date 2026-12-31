-- =============================================================================
-- Migration : conduite à haute pression d'injection, page conseils R3, cinq réponses techniques du responsable
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3916, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : raccord haute pression à laisser à un atelier, nombre d'appuis sur la pédale retiré, cales avant le mode entretien, purge avant la pédale, dégrippant interdit près de la rampe.
-- RETOUR : 20261231_seo_r3_conduite_a_haute_pression_d_injection_avis_technique.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_conduite_a_haute_pression_d_injection_avis_technique$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_conduite_a_haute_pression_d_injection_avis_technique (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_conduite_a_haute_pression_d_injection_avis_technique (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3916-S4_DEPOSE', 'S4_DEPOSE', 'edd0b80e8dd659643eb34ef392c7abb5', 'c822ad2a13893cb55d9dbde5f5367ae6', 1,
     $sec_txt$<b>1.</b> Débrancher la batterie.$sec_txt$,
     $sec_txt$<p><strong>À confier à un atelier :</strong> n'ouvrez pas vous-même un raccord de carburant haute pression. Les étapes ci-dessous décrivent le travail de l'atelier.</p><b>1.</b> Débrancher la batterie.$sec_txt$),
    ('conseil-3916-S4_DEPOSE', 'S4_DEPOSE', 'edd0b80e8dd659643eb34ef392c7abb5', 'c822ad2a13893cb55d9dbde5f5367ae6', 2,
     $sec_txt$N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur.$sec_txt$,
     $sec_txt$L'ouverture des raccords de carburant est à confier à un atelier, qui vérifie d'abord que la pression est retombée, selon la procédure du constructeur.$sec_txt$),
    ('conseil-3916-S4_REPOSE', 'S4_REPOSE', 'd2fa6633a6eae14c40dfe1b13d9caac9', '4120c4895d18357a00521260c1059a74', 1,
     $sec_txt$<p>Le remontage de la conduite$sec_txt$,
     $sec_txt$<p><strong>À confier à un atelier :</strong> n'ouvrez pas vous-même un raccord de carburant haute pression. Les étapes ci-dessous décrivent le travail de l'atelier.</p><p>Le remontage de la conduite$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_a_haute_pression_d_injection_avis_technique) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3916' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_conduite_a_haute_pression_d_injection_avis_technique : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_conduite_a_haute_pression_d_injection_avis_technique : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_a_haute_pression_d_injection_avis_technique LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3916' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_conduite_a_haute_pression_d_injection_avis_technique WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_conduite_a_haute_pression_d_injection_avis_technique : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3916';
  END LOOP;
END
$sec_conduite_a_haute_pression_d_injection_avis_technique$;
