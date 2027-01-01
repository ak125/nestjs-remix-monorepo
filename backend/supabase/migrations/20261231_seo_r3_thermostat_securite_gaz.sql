-- =============================================================================
-- Migration : Thermostat, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 316, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : « dans un endroit aéré » laisse croire qu'un garage ouvert suffit pour faire tourner le moteur.
-- RETOUR : 20261231_seo_r3_thermostat_securite_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_thermostat_securite_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_thermostat_securite_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_thermostat_securite_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('269', 'S4_REPOSE', '99ee6d4efa12cd8910b6747cf13fc3fa', 'c061df3f349f1f4fb7dac4ccb41cf008', 1,
     $sec_txt$Si le moteur tourne pendant la purge, travaillez dans un endroit aéré.$sec_txt$,
     $sec_txt$Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-316-S6', 'S6', '32083884340f71f29af820ecca910682', '7cce86032062ece8874064f327153a48', 1,
     $sec_txt$dans un endroit aéré, faites tourner le moteur au ralenti.$sec_txt$,
     $sec_txt$à l'extérieur, loin des portes et des fenêtres, faites tourner le moteur au ralenti. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_thermostat_securite_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '316' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_thermostat_securite_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_thermostat_securite_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_thermostat_securite_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '316' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_thermostat_securite_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_thermostat_securite_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '316';
  END LOOP;
END
$sec_thermostat_securite_gaz$;
