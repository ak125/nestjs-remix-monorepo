-- =============================================================================
-- Migration : Feu de recul, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 292, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_feu_de_recul_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_feu_de_recul_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_feu_de_recul_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_feu_de_recul_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-292-S6-20260321', 'S6', '012dc178736d19df654c3384665d4022', '276d1ec641187213106366ad63ed6a42', 1,
     $sec_txt$Enclencher la marche arrière (moteur tournant ou contact mis selon véhicule) et vérifier visuellement que le feu de recul s'allume bien côté remplacé$sec_txt$,
     $sec_txt$Voiture au sol, roues calées, frein de stationnement serré, mettez le contact sans démarrer le moteur et gardez le pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Vérifiez le feu par réflexion, ou avec une deuxième personne placée sur le côté, jamais derrière. Ne quittez pas le poste de conduite avec une vitesse engagée$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_feu_de_recul_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '292' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_feu_de_recul_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_feu_de_recul_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_feu_de_recul_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '292' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_feu_de_recul_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_feu_de_recul_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '292' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_feu_de_recul_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_feu_de_recul_arret_moteur_suite$;
