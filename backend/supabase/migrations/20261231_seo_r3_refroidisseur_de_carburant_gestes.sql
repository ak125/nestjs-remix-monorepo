-- =============================================================================
-- Migration : Refroidisseur de carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3640, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_refroidisseur_de_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_refroidisseur_de_carburant_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_refroidisseur_de_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_refroidisseur_de_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3640-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', '954343ae0217bedb1874a7b345d428a1', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. Moteur arrêté, laissez refroidir complètement le circuit de refroidissement et faites vérifier sa mise en sécurité avant de débrancher une durite. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$),
    ('conseil-3640-S4_REPOSE', 'S4_REPOSE', 'e2da429f92d733fe1331fa04cdbac072', 'f6b7704dd6ebede755951b4d158eb016', 1,
     $sec_txt$  <li>Démarrez le moteur et observez les raccords pendant 5 minutes : aucune goutte de carburant ni de liquide de refroidissement ne doit apparaître</li>$sec_txt$,
     $sec_txt$  <li>Démarrez le moteur et regardez les raccords à distance, avec une lampe, sans approcher le visage ni les mains, pendant 5 minutes : aucune goutte de carburant ni de liquide de refroidissement ne doit apparaître. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_refroidisseur_de_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3640' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_refroidisseur_de_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_refroidisseur_de_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_refroidisseur_de_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3640' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_refroidisseur_de_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_refroidisseur_de_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3640';
  END LOOP;
END
$sec_refroidisseur_de_carburant_gestes$;
