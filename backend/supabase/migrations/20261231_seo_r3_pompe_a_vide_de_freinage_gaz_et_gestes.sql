-- =============================================================================
-- Migration : Pompe à vide de freinage, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 387, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pompe_a_vide_de_freinage_gaz_et_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_vide_de_freinage_gaz_et_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_vide_de_freinage_gaz_et_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_vide_de_freinage_gaz_et_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('284', 'S4_REPOSE', 'e16a7d60d47ae1cc77437f41aab44578', '10e83ad77472db1bdef45abe4bed741e', 1,
     $sec_txt$<p>Le remontage d'une pompe à vide de freinage doit être mené avec attention : un raccordement défectueux des durites de dépression ou un joint d'étanchéité mal positionné annule complètement l'assistance au freinage. La pédale sera alors extrêmement dure, surtout lors des premiers freinages après démarrage à froid. Vérifier systématiquement le servofrein associé avant de conclure l'intervention.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage d'une pompe à vide de freinage doit être mené avec attention : un raccordement défectueux des durites de dépression ou un joint d'étanchéité mal positionné annule complètement l'assistance au freinage. La pédale sera alors extrêmement dure, surtout lors des premiers freinages après démarrage à froid. Vérifier systématiquement le servofrein associé avant de conclure l'intervention.</p>
$sec_txt$),
    ('284', 'S4_REPOSE', 'e16a7d60d47ae1cc77437f41aab44578', '10e83ad77472db1bdef45abe4bed741e', 2,
     $sec_txt$<li><strong>Serrer les fixations au couple prescrit</strong> — Visser les <b>vis de fixation de la pompe à vide</b> progressivement et en croix au couple constructeur. Un serrage insuffisant provoque une fuite de dépression à l'interface pompe-moteur ; un sur-serrage endommage le filetage dans l'aluminium du carter.</li>$sec_txt$,
     $sec_txt$<li><strong>Serrer les fixations au couple prescrit</strong> — Visser les <b>vis de fixation de la pompe à vide</b> progressivement et en croix au couple constructeur. Un serrage insuffisant provoque une fuite de dépression à l'interface pompe-moteur ; un sur-serrage abîme le filetage dans l'aluminium du carter.</li>$sec_txt$),
    ('284', 'S4_REPOSE', 'e16a7d60d47ae1cc77437f41aab44578', '10e83ad77472db1bdef45abe4bed741e', 3,
     $sec_txt$avec l'assistance active. Mesurer la dépression au vacuomètre si disponible (valeur cible : supérieure à -0,6 bar au ralenti).</li>$sec_txt$,
     $sec_txt$avec l'assistance active.</li>$sec_txt$),
    ('284', 'S4_REPOSE', 'e16a7d60d47ae1cc77437f41aab44578', '10e83ad77472db1bdef45abe4bed741e', 4,
     $sec_txt$<strong>Essai routier et vérification finale</strong> — Effectuer un essai de freinage à faible allure pour confirmer l'assistance normale. Contrôler l'absence de sifflement de dépression au ralenti autour de la pompe et des durites, signe d'une fuite résiduelle à corriger avant tout usage normal du véhicule.</li>$sec_txt$,
     $sec_txt$<strong>Vérification finale</strong> — Contrôler l'absence de sifflement de dépression au ralenti autour de la pompe et des durites, signe d'une fuite résiduelle à corriger avant tout usage normal du véhicule. Avant de rouler, faites contrôler en atelier l'étanchéité, la dépression et l'assistance au freinage selon la procédure et les valeurs du constructeur pour ce véhicule. En cas de doute, de pédale dure, de fuite, de sifflement ou de voyant de frein allumé, ne roulez pas. Faites transporter la voiture.</li>$sec_txt$),
    ('3b4b483c-8bbd-4aed-ab60-8ccc1cd98d84', 'S5', 'fc747c45828dc0aa5f3b3ec615dc5db3', '3ec01fa650811b7b472d1c8010a2dad4', 1,
     $sec_txt$<p>La pompe à vide de freinage assiste le servofrein. Une erreur de remplacement compromet directement la sécurité du freinage et peut entraîner un refus au contrôle technique.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La pompe à vide de freinage assiste le servofrein. Une erreur de remplacement compromet directement la sécurité du freinage et peut entraîner un refus au contrôle technique.</p>
$sec_txt$),
    ('07a51811-e761-49f7-b23d-719de875b402', 'S6', 'ce5cf6aa722440b210c4d7fad72b57b2', '46e2eacbcc7834c88db8a98b34120f3a', 1,
     $sec_txt$<div class="conseil-section">
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><div class="conseil-section">
$sec_txt$),
    ('07a51811-e761-49f7-b23d-719de875b402', 'S6', 'ce5cf6aa722440b210c4d7fad72b57b2', '46e2eacbcc7834c88db8a98b34120f3a', 2,
     $sec_txt$<li>Couper le moteur et pomper 3 à 4 fois : la pédale doit rester assistée 2 à 3 appuis puis durcir (réserve de dépression)</li>$sec_txt$,
     $sec_txt$<li>Réserve de dépression : la contrôler à l'arrêt, moteur coupé et voiture immobilisée, selon la notice du constructeur</li>$sec_txt$),
    ('07a51811-e761-49f7-b23d-719de875b402', 'S6', 'ce5cf6aa722440b210c4d7fad72b57b2', '46e2eacbcc7834c88db8a98b34120f3a', 3,
     $sec_txt$<li>Couper le moteur et freiner : l'assistance doit persister 2 à 3 coups de pédale (clapet anti-retour OK)</li>$sec_txt$,
     $sec_txt$<li>Ne coupez jamais le moteur en roulant pour tester l'assistance. Faites contrôler la réserve d'assistance à l'arrêt, voiture immobilisée, selon la notice du constructeur. Ne roulez pas au moindre doute.</li>$sec_txt$),
    ('07a51811-e761-49f7-b23d-719de875b402', 'S6', 'ce5cf6aa722440b210c4d7fad72b57b2', '46e2eacbcc7834c88db8a98b34120f3a', 4,
     $sec_txt$<h4>Essai routier</h4>$sec_txt$,
     $sec_txt$<h4>Avant de rouler</h4>$sec_txt$),
    ('07a51811-e761-49f7-b23d-719de875b402', 'S6', 'ce5cf6aa722440b210c4d7fad72b57b2', '46e2eacbcc7834c88db8a98b34120f3a', 5,
     $sec_txt$<li>Freinage normal à 30, 50, 70 km/h : la pédale doit être progressive et souple</li>$sec_txt$,
     $sec_txt$<li>Avant de rouler, faites contrôler en atelier l'étanchéité, la dépression et l'assistance au freinage selon la procédure et les valeurs du constructeur pour ce véhicule. En cas de doute, de pédale dure, de fuite, de sifflement ou de voyant de frein allumé, ne roulez pas. Faites transporter la voiture.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_vide_de_freinage_gaz_et_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '387' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_vide_de_freinage_gaz_et_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_vide_de_freinage_gaz_et_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_vide_de_freinage_gaz_et_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '387' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_vide_de_freinage_gaz_et_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_vide_de_freinage_gaz_et_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '387';
  END LOOP;
END
$sec_pompe_a_vide_de_freinage_gaz_et_gestes$;
