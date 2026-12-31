-- =============================================================================
-- Migration : Capteur pression de carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 817, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_capteur_pression_de_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_pression_de_carburant_gestes$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_pression_de_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_pression_de_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-817-S4_DEPOSE', 'S4_DEPOSE', 'e036e8add24fd849c07a26236768c8cc', '9e52884605b2574b0c6c9acdba0f9061', 1,
     $sec_txt$<li><strong>Dépressuriser le système d'injection</strong> : couper le contact et attendre au minimum 2 minutes pour que la pression chute. Sur certains véhicules, retirer le fusible de la pompe à carburant et faire tourner le démarreur 3 secondes sans carburant accélère la dépressurisation.</li>$sec_txt$,
     $sec_txt$<li><strong>Dépressuriser le système d'injection</strong> : couper le contact et suivre la procédure du constructeur. Faites vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir un raccord : un temps d'attente seul ne le prouve pas.</li>$sec_txt$),
    ('conseil-817-S4_DEPOSE', 'S4_DEPOSE', 'e036e8add24fd849c07a26236768c8cc', '9e52884605b2574b0c6c9acdba0f9061', 2,
     $sec_txt$<li><strong>Dévisser le capteur avec la clé adaptée</strong> (généralement une clé de 22 à 27 mm). Desserrer lentement pour laisser le carburant résiduel s'écouler progressivement. Mettre un chiffon autour pour absorber.</li>$sec_txt$,
     $sec_txt$<li><strong>Dévisser le capteur avec la clé adaptée</strong> (généralement une clé de 22 à 27 mm). Ne desserrer qu'une fois la pression vérifiée. Si du carburant sort sous pression, arrêtez aussitôt et éloignez-vous. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-817-S4_DEPOSE', 'S4_DEPOSE', 'e036e8add24fd849c07a26236768c8cc', '9e52884605b2574b0c6c9acdba0f9061', 3,
     $sec_txt$<li><strong>Rebrancher le connecteur</strong>, rétablir le fusible si retiré, démarrer le moteur et inspecter immédiatement l'étanchéité du montage. Effacer les codes défaut OBD.</li>$sec_txt$,
     $sec_txt$<li><strong>Rebrancher le connecteur</strong>, rétablir le fusible si retiré, démarrer le moteur et regarder à distance, avec une lampe, sans approcher le visage ni les mains, si le montage est étanche. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Effacer les codes défaut OBD.</li>$sec_txt$),
    ('conseil-817-S4_REPOSE', 'S4_REPOSE', 'd475934931a0f8fc6dbfa90a58d1fe44', 'abcef8733114d06666d679c5b130adfa', 1,
     $sec_txt$<li><strong>Démarrer et inspecter immédiatement l'étanchéité</strong> : avec un miroir ou une lampe, vérifier l'absence de toute trace de carburant autour du capteur et de la rampe. Même une micro-fuite sur un circuit haute pression est inacceptable en raison du risque incendie.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer et inspecter immédiatement l'étanchéité</strong> : regarder à distance, avec une lampe, sans approcher le visage ni les mains, le capteur et la rampe. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Même une micro-fuite sur un circuit haute pression est inacceptable en raison du risque incendie.</li>$sec_txt$),
    ('conseil-817-S6', 'S6', '442b223183639ec2b475eb0cecbeefb0', '83018c1fbe10df0b3ea53efb93caff93', 1,
     $sec_txt$<li><strong>Contrôle d'étanchéité immédiat au démarrage</strong> : dès le premier démarrage, inspecter visuellement et olfactivement la zone du capteur. La moindre odeur de carburant ou trace d'humidité autour du capteur impose l'arrêt immédiat du moteur.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle d'étanchéité immédiat au démarrage</strong> : dès le premier démarrage, regarder à distance, avec une lampe, sans approcher le visage ni les mains, la zone du capteur. La moindre odeur de carburant ou trace d'humidité autour du capteur impose l'arrêt immédiat du moteur.</li>$sec_txt$),
    ('conseil-817-S6', 'S6', '442b223183639ec2b475eb0cecbeefb0', '83018c1fbe10df0b3ea53efb93caff93', 2,
     $sec_txt$<li><strong>Vérification du couple de serrage après refroidissement</strong> : sur les moteurs très sollicités thermiquement, un contrôle du couple du capteur après le premier cycle thermique garantit que le serrage est resté conforme.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle du serrage</strong> : Ne touchez pas au capteur après l'essai. Si le constructeur prescrit un contrôle du serrage, faites-le réaliser en atelier après mise en sécurité du circuit et vérification de l'absence de pression. Le refroidissement seul ne suffit pas.</li>$sec_txt$),
    ('conseil-817-S8', 'S8', 'f8af57adc62f32787c7479cb7882ab5e', '3d8d6bf342bdea5e10fa10943c4bb56a', 1,
     $sec_txt$<p>Possible sur les moteurs essence à injection directe avec précautions standard. Sur les <strong>moteurs diesel Common Rail</strong>, l'opération est déconseillée aux novices en raison des pressions extrêmes. Il faut obligatoirement dépressuriser le système avant tout démontage. Un joint neuf est impératif. Le couple de serrage doit être respecté à la clé dynamométrique. En cas de doute sur la procédure de dépressurisation de votre moteur, préférer l'atelier.</p>
$sec_txt$,
     $sec_txt$<p>L'injection directe essence peut aussi rester sous forte pression. Confiez l'intervention à un atelier équipé si vous n'avez pas la procédure, la formation et le matériel prescrits. Sur les <strong>moteurs diesel Common Rail</strong>, l'opération est déconseillée aux novices en raison des pressions extrêmes. Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas. Un joint neuf est impératif. Le couple de serrage doit être respecté à la clé dynamométrique. En cas de doute sur la procédure de dépressurisation de votre moteur, préférer l'atelier.</p>
$sec_txt$),
    ('conseil-817-S8', 'S8', 'f8af57adc62f32787c7479cb7882ab5e', '3d8d6bf342bdea5e10fa10943c4bb56a', 2,
     $sec_txt$<p>Arrêter immédiatement le moteur — toute fuite de carburant sur un circuit sous haute pression est un risque d'incendie. Desserrer le capteur à froid, <strong>remplacer le joint</strong> (même s'il était neuf, un mauvais serrage peut l'avoir écrasé de façon incorrecte), et remonter en respectant scrupuleusement le couple constructeur à la clé dynamométrique. Ne jamais tenter de resserrer un capteur sur moteur chaud ou circuit sous pression.</p>$sec_txt$,
     $sec_txt$<p>Arrêter immédiatement le moteur — toute fuite de carburant sur un circuit sous haute pression est un risque d'incendie. Ne redémarrez pas. Faites vérifier que la pression est retombée, selon la procédure du constructeur, avant de démonter le capteur à froid. Il faut ensuite <strong>remplacer le joint</strong> (même s'il était neuf, un mauvais serrage peut l'avoir écrasé de façon incorrecte), et remonter en respectant scrupuleusement le couple constructeur à la clé dynamométrique. Ne jamais tenter de resserrer un capteur sur moteur chaud ou circuit sous pression.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_de_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '817' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_pression_de_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_pression_de_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_de_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '817' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_pression_de_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_pression_de_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '817';
  END LOOP;
END
$sec_capteur_pression_de_carburant_gestes$;
