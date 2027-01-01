-- =============================================================================
-- Migration : Filtre à air, page conseils R3, passage dangereux pour le Nissan Qashqai e-POWER 2024
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 8, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- Gammes écrites : 8
-- =============================================================================
-- Avis de Codex sur le groupe 46 : invitation à ouvrir le boîtier sans avertissement.
-- RETOUR : 20270101_seo_r3_filtre_a_air_danger_epower.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_filtre_a_air_danger_epower$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_filtre_a_air_danger_epower (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_filtre_a_air_danger_epower (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-8-S2_DIAG-1774724237788', 'S2_DIAG', 'a5923965a6bda05a049b04d1a9463a38', 'e8f9d261fdb79e300df2ce13adbe0fba', 1,
     $sec_txt$Ouvrez le boîtier et regardez le filtre. S'il est sale, remplacez-le. Si la perte de puissance continue, faites contrôler le moteur.$sec_txt$,
     $sec_txt$Faites contrôler le véhicule sans attendre la prochaine révision. Même si le filtre est sale, d'autres causes sont possibles. Cette page ne permet pas de déterminer si vous pouvez continuer à rouler en sécurité.$sec_txt$),
    ('conseil-8-S2_DIAG-1774724237788', 'S2_DIAG', 'a5923965a6bda05a049b04d1a9463a38', 'e8f9d261fdb79e300df2ce13adbe0fba', 2,
     $sec_txt$Contrôlez l'état du filtre et la position de son joint dans le boîtier.$sec_txt$,
     $sec_txt$Faites contrôler l'état du filtre et la position de son joint dans le boîtier.$sec_txt$),
    ('conseil-8-S2_DIAG-1774724237788', 'S2_DIAG', 'a5923965a6bda05a049b04d1a9463a38', 'e8f9d261fdb79e300df2ce13adbe0fba', 3,
     $sec_txt$Contrôlez le filtre. Si la fumée continue avec un filtre neuf, faites contrôler le débitmètre d'air.$sec_txt$,
     $sec_txt$Faites contrôler le filtre. Si la fumée persiste avec un filtre neuf, faites contrôler le débitmètre d'air.$sec_txt$),
    ('26', 'S4_DEPOSE', '253345a81796dea41c966531cca18a3d', '0c08e12ea2331063d895f4c90b039867', 1,
     $sec_txt$<b>1.</b> Selon Renault, coupez le contact et laissez refroidir le moteur avant de travailler sous le capot.$sec_txt$,
     $sec_txt$<b>1.</b> Selon Renault, coupez le contact et laissez refroidir le moteur avant de travailler sous le capot. <strong>Nissan Qashqai e-POWER 2024 : n'allez pas plus loin avec ces étapes, elles ne décrivent pas l'intervention sur ce modèle.</strong> Nissan avertit que le moteur peut démarrer sans prévenir en mode PRÊT. Ne touchez jamais aux composants haute tension, aux faisceaux orange ni à leurs connecteurs : risque de graves brûlures ou de choc électrique, avec des blessures graves, voire mortelles. Avant toute intervention, lisez les précautions d'entretien de la notice Nissan. En cas de doute, adressez-vous à un concessionnaire Nissan ou à un atelier qualifié.$sec_txt$),
    ('conseil-8-S8-1771439251387', 'S8', '8ba32c3f18411c269d051bd5adb5ec6b', '4e569cbb98bfd77727399d5e048abf33', 1,
     $sec_txt$Ouvrez le boîtier et regardez-le. Une perte de puissance, une consommation en hausse ou une fumée noire à l'échappement peuvent aussi l'indiquer.$sec_txt$,
     $sec_txt$Une perte de puissance, une hausse de consommation ou une fumée noire peuvent avoir plusieurs causes. Faites vérifier l'état du filtre. Sur le Qashqai e-POWER 2024, ne suivez pas les étapes de ce guide. Consultez les précautions d'entretien Nissan avant toute intervention.$sec_txt$),
    ('conseil-8-S8-1771439251387', 'S8', '8ba32c3f18411c269d051bd5adb5ec6b', '4e569cbb98bfd77727399d5e048abf33', 2,
     $sec_txt$Oui. Moteur coupé, ouvrez le boîtier (clips ou vis), retirez l'ancien filtre, nettoyez le boîtier, puis posez le filtre neuf et refermez.$sec_txt$,
     $sec_txt$Oui, sur certains véhicules. Sur le Nissan Qashqai e-POWER 2024, ne suivez pas les étapes de ce guide. Le moteur peut démarrer sans prévenir en mode PRÊT. Consultez les précautions d'entretien de la notice Nissan avant toute intervention. Pour tout véhicule, vérifiez d'abord que la notice prévoit ce remplacement par le conducteur. Si vous ne trouvez pas la procédure adaptée ou ne pouvez pas respecter toutes les précautions, confiez le remplacement à un atelier qualifié.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_air_danger_epower) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '8' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_filtre_a_air_danger_epower : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_filtre_a_air_danger_epower : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_air_danger_epower LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '8' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_filtre_a_air_danger_epower WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_air_danger_epower : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '8' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_air_danger_epower : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_filtre_a_air_danger_epower$;
