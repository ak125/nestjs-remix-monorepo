-- =============================================================================
-- Migration : Joint de pompe d'injection, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3893, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_de_pompe_d_injection_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_de_pompe_d_injection_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_de_pompe_d_injection_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_de_pompe_d_injection_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3893-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'edd0b80e8dd659643eb34ef392c7abb5', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$),
    ('conseil-3893-S4_REPOSE', 'S4_REPOSE', '52bd6c5b57926846f3fdceb4477f57ea', '4ea49d959947382701ba0439b4e52b01', 1,
     $sec_txt$<li><strong>Reconnecter et purger le circuit carburant :</strong> reconnecter les conduites d'alimentation et de retour. Sur les systèmes sans pompe d'amorçage manuelle, faire tourner le démarreur par séquences de 10 secondes (5 fois maximum avec pauses) pour amorcer le circuit avant de tenter un démarrage complet. Sur les systèmes à pompe manuelle, actionner jusqu'à sentir la résistance d'un circuit rempli.</li>$sec_txt$,
     $sec_txt$<li><strong>Reconnecter et purger le circuit carburant :</strong> reconnecter les conduites d'alimentation et de retour. Faites amorcer le circuit selon la notice du moteur.</li>$sec_txt$),
    ('conseil-3893-S4_REPOSE', 'S4_REPOSE', '52bd6c5b57926846f3fdceb4477f57ea', '4ea49d959947382701ba0439b4e52b01', 2,
     $sec_txt$<li><strong>Premier démarrage et inspection immédiate :</strong> au démarrage, maintenir le régime moteur entre 1 000 et 1 500 tr/min pendant 2 minutes. Inspecter immédiatement la zone du joint avec une lampe de travail : toute trace d'humidité autour du plan de joint impose l'arrêt moteur et une dépose pour correction. Une fuite active de gasoil sur un moteur chaud constitue un risque d'incendie.</li>$sec_txt$,
     $sec_txt$<li><strong>Premier démarrage et inspection immédiate :</strong> au démarrage, maintenir le régime moteur entre 1 000 et 1 500 tr/min pendant 2 minutes. Regarder la zone du joint à distance, avec une lampe, sans approcher le visage ni les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Une fuite active de gasoil sur un moteur chaud constitue un risque d'incendie.</li>$sec_txt$),
    ('conseil-3893-S4_REPOSE', 'S4_REPOSE', '52bd6c5b57926846f3fdceb4477f57ea', '4ea49d959947382701ba0439b4e52b01', 3,
     $sec_txt$<li><strong>Test roulant et inspection finale :</strong> effectuer un essai roulant de 10 à 15 km incluant des accélérations franches (sollicitation en pression haute) puis inspecter à nouveau la zone de la pompe moteur chaud. Vérifier l'absence d'odeur de carburant dans l'habitacle ou sous le capot après l'essai.</li>$sec_txt$,
     $sec_txt$<li><strong>Test roulant et inspection finale :</strong> effectuer un essai roulant de 10 à 15 km incluant des accélérations franches (sollicitation en pression haute) puis couper le moteur, laisser refroidir et regarder à nouveau la zone de la pompe. Vérifier l'absence d'odeur de carburant dans l'habitacle ou sous le capot après l'essai.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_pompe_d_injection_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3893' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_de_pompe_d_injection_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_de_pompe_d_injection_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_pompe_d_injection_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3893' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_de_pompe_d_injection_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_de_pompe_d_injection_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3893';
  END LOOP;
END
$sec_joint_de_pompe_d_injection_gestes$;
