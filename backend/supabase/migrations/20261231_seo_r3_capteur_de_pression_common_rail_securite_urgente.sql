-- =============================================================================
-- Migration : Capteur de pression Common Rail, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3996, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_capteur_de_pression_common_rail_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_de_pression_common_rail_securite_urgente$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_de_pression_common_rail_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_de_pression_common_rail_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 1,
     $sec_txt$<p>Le remplacement du capteur de pression Common Rail est une opération sur circuit haute pression diesel. Elle nécessite de travailler moteur froid. Prévoir environ 45 minutes. Outils nécessaires : clé à ergots ou clé de taille adaptée au capteur (selon véhicule), chiffons absorbants, outil OBD.</p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement du capteur de pression Common Rail est une opération sur circuit haute pression diesel. Elle nécessite de travailler moteur froid. Prévoir environ 45 minutes. Outils nécessaires : clé à ergots ou clé de taille adaptée au capteur (selon véhicule), chiffons absorbants, outil OBD.</p>$sec_txt$),
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 2,
     $sec_txt$<li>Placer des chiffons absorbants sous le capteur pour recueillir le carburant résiduel</li>$sec_txt$,
     $sec_txt$<li>Avant de toucher au capteur ou d'approcher un chiffon, faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur. Le temps d'attente seul ne le prouve pas</li>$sec_txt$),
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 3,
     $sec_txt$<li>Déverrouiller et déconnecter le connecteur électrique du capteur</li>$sec_txt$,
     $sec_txt$<li>Placer des chiffons absorbants sous le capteur pour recueillir le carburant résiduel, puis déverrouiller et déconnecter son connecteur électrique</li>$sec_txt$),
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 4,
     $sec_txt$<li>Dévisser le capteur avec la clé adaptée en faisant attention aux projections de carburant résiduel</li>$sec_txt$,
     $sec_txt$<li>Dévisser le capteur avec la clé adaptée. Si du liquide apparaît au desserrage, n'insistez pas. Éloignez-vous et faites contrôler le circuit.</li>$sec_txt$),
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 5,
     $sec_txt$<li>Essuyer proprement le filetage dans le rail</li>$sec_txt$,
     $sec_txt$<li>Essuyer proprement le filetage dans le rail. Faites contrôler le filetage avant le remontage. S'il est abîmé, arrêtez le montage et confiez la rampe à un atelier</li>$sec_txt$),
    ('conseil-3996-S4_DEPOSE', 'S4_DEPOSE', 'a79ce70c4ee87f88738734f410a9c2a7', '568c517781d46724dd625f5dc920d452', 6,
     $sec_txt$<li>Démarrer le moteur, vérifier l'absence de fuite et effacer les codes défaut OBD</li>$sec_txt$,
     $sec_txt$<li>Démarrer le moteur, regarder à distance l'absence de fuite, puis effacer les codes défaut OBD. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention.</li>$sec_txt$),
    ('conseil-3996-S4_REPOSE', 'S4_REPOSE', '477326522313e3413b33eb34a0e128b2', 'c38711b88d7f8d610f4f221b01b96bee', 1,
     $sec_txt$<p>La repose du capteur de pression Common Rail est une étape critique dans laquelle le respect du couple de serrage et la vérification de l'étanchéité sont absolument déterminants. Le circuit Common Rail fonctionne à des pressions allant de 1 600 à 2 200 bars — toute fuite même infime génère un risque d'incendie et une chute immédiate de pression de rail.</p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose du capteur de pression Common Rail est une étape critique dans laquelle le respect du couple de serrage et la vérification de l'étanchéité sont absolument déterminants. Le circuit Common Rail fonctionne à des pressions allant de 1 600 à 2 200 bars — toute fuite même infime génère un risque d'incendie et une chute immédiate de pression de rail.</p>$sec_txt$),
    ('conseil-3996-S4_REPOSE', 'S4_REPOSE', '477326522313e3413b33eb34a0e128b2', 'c38711b88d7f8d610f4f221b01b96bee', 2,
     $sec_txt$<li><strong>Inspecter le filetage dans la rampe d'injection avant montage</strong> : vérifier l'état du filetage dans le logement de la rampe. Nettoyer avec un chiffon propre. En cas de filetage légèrement endommagé, utiliser une filière de réparation adaptée. Ne jamais monter le capteur neuf sur un filetage douteux — la rampe d'injection est un composant très coûteux à remplacer.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspecter le filetage dans la rampe d'injection avant montage</strong> : vérifier l'état du filetage dans le logement de la rampe. Nettoyer avec un chiffon propre. Faites contrôler le filetage avant le remontage. S'il est abîmé, arrêtez le montage et confiez la rampe à un atelier. Ne jamais monter le capteur neuf sur un filetage douteux — la rampe d'injection est un composant très coûteux à remplacer.</li>$sec_txt$),
    ('conseil-3996-S4_REPOSE', 'S4_REPOSE', '477326522313e3413b33eb34a0e128b2', 'c38711b88d7f8d610f4f221b01b96bee', 3,
     $sec_txt$<li><strong>Inspecter la zone du capteur pour détecter toute fuite</strong> : avec le moteur tournant au ralenti, inspecter la rampe et le capteur avec un chiffon propre ou une lampe pour détecter tout suintement de carburant. Une fuite, même minime, exige l'arrêt immédiat du moteur et le désserrage/resserrage du capteur au bon couple.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspecter la zone du capteur pour détecter toute fuite</strong> : moteur au ralenti, regardez la rampe et le capteur à distance, avec une lampe, sans approcher le visage ni les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-3996-S5', 'S5', '1092103e464c644b65a02a8f08c157d8', 'bf31d1e08f59cc48afae90f0a6bebdc6', 1,
     $sec_txt$<li><strong>Déposer le capteur moteur chaud</strong> — Le circuit Common Rail est sous haute pression même quelques minutes après l'arrêt moteur. Une dépose à chaud provoque un jet de carburant sous pression → Laisser le circuit se dépressuriser complètement, moteur froid.</li>$sec_txt$,
     $sec_txt$<li><strong>Déposer le capteur moteur chaud</strong> — Le circuit Common Rail est sous haute pression même quelques minutes après l'arrêt moteur. Une dépose à chaud provoque un jet de carburant sous pression → Laisser refroidir le moteur et faire vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir le circuit.</li>$sec_txt$),
    ('conseil-3996-S5', 'S5', '1092103e464c644b65a02a8f08c157d8', 'bf31d1e08f59cc48afae90f0a6bebdc6', 2,
     $sec_txt$<li><strong>Sous-serrer ou sur-serrer le capteur</strong> — Le capteur se visse dans le rail sous un couple précis. Un sous-serrage cause une fuite de carburant sous pression ; un sur-serrage endommage le filetage → Respecter le couple de serrage indiqué dans la documentation constructeur.</li>$sec_txt$,
     $sec_txt$<li><strong>Sous-serrer ou sur-serrer le capteur</strong> — Le capteur se visse dans le rail sous un couple précis. Un sous-serrage cause une fuite de carburant sous pression ; un sur-serrage abîme le filetage → Respecter le couple de serrage indiqué dans la documentation constructeur.</li>$sec_txt$),
    ('conseil-3996-S6', 'S6', '09321905322b0f2ac367f4680755cdda', 'c05376125a61221d3079db8fa7a890b8', 1,
     $sec_txt$<h4>Contrôles statiques</h4>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h4>Contrôles statiques</h4>$sec_txt$),
    ('conseil-3996-S6', 'S6', '09321905322b0f2ac367f4680755cdda', 'c05376125a61221d3079db8fa7a890b8', 2,
     $sec_txt$<li>Vérifier l'absence de fuite de carburant autour du capteur après serrage (inspecter après 5 minutes moteur tournant)</li>
<li>Contrôler que le connecteur est bien verrouillé et que le câble ne frotte pas contre des pièces chaudes ou en mouvement</li>
<li>S'assurer que le filetage du capteur est propre et non endommagé</li>$sec_txt$,
     $sec_txt$<li>Regarder à distance l'absence de fuite de carburant autour du capteur, après 5 minutes moteur tournant. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention.</li>
<li>Avant de démarrer, contrôler que le connecteur est bien verrouillé et que le câble ne frotte pas contre des pièces chaudes ou en mouvement</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_de_pression_common_rail_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3996' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_de_pression_common_rail_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_de_pression_common_rail_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_de_pression_common_rail_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3996' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_de_pression_common_rail_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_de_pression_common_rail_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3996';
  END LOOP;
END
$sec_capteur_de_pression_common_rail_securite_urgente$;
