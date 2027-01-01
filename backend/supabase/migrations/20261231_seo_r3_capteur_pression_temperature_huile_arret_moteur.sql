-- =============================================================================
-- Migration : Capteur pression et température d'huile, page conseils R3, s'arrêter avant de couper le moteur
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 4175, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur ou le contact sans dire de s'arrêter d'abord : lu en roulant, on perd de l'assistance de freinage ou de direction.
-- RETOUR : 20261231_seo_r3_capteur_pression_temperature_huile_arret_moteur.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_pression_temperature_huile_arret_moteur$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_pression_temperature_huile_arret_moteur (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_pression_temperature_huile_arret_moteur (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-4175-S8', 'S8', '249ad49ac065cd44e47c2f9138bbc99e', '61cd2c792eebabf879b734752b085b20', 1,
     $sec_txt$Si le capteur envoie une fausse alerte, vous risquez de couper le moteur inutilement — ce qui est sans conséquence technique mais contraignant. Si en revanche$sec_txt$,
     $sec_txt$Une fausse alerte ne se distingue pas d'une vraie depuis le volant. Si le voyant s'allume, arrêtez-vous dès que vous pouvez le faire en sécurité. Une fois la voiture complètement arrêtée, coupez le moteur et ne redémarrez pas avant un contrôle. Si en revanche$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_temperature_huile_arret_moteur) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '4175' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_pression_temperature_huile_arret_moteur : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_pression_temperature_huile_arret_moteur : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_temperature_huile_arret_moteur LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '4175' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_pression_temperature_huile_arret_moteur WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_pression_temperature_huile_arret_moteur : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '4175' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_pression_temperature_huile_arret_moteur : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_capteur_pression_temperature_huile_arret_moteur$;
