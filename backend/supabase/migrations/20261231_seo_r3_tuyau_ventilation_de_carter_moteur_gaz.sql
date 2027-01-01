-- =============================================================================
-- Migration : Tuyau ventilation de carter moteur, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1600, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_tuyau_ventilation_de_carter_moteur_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tuyau_ventilation_de_carter_moteur_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tuyau_ventilation_de_carter_moteur_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tuyau_ventilation_de_carter_moteur_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1600-S4_DEPOSE-1772410131', 'S4_DEPOSE', 'bdb10cb335ff1ebe8ce54f630d6445f8', '996b4353203337e2b75883382197d637', 1,
     $sec_txt$<p>L'opération est accessible sans levage du véhicule sur la majorité des moteurs. La difficulté varie selon la longueur du tracé et la présence d'une valve PCV intégrée. Comptez 30 à 90 minutes selon la configuration moteur.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>L'opération est accessible sans levage du véhicule sur la majorité des moteurs. La difficulté varie selon la longueur du tracé et la présence d'une valve PCV intégrée. Comptez 30 à 90 minutes selon la configuration moteur.</p>
$sec_txt$),
    ('conseil-1600-S6-1772410131', 'S6', '2706cf0619c5e1b6bf28609baeaa78eb', '4c523fa5132da8ab7d3afefcdc68eb5f', 1,
     $sec_txt$<p>Ces contrôles confirment l'étanchéité du circuit PCV et l'absence de problèmes secondaires :</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Ces contrôles confirment l'étanchéité du circuit PCV et l'absence de problèmes secondaires :</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_ventilation_de_carter_moteur_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1600' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tuyau_ventilation_de_carter_moteur_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tuyau_ventilation_de_carter_moteur_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_ventilation_de_carter_moteur_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1600' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tuyau_ventilation_de_carter_moteur_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tuyau_ventilation_de_carter_moteur_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1600';
  END LOOP;
END
$sec_tuyau_ventilation_de_carter_moteur_gaz$;
