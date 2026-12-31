-- =============================================================================
-- Migration : Galet enrouleur de courroie de distribution, page conseils R3, pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 313, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La partie S6 fait regarder la courroie de distribution moteur tournant.
-- RETOUR : 20261231_seo_r3_galet_enrouleur_distribution_arret_moteur_suite_3.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_distribution_arret_moteur_suite_3$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_distribution_arret_moteur_suite_3 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_distribution_arret_moteur_suite_3 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-313-S6-20260301', 'S6', '9a6df10d4db2d1e9b9041566f39251b1', 'e6de1ea87f7d96dc5c2c55a42bc16dac', 1,
     $sec_txt$Après démarrage et quelques minutes de fonctionnement, vérifiez visuellement que la courroie reste centrée sur le galet sans dériver vers un bord.$sec_txt$,
     $sec_txt$Ne cherchez pas à vérifier le centrage de la courroie moteur tournant. Ne démarrez jamais le moteur avec les carters de distribution déposés. Faites contrôler le centrage de la courroie et l'alignement des galets en atelier, moteur arrêté et refroidi, redémarrage empêché et distribution mise en sécurité selon la procédure du constructeur.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_3) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_distribution_arret_moteur_suite_3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_3 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_3 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_3 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '313' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_3 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_galet_enrouleur_distribution_arret_moteur_suite_3$;
