-- =============================================================================
-- Migration : Sonde de refroidissement, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 830, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_sonde_de_refroidissement_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_sonde_de_refroidissement_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_sonde_de_refroidissement_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_sonde_de_refroidissement_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('493', 'S4_REPOSE', 'f6dc6a8744b426a57eae7d206c10d686', '31ccbedac77e41183b462c00785407d6', 1,
     $sec_txt$Purgez le circuit en ouvrant les purgeurs disponibles et en faisant tourner le moteur à froid jusqu'à ouverture du thermostat : les bulles remontent naturellement vers le <b>vase d'expansion</b>. Maintenez le niveau jusqu'à stabilisation.$sec_txt$,
     $sec_txt$Suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Attendez le refroidissement complet avant d'ouvrir le circuit et de compléter le niveau.$sec_txt$),
    ('493', 'S4_REPOSE', 'f6dc6a8744b426a57eae7d206c10d686', '31ccbedac77e41183b462c00785407d6', 2,
     $sec_txt$Rebranchez la batterie, démarrez le moteur et$sec_txt$,
     $sec_txt$Rebranchez la batterie. Démarrez le moteur à l'extérieur, loin des portes et des fenêtres, circuit fermé. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Ensuite,$sec_txt$),
    ('493', 'S4_REPOSE', 'f6dc6a8744b426a57eae7d206c10d686', '31ccbedac77e41183b462c00785407d6', 3,
     $sec_txt$Enduisez le filetage de la sonde avec du <b>téflon liquide ou un ruban PTFE</b> adapté aux applications de refroidissement pour garantir l'étanchéité sans bloquer les contacts électriques.$sec_txt$,
     $sec_txt$Utilisez uniquement le dispositif d'étanchéité prévu pour cette référence. Remplacez le joint si la notice le demande. N'ajoutez ni ruban ni pâte si le constructeur ne le prévoit pas.$sec_txt$),
    ('conseil-830-S5-1771439228909', 'S5', 'a1107eeb9426f1735404e6f6fc79e5b0', 'ba58dc5bf407d812f86ebab75c12fed1', 1,
     $sec_txt$Après remontage, purger le circuit en faisant tourner le moteur avec le bouchon du vase légèrement ouvert. Compléter le niveau jusqu'à stabilisation sans bulles.$sec_txt$,
     $sec_txt$Suivre la procédure de purge prévue pour le véhicule. Ne jamais ouvrir le bouchon ni une vis de purge moteur chaud : risque de brûlure grave$sec_txt$),
    ('conseil-830-S5-1771439228909', 'S5', 'a1107eeb9426f1735404e6f6fc79e5b0', 'ba58dc5bf407d812f86ebab75c12fed1', 2,
     $sec_txt$Vérifier la résistance de la sonde neuve avec un multimètre avant branchement : entre 200 et 500 ohms à température ambiante (20 °C) selon le type.$sec_txt$,
     $sec_txt$Mesurer la résistance de la sonde neuve avec un multimètre avant branchement et la comparer à la valeur du constructeur pour la température mesurée.$sec_txt$),
    ('conseil-830-S5-1771439228909', 'S5', 'a1107eeb9426f1735404e6f6fc79e5b0', 'ba58dc5bf407d812f86ebab75c12fed1', 3,
     $sec_txt$Remplacer le joint torique ou cuivre à chaque dépose. Vérifier s'il est fourni avec la pièce. Appliquer une légère couche de liquide de refroidissement sur le joint avant montage.$sec_txt$,
     $sec_txt$Utilisez uniquement le dispositif d'étanchéité prévu pour cette référence. Remplacez le joint si la notice le demande. N'ajoutez ni ruban ni pâte si le constructeur ne le prévoit pas.$sec_txt$),
    ('conseil-830-S6', 'S6', 'a5bd931f0bc28b765fcfb4f09ff69c86', '1bfa7e0c7740255b91068c23359d50fa', 1,
     $sec_txt$Utiliser du téflon ou un joint torique neuf si livré avec la pièce — ne jamais réutiliser un joint vieux.$sec_txt$,
     $sec_txt$Utilisez uniquement le dispositif d'étanchéité prévu pour cette référence. Remplacez le joint si la notice le demande. N'ajoutez ni ruban ni pâte si le constructeur ne le prévoit pas.$sec_txt$),
    ('conseil-830-S6', 'S6', 'a5bd931f0bc28b765fcfb4f09ff69c86', '1bfa7e0c7740255b91068c23359d50fa', 2,
     $sec_txt$<p>La sonde de refroidissement (ou capte$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La sonde de refroidissement (ou capte$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sonde_de_refroidissement_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '830' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_sonde_de_refroidissement_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_sonde_de_refroidissement_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sonde_de_refroidissement_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '830' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_sonde_de_refroidissement_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_sonde_de_refroidissement_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '830';
  END LOOP;
END
$sec_sonde_de_refroidissement_securite_gestes$;
