-- =============================================================================
-- Migration : Suspension de boîte automatique, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 248, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_suspension_boite_automatique_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_suspension_boite_automatique_securite_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_suspension_boite_automatique_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_suspension_boite_automatique_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-248-S4_DEPOSE-1772410025', 'S4_DEPOSE', 'ae382b1177ded6e03b606d047e7b5c34', '95321c63c5745db2abb7761218144166', 1,
     $sec_txt$sous le carter de boîte, légèrement en charge (le cric soutient le poids mais ne soulève pas).$sec_txt$,
     $sec_txt$aux points d'appui prévus par le constructeur, légèrement en charge (le cric soutient le poids mais ne soulève pas). N'appuyez jamais sur un carter d'huile en plastique ou en tôle : il peut se déformer et la boîte peut basculer. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$),
    ('conseil-248-S6-1772410025', 'S6', '7acfc003fd80983d8bdebc04cb53ab4f', 'ea6eea60b21e6803fcbcfc6abe01750f', 1,
     $sec_txt$démarrer le moteur au ralenti et passer successivement$sec_txt$,
     $sec_txt$avant de démarrer, vérifiez que personne ne se trouve devant, derrière ou sous le véhicule. Ne sélectionnez D ou R qu'à l'arrêt complet, frein maintenu, selon la notice. Véhicule au sol, à l'extérieur, loin des portes et des fenêtres, roues calées et frein de stationnement serré, démarrer le moteur et passer successivement$sec_txt$),
    ('conseil-248-S6-1772410025', 'S6', '7acfc003fd80983d8bdebc04cb53ab4f', 'ea6eea60b21e6803fcbcfc6abe01750f', 2,
     $sec_txt$puis de D à R (reverse) plusieurs fois.$sec_txt$,
     $sec_txt$puis de D à R (reverse). Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-248-S6-1772410025', 'S6', '7acfc003fd80983d8bdebc04cb53ab4f', 'ea6eea60b21e6803fcbcfc6abe01750f', 3,
     $sec_txt$après 5 à 10 minutes de roulage, lever le véhicule ou l'inspecter en sous-caisse.$sec_txt$,
     $sec_txt$après l'essai, immobilisez la voiture, coupez le moteur et laissez refroidir. Avant toute inspection par-dessous, faites soutenir le véhicule sur un pont ou des chandelles aux points prescrits. Ne passez jamais dessous sur un simple cric.$sec_txt$),
    ('conseil-248-S6-1772410025', 'S6', '7acfc003fd80983d8bdebc04cb53ab4f', 'ea6eea60b21e6803fcbcfc6abe01750f', 4,
     $sec_txt$inspecter les deux demi-arbres et leurs joints$sec_txt$,
     $sec_txt$dans les mêmes conditions, inspecter les deux demi-arbres et leurs joints$sec_txt$),
    ('conseil-248-S6-1772410025', 'S6', '7acfc003fd80983d8bdebc04cb53ab4f', 'ea6eea60b21e6803fcbcfc6abe01750f', 5,
     $sec_txt$avec une lingette propre après 15 minutes de conduite.$sec_txt$,
     $sec_txt$avec une lingette propre après 15 minutes de conduite, moteur coupé et refroidi, véhicule soutenu sur un pont ou des chandelles.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_suspension_boite_automatique_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '248' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_suspension_boite_automatique_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_suspension_boite_automatique_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_suspension_boite_automatique_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '248' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_suspension_boite_automatique_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_suspension_boite_automatique_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '248';
  END LOOP;
END
$sec_suspension_boite_automatique_securite_gestes$;
