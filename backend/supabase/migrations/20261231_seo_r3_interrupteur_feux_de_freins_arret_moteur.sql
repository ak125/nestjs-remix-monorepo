-- =============================================================================
-- Migration : Interrupteur des feux de freins, page conseils R3, s'arrêter avant de couper le moteur
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 806, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur ou le contact sans dire de s'arrêter d'abord : lu en roulant, on perd de l'assistance de freinage ou de direction.
-- RETOUR : 20261231_seo_r3_interrupteur_feux_de_freins_arret_moteur.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_interrupteur_feux_de_freins_arret_moteur$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_interrupteur_feux_de_freins_arret_moteur (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_interrupteur_feux_de_freins_arret_moteur (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('475', 'S2', '7b08a563e41848fd6d68fb125465bb57', 'e60950fc171ab2ebd1e1e986714c281e', 1,
     $sec_txt$Coupez le contact et faites contrôler le circuit avant de rouler.$sec_txt$,
     $sec_txt$Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le contact et faites contrôler le circuit avant de rouler. En cas de fumée, faites sortir tout le monde, éloignez-vous et appelez le 18 ou le 112.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_interrupteur_feux_de_freins_arret_moteur) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '806' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_interrupteur_feux_de_freins_arret_moteur : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_interrupteur_feux_de_freins_arret_moteur : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_interrupteur_feux_de_freins_arret_moteur LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '806' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_interrupteur_feux_de_freins_arret_moteur WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_interrupteur_feux_de_freins_arret_moteur : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '806' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_interrupteur_feux_de_freins_arret_moteur : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_interrupteur_feux_de_freins_arret_moteur$;
