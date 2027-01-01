-- =============================================================================
-- Migration : maître-cylindre de frein, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 258, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_maitre_cylindre_de_frein_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_maitre_cylindre_de_frein_lecture_entiere$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_maitre_cylindre_de_frein_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_maitre_cylindre_de_frein_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('9ec79f5e-c299-4468-8524-96b5151f467a', 'S6', '5ae4dd4865cc201681bdd6501716454e', 'a2e06a49512a42b6d6f9fa3ab98ba0ab', 1,
     $sec_txt$<p>Faites les premiers contrôles à l'arrêt.$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Faites les premiers contrôles à l'arrêt.$sec_txt$),
    ('9ec79f5e-c299-4468-8524-96b5151f467a', 'S6', '5ae4dd4865cc201681bdd6501716454e', 'a2e06a49512a42b6d6f9fa3ab98ba0ab', 2,
     $sec_txt$<b>Fuites</b> : moteur en marche et frein à main serré, appuyez fort sur la pédale. Regardez ensuite autour des raccords, du bocal et du servofrein. S'il y a une trace humide, ne roulez pas.$sec_txt$,
     $sec_txt$<b>Fuites</b> : voiture immobilisée et frein à main serré, appuyez fort sur la pédale. Arrêtez ensuite le moteur, puis regardez depuis le côté autour des raccords, du bocal et du servofrein, sans vous glisser dessous. S'il y a une trace humide, ne roulez pas.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_maitre_cylindre_de_frein_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '258' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_maitre_cylindre_de_frein_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_maitre_cylindre_de_frein_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_maitre_cylindre_de_frein_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '258' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_maitre_cylindre_de_frein_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_maitre_cylindre_de_frein_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '258';
  END LOOP;
END
$sec_maitre_cylindre_de_frein_lecture_entiere$;
