-- =============================================================================
-- Migration : Capteur température de carburant, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3943, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_capteur_temperature_de_carburant_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_temperature_de_carburant_reprise_groupe_8$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_temperature_de_carburant_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_temperature_de_carburant_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3943-S6-1772410076', 'S6', '462fb73200d66101fa22a5402aa428e0', '32cb10b754d9dbcd1dba335c1b034507', 1,
     $sec_txt$Un premier essai sur route avec observation de l'échappement confirme le bon fonctionnement.$sec_txt$,
     $sec_txt$En conduisant, regardez la route et ne surveillez pas l'échappement. L'absence de fumée ne suffit pas à valider la réparation. En cas de doute, faites contrôler le véhicule en atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3943' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_temperature_de_carburant_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3943' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_temperature_de_carburant_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3943';
  END LOOP;
END
$sec_capteur_temperature_de_carburant_reprise_groupe_8$;
