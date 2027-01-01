-- =============================================================================
-- Migration : Filtre à air, page conseils R3, rappel Nissan Qashqai e-POWER 2024 en tête du Remontage et à l'étape 1
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 8, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- Gammes écrites : 8
-- =============================================================================
-- Avis de Codex sur le 46-a et le 46-a-2 : le sommaire mène droit au Remontage.
-- RETOUR : 20270101_seo_r3_filtre_a_air_danger_epower_remontage.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_filtre_a_air_danger_epower_remontage$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_filtre_a_air_danger_epower_remontage (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_filtre_a_air_danger_epower_remontage (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('27', 'S4_REPOSE', 'a0b9f7128eecc7afe1322405d09ee69b', '0f465199aac97fec1b0c385666c21958', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong>$sec_txt$,
     $sec_txt$<p><strong>Nissan Qashqai e-POWER 2024 — Ne suivez pas ces étapes de remontage.</strong> Le moteur peut démarrer sans prévenir en mode PRÊT. Ne touchez jamais aux composants haute tension, aux faisceaux orange ni à leurs connecteurs. Vous risquez de graves brûlures ou un choc électrique pouvant entraîner des blessures graves, voire mortelles. Avant toute intervention, consultez les précautions d'entretien de la notice Nissan. En cas de doute, adressez-vous à un concessionnaire Nissan ou à un atelier qualifié.</p><p><strong>Gaz d'échappement :</strong>$sec_txt$),
    ('27', 'S4_REPOSE', 'a0b9f7128eecc7afe1322405d09ee69b', '0f465199aac97fec1b0c385666c21958', 2,
     $sec_txt$<li>Vérifiez que le filtre à air neuf$sec_txt$,
     $sec_txt$<li><strong>Nissan Qashqai e-POWER 2024 — Ne suivez pas ces étapes de remontage. Consultez d'abord les précautions d'entretien de la notice Nissan.</strong> Vérifiez que le filtre à air neuf$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_air_danger_epower_remontage) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '8' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_filtre_a_air_danger_epower_remontage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_filtre_a_air_danger_epower_remontage : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_air_danger_epower_remontage LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '8' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_filtre_a_air_danger_epower_remontage WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_air_danger_epower_remontage : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '8' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_air_danger_epower_remontage : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_filtre_a_air_danger_epower_remontage$;
