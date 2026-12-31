-- =============================================================================
-- Migration : Sonde de refroidissement, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 830, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_sonde_de_refroidissement_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_sonde_de_refroidissement_lecture_entiere$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_sonde_de_refroidissement_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_sonde_de_refroidissement_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('492', 'S4_DEPOSE', 'f0d18d01494aed5f50f93a1385a3456f', 'c27a260c98c577808208cbe07e767bda', 1,
     $sec_txt$- Arrêtez le moteur et le laissé refroidir.<br>$sec_txt$,
     $sec_txt$- Arrêtez le moteur et laissez-le refroidir complètement. N'ouvrez jamais le circuit quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.<br>$sec_txt$),
    ('492', 'S4_DEPOSE', 'f0d18d01494aed5f50f93a1385a3456f', 'c27a260c98c577808208cbe07e767bda', 2,
     $sec_txt$- Levez et calez le véhicule en cas de besoin.<br>$sec_txt$,
     $sec_txt$- S'il faut lever la voiture : levez la voiture aux points de levage prévus, sur un sol plat et stable, et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sonde_de_refroidissement_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '830' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_sonde_de_refroidissement_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_sonde_de_refroidissement_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sonde_de_refroidissement_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '830' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_sonde_de_refroidissement_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_sonde_de_refroidissement_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '830';
  END LOOP;
END
$sec_sonde_de_refroidissement_lecture_entiere$;
