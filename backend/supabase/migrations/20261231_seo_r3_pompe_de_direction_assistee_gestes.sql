-- =============================================================================
-- Migration : Pompe de direction assistée, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 12, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pompe_de_direction_assistee_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_de_direction_assistee_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_de_direction_assistee_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_de_direction_assistee_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', 'e71af3bce2c3c3d971f9d533def9abca', '1880a9d910b94014a081841f1c89d4b8', 1,
     $sec_txt$<li>Inspecter tous les raccords : aucune fuite de liquide haute pression ou retour</li>$sec_txt$,
     $sec_txt$<li>Regarder tous les raccords à distance, avec une lampe, sans approcher le visage ni les mains : aucune fuite de liquide ne doit apparaître. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', 'e71af3bce2c3c3d971f9d533def9abca', '1880a9d910b94014a081841f1c89d4b8', 2,
     $sec_txt$<li>Vérifier la tension de la courroie accessoire (pas de patinage au braquage)</li>$sec_txt$,
     $sec_txt$<li>Observez seulement un éventuel patinage. Faites contrôler la tension moteur arrêté et entraînement sécurisé.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '12' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_de_direction_assistee_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_de_direction_assistee_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '12' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_de_direction_assistee_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_de_direction_assistee_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '12';
  END LOOP;
END
$sec_pompe_de_direction_assistee_gestes$;
