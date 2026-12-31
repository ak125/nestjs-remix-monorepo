-- =============================================================================
-- Migration : Galet enrouleur de courroie de distribution, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 313, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Deux lignes du tableau font regarder le galet près de la courroie sans dire moteur arrêté et redémarrage empêché.
-- PRÉALABLE : 20261231_seo_r3_galet_enrouleur_distribution_arret_moteur_suite.sql (groupe 24-v3).
-- RETOUR : 20261231_seo_r3_galet_enrouleur_distribution_arret_moteur_suite_2.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_distribution_arret_moteur_suite_2$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_distribution_arret_moteur_suite_2 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_distribution_arret_moteur_suite_2 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('262', 'S2', 'b63806bcb24a5ee6c03e34b86ab5e02e', '4dd7c07ad44a64ff747e08e477173cd7', 1,
     $sec_txt$Inspecter le galet à la jumelle ou lampe torche côté carter ; vérifier l'alignement de la poulie$sec_txt$,
     $sec_txt$Faites contrôler en atelier le galet et l'alignement de la poulie, moteur arrêté et refroidi, redémarrage empêché et distribution mise en sécurité selon la procédure du constructeur.$sec_txt$),
    ('262', 'S2', 'b63806bcb24a5ee6c03e34b86ab5e02e', '4dd7c07ad44a64ff747e08e477173cd7', 2,
     $sec_txt$Contrôler le positionnement du galet et comparer avec le schéma constructeur ; remplacer si déport supérieur à 2 mm$sec_txt$,
     $sec_txt$Ne cherchez pas à observer le déport moteur tournant. Faites vérifier en atelier le positionnement du galet et sa conformité au montage prévu par le constructeur, moteur arrêté et refroidi, redémarrage empêché et distribution mise en sécurité selon la procédure du constructeur.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_2) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_distribution_arret_moteur_suite_2 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_2 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_2 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_2 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_2 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '313' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_2 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_galet_enrouleur_distribution_arret_moteur_suite_2$;
