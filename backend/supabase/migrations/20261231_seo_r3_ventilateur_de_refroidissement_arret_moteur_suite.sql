-- =============================================================================
-- Migration : Ventilateur de refroidissement, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 508, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_ventilateur_de_refroidissement_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ventilateur_de_refroidissement_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ventilateur_de_refroidissement_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ventilateur_de_refroidissement_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('398', 'S2', '828467e1c8fb4e5b4822318a272717cf', '8d796a77a5c2fc647e5b3cbbead8c31d', 1,
     $sec_txt$S'il ne fonctionne pas ou si la température monte anormalement, arrêtez le moteur en sécurité et ne roulez pas.</li>
  <li><strong>Ventilateur qui$sec_txt$,
     $sec_txt$Si le ventilateur ne fonctionne pas ou si la température monte anormalement, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne reprenez pas la route.</li>
  <li><strong>Ventilateur qui$sec_txt$),
    ('398', 'S2', '828467e1c8fb4e5b4822318a272717cf', '8d796a77a5c2fc647e5b3cbbead8c31d', 2,
     $sec_txt$S'il ne fonctionne pas ou si la température monte anormalement, arrêtez le moteur en sécurité et ne roulez pas.</li>
  <li><strong>Bruit de$sec_txt$,
     $sec_txt$Si le ventilateur ne fonctionne pas ou si la température monte anormalement, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne reprenez pas la route.</li>
  <li><strong>Bruit de$sec_txt$),
    ('398', 'S2', '828467e1c8fb4e5b4822318a272717cf', '8d796a77a5c2fc647e5b3cbbead8c31d', 3,
     $sec_txt$couper le moteur et faire contrôler le ventilateur en atelier.$sec_txt$,
     $sec_txt$si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur et faites contrôler le ventilateur en atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '508' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ventilateur_de_refroidissement_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '508' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ventilateur_de_refroidissement_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '508' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_ventilateur_de_refroidissement_arret_moteur_suite$;
