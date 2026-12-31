-- =============================================================================
-- Migration : Moyeu de roue, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 653, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_moyeu_de_roue_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_moyeu_de_roue_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_moyeu_de_roue_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_moyeu_de_roue_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-653-S6', 'S6', 'a2262dd55426efba0c9c8ed13fbf2c1c', 'd101955a4d2170339d80c5fb1ad0cfaa', 1,
     $sec_txt$<li><strong>Contrôle du jeu de roue à la main</strong> : avec le véhicule sur chandelles, agiter chaque roue remplacée en tous sens. Aucun jeu perceptible ne doit être détecté, confirmant le serrage correct de l'écrou de moyeu et l'absence de jeu dans le nouveau roulement.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle du jeu de roue à la main</strong> : faites contrôler la fixation du moyeu et remonter les roues avant de les manipuler. Pour le serrage initial, la mise en charge et le serrage final, respectez l'ordre et les couples du constructeur. N'effectuez aucun essai avant vérification des fixations. Ensuite, avec le véhicule sur chandelles, agiter chaque roue remplacée en tous sens. Aucun jeu perceptible ne doit être détecté, confirmant le serrage correct de l'écrou de moyeu et l'absence de jeu dans le nouveau roulement.</li>$sec_txt$),
    ('conseil-653-S6', 'S6', 'a2262dd55426efba0c9c8ed13fbf2c1c', 'd101955a4d2170339d80c5fb1ad0cfaa', 2,
     $sec_txt$<li><strong>Vérification du voyant ABS</strong> : démarrer le véhicule et vérifier que le voyant ABS ne s'allume pas. Si le voyant reste allumé, le capteur ABS est peut-être mal repositionné dans son logement ou son entrefond ne respecte pas les tolérances constructeur.</li>$sec_txt$,
     $sec_txt$<li><strong>Remise au sol avant tout essai</strong> : reposer la voiture au sol et faire vérifier les vis de roue et l'écrou de moyeu selon l'ordre et les couples du constructeur.</li>
<li><strong>Vérification du voyant ABS</strong> : voiture au sol, démarrer et vérifier que le voyant ABS ne s'allume pas. Si le voyant reste allumé, le capteur ABS est peut-être mal repositionné dans son logement ou son entrefond ne respecte pas les tolérances constructeur.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_moyeu_de_roue_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '653' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_moyeu_de_roue_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_moyeu_de_roue_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_moyeu_de_roue_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '653' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_moyeu_de_roue_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_moyeu_de_roue_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '653';
  END LOOP;
END
$sec_moyeu_de_roue_gestes$;
