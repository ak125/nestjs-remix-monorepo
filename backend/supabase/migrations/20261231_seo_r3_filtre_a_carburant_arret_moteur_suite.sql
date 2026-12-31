-- =============================================================================
-- Migration : Filtre à carburant, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 9, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_filtre_a_carburant_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_filtre_a_carburant_arret_moteur_suite$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_filtre_a_carburant_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_filtre_a_carburant_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-9-S6-20260301', 'S6', 'e0f075e4f8b162472af33dcfd30bc5a9', '1ccf06cc045de83700b0bb42b515736d', 1,
     $sec_txt$Si une odeur persiste, coupez le moteur et faites inspecter les raccords et les durites.$sec_txt$,
     $sec_txt$Si l'odeur persiste et que vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Si la voiture est déjà à l'arrêt ou dès qu'elle est complètement immobilisée, coupez le contact. Ne redémarrez pas. Allumez les feux de détresse, faites sortir tout le monde en sécurité et éloignez-vous de la voiture et de la circulation. En cas de fumée, appelez immédiatement le 18 ou le 112 en France depuis un lieu sûr. N'ouvrez pas le capot. Faites appel à l'assistance et faites inspecter les raccords et les durites.$sec_txt$),
    ('34', 'S4_REPOSE', 'a7cda947c8474b1245a45efa0f5e3914', '91fc98e97ef412f533d30e6a2f0d0a26', 1,
     $sec_txt$Démarrez le moteur et inspectez le filtre et ses raccords. À la moindre trace de carburant, coupez le moteur et corrigez la fuite avant de continuer.$sec_txt$,
     $sec_txt$Après l'amorçage, moteur arrêté, regardez le filtre et ses raccords à distance, sans toucher. À la moindre trace de carburant ou en cas de doute, ne démarrez pas. Éloignez-vous et faites reprendre le montage en atelier. Si aucune fuite n'est suspectée, suivez la procédure du constructeur. Si elle prévoit un contrôle moteur tournant, restez à distance et ne touchez à rien. Au moindre signe de fuite, coupez le contact, éloignez-vous et ne redémarrez pas. Faites contrôler le circuit en atelier.$sec_txt$),
    ('34', 'S4_REPOSE', 'a7cda947c8474b1245a45efa0f5e3914', '91fc98e97ef412f533d30e6a2f0d0a26', 2,
     $sec_txt$, puis inspectez les raccords. Démarrez et vérifiez l'absence de fuite, moteur tournant.$sec_txt$,
     $sec_txt$. Regardez les raccords à distance, sans toucher. En cas de fuite suspectée, coupez le contact, ne démarrez pas et éloignez-vous. Faites contrôler le circuit en atelier. Si aucune fuite n'est suspectée et que la procédure du constructeur prévoit un contrôle moteur tournant, regardez à distance, sans toucher. Au moindre signe de fuite, coupez le contact, éloignez-vous et ne redémarrez pas. Faites contrôler le circuit en atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_carburant_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '9' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_filtre_a_carburant_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_filtre_a_carburant_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_carburant_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '9' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_filtre_a_carburant_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_carburant_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '9' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_carburant_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_filtre_a_carburant_arret_moteur_suite$;
