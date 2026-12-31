-- =============================================================================
-- Retour de 20261231_seo_r3_radiateur_d_huile_arret_moteur_suite.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 469, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_radiateur_d_huile_arret_moteur_suite_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_radiateur_d_huile_arret_moteur_suite_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_radiateur_d_huile_arret_moteur_suite_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('365', 'S2', 'f536f8833d2c85edd6af214739c9cc8d', 'b428de8baa94838f704451fb2303f8cb', 1,
     $sec_txt$Si elle est confirmée, ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas$sec_txt$,
     $sec_txt$Arrêt moteur si confirmé$sec_txt$),
    ('365', 'S2', 'f536f8833d2c85edd6af214739c9cc8d', 'b428de8baa94838f704451fb2303f8cb', 2,
     $sec_txt$<strong>Ne pas rouler.</strong> Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas.$sec_txt$,
     $sec_txt$<strong>Arrêt immédiat du moteur.</strong> Ne pas rouler.$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', '503efb222f9d42523f5ec8661dd7cc5f', 'b5533b848c7fd68ec160dc95366a647b', 1,
     $sec_txt$ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas.$sec_txt$,
     $sec_txt$arrêter le moteur immédiatement.$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', '503efb222f9d42523f5ec8661dd7cc5f', 'b5533b848c7fd68ec160dc95366a647b', 2,
     $sec_txt$est une urgence. Ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas : rouler dans cet état abîme les coussinets$sec_txt$,
     $sec_txt$impose un arrêt moteur immédiat — rouler dans cet état abîme les coussinets$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_d_huile_arret_moteur_suite_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '469' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_radiateur_d_huile_arret_moteur_suite_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_d_huile_arret_moteur_suite_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '469' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_radiateur_d_huile_arret_moteur_suite_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '469' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite_r : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_radiateur_d_huile_arret_moteur_suite_r$;
