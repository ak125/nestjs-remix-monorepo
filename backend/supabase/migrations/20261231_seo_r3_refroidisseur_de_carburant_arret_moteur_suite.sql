-- =============================================================================
-- Migration : Refroidisseur de carburant, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3640, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_refroidisseur_de_carburant_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_refroidisseur_de_carburant_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_refroidisseur_de_carburant_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_refroidisseur_de_carburant_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3640-S2', 'S2', '9ad5020706830ba0aeef98a4ae65b6ed', '2f8f1fcd5ab16fb6667683b4ac9de3cc', 1,
     $sec_txt$arrêter immédiatement, risque de casse moteur$sec_txt$,
     $sec_txt$si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas : risque de casse moteur. Si l'odeur de gazole persiste ou si vous suspectez une fuite de carburant, faites sortir tout le monde en sécurité, éloignez-vous de la voiture et de la circulation, sans toucher à la fuite. Faites appel à l'assistance. En cas de fumée, n'ouvrez pas le capot et appelez le 18 ou le 112 en France depuis un lieu sûr.$sec_txt$),
    ('conseil-3640-S2', 'S2', '9ad5020706830ba0aeef98a4ae65b6ed', '2f8f1fcd5ab16fb6667683b4ac9de3cc', 2,
     $sec_txt$les deux circuits étant séparés, une fuite localisée$sec_txt$,
     $sec_txt$si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le contact. Ne redémarrez pas, ne touchez pas la fuite, faites sortir tout le monde et éloignez-vous. En cas de fumée, n'ouvrez pas le capot et appelez immédiatement le 18 ou le 112 en France depuis un lieu sûr. Faites contrôler le circuit en atelier : les deux circuits étant séparés, une fuite localisée$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_refroidisseur_de_carburant_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3640' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_refroidisseur_de_carburant_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_refroidisseur_de_carburant_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_refroidisseur_de_carburant_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3640' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_refroidisseur_de_carburant_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_refroidisseur_de_carburant_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3640' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_refroidisseur_de_carburant_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_refroidisseur_de_carburant_arret_moteur_suite$;
