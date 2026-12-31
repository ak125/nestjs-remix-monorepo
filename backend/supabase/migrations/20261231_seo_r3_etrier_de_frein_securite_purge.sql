-- =============================================================================
-- Migration : Étrier de frein, page conseils R3, purge et calage
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 78, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : la page décrivait une purge à la pédale, vis ouverte, valable pour toutes les voitures.
--    La procédure dépend du véhicule : la page y renvoie. Sur l'étrier, le calage passe avant le frein électrique.
-- RETOUR : 20261231_seo_r3_etrier_de_frein_securite_purge.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_etrier_de_frein_securite_purge$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_etrier_de_frein_securite_purge (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_etrier_de_frein_securite_purge (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('102', 'S4_DEPOSE', '3d889377c3ec95a5a469d7344e5d38ca', 'ce66525f1a808f00923a19a51fab07d8', 1,
     $sec_txt$<li>Si le frein de stationnement est électrique, mettez d'abord les étriers arrière en mode entretien avec l'outil de diagnostic. Sans cet outil, ne démontez pas l'étrier arrière.</li>$sec_txt$,
     $sec_txt$<li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol, selon la notice. Faites-le avant toute commande qui peut desserrer le frein de stationnement.</li>$sec_txt$),
    ('102', 'S4_DEPOSE', '3d889377c3ec95a5a469d7344e5d38ca', 'ce66525f1a808f00923a19a51fab07d8', 2,
     $sec_txt$<li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol.</li>$sec_txt$,
     $sec_txt$<li>Si le frein de stationnement est électrique, mettez ensuite les étriers arrière en mode entretien avec l'outil de diagnostic, selon la procédure prévue pour ce montage. Sans cet outil, ne démontez pas l'étrier arrière.</li>$sec_txt$),
    ('103', 'S4_REPOSE', 'f183239bb2769af72febeb59595632e6', 'be7a9d1e5ee36d409a5204ce3274968a', 1,
     $sec_txt$<li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>$sec_txt$,
     $sec_txt$<li>Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule. Le bocal doit toujours contenir du liquide neuf pendant la purge.</li>$sec_txt$),
    ('103', 'S4_REPOSE', 'f183239bb2769af72febeb59595632e6', 'be7a9d1e5ee36d409a5204ce3274968a', 2,
     $sec_txt$<li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>$sec_txt$,
     $sec_txt$<li>En cas de doute sur la purge, de fuite ou de pédale anormale, ne roulez pas.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_etrier_de_frein_securite_purge) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '78' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_etrier_de_frein_securite_purge : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_etrier_de_frein_securite_purge : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_etrier_de_frein_securite_purge LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '78' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_etrier_de_frein_securite_purge WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_etrier_de_frein_securite_purge : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '78';
  END LOOP;
END
$sec_etrier_de_frein_securite_purge$;
