-- =============================================================================
-- Migration : Capteur température de carburant, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3943, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_capteur_temperature_de_carburant_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_temperature_de_carburant_securite_urgente$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_temperature_de_carburant_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_temperature_de_carburant_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', 'eaf6d412c3a5c13ced46ced37496dfdb', '4bcb760846e367d5c4cc61b10ec39d4c', 1,
     $sec_txt$<p><strong>Intervention sur circuit carburant haute pression. La dépressurisation complète est impérative avant toute ouverture du circuit : le carburant sous pression dans un common rail est inflammable et s'échappe à grande vitesse en cas d'ouverture intempestive.</strong></p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p><strong>Intervention sur circuit carburant haute pression. La dépressurisation complète est impérative avant toute ouverture du circuit : le carburant sous pression dans un common rail est inflammable et s'échappe à grande vitesse en cas d'ouverture intempestive.</strong></p>$sec_txt$),
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', 'eaf6d412c3a5c13ced46ced37496dfdb', '4bcb760846e367d5c4cc61b10ec39d4c', 2,
     $sec_txt$<li><strong>Dépressuriser le circuit carburant</strong> : deux méthodes selon le véhicule. Méthode 1 — retirer le fusible de la pompe à carburant (repérer sur le boîtier à fusibles) puis démarrer le moteur et le laisser caler par manque de carburant. Méthode 2 — sur certains common rail, actionner la valve de décharge manuelle sur la rampe haute pression. Attendre 10 minutes après extinction pour laisser la pression résiduelle se dissiper dans la rampe.</li>$sec_txt$,
     $sec_txt$<li><strong>Dépressuriser le circuit carburant</strong> : faites dépressuriser le circuit et vérifier l'absence de pression en atelier selon la méthode du constructeur. N'actionnez pas vous-même une valve sur la rampe.</li>$sec_txt$),
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', 'eaf6d412c3a5c13ced46ced37496dfdb', '4bcb760846e367d5c4cc61b10ec39d4c', 3,
     $sec_txt$<li><strong>Dévisser le capteur défaillant</strong> : utiliser une douille ou une clé de bonne taille (dimensions selon modèle, généralement 19 à 27 mm). Desserrer lentement et progressivement — un léger suintement de carburant résiduel est normal et attendu. Récupérer le carburant avec les chiffons. Ne pas forcer si le capteur résiste : un capteur grippé dans l'aluminium de la rampe peut arracher le filetage. Utiliser un dégrippant pénétrant et attendre 15 minutes avant de retenter.</li>$sec_txt$,
     $sec_txt$<li><strong>Dévisser le capteur défaillant</strong> : utiliser une douille ou une clé de bonne taille (dimensions selon modèle, généralement 19 à 27 mm). Ne desserrer qu'une fois la pression vérifiée. Si du liquide apparaît au desserrage, n'insistez pas. Éloignez-vous et faites contrôler le circuit. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Ne pas forcer si le capteur résiste : un capteur grippé dans l'aluminium de la rampe peut arracher le filetage. Si le capteur résiste ou si le filetage est abîmé, arrêtez l'intervention. Ne chauffez pas la rampe.</li>$sec_txt$),
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', 'eaf6d412c3a5c13ced46ced37496dfdb', '4bcb760846e367d5c4cc61b10ec39d4c', 4,
     $sec_txt$<li><strong>Inspecter le logement</strong> : nettoyer le taraudage avec un écouvillon. Vérifier visuellement l'état des filets : un filet endommagé dans la rampe haute pression nécessite un retaraudage ou le remplacement de la rampe. Contrôler l'état du joint d'étanchéité dans le logement : le retirer s'il est resté en place.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspecter le logement</strong> : nettoyer le taraudage avec un écouvillon. Vérifier visuellement l'état des filets : s'ils sont abîmés, arrêtez l'intervention et confiez la rampe à un atelier. Contrôler l'état du joint d'étanchéité dans le logement : le retirer s'il est resté en place.</li>$sec_txt$),
    ('conseil-3943-S4_DEPOSE-1772410076', 'S4_DEPOSE', 'eaf6d412c3a5c13ced46ced37496dfdb', '4bcb760846e367d5c4cc61b10ec39d4c', 5,
     $sec_txt$<li><strong>Reconnecter et remettre en service</strong> : remettre le fusible de pompe, mettre le contact en position II pendant 3 à 5 secondes pour amorcer la pompe avant de démarrer. Démarrer et contrôler l'absence de fuite pendant 10 minutes.</li>$sec_txt$,
     $sec_txt$<li><strong>Reconnecter et remettre en service</strong> : mettre le contact en position II pendant 3 à 5 secondes pour amorcer la pompe avant de démarrer. Démarrer et regarder à distance l'absence de fuite pendant 10 minutes. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention.</li>$sec_txt$),
    ('conseil-3943-S5-1772410076', 'S5', '257a90b1380b644450a5e3c586bd0260', '7aa1863bc99d46094badf9a0e69eda1b', 1,
     $sec_txt$<ul>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>$sec_txt$),
    ('conseil-3943-S5-1772410076', 'S5', '257a90b1380b644450a5e3c586bd0260', '7aa1863bc99d46094badf9a0e69eda1b', 2,
     $sec_txt$<li><strong>Forcer sur un filetage grippé</strong> : le corps du capteur est souvent en acier inoxydable vissé dans une rampe en aluminium. La différence de dilatation thermique entre les deux métaux peut gripper le filetage après des années de service. Forcer provoque l'arrachage des filets dans la rampe aluminium, une réparation complexe. Utiliser un dégrippant pénétrant et attendre 15 minutes, ou chauffer prudemment la rampe à la chaleur douce (pistolet à air chaud, jamais de chalumeau).</li>$sec_txt$,
     $sec_txt$<li><strong>Forcer sur un filetage grippé</strong> : le corps du capteur est souvent en acier inoxydable vissé dans une rampe en aluminium. La différence de dilatation thermique entre les deux métaux peut gripper le filetage après des années de service. Forcer provoque l'arrachage des filets dans la rampe aluminium, une réparation complexe. Si le capteur résiste ou si le filetage est abîmé, arrêtez l'intervention. Ne chauffez pas la rampe.</li>$sec_txt$),
    ('conseil-3943-S5-1772410076', 'S5', '257a90b1380b644450a5e3c586bd0260', '7aa1863bc99d46094badf9a0e69eda1b', 3,
     $sec_txt$<li><strong>Omettre le test de fuite à chaud</strong> : une installation peut sembler étanche à froid mais fuir légèrement à chaud sous pression maximale. Faire tourner le moteur 10 à 15 minutes jusqu'à température de fonctionnement et inspecter le raccord avec une lingette blanche. Toute trace de carburant impose un reserrage ou un remplacement du joint.</li>$sec_txt$,
     $sec_txt$<li><strong>Omettre le test de fuite à chaud</strong> : une installation peut sembler étanche à froid mais fuir légèrement à chaud sous pression maximale. Faire tourner le moteur 10 à 15 minutes jusqu'à température de fonctionnement et regarder le raccord à distance, sans approcher les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention.</li>$sec_txt$),
    ('conseil-3943-S6-1772410076', 'S6', '98f99b85a99b2ce44a810b7cf95418d4', '462fb73200d66101fa22a5402aa428e0', 1,
     $sec_txt$<ul>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>$sec_txt$),
    ('conseil-3943-S6-1772410076', 'S6', '98f99b85a99b2ce44a810b7cf95418d4', '462fb73200d66101fa22a5402aa428e0', 2,
     $sec_txt$<li><strong>Test d'étanchéité à froid puis à chaud</strong> : démarrer le moteur et laisser tourner 15 minutes. Inspecter le raccord du capteur avec une lingette blanche propre à froid (après 2 minutes) puis à chaud (après 15 minutes de fonctionnement). Toute trace de carburant, même infime, indique une micro-fuite à traiter immédiatement.</li>$sec_txt$,
     $sec_txt$<li><strong>Test d'étanchéité à froid puis à chaud</strong> : démarrer le moteur et laisser tourner 15 minutes. Regarder le raccord du capteur à distance, après 2 minutes puis après 15 minutes de fonctionnement, sans approcher les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3943' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_temperature_de_carburant_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_de_carburant_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3943' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_temperature_de_carburant_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_temperature_de_carburant_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3943';
  END LOOP;
END
$sec_capteur_temperature_de_carburant_securite_urgente$;
