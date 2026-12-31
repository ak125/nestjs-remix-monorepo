-- =============================================================================
-- Migration : Démarreur, page conseils R3, conduite à tenir en cas de fumée ou d'odeur de brûlé
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La partie des contrôles donne un diagnostic à l'odeur de brûlé, sans dire quoi faire.
-- RETOUR : 20261231_seo_r3_demarreur_odeur_brule_controles.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_odeur_brule_controles$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_odeur_brule_controles (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_odeur_brule_controles (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('793', 'S6', 'fbab0ebc7169eb127d7f1fc446e7babe', '8a875f5e7a22a240bedf1a2a83b7169c', 1,
     $sec_txt$une odeur de brûlé après démarrage indique un problème de câblage ou un démarreur bloqué en position engrenée$sec_txt$,
     $sec_txt$en cas de fumée ou d'odeur de brûlé, ne redémarrez pas et n'ouvrez pas le capot. Si vous roulez, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le contact si vous pouvez le faire sans danger, faites sortir tout le monde et éloignez-vous du véhicule et de la circulation. Depuis un lieu sûr, appelez les secours (en France, le 18 ou le 112)$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_odeur_brule_controles) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_odeur_brule_controles : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_odeur_brule_controles : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_odeur_brule_controles LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_odeur_brule_controles WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_odeur_brule_controles : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_odeur_brule_controles : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_demarreur_odeur_brule_controles$;
