-- =============================================================================
-- Migration : Galet enrouleur de courroie de distribution, page conseils R3, pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 313, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La partie S6 fait écouter la distribution avant de parler des carters, et tourner le moteur à la main sans précaution.
-- RETOUR : 20261231_seo_r3_galet_enrouleur_distribution_arret_moteur_suite_4.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_distribution_arret_moteur_suite_4$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_distribution_arret_moteur_suite_4 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_distribution_arret_moteur_suite_4 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-313-S6-20260301', 'S6', 'e6de1ea87f7d96dc5c2c55a42bc16dac', '13cf976329fb6c68b59e38b4b990525d', 1,
     $sec_txt$Lors du premier démarrage, écoutez attentivement le côté distribution : aucun grondement, claquement ni sifflement de courroie ne doit être audible. Un bruit de roulement dès le démarrage indique un galet mal serré ou un défaut de fabrication.$sec_txt$,
     $sec_txt$Avant tout démarrage, faites vérifier que les outils et les piges ont été retirés et que tous les carters sont remontés. Restez au poste de conduite, sans personne près de la distribution. Au moindre bruit anormal, coupez le moteur et ne redémarrez pas avant contrôle en atelier.$sec_txt$),
    ('conseil-313-S6-20260301', 'S6', 'e6de1ea87f7d96dc5c2c55a42bc16dac', '13cf976329fb6c68b59e38b4b990525d', 2,
     $sec_txt$<b>Rotation manuelle du moteur de 2 tours avant démarrage</b> — Tournez le vilebrequin manuellement de deux tours complets à la main (clé sur le boulon central) pour vérifier que la courroie ne saute pas de dent et que le moteur tourne librement sans point dur.$sec_txt$,
     $sec_txt$<b>Contrôle du calage avant démarrage</b> — Faites contrôler le calage en atelier, moteur arrêté et refroidi, redémarrage empêché. L'atelier suit la procédure du constructeur pour le retrait des piges, la rotation manuelle et la vérification des repères. Ne forcez jamais en cas de résistance.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_4) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_distribution_arret_moteur_suite_4 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_4 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_4 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '313' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_distribution_arret_moteur_suite_4 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_4 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '313' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_distribution_arret_moteur_suite_4 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_galet_enrouleur_distribution_arret_moteur_suite_4$;
