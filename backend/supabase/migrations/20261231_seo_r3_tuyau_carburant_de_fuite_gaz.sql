-- =============================================================================
-- Migration : Tuyau carburant de fuite, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3937, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_tuyau_carburant_de_fuite_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tuyau_carburant_de_fuite_gaz$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tuyau_carburant_de_fuite_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tuyau_carburant_de_fuite_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3937-S4_REPOSE-20260302', 'S4_REPOSE', 'b6fb1f71536ed8c63f2865f56104aae6', 'fc8a2a7cc1fde18e3850e2b9b00d9227', 1,
     $sec_txt$<p>Après avoir procédé à la dépose du tuyau carburant de fuite et nettoyé les zones de connexion, la repose du tuyau neuf doit être réalisée avec la même rigueur que la dépose. Le moindre défaut de clipsage provoque une fuite de carburant, détectable immédiatement à l'odeur ou à la vue. Vérifier que les clips de remplacement fournis avec la pièce neuve sont bien présents avant de commencer.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir procédé à la dépose du tuyau carburant de fuite et nettoyé les zones de connexion, la repose du tuyau neuf doit être réalisée avec la même rigueur que la dépose. Le moindre défaut de clipsage provoque une fuite de carburant, détectable immédiatement à l'odeur ou à la vue. Vérifier que les clips de remplacement fournis avec la pièce neuve sont bien présents avant de commencer.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_carburant_de_fuite_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3937' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tuyau_carburant_de_fuite_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tuyau_carburant_de_fuite_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tuyau_carburant_de_fuite_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3937' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tuyau_carburant_de_fuite_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tuyau_carburant_de_fuite_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3937';
  END LOOP;
END
$sec_tuyau_carburant_de_fuite_gaz$;
