-- =============================================================================
-- Migration : roulement de roue, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 655, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_roulement_de_roue_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_roulement_de_roue_lecture_entiere$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_roulement_de_roue_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_roulement_de_roue_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('445', 'S2', 'db0279cb430e735bc047ef9a5fa45a90', '2519504309291f83039cbb899766da79', 1,
     $sec_txt$Effectuer des embardées légères à 60 km/h pour confirmer$sec_txt$,
     $sec_txt$Faites confirmer le côté en atelier : ne donnez pas de coups de volant sur la route$sec_txt$),
    ('445', 'S2', 'db0279cb430e735bc047ef9a5fa45a90', '2519504309291f83039cbb899766da79', 2,
     $sec_txt$Faire le test de virage sur route peu fréquentée à 50-60 km/h. La répartition droite/gauche confirme le côté à remplacer$sec_txt$,
     $sec_txt$Ne cherchez pas à provoquer le bruit en virage. Faites confirmer en atelier le côté à remplacer$sec_txt$),
    ('445', 'S2', 'db0279cb430e735bc047ef9a5fa45a90', '2519504309291f83039cbb899766da79', 3,
     $sec_txt$Lever la roue, la secouer dans les deux plans.$sec_txt$,
     $sec_txt$Voiture posée sur des chandelles et roues au sol calées, secouer la roue dans les deux plans.$sec_txt$),
    ('445', 'S2', 'db0279cb430e735bc047ef9a5fa45a90', '2519504309291f83039cbb899766da79', 4,
     $sec_txt$Contrôler la température du moyeu 10 min après roulage (comparer gauche/droit). Une différence marquée confirme le roulement défaillant — remplacement urgent$sec_txt$,
     $sec_txt$Arrêtez-vous et ne roulez plus. Ne touchez ni la roue ni le moyeu : ils peuvent brûler. Faites remorquer la voiture et contrôler la roue$sec_txt$),
    ('445', 'S2', 'db0279cb430e735bc047ef9a5fa45a90', '2519504309291f83039cbb899766da79', 5,
     $sec_txt$Faire tourner la roue à la main véhicule levé :$sec_txt$,
     $sec_txt$Voiture posée sur des chandelles et roues au sol calées, faire tourner la roue à la main :$sec_txt$),
    ('446', 'S4_DEPOSE', 'cc2cd454bb185d124364eec84ff0ae18', 'b2c1236ac48a5d7a1199eb854af1d6f1', 1,
     $sec_txt$<li>Lever et caler le véhicule. Déposer la roue du côté concerné.</li>$sec_txt$,
     $sec_txt$<li>Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul. Déposez la roue du côté concerné.</li>$sec_txt$),
    ('446', 'S4_DEPOSE', 'cc2cd454bb185d124364eec84ff0ae18', 'b2c1236ac48a5d7a1199eb854af1d6f1', 2,
     $sec_txt$Bloquer la roue avec un pied-de-biche si nécessaire.$sec_txt$,
     $sec_txt$Pour le débloquer, suivez la méthode du constructeur : un gros effort peut faire basculer une voiture levée. Au moindre doute, confiez ce travail à un atelier.$sec_txt$),
    ('447', 'S4_REPOSE', '67a692e2ff2f058998951fe77b84d172', '41e27a236b53a914a10392ba2d631bba', 1,
     $sec_txt$contamination du logement endommage le nouveau$sec_txt$,
     $sec_txt$contamination du logement abîme le nouveau$sec_txt$),
    ('447', 'S4_REPOSE', '67a692e2ff2f058998951fe77b84d172', '41e27a236b53a914a10392ba2d631bba', 2,
     $sec_txt$exact, typiquement entre <strong>180 et 280 N·m</strong> selon le véhicule (consulter la fiche technique)$sec_txt$,
     $sec_txt$exact, donné pour votre véhicule$sec_txt$),
    ('447', 'S4_REPOSE', '67a692e2ff2f058998951fe77b84d172', '41e27a236b53a914a10392ba2d631bba', 3,
     $sec_txt$Fraisez ou insérez la <strong>goupille de freinage</strong> de l'écrou si le système en dispose, pour bloquer tout desserrage en service.$sec_txt$,
     $sec_txt$Faites contrôler le montage, le jeu, le serrage et le verrouillage du moyeu selon la procédure du constructeur. Ne modifiez pas la goupille.$sec_txt$),
    ('447', 'S4_REPOSE', '67a692e2ff2f058998951fe77b84d172', '41e27a236b53a914a10392ba2d631bba', 4,
     $sec_txt$Remontez la roue et reposez le véhicule au sol. Effectuez un <strong>roulage de contrôle progressif</strong> : démarrez à 30 km/h, montez à 60 puis 90 km/h, en variant la charge latérale (légères embardées). Un roulement bien monté est silencieux à toutes les vitesses. Tout ronronnement résiduel ou vibration au volant impose un diagnostic immédiat avant de poursuivre.$sec_txt$,
     $sec_txt$Remontez la roue, puis faites dans l'ordre les contrôles de la rubrique suivante. Ne roulez pas avant de les avoir terminés.$sec_txt$),
    ('454d8346-341a-4201-8d04-ce0eac666b5b', 'S6', 'f5705b3ae3853ae9f7e49f87e211b8d0', '3fd2e7e7293923c4e51f5d69bdda4089', 1,
     $sec_txt$<h4>Contrôles statiques (véhicule au sol)</h4>
<ul>
<li>Serrer l'écrou de moyeu au couple constructeur (175-280 N·m selon le modèle — consulter la fiche technique)</li>
<li>Soulever la roue et la faire tourner librement à la main : la rotation doit être fluide, silencieuse, sans point dur ni résistance anormale</li>
<li>Secouer la roue à 12h-6h puis à 9h-3h : aucun jeu ne doit être perceptible — un jeu à 12h-6h indique un roulement usé, un jeu à 9h-3h oriente vers une rotule de direction</li>
<li>Vérifier que le voyant ABS s'éteint après démarrage (si roulement avec capteur intégré) — un voyant persistant indique un mauvais positionnement de la bague encodeur ou un capteur défaillant</li>
</ul>
<h4>Test routier progressif</h4>
<ul>
<li>Rouler à 30 km/h : pas de grondement sourd ni de ronronnement cyclique synchronisé avec la vitesse de rotation des roues</li>
<li>Rouler à 60 km/h et incliner légèrement le volant à gauche puis à droite : un roulement défaillant change de tonalité selon la charge latérale — la localisation du côté défaillant se confirme à ce stade</li>
<li>Accélérer jusqu'à 90 km/h : absence de vibration dans le plancher ou le volant</li>
<li>Freiner fermement depuis 70 km/h : pas de pulsation ni de tirage latéral</li>
</ul>
$sec_txt$,
     $sec_txt$<h4>Contrôles roue levée</h4>
<ul>
<li>Voiture posée sur des chandelles et roues au sol calées, moteur arrêté, faire tourner la roue librement à la main : la rotation doit être fluide, silencieuse, sans point dur ni résistance anormale</li>
<li>Secouer la roue à 12h-6h puis à 9h-3h : aucun jeu ne doit être perceptible. S'il y a du jeu, ne roulez pas et faites contrôler la roue</li>
<li>Faire contrôler le serrage de l'écrou de moyeu au couple et selon la méthode du constructeur</li>
</ul>
<h4>Contrôles voiture reposée sur ses roues</h4>
<ul>
<li>Reposer la voiture au sol et serrer les vis de roue au couple du constructeur</li>
<li>Appuyez plusieurs fois sur la pédale de frein, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas.</li>
<li>Une fois les contrôles terminés et la voiture reposée sur ses roues, faites vérifier le freinage et l'ABS avant de rouler. En cas de jeu, de bruit anormal ou de voyant persistant, ne roulez pas.</li>
</ul>
<h4>Premier trajet</h4>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ul>
<li>Si tout est bon, rouler à basse vitesse sur une route dégagée et freiner doucement</li>
<li>Ne donnez pas de coups de volant pour chercher un bruit</li>
<li>En cas de bruit, de jeu ou de vibration, arrêtez-vous et faites contrôler la roue avant de continuer</li>
</ul>
$sec_txt$),
    ('787fa1be-ba11-4433-bf5e-7c87c4ccc6f1', 'S8', '45f2831f2bc5dd495b7257d99595bfa9', '78a3bc5fdd6dc32c071e617be794f9bd', 1,
     $sec_txt$Un roulement qui commence à gronder peut encore fonctionner quelques milliers de km, mais le risque augmente de façon non linéaire avec le temps. Un roulement$sec_txt$,
     $sec_txt$Non, ne comptez pas sur un nombre de kilomètres. Un roulement$sec_txt$),
    ('787fa1be-ba11-4433-bf5e-7c87c4ccc6f1', 'S8', '45f2831f2bc5dd495b7257d99595bfa9', '78a3bc5fdd6dc32c071e617be794f9bd', 2,
     $sec_txt$Ne tardez pas à le remplacer, particulièrement si un <strong>jeu est détectable</strong> à la roue ou si le bruit s'est intensifié rapidement.$sec_txt$,
     $sec_txt$Faites-le contrôler sans attendre. S'il y a du <strong>jeu</strong>, un craquement ou une roue chaude, ne roulez plus et faites remorquer la voiture.$sec_txt$),
    ('650b1a61-5d29-414b-a0cc-4cb379470be5', 'S5', '9ffc65b61f07926ac525ea30f0f22599', '779868f25368d7eaee0ab892ee4ea208', 1,
     $sec_txt$serrer au couple constructeur (175-280 Nm selon modèle)$sec_txt$,
     $sec_txt$serrer au couple donné par le constructeur$sec_txt$),
    ('650b1a61-5d29-414b-a0cc-4cb379470be5', 'S5', '9ffc65b61f07926ac525ea30f0f22599', '779868f25368d7eaee0ab892ee4ea208', 2,
     $sec_txt$respecter scrupuleusement la procédure constructeur : serrer, relâcher d'un quart de tour, vérifier le jeu axial (0,02-0,05 mm au comparateur)$sec_txt$,
     $sec_txt$faire régler et contrôler le jeu selon la procédure et les valeurs du constructeur$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_roulement_de_roue_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '655' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_roulement_de_roue_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_roulement_de_roue_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_roulement_de_roue_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '655' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_roulement_de_roue_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_roulement_de_roue_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '655';
  END LOOP;
END
$sec_roulement_de_roue_lecture_entiere$;
