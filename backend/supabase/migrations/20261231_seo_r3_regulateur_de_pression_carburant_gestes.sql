-- =============================================================================
-- Migration : Régulateur de pression carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 168, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_regulateur_de_pression_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_regulateur_de_pression_carburant_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_regulateur_de_pression_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_regulateur_de_pression_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-168-S4_DEPOSE', 'S4_DEPOSE', 'a883189a412a1bc136861758a7b591ba', '8446b69a7778392d8be0a97dbf886b5f', 1,
     $sec_txt$<li><strong>Couper l'alimentation électrique de la pompe à carburant</strong> : retirer le fusible ou le relais de la pompe à carburant, puis démarrer le moteur et le laisser tourner jusqu'à extinction spontanée par manque de carburant ; cette opération dépressurise le circuit d'injection avant toute intervention.</li>$sec_txt$,
     $sec_txt$<li><strong>Mettre le circuit de carburant en sécurité</strong> : faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas.</li>$sec_txt$),
    ('conseil-168-S4_DEPOSE', 'S4_DEPOSE', 'a883189a412a1bc136861758a7b591ba', '8446b69a7778392d8be0a97dbf886b5f', 2,
     $sec_txt$<li><strong>Rétablir l'alimentation et purger le circuit</strong> : remettre le fusible de la pompe, tourner la clé de contact sans démarrer plusieurs fois (position II) pour laisser la pompe pressuriser la rampe, puis démarrer et vérifier l'absence de fuite et la stabilité du ralenti.</li>$sec_txt$,
     $sec_txt$<li><strong>Avant la remise en pression</strong> : Avant toute remise en pression, suivez les étapes de repose ci-dessous. Faites vérifier l'étanchéité selon la notice avant de démarrer. Au moindre doute, ne démarrez pas, éloignez-vous et faites contrôler le circuit en atelier. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien.</li>$sec_txt$),
    ('conseil-168-S4_REPOSE', 'S4_REPOSE', '49c8786b0cf6da1f9c391cbd107987f9', 'a98d840b8fc9f25743e6760f3703c8b1', 1,
     $sec_txt$  <li><strong>Inspection visuelle immédiate</strong> — vérifiez l'absence de suintement ou de goutte de carburant sur tous les raccords avant toute tentative de démarrage</li>$sec_txt$,
     $sec_txt$  <li><strong>Inspection visuelle immédiate</strong> — vérifiez l'absence de suintement ou de goutte de carburant sur tous les raccords avant toute tentative de démarrage. Regardez à distance, sans toucher. À la moindre suspicion de fuite, coupez le contact si vous pouvez le faire sans risque, éloignez-vous et ne redémarrez pas. Ne touchez ni ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-168-S4_REPOSE', 'S4_REPOSE', '49c8786b0cf6da1f9c391cbd107987f9', 'a98d840b8fc9f25743e6760f3703c8b1', 2,
     $sec_txt$  <li>Contrôlez la pression de carburant à l'aide d'un manomètre de diagnostic si disponible (pression de régulation conforme aux données constructeur)</li>$sec_txt$,
     $sec_txt$  <li>Faites contrôler la pression de carburant avec le matériel et aux points prévus par la notice, en atelier</li>$sec_txt$),
    ('conseil-168-S6', 'S6', 'eab5c8f6f864796b33c2bd0abf08a572', '0906da360017c6608c5b35f0eda0df3b', 1,
     $sec_txt$<li><strong>Mesurer la pression statique après remontage</strong> : brancher un manomètre carburant sur la valve de la rampe, mettre le contact sans démarrer et vérifier que la pompe monte à la pression de consigne en 2 à 3 secondes ; une montée lente indique une pompe faible, une pression excessive un régulateur mal calibré.</li>$sec_txt$,
     $sec_txt$<li><strong>Mesurer la pression statique après remontage</strong> : faites mesurer la pression avec le matériel et aux points prévus par la notice, en atelier.</li>$sec_txt$),
    ('conseil-168-S6', 'S6', 'eab5c8f6f864796b33c2bd0abf08a572', '0906da360017c6608c5b35f0eda0df3b', 2,
     $sec_txt$<li><strong>Mesurer la pression résiduelle après coupure moteur</strong> : arrêter le moteur et surveiller la pression sur le manomètre pendant 15 minutes ; elle doit rester stable ou baisser très lentement ; une chute rapide indique un clapet anti-retour de pompe défaillant ou un injecteur qui fuit.</li>$sec_txt$,
     $sec_txt$<li><strong>Mesurer la pression résiduelle après coupure moteur</strong> : faites faire cette mesure en atelier, selon la notice.</li>$sec_txt$),
    ('conseil-168-S6', 'S6', 'eab5c8f6f864796b33c2bd0abf08a572', '0906da360017c6608c5b35f0eda0df3b', 3,
     $sec_txt$<li><strong>Vérifier l'absence de fuite sur tous les raccords</strong> : avec le moteur tournant, inspecter visuellement la zone de la rampe, le corps du régulateur et les raccords de durites pour détecter toute trace de carburant.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier l'absence de fuite sur tous les raccords</strong> : moteur tournant, regarder à distance, avec une lampe, sans approcher le visage ni les mains, la rampe, le régulateur et les raccords. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_regulateur_de_pression_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '168' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_regulateur_de_pression_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_regulateur_de_pression_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_regulateur_de_pression_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '168' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_regulateur_de_pression_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_regulateur_de_pression_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '168';
  END LOOP;
END
$sec_regulateur_de_pression_carburant_gestes$;
