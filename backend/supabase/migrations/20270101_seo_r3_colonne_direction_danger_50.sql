-- =============================================================================
-- Migration : Colonne de direction, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 1211, 8 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027 (avis QY), avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r3_colonne_direction_danger_50.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_colonne_direction_danger_50$
DECLARE
  v_total constant integer := 8;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_colonne_direction_danger_50 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_colonne_direction_danger_50 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('551', 'S2', 'f77a57bd4e138323ce0a51cf6e34c9ae', '366b51592e7956882372fcbe65e28960', 1,
     $sec_txt$Ne pas attendre la panne complète pour intervenir.$sec_txt$,
     $sec_txt$En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.$sec_txt$),
    ('conseil-1211-S3-1771439204053', 'S3', '3f9b88c1222dd0af5872f46979ef4c8f', '55353b6beb5afead8f5d7760c6863bb4', 1,
     $sec_txt$Mesurer l'angle avant commande si le cardan est à remplacer séparément.$sec_txt$,
     $sec_txt$Faites relever l'angle par l'atelier avant la commande si le cardan est à remplacer séparément.$sec_txt$),
    ('552', 'S4_DEPOSE', '1d30126c7f5d579ff92b986a387b0715', '63c7fc92aeb672084b38166d580b6c07', 1,
     $sec_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/colonne-de-direction">fiche technique Colonne de direction</a> pour connaître les spécifications.</p>
- <b>Débranchez la batterie</b>.<br>- Si la voiture a un airbag conducteur, faites-le déposer par un professionnel formé : il peut se déclencher et blesser gravement. Le délai d'attente après le débranchement de la batterie est donné par le constructeur et change d'un modèle à l'autre. Ne continuez pas tant que l'airbag n'a pas été déposé.<br>- Débranchez les connecteurs électriques au niveau du <b>volant de direction</b>, sauf ceux de l'airbag. Ne manipulez pas les connecteurs d'airbag.<br>- Démontez le <b>volant de direction</b>.<br>- Démontez l'ensemble de commande sous le volant (manette de clignotant et d'essuie-glace&nbsp;…).<br>- Si le véhicule est équipé d'une clé de contact il faut débranchez le connecteur du contacteur, dégagez le faisceau électrique de la colonne et <b><a href="/pieces/neiman #LinkGamme_1367#-1367.html">démontez le neiman</a></b>.<br>- Si le véhicule est équipé d'une carte débranchez le connecteur de la <b>colonne de direction</b>, démontez la vis de fixation du verrou électrique de la colonne puis démontez le verrou.<br>- Démontez l'écrou du cardan #LinkGamme_13# de la <b>colonne de direction</b> en dessous du tapis en bas de la <b>colonne de direction</b>.<br>- Démontez le tableau de bord si nécessaire.<br>- Démontez les écrous de fixation supérieure de la <b>colonne de direction</b>.<br>- Démontez la <b>colonne de direction</b> de la traverse du tableau de bord.<br>- Retirez avec précaution la <b>colonne direction</b> vers soit.$sec_txt$,
     $sec_txt$<p>Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié.</p>
<p class="text-sm mb-3">📖 Pour comprendre la pièce, lisez la <a href="/reference-auto/colonne-de-direction">fiche technique Colonne de direction</a>.</p>$sec_txt$),
    ('553', 'S4_REPOSE', 'b47dc056146a758d1137ffacc8263772', '7b5638904d09d5f9b73fb46bd2bb20a6', 1,
     $sec_txt$- Vérifier que la nouvelle <b>colonne de direction</b> est identique à celle démontée.<br>- Contrôlez le bon <b><a href="/pieces/pompe-de-direction-assistee-12.html">fonctionnement de la pompe de direction assistée</a></b>.<br>- Contrôlez le bon <b><a href="/pieces/cremailliere-de-direction-286.html">fonctionnement de la crémaillère de direction</a></b>.<br>- Remontez la <b>colonne de direction</b>.<br>- Remontez les écrous de la <b>colonne de direction</b>.<br>- Remontez le cardan inférieur de la <b>colonne de direction</b>.<br>- <b><a href="/pieces/neiman #LinkGamme_1367#-1367.html">Remontez le neiman</a></b> ou le verrou électrique.<br>- Rebranchez les connecteurs que vous avez débranchés, sauf ceux de l'airbag. Ne manipulez pas les connecteurs d'airbag. Faites contrôler leur branchement et leur verrouillage par le professionnel formé, système mis en sécurité selon la procédure du constructeur, avant toute remise sous tension.<br>- Remontez la commande sous le volant.<br>- Remontez le <b>volant de direction</b>.<br>- Faites remonter l'airbag et rebrancher la batterie par un professionnel formé, selon la procédure du constructeur.<br>- Ne roulez pas si le voyant d'airbag ou de direction reste allumé.<br>- Contrôlez le bonfonctionnement de la direction.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/colonne-de-direction">fiche technique Colonne de direction</a>.</p>$sec_txt$,
     $sec_txt$<p>Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié.</p>
<p>Ne roulez pas si le voyant d'airbag ou de direction reste allumé. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.</p>$sec_txt$),
    ('conseil-1211-S5-1771439204117', 'S5', 'd8deb12b964cfb3a5e12bddc66d4b129', '445d576f10702721ff895ac273c26a91', 1,
     $sec_txt$Erreur n1 : oublier de débrancher la batterie — risque de déclenchement airbag pendant l'intervention.$sec_txt$,
     $sec_txt$Toucher au coussin gonflable ou au volant. Même batterie débranchée, ne touchez ni au coussin gonflable, ni à ses connecteurs, ni au volant pour le déposer. Confiez toute l'intervention à un professionnel formé à ce système.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 1,
     $sec_txt$Après le remplacement de votre colonne de direction, effectuez ces vérifications dans l'ordre.$sec_txt$,
     $sec_txt$Après le remplacement de votre colonne de direction, l'atelier réalise ces contrôles avant de vous rendre la voiture. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 2,
     $sec_txt$Vérifiez le serrage de l'accouplement cannelé entre la colonne et la crémaillière au couple préconisé : aucun jeu axial ou angulaire ne doit être perceptible à la main.$sec_txt$,
     $sec_txt$L'atelier vérifie le serrage de l'accouplement cannelé entre la colonne et la crémaillière au couple prescrit. S'il reste un jeu axial ou angulaire, la voiture ne roule pas.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 3,
     $sec_txt$Contrôlez le centrage du volant : les rayons doivent être symétriques en ligne droite avant de rouler — s'ils ne le sont pas, ne démontez ni le volant ni l'airbag. Faites corriger le centrage par un professionnel formé avant de rouler.$sec_txt$,
     $sec_txt$L'atelier contrôle le centrage du volant, roues droites. S'il est décalé, ne roulez pas et ne démontez ni le volant ni l'airbag. Faites corriger le centrage par un professionnel formé.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 4,
     $sec_txt$Regardez les témoins au tableau de bord. Si un témoin d'airbag ou de direction reste allumé, ne roulez pas et faites contrôler la voiture.$sec_txt$,
     $sec_txt$Si un témoin d'airbag ou de direction reste allumé, ne roulez pas et faites remorquer la voiture jusqu'à un atelier.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 5,
     $sec_txt$Démarrez le moteur et faites tourner le volant de butée à butée lentement : aucun craquement, point dur ni frottement dans la colonne.$sec_txt$,
     $sec_txt$L'atelier contrôle sur place, selon la procédure du véhicule, que le volant tourne sans craquement, point dur ni frottement. La voiture est calée dehors, loin des portes et des fenêtres, et personne n'est dessous ni près des roues. En cas de défaut, la voiture ne roule pas.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 6,
     $sec_txt$Contrôlez que le voyant direction assistée s'éteint bien après démarrage et ne réapparaît pas lors des manoeuvres.$sec_txt$,
     $sec_txt$L'atelier vérifie que le voyant de direction assistée s'éteint après le démarrage. S'il reste allumé ou s'il réapparaît, ne roulez pas et faites remorquer la voiture.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', 'dcbb8b869c43c05c17a381629b4ad93c', '4f894ffa0ed3eedf87e9409c5c107b8b', 7,
     $sec_txt$Effectuez un essai routier à faible allure en virage : le volant doit revenir spontanément en position droite après un virage à vitesse stabilisée.$sec_txt$,
     $sec_txt$Seul le professionnel réalise l'essai final, après tous les contrôles à l'arrêt, à faible vitesse et hors de la voie publique. Au premier défaut, la voiture reste immobilisée.$sec_txt$),
    ('554', 'S7', 'b46c50cc0372f909fe79c833f2291e35', '1b050a342dad05a1b3063061963b95a1', 1,
     $sec_txt$Vérifiez-le toujours : usé,$sec_txt$,
     $sec_txt$À faire contrôler par l'atelier : usé,$sec_txt$),
    ('conseil-1211-S8-1771439204165', 'S8', 'd4c4efe148d075aadacdb845b3e33ab7', 'a86ee7bcfd03afb8d917bb8dfc336b99', 1,
     $sec_txt$direction assistée qui grogne.$sec_txt$,
     $sec_txt$direction assistée qui grogne. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.$sec_txt$),
    ('conseil-1211-S8-1771439204165', 'S8', 'd4c4efe148d075aadacdb845b3e33ab7', 'a86ee7bcfd03afb8d917bb8dfc336b99', 2,
     $sec_txt$Déconseillé. Opération complexe impliquant l'airbag et l'électronique. Nécessite calibrage sur véhicules récents.$sec_txt$,
     $sec_txt$Non. Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié. Un calibrage est nécessaire sur les véhicules récents.$sec_txt$),
    ('conseil-1211-S8-1771439204165', 'S8', 'd4c4efe148d075aadacdb845b3e33ab7', 'a86ee7bcfd03afb8d917bb8dfc336b99', 3,
     $sec_txt$Ne pas toucher au système sans débrancher la batterie (airbag). Faire recalibrer l'angle volant après intervention.$sec_txt$,
     $sec_txt$Même batterie débranchée, ne touchez ni au coussin gonflable, ni à ses connecteurs, ni au volant pour le déposer. Confiez toute l'intervention à un professionnel formé à ce système. Faites recalibrer l'angle du volant par l'atelier après l'intervention.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_colonne_direction_danger_50) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1211' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_colonne_direction_danger_50 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_colonne_direction_danger_50 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_colonne_direction_danger_50 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1211' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_colonne_direction_danger_50 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_colonne_direction_danger_50 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1211' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_colonne_direction_danger_50 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_colonne_direction_danger_50$;
