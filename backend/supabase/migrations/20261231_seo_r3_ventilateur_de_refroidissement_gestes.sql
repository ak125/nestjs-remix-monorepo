-- =============================================================================
-- Migration : Ventilateur de refroidissement, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 508, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_ventilateur_de_refroidissement_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ventilateur_de_refroidissement_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ventilateur_de_refroidissement_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ventilateur_de_refroidissement_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('398', 'S2', 'f0b16957d49884866bd7bb42d586980e', '3e595ebe1045e9799cbca86adc4ca1a2', 1,
     $sec_txt$  <li><strong>Surchauffe uniquement au ralenti ou en circulation lente</strong> — L'indicateur de température monte dangereusement à l'arrêt (bouchon, embouteillage) mais revient à la normale dès que le véhicule reprend de la vitesse. Ce symptôme est la signature caractéristique d'un ventilateur qui ne démarre pas : en roulant, le flux d'air naturel compense. Action : faire tourner le moteur au ralenti et observer si le ventilateur démarre quand la température atteint son seuil d'enclenchement (généralement entre 95 et 105 °C selon le véhicule, à vérifier sur la revue technique). S'il ne démarre pas, diagnostiquer le moteur électrique, le relais et le capteur de température.</li>$sec_txt$,
     $sec_txt$  <li><strong>Surchauffe uniquement au ralenti ou en circulation lente</strong> — L'indicateur de température monte dangereusement à l'arrêt (bouchon, embouteillage) mais revient à la normale dès que le véhicule reprend de la vitesse. Ce symptôme est la signature caractéristique d'un ventilateur qui ne démarre pas : en roulant, le flux d'air naturel compense. Action : faites contrôler la commande, le sens de rotation et le déclenchement selon la procédure du constructeur. Le ventilateur peut démarrer à tout moment. Gardez mains et vêtements éloignés. S'il ne fonctionne pas ou si la température monte anormalement, arrêtez le moteur en sécurité et ne roulez pas.</li>$sec_txt$),
    ('398', 'S2', 'f0b16957d49884866bd7bb42d586980e', '3e595ebe1045e9799cbca86adc4ca1a2', 2,
     $sec_txt$  <li><strong>Ventilateur qui ne démarre jamais — silence complet côté radiateur</strong> — Même lors d'une montée en température franche, le ventilateur ne s'enclenche pas. Cause : moteur électrique grillé (bobinage ouvert), relais de ventilateur défaillant, fusible soufflé, ou câblage interrompu. Action : vérifier en priorité le fusible et le relais de ventilateur (côté boîte à fusibles), puis alimenter le moteur directement en 12 V pour tester son fonctionnement mécanique ; si le moteur ne tourne pas sous tension directe, il est à remplacer.</li>$sec_txt$,
     $sec_txt$  <li><strong>Ventilateur qui ne démarre jamais — silence complet côté radiateur</strong> — Même lors d'une montée en température franche, le ventilateur ne s'enclenche pas. Cause : moteur électrique grillé (bobinage ouvert), relais de ventilateur défaillant, fusible soufflé, ou câblage interrompu. Action : contact coupé, vérifier le fusible et le relais de ventilateur (côté boîte à fusibles). Faites contrôler la commande, le sens de rotation et le déclenchement selon la procédure du constructeur. Le ventilateur peut démarrer à tout moment. Gardez mains et vêtements éloignés. S'il ne fonctionne pas ou si la température monte anormalement, arrêtez le moteur en sécurité et ne roulez pas.</li>$sec_txt$),
    ('398', 'S2', 'f0b16957d49884866bd7bb42d586980e', '3e595ebe1045e9799cbca86adc4ca1a2', 3,
     $sec_txt$  <li><strong>Bruit de roulement ou grincement au démarrage du ventilateur</strong> — Lorsque le ventilateur s'enclenche, il émet un bruit de roulement (frottement métallique grave) ou un grincement aigu. Cause : palier du moteur électrique usé, pale déséquilibrée frappant le carter, ou corps étranger coincé dans la turbine. Action : couper le moteur, tenter de faire tourner manuellement le ventilateur à la main (débranché) ; un roulement dur ou grippé confirme la nécessité de remplacement.</li>$sec_txt$,
     $sec_txt$  <li><strong>Bruit de roulement ou grincement au démarrage du ventilateur</strong> — Lorsque le ventilateur s'enclenche, il émet un bruit de roulement (frottement métallique grave) ou un grincement aigu. Cause : palier du moteur électrique usé, pale déséquilibrée frappant le carter, ou corps étranger coincé dans la turbine. Action : couper le moteur et faire contrôler le ventilateur en atelier. Le ventilateur peut démarrer à tout moment, même moteur coupé : gardez les mains éloignées.</li>$sec_txt$),
    ('400', 'S4_REPOSE', 'fd2e3d9c7a87c3c6cb10fc4f7a8ef3ec', '2d3b28695d3effb0d2aa32e1a0629926', 1,
     $sec_txt$  <li>Vérifiez l'état du <b>relais de ventilateur</b> dans le boîtier de fusibles : un relais qui accroche ou qui ne commute plus est la panne électrique la plus fréquente sur les groupes ventilateurs. Testez-le en pontant temporairement les bornes 30 et 87 du relais.</li>$sec_txt$,
     $sec_txt$  <li>Vérifiez l'état du <b>relais de ventilateur</b> dans le boîtier de fusibles : un relais qui accroche ou qui ne commute plus est la panne électrique la plus fréquente sur les groupes ventilateurs. Faites contrôler la commande du ventilateur selon la procédure du constructeur.</li>$sec_txt$),
    ('400', 'S4_REPOSE', 'fd2e3d9c7a87c3c6cb10fc4f7a8ef3ec', '2d3b28695d3effb0d2aa32e1a0629926', 2,
     $sec_txt$  <li>Rebranchez la batterie. Sans démarrer le moteur, testez le ventilateur en pontant directement le relais ou en utilisant un outil de diagnostic pour activer le ventilateur par commande forcée. Il doit démarrer immédiatement et tourner sans bruit parasite.</li>$sec_txt$,
     $sec_txt$  <li>Rebranchez la batterie. Sans démarrer le moteur, faites tester le ventilateur avec un outil de diagnostic, selon la procédure du constructeur. Il peut démarrer à tout moment : gardez les mains et les vêtements éloignés.</li>$sec_txt$),
    ('400', 'S4_REPOSE', 'fd2e3d9c7a87c3c6cb10fc4f7a8ef3ec', '2d3b28695d3effb0d2aa32e1a0629926', 3,
     $sec_txt$  <li>Démarrez le moteur et laissez-le monter en température jusqu'au déclenchement automatique du ventilateur (généralement entre 90 °C et 100 °C selon les véhicules). Vérifiez que la température moteur reste stable sous la barre rouge après déclenchement.</li>$sec_txt$,
     $sec_txt$  <li>Démarrez le moteur et laissez-le monter en température jusqu'au déclenchement automatique du ventilateur (généralement entre 90 °C et 100 °C selon les véhicules). Gardez les mains et les vêtements éloignés du ventilateur et des organes mobiles. Vérifiez que la température moteur reste stable sous la barre rouge après déclenchement.</li>$sec_txt$),
    ('conseil-508-S6', 'S6', 'c440ca379da925adc21ff075cebcf3a6', 'c2652e2c50522da01d407652142aec8f', 1,
     $sec_txt$<li><strong>Test de démarrage à froid du ventilateur</strong> : connecter le moteur du ventilateur directement à la batterie (12V) hors véhicule avant le montage pour confirmer qu'il tourne librement, sans bruit de roulement ni vibration. Un bruit métallique à vide signale un problème de fabrication à traiter avant montage.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de démarrage à froid du ventilateur</strong> : faites contrôler la commande, le sens de rotation et le déclenchement selon la procédure du constructeur. Le ventilateur peut démarrer à tout moment. Gardez mains et vêtements éloignés. S'il ne fonctionne pas ou si la température monte anormalement, arrêtez le moteur en sécurité et ne roulez pas.</li>$sec_txt$),
    ('conseil-508-S6', 'S6', 'c440ca379da925adc21ff075cebcf3a6', 'c2652e2c50522da01d407652142aec8f', 2,
     $sec_txt$<li><strong>Vérification du sens de rotation</strong> : s'assurer avant le montage que les pales brassent l'air en direction du radiateur (aspiration côté moteur) et non à l'inverse. Un ventilateur monté à l'envers souffle l'air dans le mauvais sens et aggrave la surchauffe en conditions statiques.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérification du sens de rotation</strong> : un ventilateur qui souffle dans le mauvais sens aggrave la surchauffe à l'arrêt. Faites contrôler le sens de rotation selon la procédure du constructeur.</li>$sec_txt$),
    ('conseil-508-S6', 'S6', 'c440ca379da925adc21ff075cebcf3a6', 'c2652e2c50522da01d407652142aec8f', 3,
     $sec_txt$<li><strong>Test de déclenchement électrique</strong> : après montage, mettre le contact et attendre que le moteur monte en température jusqu'à 90-95°C. Le ventilateur doit se déclencher automatiquement via le manocontact ou la sonde de température dédiée. S'il ne se déclenche pas, vérifier le fusible de puissance du ventilateur (généralement 20 à 40A) et le relais associé.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de déclenchement électrique</strong> : faites contrôler le déclenchement selon la procédure du constructeur, sans provoquer de surchauffe.</li>$sec_txt$),
    ('conseil-508-S6', 'S6', 'c440ca379da925adc21ff075cebcf3a6', 'c2652e2c50522da01d407652142aec8f', 4,
     $sec_txt$<li><strong>Contrôle de l'absence de bruit de rotation</strong> : ventilateur tournant sous le capot, aucun bruit de frottement des pales sur le carter de protection ni grincement de roulement ne doit être perceptible. Un bruit en rotation indique un jeu excessif dû à un mauvais positionnement du motoventilateur dans son support.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle de l'absence de bruit de rotation</strong> : ventilateur tournant sous le capot, mains et vêtements éloignés, aucun bruit de frottement des pales sur le carter de protection ni grincement de roulement ne doit être perceptible. Un bruit en rotation indique un jeu excessif dû à un mauvais positionnement du motoventilateur dans son support.</li>$sec_txt$),
    ('conseil-508-S6', 'S6', 'c440ca379da925adc21ff075cebcf3a6', 'c2652e2c50522da01d407652142aec8f', 5,
     $sec_txt$<li><strong>Test d'efficacité en conditions réelles</strong> : effectuer un trajet en circulation urbaine dense (arrêts fréquents, ralenti prolongé) et surveiller l'aiguille de température. Celle-ci doit rester stable dans la zone normale, confirmant que le ventilateur assure correctement le refroidissement sans apport de vitesse du véhicule.</li>$sec_txt$,
     $sec_txt$<li><strong>Test d'efficacité en conditions réelles</strong> : une fois le déclenchement contrôlé, surveillez l'aiguille de température pendant les premiers trajets. Si elle monte anormalement, arrêtez-vous et coupez le moteur en sécurité. Ne roulez pas.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '508' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ventilateur_de_refroidissement_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '508' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ventilateur_de_refroidissement_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '508';
  END LOOP;
END
$sec_ventilateur_de_refroidissement_gestes$;
