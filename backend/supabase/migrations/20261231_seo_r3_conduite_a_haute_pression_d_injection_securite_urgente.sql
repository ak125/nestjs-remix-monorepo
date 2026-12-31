-- =============================================================================
-- Migration : Conduite à haute pression d'injection, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3916, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_conduite_a_haute_pression_d_injection_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_conduite_a_haute_pression_d_injection_securite_urgente$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_conduite_a_haute_pression_d_injection_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_conduite_a_haute_pression_d_injection_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3916-S4_REPOSE', 'S4_REPOSE', 'd433b8bc7608f05d09ec78fb9df0dd73', 'd2fa6633a6eae14c40dfe1b13d9caac9', 1,
     $sec_txt$<p>Le remontage de la conduite à haute p$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage de la conduite à haute p$sec_txt$),
    ('conseil-3916-S4_REPOSE', 'S4_REPOSE', 'd433b8bc7608f05d09ec78fb9df0dd73', 'd2fa6633a6eae14c40dfe1b13d9caac9', 2,
     $sec_txt$<strong>Démarrer et inspecter immédiatement avec un miroir et une lampe</strong> : après le démarrage, inspecter chaque raccord à l'aide d'un miroir et d'une lampe. La moindre trace de carburant — visible, olfactive ou perçue par une irritation cutanée au passage de la main à proximité — impose l'arrêt immédiat du moteur et la correction avant tout nouvel essai.$sec_txt$,
     $sec_txt$<strong>Démarrer et contrôler à distance</strong> : après le démarrage, regardez les raccords à distance, avec une lampe, sans approcher le visage ni les mains. Une trace ou une odeur de carburant suffit pour suspecter une fuite. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.$sec_txt$),
    ('conseil-3916-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'edd0b80e8dd659643eb34ef392c7abb5', 1,
     $sec_txt$Déconnecter les connecteurs électriques et raccords.$sec_txt$,
     $sec_txt$Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_a_haute_pression_d_injection_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3916' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_conduite_a_haute_pression_d_injection_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_conduite_a_haute_pression_d_injection_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_a_haute_pression_d_injection_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3916' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_conduite_a_haute_pression_d_injection_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_conduite_a_haute_pression_d_injection_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3916';
  END LOOP;
END
$sec_conduite_a_haute_pression_d_injection_securite_urgente$;
