-- =============================================================================
-- Migration : Câble d'accélérateur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 618, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_cable_d_accelerateur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cable_d_accelerateur_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cable_d_accelerateur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cable_d_accelerateur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-618-S4_REPOSE', 'S4_REPOSE', '9fb15009f5f6992790ce2928f1e23465', 'e967c844150b46aea03787d27ff67a9f', 1,
     $sec_txt$<li><strong>Contrôler le retour au ralenti sans résistance</strong> : appuyer sur la pédale jusqu'en butée, relâcher brusquement — le papillon doit revenir immédiatement en position de fermeture complète sans accrochage. Si le retour est lent ou incomplet, réduire la tension du câble ou vérifier le ressort de rappel du papillon.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler le retour au ralenti sans résistance</strong> : moteur arrêté et redémarrage empêché, appuyer sur la pédale jusqu'en butée, relâcher brusquement — le papillon doit revenir immédiatement en position de fermeture complète sans accrochage. Si le retour est lent ou incomplet, réduire la tension du câble ou vérifier le ressort de rappel du papillon.</li>$sec_txt$),
    ('conseil-618-S4_REPOSE', 'S4_REPOSE', '9fb15009f5f6992790ce2928f1e23465', 'e967c844150b46aea03787d27ff67a9f', 2,
     $sec_txt$<li><strong>Démarrer le moteur et valider le ralenti</strong> : le régime de ralenti doit être stable (généralement 700 à 900 tr/min selon le moteur). Toute augmentation du ralenti au-dessus de 1 200 tr/min sans actionnement de la pédale indique un câble trop tendu à re-ajuster immédiatement.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler le ralenti</strong> : Avant de démarrer, immobilisez la voiture et éloignez toute personne des pièces mobiles. Contrôlez le ralenti selon la notice. Si le régime est anormal ou si la commande revient mal, coupez le moteur et empêchez tout redémarrage avant tout réglage. Ne roulez pas avant résolution du défaut.</li>$sec_txt$),
    ('conseil-618-S4_REPOSE', 'S4_REPOSE', '9fb15009f5f6992790ce2928f1e23465', 'e967c844150b46aea03787d27ff67a9f', 3,
     $sec_txt$<li><strong>Tester l'accélération progressive et les pleins gaz</strong> : depuis le ralenti, accélérer progressivement jusqu'à pleine charge et vérifier que la réponse du moteur est linéaire, sans à-coups. Appuyer franchement sur la pédale et relâcher 5 fois pour confirmer la répétabilité du retour au ralenti.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler la course complète, moteur arrêté</strong> : vérifiez la course selon la notice, moteur arrêté et redémarrage empêché. N'accélérez pas à fond à vide.</li>$sec_txt$),
    ('conseil-618-S6', 'S6', 'b7592ab0c983dcf8e7f033b7e489a7a6', 'cb13d4328226b9b60fb3391715d336b5', 1,
     $sec_txt$<li><strong>Test de retour au ralenti :</strong> Démarrez et laissez le moteur atteindre sa température normale. Accélérez brièvement à mi-régime puis relâchez la pédale d'un coup. Le ralenti doit reprendre immédiatement (moins de 1 seconde). Un retour lent signale un câble trop tendu ou mal guidé.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de retour au ralenti :</strong> Moteur arrêté et redémarrage empêché, appuyez puis relâchez la pédale : le papillon doit revenir aussitôt en position fermée. Un retour lent signale un câble trop tendu ou mal guidé.</li>$sec_txt$),
    ('conseil-618-S6', 'S6', 'b7592ab0c983dcf8e7f033b7e489a7a6', 'cb13d4328226b9b60fb3391715d336b5', 2,
     $sec_txt$<li><strong>Vérification du papillon en butée :</strong> Avec l'aide d'un assistant, appuyez à fond sur la pédale et observez le secteur du papillon sous capot : il doit atteindre sa butée mécanique d'ouverture maximale. S'il reste à mi-course, le câble est trop long ou mal réglé.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérification du papillon en butée :</strong> Moteur arrêté et redémarrage empêché, avec l'aide d'un assistant, appuyez à fond sur la pédale et observez le secteur du papillon sous capot : il doit atteindre sa butée mécanique d'ouverture maximale. S'il reste à mi-course, le câble est trop long ou mal réglé.</li>$sec_txt$),
    ('conseil-618-S6', 'S6', 'b7592ab0c983dcf8e7f033b7e489a7a6', 'cb13d4328226b9b60fb3391715d336b5', 3,
     $sec_txt$<li><strong>Inspection visuelle du tracé :</strong> Moteur tournant, vérifiez visuellement que le câble ne frotte pas sur les parties mobiles (poulies d'alternateur, ventilateur), les pièces chaudes (collecteur) ou les arêtes métalliques du berceau moteur.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspection visuelle du tracé :</strong> Moteur arrêté et redémarrage empêché, vérifiez visuellement que le câble ne frotte pas sur les parties mobiles (poulies d'alternateur, ventilateur), les pièces chaudes (collecteur) ou les arêtes métalliques du berceau moteur. Personne ne doit se trouver près des pièces mobiles au démarrage.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cable_d_accelerateur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '618' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cable_d_accelerateur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cable_d_accelerateur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cable_d_accelerateur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '618' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cable_d_accelerateur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cable_d_accelerateur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '618';
  END LOOP;
END
$sec_cable_d_accelerateur_gestes$;
