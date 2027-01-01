-- =============================================================================
-- Migration : Crémaillère de direction, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 286, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027 (avis QW, QX et groupe 49), avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r3_cremaillere_direction_danger_49_v2.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cremaillere_direction_danger_49_v2$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cremaillere_direction_danger_49_v2 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cremaillere_direction_danger_49_v2 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('219', 'S2', '31105daae12f41812576efc266b6e06b', 'a4438296ec468317c7dd95b41cc8e2e9', 1,
     $sec_txt$le niveau de liquide.<br><b>Symptômes$sec_txt$,
     $sec_txt$le niveau de liquide.<br>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.<br><b>Symptômes$sec_txt$),
    ('conseil-286-S2_DIAG-1775229736465', 'S2_DIAG', 'a57ebbcf30ed24407eccdebfa38aef33', '056f63501c5a9ebb3074c7a8e66db374', 1,
     $sec_txt$<td>Fuite liquide direction visible sous le véhicule</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Faites contrôler la pièce avant de la remplacer.$sec_txt$,
     $sec_txt$<td>Fuite liquide direction visible sous le véhicule</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.$sec_txt$),
    ('conseil-286-S2_DIAG-1775229736465', 'S2_DIAG', 'a57ebbcf30ed24407eccdebfa38aef33', '056f63501c5a9ebb3074c7a8e66db374', 2,
     $sec_txt$<td>Direction dure ou assistance intermittente</td><td>Fuite hydraulique : joints d'étanchéité détériorés, soufflets fissurés laissant entrer eau/poussière</td><td>Faites contrôler la pièce avant de la remplacer.$sec_txt$,
     $sec_txt$<td>Direction dure ou assistance intermittente</td><td>Fuite hydraulique : joints d'étanchéité détériorés, soufflets fissurés laissant entrer eau/poussière</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.$sec_txt$),
    ('conseil-286-S2_DIAG-1775229736465', 'S2_DIAG', 'a57ebbcf30ed24407eccdebfa38aef33', '056f63501c5a9ebb3074c7a8e66db374', 3,
     $sec_txt$<td>Niveau de liquide de direction qui baisse régulièrement</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Faites contrôler la pièce avant de la remplacer.$sec_txt$,
     $sec_txt$<td>Niveau de liquide de direction qui baisse régulièrement</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.$sec_txt$),
    ('220', 'S4_DEPOSE', '4eab9df72e6acfd6ff0c9ac09cffd106', '7bc8903fedf10c876d091d6490d55fc6', 1,
     $sec_txt$<b>1.</b> Mise en sécurité et préparation : Garer sur surface plane et stable. Serrer le frein de parking. Placer le véhicule sur cric hydraulique puis poser les chandelles aux longerons. Ne jamais travailler sous un véhicule tenu seulement par un cric.<br><b>2.</b> Démontage des roues et déconnexion des rotules : Retirer les roues avant. Déconnecter les rotules de direction aux deux extrémités de la crémaillère à l'aide d'un extracteur de rotule (ne jamais frapper à la masse sur la rotule). Déconnecter le joint de colonne liant la colonne de direction à la crémaillère.<br><b>3.</b> Déconnexion hydraulique (uniquement direction hydraulique) : Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas. Démonter ensuite les raccords hydrauliques (tuyaux aller et retour de la pompe). Récupérer l'intégralité du liquide de direction dans un bac propre. Boucher immédiatement les raccords. Vérifier le liquide récupéré sur un chiffon blanc — si des particules métalliques sont visibles, la pompe d'assistance doit être remplacée<br><b>4.</b> Dépose de la crémaillère : Retirer les boulons de fixation sur le berceau moteur (généralement 2 à 4 points de fixation). Faire coulisser la crémaillère hors du berceau en manoeuvrant les roues si nécessaire.<br><b>5.</b> Inspection avant remontage : Contrôler l'état des silent-blocs de berceau et des biellettes. Remplacer systématiquement les soufflets. Vérifier l'état des rotules axiales. Nettoyer le conduit de retour à l'air comprimé — c'est le seul conduit non nettoyé lors de la purge<br><b>6.</b> Remontage et serrage au couple : Positionner la nouvelle crémaillère. Serrer les boulons de fixation au couple prescrit par le constructeur (clé dynamométrique obligatoire). Reconnecter les durits hydrauliques avec joints neufs. Reconnecter les rotules et la colonne. Vérifier et remettre le clapet anti-retour situé dans l'orifice d'alimentation sur certains modèles — Ford, Espace V6 notamment<br>$sec_txt$,
     $sec_txt$<b>1.</b> Confiez ce travail dès le départ à un atelier. Les étapes suivantes décrivent son travail : ne les réalisez pas vous-même. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.<br><b>2.</b> Avant de désaccoupler la colonne, le professionnel immobilise le volant en position centrale et met le système de retenue en sécurité selon la procédure du constructeur.<br><b>3.</b> Le professionnel utilise les points d'appui prévus et soutient les pièces avant tout desserrage.<br><b>4.</b> Direction hydraulique : le professionnel vérifie l'absence de pression avant d'ouvrir le circuit. En cas de doute, il n'ouvre aucun raccord. En présence de particules métalliques, l'atelier recherche la cause et vérifie les prescriptions de remplacement de la pompe avant la pose.<br><b>5.</b> Le professionnel applique seulement les couples et verrouillages du véhicule. L'atelier remplace les joints prescrits et remet le clapet à l'endroit prévu si le montage en comporte un.<br><b>6.</b> Ne roulez pas avant la fin des contrôles sur place. Si l'atelier ne peut pas les réaliser sur place, faites transporter la voiture.<br>$sec_txt$),
    ('220', 'S4_DEPOSE', '4eab9df72e6acfd6ff0c9ac09cffd106', '7bc8903fedf10c876d091d6490d55fc6', 2,
     $sec_txt$À réaliser en atelier équipé.
<ul>
<li>déconnecter les rotules de direction avec un extracteur de rotule — ne jamais frapper à la masse sur le cône</li>
<li>récupérer intégralement le liquide de direction dans un bac propre — verser sur chiffon blanc pour détecter des particules métalliques : si visibles, la pompe doit être remplacée (BT-110 Da Silva)</li>
<li>nettoyer le conduit de retour à l'air comprime : c est le seul conduit non nettoyé lors de la purge (BT-110 Da Silva)</li>
<li>remettre le clapet anti-retour dans l'orifice d'alimentation sur certains modèles — Ford, Espace V6 notamment (BT-110 Da Silva)</li>
</ul>$sec_txt$,
     $sec_txt$À réaliser en atelier équipé.<br><b>9.</b> Ce n'est qu'après le remontage complet, la purge si le circuit est hydraulique et les contrôles satisfaisants de direction, d'étanchéité et de géométrie que le professionnel réalise l'essai en zone fermée à la circulation.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 1,
     $sec_txt$<p>Avant de remonter la crémaillière de direction, vérifiez que la pièce neuve correspond exactement à celle déposée : $sec_txt$,
     $sec_txt$<p><strong>Confiez ce travail dès le départ à un atelier. Les étapes suivantes décrivent le travail de l'atelier. Ne les réalisez pas vous-même.</strong></p><p>L'atelier vérifie que la crémaillère correspond au véhicule et au montage d'origine : $sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 2,
     $sec_txt$Contrôlez les <b>rotules de direction</b> et les <b>biellettes de direction</b> : remplacez-les si les rotules présentent du jeu ou si les soufflets sont fissurés avant de remonter la crémaillière.$sec_txt$,
     $sec_txt$L'atelier contrôle les <b>rotules</b> et les <b>biellettes de direction</b>. En cas de jeu ou de soufflet fissuré, il remplace les éléments défectueux avant la pose.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 3,
     $sec_txt$Inspectez les <b>$sec_txt$,
     $sec_txt$L'atelier vérifie les <b>$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 4,
     $sec_txt$neufs : posez-les sur la crémaillière neuve avant mise en place, sans les tordre.$sec_txt$,
     $sec_txt$neufs et les pose sans les tordre.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 5,
     $sec_txt$Engagez la crémaillière dans son logement sur le <b>berceau</b> et serrez les vis de fixation au couple préconisé par le constructeur (généralement 50 à 80 N·m selon modèle).$sec_txt$,
     $sec_txt$L'atelier met la crémaillère en place sur le <b>berceau</b>. Il applique seulement les couples et verrouillages du véhicule. Il garde le volant maintenu au centre et ne le libère qu'une fois la liaison avec la colonne serrée et verrouillée selon la procédure, avant tout braquage.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 6,
     $sec_txt$Remontez les <b>rotules de direction</b> sur les pivots : serrez les écrous d'axe de rotule au couple et posez les goupilles de sécurité ou les contre-écrous selon le type.$sec_txt$,
     $sec_txt$L'atelier fixe la <b>rotule de direction</b> au porte-fusée, serre la fixation au couple prescrit et pose le verrouillage prévu, avec une goupille neuve si le montage l'exige.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 7,
     $sec_txt$Remontez les <b>roues avant</b> et descendez le véhicule. Serrez les écrous de roue en croix au couple (110 à 130 N·m selon véhicule).$sec_txt$,
     $sec_txt$L'atelier remet les <b>roues avant</b>. Si la purge exige les roues levées, la voiture reste stable sur les appuis prévus. À la descente, moteur arrêté, voiture calée et personne dessous, l'atelier reprend la charge aux points prévus avant de retirer les chandelles, puis abaisse le véhicule et vérifie le serrage des roues selon la procédure.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 8,
     $sec_txt$Faites le niveau d'<b>huile de direction assistée hydraulique</b> : remplissez le réservoir, puis faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus. Contrôlez ensuite le niveau comme la notice le demande.$sec_txt$,
     $sec_txt$Direction hydraulique : avant toute alimentation de la pompe, l'atelier remplit le circuit d'<b>huile de direction assistée hydraulique</b> comme le prévoit le constructeur. Avant la remise en service, pendant la purge et avant tout braquage, personne ne se trouve dessous ni près des roues, de la courroie ou des pièces mobiles. Si la procédure exige de démarrer, la voiture est dehors, loin des portes et des fenêtres.</li>
  <li>L'atelier purge ensuite le circuit selon la procédure du véhicule, avec les appuis prévus, puis vérifie le niveau comme l'indique la notice.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 9,
     $sec_txt$Regardez l'absence de fuite autour des raccords de la crémaillière et sur les soufflets, moteur arrêté. Si la crémaillère n'est pas visible depuis une position sûre, confiez la recherche de fuite à un atelier.$sec_txt$,
     $sec_txt$Pour vérifier l'absence de fuite, l'atelier observe à distance, moteur arrêté, contact coupé et remise en marche empêchée. Il n'approche ni le visage, ni la main, ni un chiffon des raccords. Au moindre doute, il interrompt le contrôle et la voiture reste immobilisée.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 10,
     $sec_txt$Faites régler la <b>géométrie et le parallélisme</b> en atelier équipé d'un banc de géométrie : un défaut de parallélisme entraîne une usure rapide des pneumatiques et un tirage de direction.$sec_txt$,
     $sec_txt$Ne roulez pas avant les contrôles de direction, d'étanchéité et de géométrie sur place. Sinon, faites transporter la voiture. Un défaut de <b>parallélisme</b> entraîne une usure rapide des pneumatiques et un tirage de direction.$sec_txt$),
    ('221', 'S4_REPOSE', 'b5721826c3ec3e63bd2302a86f637075', '077c49abdbf5feef2766dc44da2038a4', 11,
     $sec_txt$Effectuez un essai routier en conditions variées (ligne droite, virage, manœuvres à faible vitesse) pour confirmer le centrage du volant et l'absence de bruit.$sec_txt$,
     $sec_txt$Ce n'est qu'après le remontage complet, la purge si le circuit est hydraulique et les contrôles satisfaisants de direction, d'étanchéité et de géométrie que le professionnel réalise l'essai en zone fermée à la circulation.$sec_txt$),
    ('778', 'S6', '8f560ee30c377e15dcc1035c4fa95a19', '91e77ca87edc7cb262b71414b35d54ab', 1,
     $sec_txt$À chaque remplacement, inspecter l'état de chaque flexible du circuit hydraulique. Un flexible rigide, dur ou spongieux libère des micro-particules de caoutchouc qui endommagent la crémaillère neuve et le bloc de soupapes. $sec_txt$,
     $sec_txt$Confiez à l'atelier le contrôle des flexibles et du liquide. Ne cherchez pas la fuite et ne prélevez pas de liquide vous-même. $sec_txt$),
    ('778', 'S6', '8f560ee30c377e15dcc1035c4fa95a19', '91e77ca87edc7cb262b71414b35d54ab', 2,
     $sec_txt$Verser quelques millilitres du liquide de direction récupéré lors de la dépose sur un chiffon blanc. $sec_txt$,
     $sec_txt$L'atelier examine le liquide récupéré lors de la dépose. $sec_txt$),
    ('778', 'S6', '8f560ee30c377e15dcc1035c4fa95a19', '91e77ca87edc7cb262b71414b35d54ab', 3,
     $sec_txt$Une baisse régulière indique une fuite active sur les joints ou les raccords hydrauliques.$sec_txt$,
     $sec_txt$Une baisse régulière peut signaler une fuite. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.$sec_txt$),
    ('778', 'S6', '8f560ee30c377e15dcc1035c4fa95a19', '91e77ca87edc7cb262b71414b35d54ab', 4,
     $sec_txt$<strong>Essai routier progressif</strong> — Effectuer un premier essai à faible vitesse, vérifier la fluidité de l'assistance dans les deux sens, l'absence de bruit anormal (gémissement, grincement), le recentrage spontané du volant. Contrôler l'absence de fuite sur tous les raccords hydrauliques après l'essai.$sec_txt$,
     $sec_txt$<strong>Essai routier</strong> — Ne roulez pas avant les contrôles de direction, d'étanchéité et de géométrie sur place. Sinon, faites transporter la voiture. Seul le professionnel procède ensuite à l'essai en zone fermée à la circulation.$sec_txt$),
    ('780', 'S8', '36dc712372ba88a13c1570c09526b22f', 'b2f02147fba3e3ba2741a3ab48d826ec', 1,
     $sec_txt$Remplacer dès l'apparition de fuites de liquide, de direction dure intermittente, de jeu excessif au volant ou de soufflets fissurés.$sec_txt$,
     $sec_txt$Après diagnostic, l'atelier détermine si la crémaillère doit être remplacée. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.$sec_txt$),
    ('780', 'S8', '36dc712372ba88a13c1570c09526b22f', 'b2f02147fba3e3ba2741a3ab48d826ec', 2,
     $sec_txt$risque de blocage. Intervention rapide recommandée.$sec_txt$,
     $sec_txt$risque de blocage. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremaillere_direction_danger_49_v2) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '286' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cremaillere_direction_danger_49_v2 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cremaillere_direction_danger_49_v2 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremaillere_direction_danger_49_v2 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '286' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cremaillere_direction_danger_49_v2 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cremaillere_direction_danger_49_v2 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '286' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_cremaillere_direction_danger_49_v2 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_cremaillere_direction_danger_49_v2$;
