-- =============================================================================
-- Migration : Joint de turbo, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 141, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_de_turbo_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_de_turbo_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_de_turbo_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_de_turbo_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-141-S6-20260328', 'S6', '27d5afd28531d0020ac894a6e4cd2690', '4be01cceb679e0352f6e0ae0db22189c', 1,
     $sec_txt$  <li><strong>Amorçage turbo</strong> : verser de l'huile propre dans le raccord d'alimentation du turbo et faire tourner le démarreur 5 à 10 secondes sans démarrer (fusible bobine retiré si possible) pour amorcer le circuit.</li>$sec_txt$,
     $sec_txt$  <li><strong>Amorçage turbo</strong> : Faites amorcer le turbo selon la procédure du constructeur. Avant toute action sur le démarreur, faites vérifier le raccordement des conduites d'huile et d'air et la mise en sécurité du moteur contre tout démarrage involontaire.</li>$sec_txt$),
    ('conseil-141-S6-20260328', 'S6', '27d5afd28531d0020ac894a6e4cd2690', '4be01cceb679e0352f6e0ae0db22189c', 2,
     $sec_txt$  <li><strong>Démarrage initial au ralenti</strong> : laisser tourner le moteur 2 à 3 minutes au ralenti sans accélérer — vérifier visuellement l'absence de fuite d'huile autour des raccords de durites.</li>$sec_txt$,
     $sec_txt$  <li><strong>Démarrage initial au ralenti</strong> : laisser tourner le moteur 2 à 3 minutes au ralenti sans accélérer — regarder à distance, avec une lampe, sans approcher le visage ni les mains, l'absence de fuite d'huile autour des raccords de durites. Si de l'huile coule, couper aussitôt le moteur.</li>$sec_txt$),
    ('conseil-141-S6-20260328', 'S6', '27d5afd28531d0020ac894a6e4cd2690', '4be01cceb679e0352f6e0ae0db22189c', 3,
     $sec_txt$  <li><strong>Contrôle visuel des joints de collecteur</strong> : à chaud (après 5 min de fonctionnement), passer la main (avec protection thermique) près du collecteur pour détecter un souffle de gaz chaud.</li>$sec_txt$,
     $sec_txt$  <li><strong>Contrôle visuel des joints de collecteur</strong> : après 5 minutes de fonctionnement, un bruit de souffle fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$),
    ('conseil-141-S6-20260328', 'S6', '27d5afd28531d0020ac894a6e4cd2690', '4be01cceb679e0352f6e0ae0db22189c', 4,
     $sec_txt$  <li><strong>Essai routier progressif</strong> : effectuer un premier trajet court (5 à 10 km) en évitant les fortes accélérations. Puis contrôler à nouveau le niveau d'huile et inspecter les raccords.</li>$sec_txt$,
     $sec_txt$  <li><strong>Essai routier progressif</strong> : si une fuite est suspectée ou si la fumée persiste, ne faites pas l'essai routier. Faites contrôler le montage. Sinon, effectuer un premier trajet court (5 à 10 km) en évitant les fortes accélérations. Puis contrôler à nouveau le niveau d'huile et inspecter les raccords.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_turbo_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '141' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_de_turbo_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_de_turbo_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_turbo_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '141' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_de_turbo_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_de_turbo_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '141';
  END LOOP;
END
$sec_joint_de_turbo_gestes$;
