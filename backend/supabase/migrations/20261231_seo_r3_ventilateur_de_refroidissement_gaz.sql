-- =============================================================================
-- Migration : Ventilateur de refroidissement, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 508, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_ventilateur_de_refroidissement_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ventilateur_de_refroidissement_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ventilateur_de_refroidissement_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ventilateur_de_refroidissement_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('398', 'S2', '0b899dbb293b4f92614657fa51a8d9a5', 'f0b16957d49884866bd7bb42d586980e', 1,
     $sec_txt$<p>Le ventilateur de refroidissement (motoventilateur) force le passage de l'air à travers le radiateur lorsque le véhicule est à l'arrêt ou circule lentement, compensant l'absence du flux d'air naturel dû à la vitesse. Sur les véhicules modernes, il est entraîné par un ou deux moteurs électriques commandés par le calculateur moteur selon la température du liquide de refroidissement. Sa défaillance est particulièrement critique en conduite urbaine et par temps chaud.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le ventilateur de refroidissement (motoventilateur) force le passage de l'air à travers le radiateur lorsque le véhicule est à l'arrêt ou circule lentement, compensant l'absence du flux d'air naturel dû à la vitesse. Sur les véhicules modernes, il est entraîné par un ou deux moteurs électriques commandés par le calculateur moteur selon la température du liquide de refroidissement. Sa défaillance est particulièrement critique en conduite urbaine et par temps chaud.</p>
$sec_txt$),
    ('400', 'S4_REPOSE', 'f42ae17032f24b54c8bb05daa9a24b52', 'fd2e3d9c7a87c3c6cb10fc4f7a8ef3ec', 1,
     $sec_txt$<p>La repose du ventilateur de refroidissement doit s'accompagner d'une vérification du circuit électrique de commande. Un ventilateur neuf qui ne se déclenche pas faute d'un relais défaillant ou d'une sonde de température hors service conduira à une surchauffe moteur malgré l'intervention. Testez toujours le déclenchement avant de refermer le compartiment moteur.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose du ventilateur de refroidissement doit s'accompagner d'une vérification du circuit électrique de commande. Un ventilateur neuf qui ne se déclenche pas faute d'un relais défaillant ou d'une sonde de température hors service conduira à une surchauffe moteur malgré l'intervention. Testez toujours le déclenchement avant de refermer le compartiment moteur.</p>
$sec_txt$),
    ('conseil-508-S6', 'S6', '41482c4c5b6d57f76d1072a5047b1c67', 'c440ca379da925adc21ff075cebcf3a6', 1,
     $sec_txt$<p>Après le remplacement d'un ventilateur de refroidissement, les vérifications portent sur le déclenchement électrique, la rotation libre du motoventilateur et l'efficacité du refroidissement en conditions statiques (ralenti et embouteillage). C'est dans ces conditions que la panne se manifestait, et c'est là que la réparation doit être confirmée.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement d'un ventilateur de refroidissement, les vérifications portent sur le déclenchement électrique, la rotation libre du motoventilateur et l'efficacité du refroidissement en conditions statiques (ralenti et embouteillage). C'est dans ces conditions que la panne se manifestait, et c'est là que la réparation doit être confirmée.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '508' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ventilateur_de_refroidissement_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '508' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ventilateur_de_refroidissement_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '508';
  END LOOP;
END
$sec_ventilateur_de_refroidissement_gaz$;
