-- =============================================================================
-- Migration : Crémaillère de direction, page gamme R1, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme, gamme 286, 1 ligne(s), colonne sg_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027 (avis QW et QX), avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r1_cremaillere_direction_danger_49.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_r1_cremaillere_direction_danger_49$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_r1_cremaillere_direction_danger_49 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_r1_cremaillere_direction_danger_49 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('37', 'R1', '77cbc6cc121ab2b8b06c0bd3d9d88af0', '6055ac5f53f3167f765bdc5d477e68a4', 1,
     $sec_txt$vérifier si fuite d'huile$sec_txt$,
     $sec_txt$à faire contrôler par un atelier si vous soupçonnez une fuite$sec_txt$),
    ('37', 'R1', '77cbc6cc121ab2b8b06c0bd3d9d88af0', '6055ac5f53f3167f765bdc5d477e68a4', 2,
     $sec_txt$le remplacement complet est nécessaire.</p>$sec_txt$,
     $sec_txt$le remplacement complet est nécessaire. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p>$sec_txt$),
    ('37', 'R1', '77cbc6cc121ab2b8b06c0bd3d9d88af0', '6055ac5f53f3167f765bdc5d477e68a4', 3,
     $sec_txt$d'isoler la pièce responsable.</p>$sec_txt$,
     $sec_txt$d'isoler la pièce responsable. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sg_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sg_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_cremaillere_direction_danger_49) t
    JOIN public.__seo_gamme c ON c.sg_id::text = t.id AND c.sg_pg_id::text = '286';
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_r1_cremaillere_direction_danger_49 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_r1_cremaillere_direction_danger_49 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_cremaillere_direction_danger_49 LOOP
    SELECT c.sg_content INTO STRICT v_texte FROM public.__seo_gamme c
      WHERE c.sg_id::text = r.id AND c.sg_pg_id::text = '286' AND md5(c.sg_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_r1_cremaillere_direction_danger_49 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_cremaillere_direction_danger_49 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme SET sg_content = v_texte
      WHERE sg_id::text = r.id AND sg_pg_id::text = '286' AND md5(sg_content) = r.md5_avant
      RETURNING md5(sg_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_cremaillere_direction_danger_49 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_r1_cremaillere_direction_danger_49$;
