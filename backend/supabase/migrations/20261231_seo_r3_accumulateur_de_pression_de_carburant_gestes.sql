-- =============================================================================
-- Migration : Accumulateur de pression de carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1303, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_accumulateur_de_pression_de_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accumulateur_de_pression_de_carburant_gestes$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accumulateur_de_pression_de_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accumulateur_de_pression_de_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1303-S4_DEPOSE', 'S4_DEPOSE', '794468f611a59c954cff6b6e946a2fcc', '77e20e0122fd49f2f55c6a4ea5713e71', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'un accumulateur de pression de carburant nécessite de travailler sur le circuit carburant haute pression. Cette opération doit être réalisée moteur froid et avec les précautions de sécurité liées au carburant sous pression. Voici les étapes de la procédure :</p><ol><li><strong>Dépressurisez le circuit carburant :</strong> retirez le fusible de la pompe à carburant (consultez le schéma de fusibles du véhicule), puis faites tourner le moteur jusqu'à ce qu'il cale par manque de carburant. Cela vide la pression résiduelle dans la rampe.</li>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'un accumulateur de pression de carburant nécessite de travailler sur le circuit carburant haute pression. Cette opération doit être réalisée moteur froid et avec les précautions de sécurité liées au carburant sous pression. Voici les étapes de la procédure :</p><ol><li><strong>Mettez le circuit de carburant en sécurité :</strong> faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas.</li>$sec_txt$),
    ('conseil-1303-S4_DEPOSE', 'S4_DEPOSE', '794468f611a59c954cff6b6e946a2fcc', '77e20e0122fd49f2f55c6a4ea5713e71', 2,
     $sec_txt$<li><strong>Desserrez les raccords de carburant :</strong> utilisez deux clés plates (contresoutenez toujours la partie fixe pour ne pas tordre la rampe ou les canalisations) pour dévisser les raccords haute pression aux deux extrémités de l'accumulateur.</li>$sec_txt$,
     $sec_txt$<li><strong>Desserrez les raccords de carburant :</strong> une fois la pression vérifiée, utilisez deux clés plates (contresoutenez toujours la partie fixe pour ne pas tordre la rampe ou les canalisations) pour dévisser les raccords haute pression aux deux extrémités de l'accumulateur.</li>$sec_txt$),
    ('conseil-1303-S4_DEPOSE', 'S4_DEPOSE', '794468f611a59c954cff6b6e946a2fcc', '77e20e0122fd49f2f55c6a4ea5713e71', 3,
     $sec_txt$<li><strong>Reconnectez la batterie et réenclenchez le fusible pompe :</strong> faites tourner le démarreur sans démarrer (position contact sans pousser la pédale d'accélérateur) 3 à 4 fois de 10 secondes pour remonter la pression progressivement.</li>$sec_txt$,
     $sec_txt$<li><strong>Reconnectez la batterie et amorcez le circuit</strong> selon la notice du constructeur.</li>$sec_txt$),
    ('conseil-1303-S4_DEPOSE', 'S4_DEPOSE', '794468f611a59c954cff6b6e946a2fcc', '77e20e0122fd49f2f55c6a4ea5713e71', 4,
     $sec_txt$<li><strong>Contrôlez l'absence de fuite :</strong> démarrez le moteur et inspectez visuellement tous les raccords démontés. Toute trace d'humidité ou de carburant indique une fuite à corriger immédiatement.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôlez l'absence de fuite :</strong> démarrez le moteur et regardez à distance, avec une lampe, sans approcher le visage ni les mains, les raccords démontés. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-1303-S4_REPOSE', 'S4_REPOSE', '32a59c4452e52eb1eddc931f774daf76', 'b6a2c89b606da621fa1f5a652f01cb4c', 1,
     $sec_txt$<li><strong>Remettre le fusible de la pompe à carburant :</strong> réinstallez le fusible retiré lors de la dépressurisation. C'est une étape critique — sans ce fusible, la pompe ne peut pas reprimer le circuit et le moteur ne démarrera pas.</li>$sec_txt$,
     $sec_txt$<li><strong>Amorcer le circuit carburant avant le démarrage :</strong> suivez la notice du constructeur. Contact mis, regardez les raccords à distance, sans toucher. À la moindre suspicion de fuite, coupez le contact si vous pouvez le faire sans risque, éloignez-vous et ne redémarrez pas. Ne touchez ni ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-1303-S4_REPOSE', 'S4_REPOSE', '32a59c4452e52eb1eddc931f774daf76', 'b6a2c89b606da621fa1f5a652f01cb4c', 2,
     $sec_txt$<li><strong>Amorcer le circuit carburant avant le démarrage :</strong> tournez la clé sur le contact (position « ON ») sans démarrer le moteur, attendez 3 à 5 secondes, puis coupez le contact. Répétez cette opération 3 à 4 fois. Cette procédure active la pompe à carburant et reprime progressivement le circuit, évitant un démarrage à sec qui pourrait endommager la pompe.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer le moteur et contrôler l'étanchéité :</strong> au premier démarrage, le moteur peut mettre quelques secondes à s'amorcer — c'est normal. Laissez tourner 1 à 2 minutes au ralenti. Regardez les raccords à distance, avec une lampe, sans approcher le visage ni les mains : aucune trace ni odeur de carburant ne doit apparaître. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-1303-S4_REPOSE', 'S4_REPOSE', '32a59c4452e52eb1eddc931f774daf76', 'b6a2c89b606da621fa1f5a652f01cb4c', 3,
     $sec_txt$<li><strong>Démarrer le moteur et contrôler l'étanchéité :</strong> au premier démarrage, le moteur peut mettre quelques secondes à s'amorcer — c'est normal. Laissez tourner 1 à 2 minutes au ralenti. Examinez minutieusement tous les raccords avec une lampe puissante : aucune trace de carburant, aucune odeur d'essence ne doit être détectée. Toute fuite impose l'arrêt immédiat du moteur.</li>
<li><strong>Contrôler la pression carburant :</strong> si vous disposez d'un manomètre de pression carburant (ou d'un outil de diagnostic), vérifiez que la pression maintenue après arrêt du moteur correspond aux valeurs constructeur (généralement 3 à 4 bar au repos pour un circuit injection multipoint, 100 à 200 bar pour un rail common rail diesel). Un chute rapide indique que l'accumulateur ne remplit pas sa fonction.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler la pression carburant :</strong> faites mesurer la pression en atelier, avec le matériel et aux points prévus par la notice. Une chute rapide après l'arrêt indique que l'accumulateur ne remplit pas sa fonction.</li>$sec_txt$),
    ('conseil-1303-S5', 'S5', '79b0bfb3250600ae0adcfb105fef45ac', '5665e9197df1ed775770dbec4a58bd0f', 1,
     $sec_txt$<li><strong>Oublier de dépressuriser le circuit avant démontage :</strong> tenter de déposer l'accumulateur sur un circuit encore sous pression projette du carburant sous haute pression, avec risque de brûlure et d'incendie. La dépressurisation par le fusible pompe est une étape non négociable.</li>$sec_txt$,
     $sec_txt$<li><strong>Oublier de dépressuriser le circuit avant démontage :</strong> tenter de déposer l'accumulateur sur un circuit encore sous pression projette du carburant sous haute pression, avec risque de brûlure et d'incendie. Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas.</li>$sec_txt$),
    ('conseil-1303-S6', 'S6', 'a70afdd3fb9c0c9acb10007fa7c72073', '62f18e37a8968909e602faedbc58651a', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir remplacé l'accumulateur de pression de carburant, les vérifications suivantes sont indispensables pour confirmer la réussite de l'intervention et s'assurer que le circuit fonctionne dans ses paramètres nominaux :</p><ul><li><strong>Contrôle visuel des raccords à froid :</strong> moteur arrêté et circuit mis en pression par la pompe, inspectez chaque raccord démonté avec une lampe. La moindre trace de carburant (brillance, odeur) indique une fuite à corriger avant tout démarrage.</li>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir remplacé l'accumulateur de pression de carburant, les vérifications suivantes sont indispensables pour confirmer la réussite de l'intervention et s'assurer que le circuit fonctionne dans ses paramètres nominaux :</p><ul><li><strong>Contrôle visuel des raccords à froid :</strong> moteur arrêté et circuit mis en pression par la pompe, regardez chaque raccord démonté à distance, avec une lampe, sans approcher le visage ni les mains. À la moindre suspicion de fuite, coupez le contact si vous pouvez le faire sans risque, éloignez-vous et ne redémarrez pas. Ne touchez ni ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-1303-S6', 'S6', 'a70afdd3fb9c0c9acb10007fa7c72073', '62f18e37a8968909e602faedbc58651a', 2,
     $sec_txt$<li><strong>Mesure de la pression résiduelle après arrêt :</strong> branchez un manomètre de circuit carburant et notez la pression après arrêt du moteur. Elle doit se maintenir au-dessus de 2 bar (ou selon les spécifications constructeur) pendant au moins 30 minutes — c'est la signature d'un accumulateur qui fonctionne.</li>$sec_txt$,
     $sec_txt$<li><strong>Mesure de la pression résiduelle après arrêt :</strong> faites mesurer la tenue de la pression en atelier, avec le matériel et aux points prévus par la notice.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_de_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1303' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accumulateur_de_pression_de_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accumulateur_de_pression_de_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_de_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1303' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accumulateur_de_pression_de_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accumulateur_de_pression_de_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1303';
  END LOOP;
END
$sec_accumulateur_de_pression_de_carburant_gestes$;
