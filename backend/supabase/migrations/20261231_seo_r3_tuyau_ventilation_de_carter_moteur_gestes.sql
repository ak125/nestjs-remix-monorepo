-- =============================================================================
-- Migration : Tuyau ventilation de carter moteur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1600, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_tuyau_ventilation_de_carter_moteur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tuyau_ventilation_de_carter_moteur_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tuyau_ventilation_de_carter_moteur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tuyau_ventilation_de_carter_moteur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1600-S6-1772410131', 'S6', '4c523fa5132da8ab7d3afefcdc68eb5f', '3d1951a2a87ab57f8f9a771ed9432752', 1,
     $sec_txt$<li><strong>Démarrer le moteur et écouter immédiatement</strong> : un sifflement ou un léger soufflement dans le compartiment moteur indique une fuite d'air au niveau d'un raccord mal clipé ou mal serré. Localiser la source avec le moteur au ralenti.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer le moteur et écouter immédiatement</strong> : un sifflement ou un léger soufflement dans le compartiment moteur indique une fuite d'air au niveau d'un raccord mal clipé ou mal serré. Couper le moteur et le laisser refroidir avant de chercher la source.</li>$sec_txt$),
    ('conseil-1600-S6-1772410131', 'S6', '4c523fa5132da8ab7d3afefcdc68eb5f', '3d1951a2a87ab57f8f9a771ed9432752', 2,
     $sec_txt$<li><strong>Vérifier l'étanchéité des raccords avec une lingette propre</strong> : passer une lingette blanche sur chaque raccord. Toute trace d'huile signale une étanchéité insuffisante entre le tuyau et l'embout. Resserrer le collier ou reclipser le raccord.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier l'étanchéité des raccords avec une lingette propre</strong> : moteur coupé et refroidi, passer une lingette blanche sur chaque raccord. Toute trace d'huile signale une étanchéité insuffisante entre le tuyau et l'embout. Resserrer le collier ou reclipser le raccord avant de redémarrer. Tenez les mains et les vêtements éloignés du ventilateur et des organes mobiles.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_ventilation_de_carter_moteur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1600' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tuyau_ventilation_de_carter_moteur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tuyau_ventilation_de_carter_moteur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_ventilation_de_carter_moteur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1600' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tuyau_ventilation_de_carter_moteur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tuyau_ventilation_de_carter_moteur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1600';
  END LOOP;
END
$sec_tuyau_ventilation_de_carter_moteur_gestes$;
