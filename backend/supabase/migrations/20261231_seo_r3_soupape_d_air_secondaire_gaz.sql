-- =============================================================================
-- Migration : Soupape d'air secondaire, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 904, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_soupape_d_air_secondaire_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_soupape_d_air_secondaire_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_soupape_d_air_secondaire_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_soupape_d_air_secondaire_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-904-S4_REPOSE', 'S4_REPOSE', 'b0f6dc19d43d9a2836214fa2380190fa', 'f102f3673516868f00c674b57847ccad', 1,
     $sec_txt$<p>Après avoir fixé la soupape d'air secondaire neuve dans son logement, la repose des durites et la vérification électronique sont les deux étapes critiques pour garantir le bon fonctionnement du système de dépollution à froid. Un effacement des codes défaut OBD est impératif avant la validation.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir fixé la soupape d'air secondaire neuve dans son logement, la repose des durites et la vérification électronique sont les deux étapes critiques pour garantir le bon fonctionnement du système de dépollution à froid. Un effacement des codes défaut OBD est impératif avant la validation.</p>
$sec_txt$),
    ('conseil-904-S6', 'S6', '25e79756f1ed39ffe1bc1fe2773dbab4', '8820c6809e26f2ec4f58e3daae89a3f2', 1,
     $sec_txt$<p>Après l'installation de la nouvelle soupape d'air secondaire, une série de contrôles techniques et électroniques doit être réalisée pour valider la réparation avant de rendre le véhicule à son usage normal :</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après l'installation de la nouvelle soupape d'air secondaire, une série de contrôles techniques et électroniques doit être réalisée pour valider la réparation avant de rendre le véhicule à son usage normal :</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_d_air_secondaire_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '904' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_soupape_d_air_secondaire_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_soupape_d_air_secondaire_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_d_air_secondaire_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '904' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_soupape_d_air_secondaire_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_soupape_d_air_secondaire_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '904';
  END LOOP;
END
$sec_soupape_d_air_secondaire_gaz$;
