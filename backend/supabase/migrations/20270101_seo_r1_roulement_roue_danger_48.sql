-- =============================================================================
-- Migration : Roulement de roue, page gamme R1, deux réponses dangereuses seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme, gamme 655, 1 ligne(s), colonne sg_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027, avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r1_roulement_roue_danger_48.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_r1_roulement_roue_danger_48$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_r1_roulement_roue_danger_48 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_r1_roulement_roue_danger_48 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('79', 'R1', 'e967e028c5e493e54df1894726f202d6', '9646e7691964282056f5e19efd7bdcda', 1,
     $sec_txt$Roulez en ligne droite à 60-80 km/h : si le bourdonnement diminue en tournant le volant à gauche, c'est le roulement droit qui est usé (déchargé en virage). Inversement pour le côté gauche. En atelier : lever la roue et vérifier le jeu latéral à la main.$sec_txt$,
     $sec_txt$Faites trouver le côté par un atelier. Ne roulez pas pour écouter le bruit : arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.$sec_txt$),
    ('79', 'R1', 'e967e028c5e493e54df1894726f202d6', '9646e7691964282056f5e19efd7bdcda', 2,
     $sec_txt$Sur quelques centaines de kilomètres oui, mais le risque augmente avec l'usure : surchauffe du roulement → blocage de la roue ou perte de roue dans les cas extrêmes. À remplacer dès que le bruit est confirmé.$sec_txt$,
     $sec_txt$Non, pas même sur une courte distance. Le roulement peut se bloquer, et la roue peut se détacher. Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture jusqu'à un atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sg_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sg_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_roulement_roue_danger_48) t
    JOIN public.__seo_gamme c ON c.sg_id::text = t.id AND c.sg_pg_id::text = '655';
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_r1_roulement_roue_danger_48 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_r1_roulement_roue_danger_48 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_roulement_roue_danger_48 LOOP
    SELECT c.sg_content INTO STRICT v_texte FROM public.__seo_gamme c
      WHERE c.sg_id::text = r.id AND c.sg_pg_id::text = '655' AND md5(c.sg_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_r1_roulement_roue_danger_48 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_roulement_roue_danger_48 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme SET sg_content = v_texte
      WHERE sg_id::text = r.id AND sg_pg_id::text = '655' AND md5(sg_content) = r.md5_avant
      RETURNING md5(sg_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_roulement_roue_danger_48 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_r1_roulement_roue_danger_48$;
