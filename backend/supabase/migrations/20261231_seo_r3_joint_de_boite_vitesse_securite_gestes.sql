-- =============================================================================
-- Migration : Joint de boîte de vitesses, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 146, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_joint_de_boite_vitesse_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_de_boite_vitesse_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_de_boite_vitesse_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_de_boite_vitesse_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-146-S4_REPOSE', 'S4_REPOSE', '07e1c3ceaeb83f0c794f7060747c2b1e', '38af937628c4928a46a6c708f3a56256', 1,
     $sec_txt$démarrer le véhicule et passer successivement les rapports de boîte en restant immobile (sur pont ou chandelles). Observer la zone du joint pendant 2 à 3 minutes à la recherche de toute trace de suintement ou de fuite active.$sec_txt$,
     $sec_txt$redescendre le véhicule au sol, le mettre à l'extérieur, loin des portes et des fenêtres, puis démarrer le moteur et le laisser tourner 2 à 3 minutes au ralenti. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Arrêter le moteur, puis chercher toute trace de suintement ou de fuite. Ne passez jamais les rapports voiture sur chandelles, et ne vous glissez jamais dessous moteur en marche.$sec_txt$),
    ('conseil-146-S4_REPOSE', 'S4_REPOSE', '07e1c3ceaeb83f0c794f7060747c2b1e', '38af937628c4928a46a6c708f3a56256', 2,
     $sec_txt$consulter la procédure constructeur spécifique au modèle.$sec_txt$,
     $sec_txt$dans ce cas, confiez ce contrôle à un atelier.$sec_txt$),
    ('conseil-146-S4_REPOSE', 'S4_REPOSE', '07e1c3ceaeb83f0c794f7060747c2b1e', '38af937628c4928a46a6c708f3a56256', 3,
     $sec_txt$<strong>Effectuer un premier démarrage moteur à l'arrêt :</strong>$sec_txt$,
     $sec_txt$<strong>Contrôler l'arbre de transmission avant tout essai :</strong> si sa vis de fixation a été déposée, la serrer au moment et au couple prévus par le constructeur, toujours avant de rouler.</li>
<li><strong>Effectuer un premier démarrage, voiture immobile :</strong>$sec_txt$),
    ('conseil-146-S4_REPOSE', 'S4_REPOSE', '07e1c3ceaeb83f0c794f7060747c2b1e', '38af937628c4928a46a6c708f3a56256', 4,
     $sec_txt$inspecter à nouveau la zone du joint avec le moteur chaud.$sec_txt$,
     $sec_txt$arrêter le moteur, puis inspecter à nouveau la zone du joint sans toucher les pièces chaudes. Ne vous glissez jamais sous une voiture tenue par un cric seul.$sec_txt$),
    ('conseil-146-S4_REPOSE', 'S4_REPOSE', '07e1c3ceaeb83f0c794f7060747c2b1e', '38af937628c4928a46a6c708f3a56256', 5,
     $sec_txt$<strong>Vérifier le couple de serrage de l'arbre de transmission :</strong> si l'intervention a nécessité de déposer la vis de fixation de l'arbre, confirmer que le serrage au couple constructeur a été respecté (typiquement 40 à 80 Nm selon les boîtes).$sec_txt$,
     $sec_txt$<strong>Au moindre doute sur le serrage de l'arbre de transmission :</strong> ne roulez plus et faites contrôler sa fixation.$sec_txt$),
    ('conseil-146-S6', 'S6', '48172279bceec7b87effea900cb31783', '88aa614391a2295b58edec024acd9243', 1,
     $sec_txt$démarrer le véhicule et laisser tourner 2 à 3 minutes en observant la zone du joint — aucune trace d'huile ne doit apparaître.$sec_txt$,
     $sec_txt$voiture au sol, à l'extérieur, loin des portes et des fenêtres, laisser tourner le moteur 2 à 3 minutes. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Arrêter le moteur, puis regarder le sol sous la boîte : aucune trace d'huile ne doit apparaître.$sec_txt$),
    ('conseil-146-S6', 'S6', '48172279bceec7b87effea900cb31783', '88aa614391a2295b58edec024acd9243', 2,
     $sec_txt$passer tous les rapports disponibles pour vérifier$sec_txt$,
     $sec_txt$voiture au sol et dehors, frein de stationnement serré et pied sur la pédale de frein, passer à l'arrêt les seuls rapports admis par la notice pour vérifier$sec_txt$),
    ('conseil-146-S6', 'S6', '48172279bceec7b87effea900cb31783', '88aa614391a2295b58edec024acd9243', 3,
     $sec_txt$<strong>Contrôle définitif du niveau d'huile à froid :</strong> après l'essai roulant et refroidissement complet, vérifier une dernière fois le niveau d'huile de boîte pour s'assurer de l'absence de perte.$sec_txt$,
     $sec_txt$<strong>Contrôle définitif du niveau d'huile :</strong> faites vérifier le niveau à la température et dans les conditions prescrites pour cette boîte. Si la procédure exige le moteur en marche, confiez-la à l'atelier.$sec_txt$),
    ('conseil-146-S4_DEPOSE', 'S4_DEPOSE', 'f59e0433920f1c3cab8c91f457114922', 'a40dfac59f241a989c09f31a600953c5', 1,
     $sec_txt$démarrer le moteur, passer les vitesses, effectuer un essai roulant de 10 à 15 minutes puis contrôler visuellement la zone du joint remplacé.$sec_txt$,
     $sec_txt$avant tout essai, faites vérifier le montage et le serrage de l'arbre, remontez et serrez la roue selon la notice, puis remettez la voiture au sol. Suivez ensuite la procédure de contrôle de la boîte. Ne passez aucun rapport sur chandelles. Si le moteur doit tourner, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_boite_vitesse_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '146' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_de_boite_vitesse_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_de_boite_vitesse_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_boite_vitesse_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '146' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_de_boite_vitesse_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_de_boite_vitesse_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '146';
  END LOOP;
END
$sec_joint_de_boite_vitesse_securite_gestes$;
