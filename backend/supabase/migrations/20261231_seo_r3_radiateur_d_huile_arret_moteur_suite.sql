-- =============================================================================
-- Migration : Radiateur d'huile, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 469, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_radiateur_d_huile_arret_moteur_suite.down.sql, à la main.
-- SECOND DÉPART : le texte exact laissé par le retour (un mot neutre, voir le retour) est accepté aussi, avec ses propres remplacements.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_radiateur_d_huile_arret_moteur_suite$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  v_faits integer := 0;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_radiateur_d_huile_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_radiateur_d_huile_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('365', 'S2', 'b428de8baa94838f704451fb2303f8cb', 'f536f8833d2c85edd6af214739c9cc8d', 1,
     $sec_txt$<strong>Arrêt immédiat du moteur.</strong> Ne pas rouler.$sec_txt$,
     $sec_txt$<strong>Ne pas rouler.</strong> Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas.$sec_txt$),
    ('365', 'S2', 'b428de8baa94838f704451fb2303f8cb', 'f536f8833d2c85edd6af214739c9cc8d', 2,
     $sec_txt$Arrêt moteur si confirmé$sec_txt$,
     $sec_txt$Si elle est confirmée, ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', '90857e8c3b18499cec3ba71e5716092b', '503efb222f9d42523f5ec8661dd7cc5f', 1,
     $sec_txt$impose un arrêt moteur immédiat — rouler dans cet état endommage les coussinets$sec_txt$,
     $sec_txt$est une urgence. Ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas : rouler dans cet état abîme les coussinets$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', '90857e8c3b18499cec3ba71e5716092b', '503efb222f9d42523f5ec8661dd7cc5f', 2,
     $sec_txt$arrêter le moteur immédiatement.$sec_txt$,
     $sec_txt$ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas.$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', 'b5533b848c7fd68ec160dc95366a647b', '503efb222f9d42523f5ec8661dd7cc5f', 1,
     $sec_txt$impose un arrêt moteur immédiat — rouler dans cet état abîme les coussinets$sec_txt$,
     $sec_txt$est une urgence. Ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas : rouler dans cet état abîme les coussinets$sec_txt$),
    ('conseil-469-S8-1771509167964', 'S8', 'b5533b848c7fd68ec160dc95366a647b', '503efb222f9d42523f5ec8661dd7cc5f', 2,
     $sec_txt$arrêter le moteur immédiatement.$sec_txt$,
     $sec_txt$ne prenez pas la route. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur. Ne redémarrez pas.$sec_txt$);
  SELECT count(DISTINCT t.id) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(DISTINCT t.id) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_d_huile_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '469' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_radiateur_d_huile_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT t.id, t.section, t.md5_avant, t.md5_apres FROM sec_radiateur_d_huile_arret_moteur_suite t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '469' AND c.sgc_section_type::text = t.section AND md5(c.sgc_content) = t.md5_avant LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '469' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_radiateur_d_huile_arret_moteur_suite WHERE id = r.id AND md5_avant = r.md5_avant ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '469' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    v_faits := v_faits + 1;
  END LOOP;
  IF v_faits <> v_total THEN
    RAISE EXCEPTION 'sec_radiateur_d_huile_arret_moteur_suite : % ligne(s) traitée(s) sur % ; rien n''est écrit', v_faits, v_total;
  END IF;
END
$sec_radiateur_d_huile_arret_moteur_suite$;
