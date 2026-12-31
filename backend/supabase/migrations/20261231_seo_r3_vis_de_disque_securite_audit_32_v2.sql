-- =============================================================================
-- Migration : Vis de disque, page conseils R3, freinage, levage, liquide sous pression, gaz
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 54, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Gestes dangereux relevés par l'audit QD du 31 décembre 2026 et relus en base.
-- RETOUR : 20261231_seo_r3_vis_de_disque_securite_audit_32_v2.down.sql, à la main.
-- SECOND DÉPART : le texte exact laissé par le retour (un mot neutre, voir le retour) est accepté aussi, avec ses propres remplacements.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_vis_de_disque_securite_audit_32_v2$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  v_faits integer := 0;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_vis_de_disque_securite_audit_32_v2 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_vis_de_disque_securite_audit_32_v2 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-54-S2', 'S2', 'f4fecbd807adaecf3dc095173e5bc55b', '6f9ee11c5485cd55cae617a6e6e0e9b8', 1,
     $sec_txt$embout neuf, chaleur si nécessaire.$sec_txt$,
     $sec_txt$embout neuf. Ne chauffez pas la vis. Un dégrippant peut être inflammable. Protégez le disque, les plaquettes et les autres éléments du frein de toute projection. En cas de contamination, ne déplacez pas la voiture et faites contrôler le freinage par un professionnel.$sec_txt$),
    ('conseil-54-S4_DEPOSE', 'S4_DEPOSE', '95338bf08c085d4b868cf0394bc1b03e', '51349047231d5a0a80ec60b0096b772e', 1,
     $sec_txt$soulever le véhicule sur chandelles, retirer les écrous de roue et sortir la roue.$sec_txt$,
     $sec_txt$Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez la voiture aux points de levage prévus par le constructeur et posez-la sur des chandelles adaptées, placées aux points d'appui prescrits. Ne travaillez jamais dessous si elle tient avec le cric seul. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive. Retirez ensuite la roue.$sec_txt$),
    ('conseil-54-S4_DEPOSE', 'S4_DEPOSE', '95338bf08c085d4b868cf0394bc1b03e', '51349047231d5a0a80ec60b0096b772e', 2,
     $sec_txt$Éliminer les copeaux avec de l'air comprimé.$sec_txt$,
     $sec_txt$Retirer les copeaux avec un chiffon propre.$sec_txt$),
    ('conseil-54-S4_DEPOSE', 'S4_DEPOSE', '95338bf08c085d4b868cf0394bc1b03e', '51349047231d5a0a80ec60b0096b772e', 3,
     $sec_txt$</strong> : pulvériser du dégrippant$sec_txt$,
     $sec_txt$</strong> : Ne chauffez pas la vis. Un dégrippant peut être inflammable. Protégez le disque, les plaquettes et les autres éléments du frein de toute projection. En cas de contamination, ne déplacez pas la voiture et faites contrôler le freinage par un professionnel. Pour l'application, pulvériser du dégrippant$sec_txt$),
    ('conseil-54-S4_DEPOSE', 'S4_DEPOSE', '95338bf08c085d4b868cf0394bc1b03e', '51349047231d5a0a80ec60b0096b772e', 4,
     $sec_txt$Descendre le véhicule, effectuer un déplacement de 10 m en marche avant et arrière, puis re-contrôler le serrage des écrous.$sec_txt$,
     $sec_txt$Descendre le véhicule, puis re-contrôler le serrage des écrous. Avant tout déplacement, faites vérifier à l'arrêt le montage, le serrage des roues et le fonctionnement du freinage par un professionnel. Si la pédale est anormale ou en cas de doute, ne déplacez pas la voiture et faites-la dépanner.$sec_txt$),
    ('conseil-54-S4_REPOSE', 'S4_REPOSE', '9a57d8ea50cb97ed4af77ef09ae07908', 'd1e3bc17308b8a0a9a143958a1179b84', 1,
     $sec_txt$Souffler les copeaux à l'air comprimé ou les retirer avec un chiffon propre.$sec_txt$,
     $sec_txt$Retirer les copeaux avec un chiffon propre. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.$sec_txt$),
    ('conseil-54-S4_REPOSE', 'S4_REPOSE', '9a57d8ea50cb97ed4af77ef09ae07908', 'd1e3bc17308b8a0a9a143958a1179b84', 2,
     $sec_txt$<strong>Effectuer un freinage d'rodage :</strong> réaliser 5 à 10 freinages modérés depuis 50 km/h pour rodage si le disque de frein est neuf. Ce rodage n'est pas lié à la vis mais s'effectue naturellement lors de la validation de l'intervention.$sec_txt$,
     $sec_txt$<strong>Contrôle avant de rouler</strong> — Faites contrôler le freinage par un professionnel avant de reprendre la route. Ne faites pas d'essai pour vérifier vous-même le montage. Si le disque est neuf, suivez ensuite les consignes de rodage du fabricant.$sec_txt$),
    ('conseil-54-S5', 'S5', '555123e188651b76b8560260f476d829', 'b22c04cd0822345f1a805a8b356b70e7', 1,
     $sec_txt$puis souffler les copeaux à l'air comprimé.$sec_txt$,
     $sec_txt$puis retirer les copeaux avec un chiffon propre, sans air comprimé.$sec_txt$),
    ('conseil-54-S5', 'S5', '555123e188651b76b8560260f476d829', 'b22c04cd0822345f1a805a8b356b70e7', 2,
     $sec_txt$Pulvériser du dégrippant à base de molybdène$sec_txt$,
     $sec_txt$Ne chauffez pas la vis. Un dégrippant peut être inflammable. Protégez le disque, les plaquettes et les autres éléments du frein de toute projection. En cas de contamination, ne déplacez pas la voiture et faites contrôler le freinage par un professionnel. Pour l'application, pulvériser du dégrippant à base de molybdène$sec_txt$),
    ('conseil-54-S8', 'S8', '00a104f74980a8a16591f6d7b2074a3d', '07c1f98025ad46b004a4ee86994cc642', 1,
     $sec_txt$Dégrippant, chaleur localisée, embout à frapper. En dernier recours : perçage et extraction.$sec_txt$,
     $sec_txt$Utilisez un dégrippant et un embout neuf. Ne chauffez pas la vis. Un dégrippant peut être inflammable. Protégez le disque, les plaquettes et les autres éléments du frein de toute projection. En cas de contamination, ne déplacez pas la voiture et faites contrôler le freinage par un professionnel. Si la vis résiste, confiez son extraction à un atelier.$sec_txt$),
    ('conseil-54-S8', 'S8', '00a104f74980a8a16591f6d7b2074a3d', '07c1f98025ad46b004a4ee86994cc642', 2,
     $sec_txt$embout neuf + dégrippant. Si$sec_txt$,
     $sec_txt$embout neuf + dégrippant. Ne chauffez pas la vis. Un dégrippant peut être inflammable. Protégez le disque, les plaquettes et les autres éléments du frein de toute projection. En cas de contamination, ne déplacez pas la voiture et faites contrôler le freinage par un professionnel. Si$sec_txt$),
    ('conseil-54-S6', 'S6', '2a6f104f85c9a61e3fa3582ccbb2f1ef', 'cdd0f58ca2eebef11c413ae8bdd36a8d', 1,
     $sec_txt$Descendre le véhicule, avancer de 10 mètres, puis re-contrôler le serrage à la clé dynamométrique.$sec_txt$,
     $sec_txt$Descendre le véhicule, puis re-contrôler le serrage à la clé dynamométrique. Avant tout déplacement, faites vérifier à l'arrêt le montage, le serrage des roues et le fonctionnement du freinage par un professionnel. Si la pédale est anormale ou en cas de doute, ne déplacez pas la voiture et faites-la dépanner.$sec_txt$),
    ('conseil-54-S6', 'S6', '2a6f104f85c9a61e3fa3582ccbb2f1ef', 'cdd0f58ca2eebef11c413ae8bdd36a8d', 2,
     $sec_txt$<strong>Premier freinage progressif</strong> : effectuer 5 à 10 freinages progressifs depuis 40 km/h jusqu'à l'arrêt complet pour constater l'absence de bruit anormal (claquement, craquement, sifflement) qui signalerait un problème de montage.$sec_txt$,
     $sec_txt$<strong>Contrôle avant de rouler</strong> — Faites contrôler le freinage par un professionnel avant de reprendre la route. Ne faites pas d'essai pour vérifier vous-même le montage. Si le disque est neuf, suivez ensuite les consignes de rodage du fabricant.$sec_txt$),
    ('conseil-54-S4_REPOSE', 'S4_REPOSE', '900847d4b973f2f5957ab86c86d571a2', 'd1e3bc17308b8a0a9a143958a1179b84', 1,
     $sec_txt$Souffler les copeaux à l'air comprimé ou les retirer avec un chiffon propre.$sec_txt$,
     $sec_txt$Retirer les copeaux avec un chiffon propre. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.$sec_txt$),
    ('conseil-54-S4_REPOSE', 'S4_REPOSE', '900847d4b973f2f5957ab86c86d571a2', 'd1e3bc17308b8a0a9a143958a1179b84', 2,
     $sec_txt$<strong>Effectuer un freinage d'rodage :</strong> réaliser 5 à 10 freinages modérés depuis 50 km/h pour rodage si le disque de frein est neuf. Ce rodage n'est pas lié à la vis mais se fait naturellement lors de la validation de l'intervention.$sec_txt$,
     $sec_txt$<strong>Contrôle avant de rouler</strong> — Faites contrôler le freinage par un professionnel avant de reprendre la route. Ne faites pas d'essai pour vérifier vous-même le montage. Si le disque est neuf, suivez ensuite les consignes de rodage du fabricant.$sec_txt$);
  SELECT count(DISTINCT t.id) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(DISTINCT t.id) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vis_de_disque_securite_audit_32_v2) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '54' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_vis_de_disque_securite_audit_32_v2 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_vis_de_disque_securite_audit_32_v2 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT t.id, t.section, t.md5_avant, t.md5_apres FROM sec_vis_de_disque_securite_audit_32_v2 t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '54' AND c.sgc_section_type::text = t.section AND md5(c.sgc_content) = t.md5_avant LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '54' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_vis_de_disque_securite_audit_32_v2 WHERE id = r.id AND md5_avant = r.md5_avant ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_vis_de_disque_securite_audit_32_v2 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '54' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_vis_de_disque_securite_audit_32_v2 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    v_faits := v_faits + 1;
  END LOOP;
  IF v_faits <> v_total THEN
    RAISE EXCEPTION 'sec_vis_de_disque_securite_audit_32_v2 : % ligne(s) traitée(s) sur % ; rien n''est écrit', v_faits, v_total;
  END IF;
END
$sec_vis_de_disque_securite_audit_32_v2$;
