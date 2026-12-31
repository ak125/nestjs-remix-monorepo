-- =============================================================================
-- Migration : Pompe à carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 458, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pompe_a_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_carburant_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('348', 'S4_DEPOSE', '94102d585bfa7f90b6b386b0c51a4079', '1c1982b5f3fe7579fd304b6c26121172', 1,
     $sec_txt$<li>Déprimer le circuit carburant avant tout démontage : couper le contact, déposer le fusible de pompe à carburant, puis actionner le démarreur quelques secondes pour purger la pression résiduelle dans la rampe d'injection.</li>$sec_txt$,
     $sec_txt$<li>Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas.</li>$sec_txt$),
    ('349', 'S4_REPOSE', 'cac9024713aa4387929be1fcb49e8c5d', 'ab705847e0009404e161758ae41ceb72', 1,
     $sec_txt$<li><strong>Contrôler le démarrage et vérifier l'absence de fuite</strong> — Démarrer le moteur et laisser tourner au ralenti 2 à 3 minutes. Vérifier l'absence d'odeur de carburant dans l'habitacle et l'absence de fuite autour du couvercle de réservoir. Contrôler l'affichage correct de la jauge de carburant au tableau de bord.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler le démarrage et vérifier l'absence de fuite</strong> — Avant de démarrer, faites contrôler l'étanchéité selon la notice. À la moindre trace ou odeur de carburant, ne démarrez pas. Démarrer ensuite le moteur et laisser tourner au ralenti 2 à 3 minutes. Si une trace ou une odeur apparaît, coupez le moteur, éloignez-vous et ne redémarrez pas. Vérifier l'absence d'odeur de carburant dans l'habitacle et l'absence de fuite autour du couvercle de réservoir. Contrôler l'affichage correct de la jauge de carburant au tableau de bord.</li>$sec_txt$),
    ('conseil-458-S5-1771439222283', 'S5', '247ba0ff40bb7aa9e74295c51f607c53', '8b6fbd4b3a0925d66ae84833c2f52afa', 1,
     $sec_txt$  <td>Couper le relais de pompe à carburant et faire tourner le moteur jusqu'à extinction, puis mettre le contact sans démarrer plusieurs fois pour vider la pression résiduelle</td>
$sec_txt$,
     $sec_txt$  <td>Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas.</td>
$sec_txt$),
    ('conseil-458-S5-1771439222283', 'S5', '247ba0ff40bb7aa9e74295c51f607c53', '8b6fbd4b3a0925d66ae84833c2f52afa', 2,
     $sec_txt$  <td>Brancher un manomètre sur la rampe d'injection pour mesurer la pression réelle avant de conclure à une panne de pompe</td>
$sec_txt$,
     $sec_txt$  <td>Faire mesurer la pression en atelier, avec le matériel et aux points prévus par la notice, avant de conclure à une panne de pompe</td>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '458' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '458' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '458';
  END LOOP;
END
$sec_pompe_a_carburant_gestes$;
