-- =============================================================================
-- Migration : Galet enrouleur de courroie de distribution, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 313, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_galet_enrouleur_distribution_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_distribution_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_distribution_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_distribution_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('262', 'S2', '0835abc17fbbfa6665edcd52f305d30f', 'b63806bcb24a5ee6c03e34b86ab5e02e', 1,
     $sec_txt$Inspecter visuellement la courroie et le galet en marche (stroboscope ou inspection à froid moteur éteint)$sec_txt$,
     $sec_txt$Ne vous approchez pas de la courroie ni des galets moteur tournant. Faites contrôler la distribution en atelier.$sec_txt$),
    ('262', 'S2', '0835abc17fbbfa6665edcd52f305d30f', 'b63806bcb24a5ee6c03e34b86ab5e02e', 2,
     $sec_txt$Faire tourner le galet à la main : résistance ou bruit → remplacement. Contrôler aussi le galet tendeur$sec_txt$,
     $sec_txt$Faites contrôler les galets en atelier, moteur arrêté et refroidi, redémarrage empêché et distribution mise en sécurité selon la procédure du constructeur. Résistance ou bruit à la rotation → remplacement$sec_txt$),
    ('262', 'S2', '0835abc17fbbfa6665edcd52f305d30f', 'b63806bcb24a5ee6c03e34b86ab5e02e', 3,
     $sec_txt$Contrôler le jeu radial en secouant le galet à la main, moteur éteint et refroidi$sec_txt$,
     $sec_txt$Faites contrôler le jeu du galet en atelier, moteur arrêté et refroidi, redémarrage empêché et distribution mise en sécurité selon la procédure du constructeur$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_distribution_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '313' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_galet_enrouleur_distribution_arret_moteur_suite$;
