-- =============================================================================
-- Migration : Soupape d'aspiration d'air secondaire, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1136, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_soupape_d_aspiration_d_air_secondaire_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_soupape_d_aspiration_d_air_secondaire_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_soupape_d_aspiration_d_air_secondaire_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_soupape_d_aspiration_d_air_secondaire_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1136-S6', 'S6', 'f174644c7f32df120f3257cfdc71efec', '69c77bb65f4f78fbc839967fa390d11a', 1,
     $sec_txt$<li><strong>Vérifier l'étanchéité des raccords de tuyaux</strong> en passant la main près des jonctions moteur chaud (à distance de sécurité) pour détecter tout courant d'air chaud caractéristique d'une fuite résiduelle.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier l'étanchéité des raccords de tuyaux</strong> moteur coupé et froid. Un sifflement au démarrage fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_d_aspiration_d_air_secondaire_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1136' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_soupape_d_aspiration_d_air_secondaire_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_soupape_d_aspiration_d_air_secondaire_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_d_aspiration_d_air_secondaire_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1136' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_soupape_d_aspiration_d_air_secondaire_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_soupape_d_aspiration_d_air_secondaire_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1136';
  END LOOP;
END
$sec_soupape_d_aspiration_d_air_secondaire_gestes$;
