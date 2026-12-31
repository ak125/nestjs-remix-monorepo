-- =============================================================================
-- Migration : Joint de carter d'huile, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 455, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_de_carter_d_huile_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_de_carter_d_huile_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_de_carter_d_huile_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_de_carter_d_huile_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-455-S6', 'S6', 'c53376d271f6c532870f1a6a2faced5a', '7e52bfc5011f37401cdefc7806ef9eff', 1,
     $sec_txt$<li><strong>Premier démarrage — surveillance immédiate des fuites :</strong> démarrer le moteur et observer immédiatement sous le véhicule. Aucune goutte d'huile ne doit apparaître sur le sol dans les premières minutes. Une fuite visible dès le démarrage indique un joint mal positionné ou un résidu d'ancien joint sous la surface d'appui.</li>$sec_txt$,
     $sec_txt$<li><strong>Premier démarrage — surveillance immédiate des fuites :</strong> démarrer le moteur et regarder le sol depuis le côté, sans se glisser dessous. Aucune goutte d'huile ne doit apparaître dans les premières minutes. Si de l'huile coule, coupez aussitôt le moteur. Une fuite visible dès le démarrage indique un joint mal positionné ou un résidu d'ancien joint sous la surface d'appui.</li>$sec_txt$),
    ('conseil-455-S6', 'S6', 'c53376d271f6c532870f1a6a2faced5a', '7e52bfc5011f37401cdefc7806ef9eff', 2,
     $sec_txt$<li><strong>Inspection sous le véhicule après 10 minutes :</strong> couper le moteur et contrôler visuellement toute la périphérie du carter. Passer un chiffon propre sur le joint pour détecter le moindre suintement. Un suintement minime peut se stabiliser après quelques kilomètres, mais tout écoulement actif nécessite une nouvelle intervention.</li>$sec_txt$,
     $sec_txt$<li><strong>Inspection sous le véhicule après 10 minutes :</strong> couper le moteur, le laisser refroidir et faire soutenir la voiture sur un pont ou des chandelles avant de regarder le tour du carter. Passer un chiffon propre sur le joint pour détecter le moindre suintement. Un suintement minime peut se stabiliser après quelques kilomètres, mais tout écoulement actif nécessite une nouvelle intervention.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_carter_d_huile_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '455' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_de_carter_d_huile_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_de_carter_d_huile_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_carter_d_huile_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '455' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_de_carter_d_huile_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_de_carter_d_huile_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '455';
  END LOOP;
END
$sec_joint_de_carter_d_huile_gestes$;
