-- =============================================================================
-- Migration : Vis de culasse, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1533, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_vis_de_culasse_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_vis_de_culasse_securite_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_vis_de_culasse_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_vis_de_culasse_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('610', 'S4_REPOSE', '8b02f516bf136786c8491bdca4754660', '005a9a3b8e0ad873d4af45ffa8d43234', 1,
     $sec_txt$Démarrez le moteur et laissez-le atteindre la température normale de fonctionnement. Purgez l'air du circuit de refroidissement via la vis de purge.$sec_txt$,
     $sec_txt$Purgez l'air du circuit de refroidissement selon la procédure prévue pour votre véhicule. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Circuit fermé, démarrez le moteur à l'extérieur, loin des portes et des fenêtres, et laissez-le atteindre la température normale de fonctionnement. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vis_de_culasse_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1533' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_vis_de_culasse_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_vis_de_culasse_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vis_de_culasse_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1533' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_vis_de_culasse_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_vis_de_culasse_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1533';
  END LOOP;
END
$sec_vis_de_culasse_securite_gestes$;
