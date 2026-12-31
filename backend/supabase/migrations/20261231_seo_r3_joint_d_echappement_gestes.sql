-- =============================================================================
-- Migration : Joint d'échappement, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 138, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_d_echappement_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_d_echappement_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_d_echappement_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_d_echappement_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-138-S4_REPOSE', 'S4_REPOSE', '4dc6228c720c97c56c5397a35783f34d', 'cfb0aa3e9148b4f5fe1700ceaf271f63', 1,
     $sec_txt$<li><strong>Resserrage à chaud recommandé</strong> : après le premier démarrage et montée en température, laisser refroidir et resserrer les vis au couple prescrit. Le joint d'échappement se tasse légèrement à la première chauffe, ce resserrage garantit l'étanchéité durable.</li>$sec_txt$,
     $sec_txt$<li><strong>Reconnexion du reste de la ligne</strong> : si d'autres tronçons ont été débranchés, les reconnecter en vérifiant l'état des joints intermédiaires et des coussinets de suspension. Un point de suspension défaillant crée des contraintes sur les joints. Avant tout démarrage, faites vérifier que toute la ligne d'échappement est raccordée et fixée. En cas de fuite suspectée, ne démarrez pas.</li>$sec_txt$),
    ('conseil-138-S4_REPOSE', 'S4_REPOSE', '4dc6228c720c97c56c5397a35783f34d', 'cfb0aa3e9148b4f5fe1700ceaf271f63', 2,
     $sec_txt$<li><strong>Reconnexion du reste de la ligne</strong> : si d'autres tronçons ont été débranchés, les reconnecter en vérifiant l'état des joints intermédiaires et des coussinets de suspension. Un point de suspension défaillant crée des contraintes sur les joints.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle après la première chauffe</strong> : couper le moteur et laisser refroidir complètement. Après refroidissement, ne resserrez que si la notice le demande, au couple prescrit.</li>$sec_txt$),
    ('conseil-138-S6', 'S6', '9f531ed4e38f95829050a66f6d32666b', 'c2443e418ff1deed0d9451e43bd1d338', 1,
     $sec_txt$<li><strong>Inspection visuelle moteur chaud après 5 minutes</strong> : couper le moteur (prudence — les pièces sont brûlantes). Inspecter visuellement les brides pour détecter toute trace de suie noire fraîche, signe d'une fuite sous pression.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspection visuelle après 5 minutes de fonctionnement</strong> : couper le moteur et laisser refroidir complètement. Inspecter visuellement les brides pour détecter toute trace de suie noire fraîche, signe d'une fuite sous pression.</li>$sec_txt$),
    ('conseil-138-S6', 'S6', '9f531ed4e38f95829050a66f6d32666b', 'c2443e418ff1deed0d9451e43bd1d338', 2,
     $sec_txt$<li><strong>Test de fuite à la flamme ou au détecteur de CO</strong> : avec précaution et loin de tout inflammable, une flamme (briquet) déviée vers les jonctions confirme une fuite de gaz chauds. Un détecteur de CO portatif est une alternative plus sûre pour détecter des fuites non visibles.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de fuite</strong> : n'approchez jamais de flamme, de briquet ou d'objet incandescent du moteur ou de l'échappement. Un atelier peut confirmer la fuite avec un équipement adapté.</li>$sec_txt$),
    ('conseil-138-S6', 'S6', '9f531ed4e38f95829050a66f6d32666b', 'c2443e418ff1deed0d9451e43bd1d338', 3,
     $sec_txt$<li><strong>Vérification de l'absence d'odeur dans l'habitacle</strong> : rouler quelques kilomètres fenêtres fermées et vérifier qu'aucune odeur d'échappement ne pénètre dans l'habitacle. Toute odeur — même légère — impose un retour en inspection immédiat.</li>$sec_txt$,
     $sec_txt$<li><strong>Odeur ou bruit de fuite</strong> : ne roulez pas avec une fuite suspectée. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez le moteur et faites sortir tout le monde à l'air libre, à l'écart de la circulation. Ne redémarrez pas. Faites remorquer la voiture. En cas de suspicion d'intoxication, appelez immédiatement les secours depuis un endroit sûr, en France le 15, le 18 ou le 112.</li>$sec_txt$),
    ('conseil-138-S8', 'S8', '6ec1206335a06ae1eacd0e6aa5a80c9c', 'e61777df5c4df7b13cbb44f11b8d100d', 1,
     $sec_txt$<p>Moteur tournant (précautions de sécurité obligatoires), s'approcher progressivement des brides avec un chiffon propre maintenu à distance. Un souffle chaud déviant le chiffon indique une fuite localisée. Les traces de suie noire sont également diagnostiques : elles marquent précisément l'emplacement de la fuite sur les brides ou le pourtour du joint. Un diagnostic sonore à la mise en route à froid est également très indicatif (le bruit est maximal avant dilatation thermique).</p>
$sec_txt$,
     $sec_txt$<p>Un bruit de souffle au démarrage fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté. Les traces de suie noire, visibles moteur froid, marquent précisément l'emplacement de la fuite sur les brides ou le pourtour du joint. Un diagnostic sonore à la mise en route à froid est également très indicatif (le bruit est maximal avant dilatation thermique).</p>
$sec_txt$),
    ('conseil-138-S8', 'S8', '6ec1206335a06ae1eacd0e6aa5a80c9c', 'e61777df5c4df7b13cbb44f11b8d100d', 2,
     $sec_txt$<p>Temporairement et sous conditions : si la fuite est localisée loin de l'habitacle (sous le véhicule, à l'arrière) et que le bruit est le seul symptôme. En revanche, toute fuite en amont du catalyseur ou proche du plancher impose un arrêt rapide — le monoxyde de carbone (CO) est inodore et mortel. Ne jamais rouler avec une odeur d'échappement dans l'habitacle.</p>
$sec_txt$,
     $sec_txt$<p>Ne roulez pas avec une fuite suspectée. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez le moteur et faites sortir tout le monde à l'air libre, à l'écart de la circulation. Ne redémarrez pas. Faites remorquer la voiture. En cas de suspicion d'intoxication, appelez immédiatement les secours depuis un endroit sûr, en France le 15, le 18 ou le 112. L'absence d'odeur ne prouve rien : le monoxyde de carbone (CO) est inodore et mortel.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_d_echappement_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '138' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_d_echappement_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_d_echappement_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_d_echappement_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '138' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_d_echappement_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_d_echappement_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '138';
  END LOOP;
END
$sec_joint_d_echappement_gestes$;
