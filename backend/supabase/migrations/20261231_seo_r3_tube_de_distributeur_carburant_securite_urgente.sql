-- =============================================================================
-- Migration : Tube de distributeur carburant, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3964, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_tube_de_distributeur_carburant_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tube_de_distributeur_carburant_securite_urgente$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tube_de_distributeur_carburant_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tube_de_distributeur_carburant_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3964-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'edd0b80e8dd659643eb34ef392c7abb5', 1,
     $sec_txt$Déconnecter les connecteurs électriques et raccords.$sec_txt$,
     $sec_txt$Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.$sec_txt$),
    ('conseil-3964-S4_REPOSE-20260302', 'S4_REPOSE', '4b8f33913727ab673fff0249c8a20aef', '26c8e99b68cfa46698b8b53d1436bb07', 1,
     $sec_txt$<p>Après avoir fixé le tube de distribut$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir fixé le tube de distribut$sec_txt$),
    ('conseil-3964-S4_REPOSE-20260302', 'S4_REPOSE', '4b8f33913727ab673fff0249c8a20aef', '26c8e99b68cfa46698b8b53d1436bb07', 2,
     $sec_txt$<strong>Inspecter visuellement tous les raccords</strong> avec un chiffon blanc sous chaque connexion. La moindre humidité de carburant impose un desserrage et un re-serrage au couple avant démarrage.$sec_txt$,
     $sec_txt$<strong>Regarder tous les raccords à distance</strong>, sans passer la main ni un chiffon. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.$sec_txt$),
    ('conseil-3964-S4_REPOSE-20260302', 'S4_REPOSE', '4b8f33913727ab673fff0249c8a20aef', '26c8e99b68cfa46698b8b53d1436bb07', 3,
     $sec_txt$en surveillant la zone de la rampe d'injection. Contrôler à nouveau après extinction et refroidissement partiel$sec_txt$,
     $sec_txt$en regardant à distance la zone de la rampe d'injection. Regarder à nouveau, toujours sans toucher les raccords, après extinction et refroidissement$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tube_de_distributeur_carburant_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3964' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tube_de_distributeur_carburant_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tube_de_distributeur_carburant_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tube_de_distributeur_carburant_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3964' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tube_de_distributeur_carburant_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tube_de_distributeur_carburant_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3964';
  END LOOP;
END
$sec_tube_de_distributeur_carburant_securite_urgente$;
