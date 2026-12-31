-- =============================================================================
-- Migration : rotule de direction, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2066, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_rotule_de_direction_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_rotule_de_direction_lecture_entiere$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_rotule_de_direction_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_rotule_de_direction_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-2066-S6', 'S6', 'eacdd1c36a1b6a7be36476194e526017', 'ace85506de2b989b29060ac020019b1a', 1,
     $sec_txt$cela donne un parallélisme approximatif suffisant pour rouler jusqu'au garage$sec_txt$,
     $sec_txt$ce réglage est seulement approximatif. Faites régler la géométrie avant de reprendre la route. Si la direction a du jeu ou si le volant n'est pas droit, ne roulez pas$sec_txt$),
    ('conseil-2066-S6', 'S6', 'eacdd1c36a1b6a7be36476194e526017', 'ace85506de2b989b29060ac020019b1a', 2,
     $sec_txt$faire un parallélisme complet dans les 50 km suivant le remplacement$sec_txt$,
     $sec_txt$faire régler le parallélisme en atelier après le remplacement$sec_txt$),
    ('conseil-2066-S6', 'S6', 'eacdd1c36a1b6a7be36476194e526017', 'ace85506de2b989b29060ac020019b1a', 3,
     $sec_txt$écrou de rotule sur fusée = 40-60 Nm selon constructeur. Contre-écrou de biellette = 50-70 Nm$sec_txt$,
     $sec_txt$serrez l'écrou de rotule et le contre-écrou de biellette à la clé dynamométrique, au couple donné par le constructeur pour votre véhicule. Un écrou mal serré peut se desserrer en roulant$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_rotule_de_direction_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2066' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_rotule_de_direction_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_rotule_de_direction_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_rotule_de_direction_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2066' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_rotule_de_direction_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_rotule_de_direction_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2066';
  END LOOP;
END
$sec_rotule_de_direction_lecture_entiere$;
