-- =============================================================================
-- Migration : Palpeur de régime gestion moteur, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3896, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_palpeur_de_regime_gestion_moteur_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_palpeur_de_regime_gestion_moteur_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_palpeur_de_regime_gestion_moteur_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_palpeur_de_regime_gestion_moteur_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('692', 'S4_REPOSE', '8c7d70d3fe401010e9ef9b117ba3a8e3', '6cffcfc62dd1509410824a21cc7689e0', 1,
     $sec_txt$<h3>Remontage du palpeur de régime — pro$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h3>Remontage du palpeur de régime — pro$sec_txt$),
    ('conseil-3896-S6', 'S6', '7f897e202b72f755a1a3b77faa9cb9cd', '32b4709565209d0b333b0bd9eaefb370', 1,
     $sec_txt$<p>Après la pose du palpeur de régime, u$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose du palpeur de régime, u$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_palpeur_de_regime_gestion_moteur_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3896' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_palpeur_de_regime_gestion_moteur_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_palpeur_de_regime_gestion_moteur_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_palpeur_de_regime_gestion_moteur_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3896' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_palpeur_de_regime_gestion_moteur_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_palpeur_de_regime_gestion_moteur_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3896';
  END LOOP;
END
$sec_palpeur_de_regime_gestion_moteur_gaz$;
