-- =============================================================================
-- Migration : Bagues d'étanchéité moteur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3874, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_bagues_d_etancheite_moteur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bagues_d_etancheite_moteur_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bagues_d_etancheite_moteur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bagues_d_etancheite_moteur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3874-S6', 'S6', '77c58c84ab09042524d748a892a17d25', '49b064e03a349ace053fac1b5798034c', 1,
     $sec_txt$  <li>Démarrer le moteur et laisser monter en température normale : inspecter les zones de joint toutes les 2 minutes pendant les 10 premières minutes</li>$sec_txt$,
     $sec_txt$  <li>Démarrer le moteur et laisser monter en température normale : regarder à distance les zones de joint pendant les 10 premières minutes, mains et vêtements éloignés du ventilateur et des organes mobiles. Avant de s'approcher, couper le moteur et laisser refroidir</li>$sec_txt$),
    ('conseil-3874-S6', 'S6', '77c58c84ab09042524d748a892a17d25', '49b064e03a349ace053fac1b5798034c', 2,
     $sec_txt$  <li>Effectuer un essai routier court (10 à 15 km) puis contrôler à nouveau la face concernée à moteur chaud</li>$sec_txt$,
     $sec_txt$  <li>Effectuer un essai routier court (10 à 15 km) puis couper le moteur, laisser refroidir et contrôler à nouveau la face concernée</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bagues_d_etancheite_moteur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3874' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bagues_d_etancheite_moteur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bagues_d_etancheite_moteur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bagues_d_etancheite_moteur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3874' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bagues_d_etancheite_moteur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bagues_d_etancheite_moteur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3874';
  END LOOP;
END
$sec_bagues_d_etancheite_moteur_gestes$;
