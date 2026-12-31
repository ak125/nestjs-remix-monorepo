-- =============================================================================
-- Retour de 20261231_seo_r3_durite_de_refroidissement_arret_moteur_suite.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 475, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_durite_de_refroidissement_arret_moteur_suite_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_durite_de_refroidissement_arret_moteur_suite_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_durite_de_refroidissement_arret_moteur_suite_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('381', 'S2', '4b3f947981b92f0f1653b53126f57c4e', '31bf43f8a40bc20d46bc04d303b4a329', 1,
     $sec_txt$si le moteur surchauffe, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur.$sec_txt$,
     $sec_txt$si le moteur surchauffe, arrêter immédiatement.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '772b044445f0bf5dabbdac0c04504318', '90379fcce67a8e0e0247ccb6a5a78d1b', 1,
     $sec_txt$Si elle monte vers la zone rouge, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur et laissez-le refroidir complètement. Ne reprenez pas la route avant un contrôle du circuit.$sec_txt$,
     $sec_txt$Tout mouvement vers la zone rouge impose un arrêt immédiat pour inspection de l'étanchéité du circuit.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_durite_de_refroidissement_arret_moteur_suite_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '475' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_durite_de_refroidissement_arret_moteur_suite_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_durite_de_refroidissement_arret_moteur_suite_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_durite_de_refroidissement_arret_moteur_suite_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '475' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_durite_de_refroidissement_arret_moteur_suite_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_durite_de_refroidissement_arret_moteur_suite_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '475' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_durite_de_refroidissement_arret_moteur_suite_r : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_durite_de_refroidissement_arret_moteur_suite_r$;
