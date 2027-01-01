-- =============================================================================
-- Migration : Roulement de roue, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 655, 7 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027, avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r3_roulement_roue_danger_48.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_roulement_roue_danger_48$
DECLARE
  v_total constant integer := 7;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_roulement_roue_danger_48 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_roulement_roue_danger_48 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('445', 'S2', '2519504309291f83039cbb899766da79', '3118d744ee0b80c15be7037365a31b91', 1,
     $sec_txt$Identifier le côté : si le bruit diminue en tournant à gauche, le roulement droit est défaillant (et inversement). Faites confirmer le côté en atelier : ne donnez pas de coups de volant sur la route$sec_txt$,
     $sec_txt$Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. L'atelier cherchera le côté. Ne donnez pas de coups de volant pour chercher le bruit.$sec_txt$),
    ('445', 'S2', '2519504309291f83039cbb899766da79', '3118d744ee0b80c15be7037365a31b91', 2,
     $sec_txt$ (généralement > 0,05 mm)</td><td>Voiture posée sur des chandelles et roues au sol calées, secouer la roue dans les deux plans. Tout jeu perceptible à la main indique un roulement très usé à remplacer sans attendre$sec_txt$,
     $sec_txt$</td><td>En cas de jeu, ne roulez plus. Faites remorquer la voiture et faites contrôler en atelier la roue, le moyeu, la direction et la suspension.$sec_txt$),
    ('445', 'S2', '2519504309291f83039cbb899766da79', '3118d744ee0b80c15be7037365a31b91', 3,
     $sec_txt$Différencier du déséquilibrage des pneus (qui s'atténue en montant en vitesse). Vérifier le jeu du roulement avant de conclure au déséquilibrage$sec_txt$,
     $sec_txt$N'accélérez pas pour comparer les vibrations. Arrêtez-vous en sécurité et faites contrôler la voiture avant de reprendre la route. En cas de doute sur la roue, faites remorquer la voiture.$sec_txt$),
    ('445', 'S2', '2519504309291f83039cbb899766da79', '3118d744ee0b80c15be7037365a31b91', 4,
     $sec_txt$Voiture posée sur des chandelles et roues au sol calées, faire tourner la roue à la main : un point dur, un craquement ou un frottement irrégulier confirme le remplacement nécessaire$sec_txt$,
     $sec_txt$Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Faites rechercher la cause en atelier.$sec_txt$),
    ('conseil-655-S2_DIAG-1775149411159', 'S2_DIAG', '032e2dfe08282ba672f9b02aae7b190e', '0e37a349df8dacaa07fe8fade5e1d4f6', 1,
     $sec_txt$ (> 0,05 mm)</td><td>Faites contrôler la pièce avant de la remplacer.$sec_txt$,
     $sec_txt$</td><td>Arrêtez-vous en sécurité. Ne roulez pas : faites remorquer la voiture. Faites contrôler la pièce avant de la remplacer.$sec_txt$),
    ('conseil-655-S2_DIAG-1775149411159', 'S2_DIAG', '032e2dfe08282ba672f9b02aae7b190e', '0e37a349df8dacaa07fe8fade5e1d4f6', 2,
     $sec_txt$Faites contrôler la pièce avant de la remplacer. Si une roue est nettement plus chaude que les trois autres → roulement à remplacer en urgence$sec_txt$,
     $sec_txt$Arrêtez-vous en sécurité. Ne roulez pas : faites remorquer la voiture. Ne touchez ni la roue ni le moyeu. Ils peuvent vous brûler. Faites contrôler la roue et le frein en atelier.$sec_txt$),
    ('conseil-655-S2_DIAG-1775149411159', 'S2_DIAG', '032e2dfe08282ba672f9b02aae7b190e', '0e37a349df8dacaa07fe8fade5e1d4f6', 3,
     $sec_txt$Faites contrôler la pièce avant de la remplacer. Intervention urgente$sec_txt$,
     $sec_txt$Arrêtez-vous en sécurité. Ne roulez pas : faites remorquer la voiture. Faites contrôler la pièce avant de la remplacer. Intervention urgente$sec_txt$),
    ('787fa1be-ba11-4433-bf5e-7c87c4ccc6f1', 'S8', '78a3bc5fdd6dc32c071e617be794f9bd', '376a2ccfc312f6374b91e089e6244e00', 1,
     $sec_txt$ Pour identifier le côté défaillant : si le bruit diminue en tournant à gauche, c'est le roulement droit qui est en cause (et inversement). Un jeu perceptible en secouant la roue à 12h-6h confirme le diagnostic. Un craquement à basse vitesse indique un roulement en fin de vie immédiate.$sec_txt$,
     $sec_txt$ Un jeu ou un craquement ne suffit pas à identifier la pièce en cause. Ne roulez pas pour écouter le bruit. Arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Faites trouver la cause et le côté par un atelier.$sec_txt$),
    ('446', 'S4_DEPOSE', 'b2c1236ac48a5d7a1199eb854af1d6f1', '063c8651f7f3e5cdcca1d7ccffef40e9', 1,
     $sec_txt$Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. $sec_txt$,
     $sec_txt$Garez la voiture sur un sol dur et horizontal, puis calez les roues qui restent au sol. Coupez le moteur, empêchez tout redémarrage et laissez refroidir les freins. Avant de lever la voiture, vérifiez à quel moment et avec quel outil le constructeur prévoit de débloquer l'écrou de moyeu. Ne forcez pas au risque de déstabiliser la voiture sur ses appuis. Au moindre doute, confiez la dépose à un atelier. Si le constructeur prévoit un déblocage au sol, faites débloquer l'écrou maintenant, voiture immobilisée et calée, sans retirer l'écrou. Dès le premier desserrage, ne poussez pas la voiture et ne la conduisez pas. $sec_txt$),
    ('446', 'S4_DEPOSE', 'b2c1236ac48a5d7a1199eb854af1d6f1', '063c8651f7f3e5cdcca1d7ccffef40e9', 2,
     $sec_txt$Déposer la rotule de direction (extracteur de rotule) et le bras de suspension inférieur si nécessaire pour dégager le porte-fusée.$sec_txt$,
     $sec_txt$Si l'écrou doit être débloqué roue levée, faites-le débloquer avec le dispositif de maintien prescrit, au moment prévu par le constructeur. Si sa procédure ne suit pas cet ordre, arrêtez-vous et confiez la suite à un atelier. Avant de détacher la rotule de direction ou le bras inférieur, faites soutenir le porte-fusée et sécuriser la suspension selon la procédure du constructeur. Un ressort peut rester sous tension. Ne desserrez rien si vous ne savez pas comment retenir ces pièces. Confiez alors la dépose à un atelier. Ne laissez pas le porte-fusée tirer sur le flexible de frein ou le câble du capteur ABS.$sec_txt$),
    ('446', 'S4_DEPOSE', 'b2c1236ac48a5d7a1199eb854af1d6f1', '063c8651f7f3e5cdcca1d7ccffef40e9', 3,
     $sec_txt$Déposer l'écrou de moyeu (souvent à usage unique, très serré — 175 à 280 N.m selon le modèle). Utiliser une clé de 30 à 36 selon le véhicule. Pour le débloquer, suivez la méthode du constructeur : un gros effort peut faire basculer une voiture levée. Au moindre doute, confiez ce travail à un atelier.$sec_txt$,
     $sec_txt$Faites retirer l'écrou de moyeu déjà débloqué selon la procédure du constructeur. S'il résiste, ne forcez pas sur la voiture levée. Arrêtez-vous et faites intervenir un professionnel.$sec_txt$),
    ('446', 'S4_DEPOSE', 'b2c1236ac48a5d7a1199eb854af1d6f1', '063c8651f7f3e5cdcca1d7ccffef40e9', 4,
     $sec_txt$Désolidariser le cardan du moyeu en extrayant l'arbre de transmission (traction axiale avec extracteur ou pression depuis l'intérieur avec une barre).$sec_txt$,
     $sec_txt$Faites dégager le cardan avec l'outil prévu pour le véhicule. N'utilisez pas de barre pour le chasser.$sec_txt$),
    ('446', 'S4_DEPOSE', 'b2c1236ac48a5d7a1199eb854af1d6f1', '063c8651f7f3e5cdcca1d7ccffef40e9', 5,
     $sec_txt$Sur roulement 1re ou 2e génération : extraire le roulement à la presse hydraulique en appuyant sur la bague extérieure uniquement. Ne jamais frapper directement au marteau sur le roulement.$sec_txt$,
     $sec_txt$Roulement de 1re ou 2e génération. Pour la dépose et la pose à la presse, faites utiliser en atelier les appuis et l'outillage prévus pour ce montage. À la pose, appliquez l'effort sur la bague à emmancher, sans le transmettre par les billes ou les rouleaux. Ne frappez pas le roulement au marteau.$sec_txt$),
    ('447', 'S4_REPOSE', '41e27a236b53a914a10392ba2d631bba', '8f003f3702b80895831242c7a191328f', 1,
     $sec_txt$Pressez ou vissez le nouveau <strong>roulement de roue</strong> dans son logement en poussant <em>uniquement sur la bague extérieure</em> (jamais sur la bague intérieure pour un roulement à presser), jusqu'à venue en butée franche sans jeu résiduel.$sec_txt$,
     $sec_txt$Mettez en place le nouveau <strong>roulement de roue</strong>, pressé ou vissé selon le modèle. Pour la dépose et la pose à la presse, faites utiliser en atelier les appuis et l'outillage prévus pour ce montage. À la pose, appliquez l'effort sur la bague à emmancher, sans le transmettre par les billes ou les rouleaux. Ne frappez pas le roulement au marteau.$sec_txt$),
    ('447', 'S4_REPOSE', '41e27a236b53a914a10392ba2d631bba', '8f003f3702b80895831242c7a191328f', 2,
     $sec_txt$<li>Contrôlez l'état de la <strong>rotule de suspension</strong> et du <strong>demi-arbre de transmission</strong> accessibles lors de la dépose : remplacez toute rotule présentant du jeu et tout soufflet de transmission fendu ou desserré.</li>$sec_txt$,
     $sec_txt$<li>Tant que les pièces sont accessibles et soutenues, faites examiner en atelier la <strong>rotule de suspension</strong>, le <strong>demi-arbre de transmission</strong> et son soufflet. En cas de jeu suspect, de soufflet fendu ou desserré, faites effectuer les contrôles et les réparations nécessaires selon la procédure du constructeur avant de poursuivre le remontage.</li>
<li>Faites remettre en place tous les éléments déposés de la direction, de la suspension et de la transmission, y compris le porte-fusée, le bras, les rotules et le cardan, dans l'ordre prescrit pour le véhicule. Faites contrôler chaque fixation, son serrage et son verrouillage selon la procédure du constructeur. Ne déplacez pas la voiture tant que la direction, la suspension, la transmission, les freins et les roues n'ont pas été remontés et contrôlés.</li>$sec_txt$),
    ('650b1a61-5d29-414b-a0cc-4cb379470be5', 'S5', '779868f25368d7eaee0ab892ee4ea208', '922423d8e2572cac6e44ee287c3f8d8b', 1,
     $sec_txt$utiliser un tube d'appui diamétré sur la bague extérieure et une presse hydraulique uniquement$sec_txt$,
     $sec_txt$Pour la dépose et la pose à la presse, faites utiliser en atelier les appuis et l'outillage prévus pour ce montage. À la pose, appliquez l'effort sur la bague à emmancher, sans le transmettre par les billes ou les rouleaux. Ne frappez pas le roulement au marteau.$sec_txt$),
    ('454d8346-341a-4201-8d04-ce0eac666b5b', 'S6', '3fd2e7e7293923c4e51f5d69bdda4089', 'c73c2d9de86d301640c2e4d520c54773', 1,
     $sec_txt$<li>Si tout est bon, rouler$sec_txt$,
     $sec_txt$<li>Ne déplacez pas la voiture tant que la direction, la suspension, la transmission, les freins et les roues n'ont pas été remontés et contrôlés.</li>
<li>Si tout est bon, rouler$sec_txt$),
    ('454d8346-341a-4201-8d04-ce0eac666b5b', 'S6', '3fd2e7e7293923c4e51f5d69bdda4089', 'c73c2d9de86d301640c2e4d520c54773', 2,
     $sec_txt$En cas de bruit, de jeu ou de vibration, arrêtez-vous et faites contrôler la roue avant de continuer$sec_txt$,
     $sec_txt$En cas de bruit, de jeu ou de vibration, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.$sec_txt$),
    ('454d8346-341a-4201-8d04-ce0eac666b5b', 'S6', '3fd2e7e7293923c4e51f5d69bdda4089', 'c73c2d9de86d301640c2e4d520c54773', 3,
     $sec_txt$Si un grondement persiste après remplacement, vérifiez que le roulement est correctement pressé en butée (pas de biais) et que l'écrou de moyeu est au couple exact. Un bruit de roulement peut aussi provenir du côté opposé — toujours confirmer le côté défaillant avant toute intervention.$sec_txt$,
     $sec_txt$Si le grondement persiste, ne repartez pas. Faites contrôler en atelier le côté en cause, le montage et le serrage du moyeu.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_roulement_roue_danger_48) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '655' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_roulement_roue_danger_48 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_roulement_roue_danger_48 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_roulement_roue_danger_48 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '655' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_roulement_roue_danger_48 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_roulement_roue_danger_48 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '655' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_roulement_roue_danger_48 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_roulement_roue_danger_48$;
