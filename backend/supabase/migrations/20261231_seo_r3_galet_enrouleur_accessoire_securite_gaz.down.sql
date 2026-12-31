-- =============================================================================
-- Retour de 20261231_seo_r3_galet_enrouleur_accessoire_securite_gaz.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 312, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_accessoire_securite_gaz_r$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_accessoire_securite_gaz_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_accessoire_securite_gaz_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-312-S6-20260301', 'S6', 'de654ca9984eaf7ceb92055c33895c84', '58de5c698b5e93e6d929f2b8b68b7292', 1,
     $sec_txt$à l'extérieur, loin des portes et des fenêtres, faites tourner le moteur au ralenti. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$,
     $sec_txt$dans un endroit aéré, faites tourner le moteur au ralenti.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_accessoire_securite_gaz_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '312' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_accessoire_securite_gaz_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_accessoire_securite_gaz_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_accessoire_securite_gaz_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '312' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_accessoire_securite_gaz_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_accessoire_securite_gaz_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '312';
  END LOOP;
END
$sec_galet_enrouleur_accessoire_securite_gaz_r$;
