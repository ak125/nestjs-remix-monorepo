-- =============================================================================
-- Migration : Bague d'étanchéité boîte automatique, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 626, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_bague_d_etancheite_boite_automatique_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bague_d_etancheite_boite_automatique_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bague_d_etancheite_boite_automatique_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bague_d_etancheite_boite_automatique_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-626-S4_DEPOSE', 'S4_DEPOSE', 'ae514da8f19a555dbce47162253ebeb0', '0bdfb3326d9721b17b5df465c490919b', 1,
     $sec_txt$<li><strong>Identifier la source de fuite avec précision :</strong> nettoyez le carter de boîte avec un dégraissant, laissez le véhicule tourner 10 minutes, puis repérez l'origine exacte de la fuite pour ne déposer que l'arbre concerné.</li>$sec_txt$,
     $sec_txt$<li><strong>Identifier la source de fuite avec précision :</strong> ne cherchez pas la fuite moteur tournant. Immobilisez la voiture, coupez le moteur et laissez refroidir. Regardez le sol depuis le côté. Pour toute inspection par-dessous, faites soutenir la voiture sur un pont ou des chandelles aux points prescrits. Ne passez jamais dessous sur un simple cric. Repérez ainsi l'origine de la fuite pour ne déposer que l'arbre concerné.</li>$sec_txt$),
    ('conseil-626-S4_DEPOSE', 'S4_DEPOSE', 'ae514da8f19a555dbce47162253ebeb0', '0bdfb3326d9721b17b5df465c490919b', 2,
     $sec_txt$<li><strong>Tester l'étanchéité :</strong> démarrez le véhicule, laissez-le fonctionner 10 à 15 minutes avec plusieurs passages en marche avant, marche arrière et vitesses différentes, puis inspectez visuellement la bague remplacée pour confirmer l'absence de fuite.</li>$sec_txt$,
     $sec_txt$<li><strong>Tester l'étanchéité :</strong> avant l'essai, remontez les éléments déposés et faites vérifier les fixations. Immobilisez la voiture au sol, frein de stationnement serré, pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Dès la fin du contrôle, immobilisez complètement la voiture, revenez à la position de stationnement prescrite et coupez le moteur. Ne quittez jamais le poste avec une vitesse engagée. Regardez le sol depuis le côté, sans vous glisser dessous. Pour regarder la bague, faites soutenir la voiture sur un pont ou des chandelles, moteur coupé et refroidi.</li>$sec_txt$),
    ('conseil-626-S4_REPOSE', 'S4_REPOSE', '41bf89376c3cdbda1596b4ad0e2ce206', '5c3b08ab4ad62089ceb6e918be4bdf73', 1,
     $sec_txt$  <li><strong>Refaire le niveau d'huile ATF :</strong> une partie de l'huile de boîte s'est écoulée lors de la dépose. Refaites le niveau selon la procédure constructeur (souvent par l'orifice de remplissage sur le carter latéral, niveau à chaud moteur tournant) et utilisez uniquement le grade ATF spécifié pour la boîte concernée.</li>$sec_txt$,
     $sec_txt$  <li><strong>Refaire le niveau d'huile ATF :</strong> une partie de l'huile de boîte s'est écoulée lors de la dépose. Refaites le niveau selon la procédure constructeur (si elle demande le moteur en marche, confiez-la à un atelier équipé) et utilisez uniquement le grade ATF spécifié pour la boîte concernée.</li>$sec_txt$),
    ('conseil-626-S4_REPOSE', 'S4_REPOSE', '41bf89376c3cdbda1596b4ad0e2ce206', '5c3b08ab4ad62089ceb6e918be4bdf73', 2,
     $sec_txt$  <li><strong>Test d'étanchéité :</strong> démarrez le véhicule, laissez la boîte monter en température, effectuez quelques passages de vitesses, puis inspectez visuellement la zone de la bague après 10 minutes de fonctionnement. Aucune trace d'huile fraîche ne doit être visible.</li>$sec_txt$,
     $sec_txt$  <li><strong>Test d'étanchéité :</strong> remontez les éléments déposés et faites vérifier les fixations. Immobilisez la voiture au sol, frein de stationnement serré, pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Dès la fin du contrôle, immobilisez complètement la voiture, revenez à la position de stationnement prescrite et coupez le moteur. Ne quittez jamais le poste avec une vitesse engagée. Regardez le sol depuis le côté, sans vous glisser dessous. Pour regarder la bague, faites soutenir la voiture sur un pont ou des chandelles, moteur coupé et refroidi. Aucune trace d'huile fraîche ne doit être visible.</li>$sec_txt$),
    ('conseil-626-S6', 'S6', 'f3b598ef5539935a2cd2ec44def33421', '527b27c652de7be258a1bc778934d563', 1,
     $sec_txt$<li><strong>Test de fonctionnement à chaud :</strong> laissez le véhicule tourner 10 à 15 minutes avec des passages manuels dans tous les rapports (P, R, N, D et les rapports manuels si disponibles). Les passages de vitesses doivent être doux et sans à-coups — signe que la pression hydraulique est correcte.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de fonctionnement à chaud :</strong> voiture au sol, frein de stationnement serré, pied sur le frein, sans personne devant, derrière ou dessous. Sélectionnez à l'arrêt complet les seuls rapports admis par la notice, moteur au ralenti. Les passages de vitesses doivent être doux et sans à-coups — signe que la pression hydraulique est correcte.</li>$sec_txt$),
    ('conseil-626-S6', 'S6', 'f3b598ef5539935a2cd2ec44def33421', '527b27c652de7be258a1bc778934d563', 2,
     $sec_txt$<li><strong>Inspection visuelle de la bague remplacée après test :</strong> après le test à chaud, éteignez le véhicule et inspectez visuellement la zone de la bague remplacée avec une lampe. Aucune trace d'huile fraîche ne doit être présente sur le carter ou l'arbre à l'emplacement de la bague.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspection visuelle de la bague remplacée après test :</strong> après le test, coupez le moteur, laissez refroidir et faites soutenir la voiture sur un pont ou des chandelles, puis inspectez visuellement la zone de la bague remplacée avec une lampe. Aucune trace d'huile fraîche ne doit être présente sur le carter ou l'arbre à l'emplacement de la bague.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_boite_automatique_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '626' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bague_d_etancheite_boite_automatique_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bague_d_etancheite_boite_automatique_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_boite_automatique_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '626' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bague_d_etancheite_boite_automatique_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bague_d_etancheite_boite_automatique_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '626';
  END LOOP;
END
$sec_bague_d_etancheite_boite_automatique_gestes$;
