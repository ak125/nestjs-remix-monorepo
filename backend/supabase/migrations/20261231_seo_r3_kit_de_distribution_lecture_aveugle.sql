-- =============================================================================
-- Migration : Kit de distribution, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 307, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_kit_de_distribution_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_distribution_lecture_aveugle$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_distribution_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_distribution_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-307-S8-1771439258376', 'S8', '753ddee7f76626febb81c18d56a9fb9e', 'ed9deb8fea182da6e55b92bf7f0dacf1', 1,
     $sec_txt$Coupez le moteur et faites contrôler le calage : rouler ainsi peut l'abîmer.$sec_txt$,
     $sec_txt$Gardez la maîtrise de la voiture et arrêtez-vous en sécurité. Ne coupez le contact qu'une fois la voiture complètement arrêtée, puis faites contrôler le calage : rouler ainsi peut abîmer le moteur.$sec_txt$),
    ('conseil-307-S8-1771439258376', 'S8', '753ddee7f76626febb81c18d56a9fb9e', 'ed9deb8fea182da6e55b92bf7f0dacf1', 2,
     $sec_txt$Cassée, elle arrête le moteur : coupez le contact, ne redémarrez pas et faites remorquer la voiture.$sec_txt$,
     $sec_txt$Cassée, elle arrête le moteur. Si la courroie casse en roulant, gardez la maîtrise de la voiture et arrêtez-vous en sécurité. Ne coupez le contact qu'une fois la voiture complètement arrêtée. Ne redémarrez pas et faites remorquer le véhicule.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_distribution_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '307' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_distribution_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_distribution_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_distribution_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '307' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_distribution_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_distribution_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '307';
  END LOOP;
END
$sec_kit_de_distribution_lecture_aveugle$;
