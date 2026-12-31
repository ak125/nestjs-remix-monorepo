-- =============================================================================
-- Retour de 20261231_seo_r3_tuyau_carburant_de_fuite_gestes.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3937, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tuyau_carburant_de_fuite_gestes_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tuyau_carburant_de_fuite_gestes_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tuyau_carburant_de_fuite_gestes_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3937-S4_DEPOSE', 'S4_DEPOSE', 'edd0b80e8dd659643eb34ef392c7abb5', 'f2d2751d6a0a65df8e5668a98cd9efdd', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$),
    ('conseil-3937-S4_REPOSE-20260302', 'S4_REPOSE', '3affd0e6c892f538d5201de1faedfcce', 'fc8a2a7cc1fde18e3850e2b9b00d9227', 1,
     $sec_txt$<li><strong>Démarrer et contrôler sous chaque connexion :</strong> démarrer le moteur et laisser tourner 3 minutes au ralenti. Regarder chaque raccord à distance, avec une lampe, sans approcher le visage ni les mains. Une odeur de carburant suffit pour suspecter une fuite. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. L'absence totale d'odeur de carburant et de traces d'humidité confirme une repose correcte.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer et contrôler sous chaque connexion :</strong> démarrer le moteur et laisser tourner 3 minutes au ralenti. Inspecter à vue et à l'odorat chaque raccord le long du tuyau. L'absence totale d'odeur de carburant et de traces d'humidité confirme une repose correcte.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_carburant_de_fuite_gestes_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3937' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tuyau_carburant_de_fuite_gestes_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tuyau_carburant_de_fuite_gestes_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_carburant_de_fuite_gestes_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3937' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tuyau_carburant_de_fuite_gestes_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tuyau_carburant_de_fuite_gestes_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3937';
  END LOOP;
END
$sec_tuyau_carburant_de_fuite_gestes_r$;
