-- =============================================================================
-- Migration : Interrupteur position de marche, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2197, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_interrupteur_position_de_marche_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_interrupteur_position_de_marche_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_interrupteur_position_de_marche_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_interrupteur_position_de_marche_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-2197-S4_REPOSE', 'S4_REPOSE', '07c3e1c180742a10fdb92e1462715bed', '7ead0bbc1f5c61581152abaecf099a3e', 1,
     $sec_txt$passer la boîte en marche arrière, vérifier l'allumage des feux de recul et, si le véhicule est équipé d'une caméra de recul, vérifier son déclenchement.$sec_txt$,
     $sec_txt$immobiliser la voiture au sol, frein de stationnement serré, pied sur le frein, puis passer la boîte en marche arrière, sans personne devant ou derrière. Vérifier les feux de recul par réflexion, ou avec une deuxième personne placée sur le côté, jamais derrière. Ne pas quitter le poste de conduite avec une vitesse engagée. Si le véhicule est équipé d'une caméra de recul, vérifier son déclenchement.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_interrupteur_position_de_marche_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2197' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_interrupteur_position_de_marche_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_interrupteur_position_de_marche_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_interrupteur_position_de_marche_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2197' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_interrupteur_position_de_marche_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_interrupteur_position_de_marche_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2197' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_interrupteur_position_de_marche_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_interrupteur_position_de_marche_arret_moteur_suite$;
