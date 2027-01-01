-- =============================================================================
-- Migration : capteur température de carburant, page conseils R3, cinq réponses techniques du responsable
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3943, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : raccord haute pression à laisser à un atelier, nombre d'appuis sur la pédale retiré, cales avant le mode entretien, purge avant la pédale, dégrippant interdit près de la rampe.
-- RETOUR : 20261231_seo_r3_capteur_temperature_de_carburant_avis_technique.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_temperature_de_carburant_avis_technique$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_temperature_de_carburant_avis_technique (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_temperature_de_carburant_avis_technique (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', '4bcb760846e367d5c4cc61b10ec39d4c', '84448c7b93754b39bb00547d270dd714', 1,
     $sec_txt$Si le capteur résiste ou si le filetage est abîmé, arrêtez l'intervention. Ne chauffez pas la rampe.$sec_txt$,
     $sec_txt$Dès que le capteur résiste, ou si le filetage est abîmé, arrêtez l'intervention et confiez-la à un atelier. N'utilisez pas de dégrippant et ne chauffez pas la rampe.$sec_txt$),
    ('conseil-3943-S5-1772410076', 'S5', '7aa1863bc99d46094badf9a0e69eda1b', '2d5f5a28ba5bf2fcef64c70cb8e2d502', 1,
     $sec_txt$Si le capteur résiste ou si le filetage est abîmé, arrêtez l'intervention. Ne chauffez pas la rampe.$sec_txt$,
     $sec_txt$Dès que le capteur résiste, ou si le filetage est abîmé, arrêtez l'intervention et confiez-la à un atelier. N'utilisez pas de dégrippant et ne chauffez pas la rampe.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_avis_technique) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3943' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_temperature_de_carburant_avis_technique : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_avis_technique : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_avis_technique LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3943' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_temperature_de_carburant_avis_technique WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_avis_technique : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3943';
  END LOOP;
END
$sec_capteur_temperature_de_carburant_avis_technique$;
