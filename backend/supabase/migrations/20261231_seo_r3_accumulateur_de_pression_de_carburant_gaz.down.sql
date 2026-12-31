-- =============================================================================
-- Retour de 20261231_seo_r3_accumulateur_de_pression_de_carburant_gaz.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1303, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accumulateur_de_pression_de_carburant_gaz_r$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accumulateur_de_pression_de_carburant_gaz_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accumulateur_de_pression_de_carburant_gaz_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1303-S4_DEPOSE', 'S4_DEPOSE', '794468f611a59c954cff6b6e946a2fcc', 'b39aabc54dc599a6d72b3613b6b5ae12', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'un accumulateur de pression de carburant nécessite de travailler sur le circuit carburant haute pression. Cette opération doit être réalisée moteur froid et avec les précautions de sécurité liées au carburant sous pression. Voici les étapes de la procédure :</p><ol><li><strong>Dépressurisez le circuit carburant :</strong> retirez le fusible de la pompe à carburant (consultez le schéma de fusibles du véhicule), puis faites tourner le moteur jusqu'à ce qu'il cale par manque de carburant. Cela vide la pression résiduelle dans la rampe.</li>$sec_txt$,
     $sec_txt$<p>Le remplacement d'un accumulateur de pression de carburant nécessite de travailler sur le circuit carburant haute pression. Cette opération doit être réalisée moteur froid et avec les précautions de sécurité liées au carburant sous pression. Voici les étapes de la procédure :</p><ol><li><strong>Dépressurisez le circuit carburant :</strong> retirez le fusible de la pompe à carburant (consultez le schéma de fusibles du véhicule), puis faites tourner le moteur jusqu'à ce qu'il cale par manque de carburant. Cela vide la pression résiduelle dans la rampe.</li>$sec_txt$),
    ('conseil-1303-S4_REPOSE', 'S4_REPOSE', '32a59c4452e52eb1eddc931f774daf76', '6e7d2cbc16eb2a08b5c8b88d3e6df763', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose d'un accumulateur de pression de carburant se fait en inversant rigoureusement les étapes de dépose. Le circuit carburant haute pression exige une attention particulière à l'étanchéité de chaque raccord : une fuite, même minime, peut provoquer un risque d'incendie. Ne démarrez le moteur qu'une fois tous les raccords vérifiés et les protections remises en place.</p>
$sec_txt$,
     $sec_txt$<p>La repose d'un accumulateur de pression de carburant se fait en inversant rigoureusement les étapes de dépose. Le circuit carburant haute pression exige une attention particulière à l'étanchéité de chaque raccord : une fuite, même minime, peut provoquer un risque d'incendie. Ne démarrez le moteur qu'une fois tous les raccords vérifiés et les protections remises en place.</p>
$sec_txt$),
    ('conseil-1303-S6', 'S6', 'a70afdd3fb9c0c9acb10007fa7c72073', '97291351fdddb69f73fbc6f267bba3af', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir remplacé l'accumulateur de pression de carburant, les vérifications suivantes sont indispensables pour confirmer la réussite de l'intervention et s'assurer que le circuit fonctionne dans ses paramètres nominaux :</p><ul><li><strong>Contrôle visuel des raccords à froid :</strong> moteur arrêté et circuit mis en pression par la pompe, inspectez chaque raccord démonté avec une lampe. La moindre trace de carburant (brillance, odeur) indique une fuite à corriger avant tout démarrage.</li>$sec_txt$,
     $sec_txt$<p>Après avoir remplacé l'accumulateur de pression de carburant, les vérifications suivantes sont indispensables pour confirmer la réussite de l'intervention et s'assurer que le circuit fonctionne dans ses paramètres nominaux :</p><ul><li><strong>Contrôle visuel des raccords à froid :</strong> moteur arrêté et circuit mis en pression par la pompe, inspectez chaque raccord démonté avec une lampe. La moindre trace de carburant (brillance, odeur) indique une fuite à corriger avant tout démarrage.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_de_carburant_gaz_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1303' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accumulateur_de_pression_de_carburant_gaz_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accumulateur_de_pression_de_carburant_gaz_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_de_carburant_gaz_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1303' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accumulateur_de_pression_de_carburant_gaz_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accumulateur_de_pression_de_carburant_gaz_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1303';
  END LOOP;
END
$sec_accumulateur_de_pression_de_carburant_gaz_r$;
