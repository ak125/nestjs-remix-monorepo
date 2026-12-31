-- =============================================================================
-- Migration : Gicleur détendeur, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2408, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_gicleur_detendeur_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_gicleur_detendeur_gaz$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_gicleur_detendeur_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_gicleur_detendeur_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-2408-S4_REPOSE', 'S4_REPOSE', '117fd004e763a3063aff6e998fff0be6', '2c6ad46ef2202730405fd32763b9f5dd', 1,
     $sec_txt$<p>La repose du gicleur détendeur et la recharge du circuit de climatisation constituent la phase critique de l'intervention. Un tirage au vide insuffisant ou une charge incorrecte en fluide frigorigène rendent la climatisation inefficace et peuvent endommager le compresseur.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose du gicleur détendeur et la recharge du circuit de climatisation constituent la phase critique de l'intervention. Un tirage au vide insuffisant ou une charge incorrecte en fluide frigorigène rendent la climatisation inefficace et peuvent endommager le compresseur.</p>
$sec_txt$),
    ('conseil-2408-S4_REPOSE', 'S4_REPOSE', '117fd004e763a3063aff6e998fff0be6', '2c6ad46ef2202730405fd32763b9f5dd', 2,
     $sec_txt$<li><strong>Recharge en fluide frigorigène</strong> : recharger avec la quantité exacte de fluide indiquée sur l'étiquette du véhicule (en grammes, visible dans le compartiment moteur). Dépasser la charge préconisée endommage le compresseur. Utiliser exclusivement le type de fluide indiqué (R-134a ou R-1234yf — incompatibles entre eux).</li>$sec_txt$,
     $sec_txt$<li><strong>Recharge en fluide frigorigène</strong> : recharger avec la quantité exacte de fluide indiquée sur l'étiquette du véhicule (en grammes, visible dans le compartiment moteur). Dépasser la charge préconisée abîme le compresseur. Utiliser exclusivement le type de fluide indiqué (R-134a ou R-1234yf — incompatibles entre eux).</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_gicleur_detendeur_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2408' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_gicleur_detendeur_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_gicleur_detendeur_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_gicleur_detendeur_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2408' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_gicleur_detendeur_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_gicleur_detendeur_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2408';
  END LOOP;
END
$sec_gicleur_detendeur_gaz$;
