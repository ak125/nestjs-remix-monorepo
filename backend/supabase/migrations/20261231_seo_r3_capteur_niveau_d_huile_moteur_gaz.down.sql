-- =============================================================================
-- Retour de 20261231_seo_r3_capteur_niveau_d_huile_moteur_gaz.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1289, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_niveau_d_huile_moteur_gaz_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_niveau_d_huile_moteur_gaz_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_niveau_d_huile_moteur_gaz_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('582', 'S4_REPOSE', '305bb9b444ba018d0238368bd5be743a', 'e98a25f16cd350c61d4323e46e61c3c1', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Avant de remettre en place le capteur$sec_txt$,
     $sec_txt$<p>Avant de remettre en place le capteur$sec_txt$),
    ('conseil-1289-S6-20260301', 'S6', 'ce6cb91d7eeb6866277f4b67eaa4c41f', '4819bd9d4720a3c39125eb009048e333', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement de votre capteu$sec_txt$,
     $sec_txt$<p>Après le remplacement de votre capteu$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_niveau_d_huile_moteur_gaz_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1289' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_niveau_d_huile_moteur_gaz_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_niveau_d_huile_moteur_gaz_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_niveau_d_huile_moteur_gaz_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1289' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_niveau_d_huile_moteur_gaz_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_niveau_d_huile_moteur_gaz_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1289';
  END LOOP;
END
$sec_capteur_niveau_d_huile_moteur_gaz_r$;
