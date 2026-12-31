-- =============================================================================
-- Plaquette de frein : textes de la page conseils, page complète
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_gamme_conseil (sgc_content), gamme 402, huit parties.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE  : clé, gamme, partie et md5 du texte de chaque ligne.
--          Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261231_seo_r3_plaquette_de_frein_page_complete.down.sql, à la main.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $r3_402_complete$
DECLARE
  v_avant integer;
  v_apres integer;
  v_rows  integer;
BEGIN
  CREATE TEMP TABLE r3_402_complete (id text PRIMARY KEY, section text, md5_avant text, md5_apres text, texte text) ON COMMIT DROP;
  INSERT INTO r3_402_complete (id, section, md5_avant, md5_apres, texte) VALUES
    ('294', 'S2', '477d655c8c240db46c73ab3d5becbb14', '92de43f1678bfd45b59d8a51ae14becf',
     $t402$<p>Changez les plaquettes dès qu'il reste moins de 3 mm de garniture. Si le constructeur demande de les changer plus tôt, suivez sa limite.</p>
<p>Aucun kilométrage ne garantit que les plaquettes sont encore utilisables. Comme ordre de grandeur, les plaquettes avant se changent souvent entre 30 000 et 40 000 km, parfois avant 25 000 km. Celles de l'arrière durent souvent plus longtemps, mais ce n'est pas garanti.</p>
<p>Faites contrôler les plaquettes des deux essieux à chaque entretien, et plus souvent en ville, en montagne, en conduite sportive ou lors de freinages répétés.</p>
<p>Entre deux contrôles, dès le premier signe du tableau ci-dessous, faites vérifier les freins sans attendre.</p>$t402$),
    ('291', 'S3', 'df183a85d0cf1d372ab889c65b9c4c72', '27aa8ea08d06a84d167f0c47ce039be6',
     $t402$<p>Les plaquettes doivent être prévues pour la marque et le modèle de votre voiture.</p>

<h4>Critères de choix</h4>
<ul>
  <li><strong>Essieu</strong> — avant ou arrière, avec un jeu complet pour ses deux roues</li>
  <li><strong>Référence</strong> — celle du constructeur ou son équivalence chez le fabricant des plaquettes</li>
  <li><strong>Homologation</strong> — ECE R90, obligatoire en Europe</li>
  <li><strong>Témoin d'usure</strong> — regardez si votre voiture demande des plaquettes avec un capteur</li>
  <li><strong>Accessoires</strong> — préférez un jeu livré avec ses ressorts et ses clips</li>
  <li><strong>Prix</strong> — il dépend du véhicule, de l'essieu, de la garniture et de la marque ; il s'affiche sur la page des <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> une fois le véhicule choisi</li>
</ul>

<h4>Types de garniture</h4>
<ul>
  <li><strong>Organique</strong> — douce et silencieuse, pour les trajets de tous les jours ; elle s'use plus vite</li>
  <li><strong>Semi-métallique</strong> — elle supporte mieux la forte chaleur, avec une charge lourde ou une conduite soutenue</li>
  <li><strong>Céramique</strong> — un freinage silencieux et peu de poussière ; elle coûte souvent plus cher</li>
</ul>$t402$),
    ('295', 'S4_DEPOSE', 'e9e1edc0cfa1e37f15ad28c44a21c94c', '5af5097d941d17efa472dd1cefbfb8e8',
     $t402$<p>Une erreur peut rendre les freins totalement inefficaces. Au moindre doute, confiez le travail à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, un crochet pour l'étrier, un repousse-piston, une clé dynamométrique et les couples de serrage du constructeur.</p>
<p><b>Tant que les freins sont démontés :</b> selon Brembo, n'appuyez jamais sur la pédale de frein et ne serrez pas le frein de stationnement.</p>
<p><b>Pendant tout le travail :</b> ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol, selon la notice. Faites-le avant toute commande qui peut desserrer le frein de stationnement.</li>
  <li>Selon Oreca, laissez refroidir la voiture avant de commencer.</li>
  <li>Si le frein de stationnement est électrique, vérifiez d'abord comment le mettre hors service, puis le remettre en service, sur ce montage. La voiture doit être immobilisée et calée. Suivez les étapes dans l'ordre prévu par le constructeur. Sans cette procédure ou l'outillage prescrit, confiez le travail à un professionnel.</li>
  <li>Desserrez un peu les écrous de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez la roue. Selon Brembo, certaines pièces ont des bords coupants.</li>
  <li>Travaillez un côté à la fois : l'autre côté sert de modèle.</li>
  <li>Débranchez le témoin d'usure, s'il y en a un, avant de sortir l'étrier.</li>
  <li>Notez la place et le sens des plaquettes, des ressorts et des clips. Retirez les ressorts doucement : ils sont sous tension et peuvent blesser.</li>
  <li>Démontez les vis de l'étrier sans débrancher le flexible. Un circuit ouvert doit être purgé pour en chasser l'air.</li>
  <li>Suspendez aussitôt l'étrier avec un crochet, sans mettre le flexible en tension. Ne le laissez jamais pendre au flexible, qui peut s'abîmer.</li>
  <li>Retirez les anciennes plaquettes et comparez leur usure. Une usure inégale peut venir de l'étrier ou de ses guides : faites-les contrôler avant de monter des plaquettes neuves.</li>
</ol>$t402$),
    ('296', 'S4_REPOSE', '2770a1652c22819f23da7221aae0365f', '294ef9669aa3e67aac104357399aab01',
     $t402$<p>Vérifiez d'abord que les plaquettes neuves sont bien celles de votre voiture et du bon essieu.</p>
<ol>
  <li>Contrôlez les disques. Remplacez les deux disques de l'essieu si l'un d'eux est fissuré, profondément rayé ou plus mince que le minimum gravé dessus. Selon Brembo, des taches sombres ou bleues demandent aussi un remplacement.</li>
  <li>Regardez le soufflet du piston et le flexible, et vérifiez que l'étrier glisse librement sur ses guides. Remplacez toute pièce déchirée, craquelée ou gonflée.</li>
  <li>Nettoyez l'étrier et les portées des plaquettes comme le demande la notice de la pièce.</li>
  <li>Ouvrez le réservoir de liquide de frein et surveillez le niveau : il monte quand le piston recule. Retirez un peu de liquide avant qu'il déborde.</li>
  <li>Évitez tout contact de ce liquide avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez tout de suite à grande eau et voyez un médecin. Si du liquide tombe sur la peinture, lavez aussitôt à l'eau : il abîme la peinture.</li>
  <li>Repoussez le piston lentement avec un repousse-piston. Selon ATE, cet outil évite d'abîmer le piston ou son joint : n'utilisez pas de pince. À l'arrière, certains pistons se poussent et d'autres se vissent : utilisez l'outil et le mouvement prévus pour cet étrier. Selon Brembo, sur un étrier à plusieurs pistons, reculer un piston peut faire sortir les autres : surveillez-les tous.</li>
  <li>Montez les ressorts et les clips neufs à la même place que les anciens.</li>
  <li>Montez les plaquettes, garniture contre le disque. Respectez la flèche ou le sens noté au démontage. Elles doivent bouger librement dans leur logement.</li>
  <li>Ne mettez jamais de graisse sur la garniture ni sur le disque : la voiture peut mal freiner. Remplacez les plaquettes tachées. Ailleurs, graissez seulement les points indiqués par le fabricant.</li>
  <li>Remontez l'étrier sans tordre ni tendre le flexible. Remplacez les vis autobloquantes par des vis neuves, puis serrez au couple donné par le constructeur, avec une clé dynamométrique.</li>
  <li>Rebranchez le témoin d'usure, s'il y en a un. Remplacez-le s'il est usé ou abîmé.</li>
  <li>Vérifiez que les vis de l'étrier sont en place et serrées, puis refaites tout le travail sur l'autre roue de l'essieu.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les écrous au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses écrous sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Avant de démarrer le moteur, appuyez plusieurs fois sur la pédale jusqu'à ce qu'elle devienne ferme. Selon ATE, sans cela, le premier freinage ne marche pas.</li>
</ol>$t402$),
    ('b0f760c7-7d42-45f4-8148-3b87fdccec48', 'S6', '8372d128d2ec0d8461980abc52bda7e4', '7f78a7d39381485d89e47c4a57d98d50',
     $t402$<p>Faites les premiers contrôles à l'arrêt, avant de reprendre la route.</p><ul><li><b>Pédale</b> : elle doit rester ferme. Si elle est molle ou change sous le pied, ne roulez pas et faites contrôler les freins : il peut y avoir une fuite ou de l'air dans le circuit.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. Complétez seulement avec du liquide neuf prévu pour la voiture. Selon Brembo, un mauvais niveau peut faire fuir le liquide et affaiblir le freinage. Ce liquide absorbe l'humidité avec le temps et peut perdre en efficacité : faites-le contrôler aussi.</li><li><b>Fuites</b> : regardez l'étrier, les flexibles et les raccords. S'il y a une trace humide, ne roulez pas.</li><li><b>Feux stop</b> : selon Brembo, vérifiez qu'ils s'allument quand vous appuyez sur la pédale. S'ils restent éteints, ne roulez pas.</li><li><b>Frein de stationnement électrique</b> : avant de déplacer la voiture, vérifiez que la remise en service et les contrôles prescrits pour ce montage sont terminés. Si ce frein ne fonctionne pas normalement ou si un défaut persiste, ne roulez pas et faites intervenir un professionnel.</li><li><b>Premier essai</b> : roulez à basse vitesse sur une route dégagée et freinez doucement. Il ne doit y avoir ni bruit métallique ni vibration.</li><li><b>Voiture qui tire d'un côté</b> : ne continuez pas à rouler et faites contrôler l'étrier et les plaquettes.</li><li><b>Premières centaines de kilomètres</b> : les plaquettes neuves freinent un peu moins bien au début. Suivez les consignes de rodage du constructeur et du fabricant des plaquettes. Gardez plus de distance et évitez les freinages brusques inutiles. En cas d'urgence, freinez aussi fort que nécessaire.</li><li><b>Écrous de roue</b> : contrôlez à nouveau leur serrage après les premiers kilomètres, au couple du constructeur.</li></ul>$t402$),
    ('conseil-402-S_GARAGE-1772763764726', 'S_GARAGE', '40ee734b30285107a23e06e546260ecd', '68ea86beb2c727bc3739614d6456d393',
     $t402$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- le frein de stationnement est électrique et vous n'avez pas la procédure du constructeur ou l'outillage prescrit<br>- le piston reste bloqué ou porte de la rouille<br>- l'étrier fuit ou un soufflet est déchiré<br>- la pédale reste molle après le remontage<br>- la voiture tire d'un côté ou les freins font encore du bruit après le remontage<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$t402$),
    ('conseil-402-S2_DIAG-1772763764725', 'S2_DIAG', 'c28b81d5b2434c2cf93ffecda01c1b21', '204e35aba7994b06ec3dbb80e691c9fd',
     $t402$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Voyant d'usure allumé au tableau de bord</td><td>Garniture usée jusqu'au capteur</td><td>Remplacer les plaquettes des deux roues de l'essieu</td></tr><tr><td>Grincement ou crissement métallique au freinage</td><td>Garniture usée, ou disque usé ou déformé</td><td>Faire contrôler les plaquettes et les disques sans attendre</td></tr><tr><td>Freinage plus long</td><td>Garniture usée</td><td>S'arrêter en sécurité et faire dépanner la voiture</td></tr><tr><td>Pédale molle ou qui s'enfonce plus loin</td><td>Garniture usée, fuite de liquide ou air dans le circuit</td><td>Ne pas rouler et faire contrôler les freins</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Étrier bloqué ou usure différente entre les deux roues</td><td>Faire contrôler l'étrier avant de monter des plaquettes neuves</td></tr></tbody></table>$t402$),
    ('4213a26a-8aa2-4440-9228-c9b68ea84759', 'S8', '3cfcecf6f2f03fb812a5d79ff8206420', 'f3249685f8269122279b2d582275f8d8',
     $t402$<details><summary><b>Faut-il changer les 4 plaquettes en même temps ?</b></summary><p>Oui, sur un même essieu : le jeu complet sert aux deux roues, gauche et droite. L'avant et l'arrière peuvent se changer à des moments différents, selon leur usure.</p></details>

<details><summary><b>Combien de temps durent les plaquettes ?</b></summary><p>Aucun kilométrage ne garantit que les plaquettes sont encore utilisables. Comme ordre de grandeur, celles de l'avant se changent souvent entre 30 000 et 40 000 km, parfois avant 25 000 km. Celles de l'arrière durent souvent plus longtemps, mais ce n'est pas garanti. Cette durée varie avec la conduite, les trajets et la garniture. Faites contrôler les deux essieux sans attendre un nombre de kilomètres.</p></details>

<details><summary><b>Quel bruit font des plaquettes usées ?</b></summary><p>Un grincement ou un crissement métallique au freinage. Sur certaines plaquettes, c'est une languette qui frotte sur le disque pour prévenir de l'usure. Faites contrôler les freins sans attendre.</p></details>

<details><summary><b>Est-il dangereux de rouler avec des plaquettes usées ?</b></summary><p>Oui. La voiture met plus de temps à s'arrêter et un accident grave est possible. Les plaquettes usées peuvent aussi rayer ou déformer les disques.</p></details>

<details><summary><b>Quels signes surveiller sans démonter la roue ?</b></summary><p>Si la jante est ajourée, vous pouvez voir l'étrier et parfois la garniture. Ce coup d'œil ne remplace pas une mesure : faites mesurer les deux plaquettes de chaque roue de l'essieu, côté intérieur et côté extérieur. Surveillez aussi un voyant allumé, un bruit métallique, un freinage plus long. Ces signes ne donnent pas l'épaisseur de la garniture. Le niveau du liquide de frein baisse aussi un peu quand les plaquettes s'usent ; s'il est très bas, une fuite est possible. Si vous soupçonnez une fuite ou si la voiture freine moins bien, arrêtez-vous en sécurité et faites-la dépanner.</p></details>

<details><summary><b>Faut-il changer les disques avec les plaquettes ?</b></summary><p>Pas toujours. Un disque assez épais et sans défaut peut rester en place. Sous son épaisseur minimale, il se remplace avec les plaquettes.</p></details>

<details><summary><b>Pourquoi des plaquettes neuves grincent-elles ?</b></summary><p>Des plaquettes ou des accessoires mal montés font du bruit. Un disque usé ou déformé peut aussi grincer. Faites contrôler le montage et les disques.</p></details>

<details><summary><b>Peut-on changer ses plaquettes soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, car une erreur touche directement le freinage. Sans l'outillage ou au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Qu'est-ce que la norme ECE R90 pour les plaquettes de frein ?</b></summary><p>C'est l'homologation des plaquettes de remplacement. Elle est obligatoire en Europe : choisissez un jeu qui la porte.</p></details>$t402$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_pg_id::text = '402' FOR UPDATE;
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM r3_402_complete t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '402' AND c.sgc_section_type::text = t.section;
  IF v_apres = 8 THEN
    RAISE NOTICE 'r3_402_complete : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> 8 THEN
    RAISE EXCEPTION 'r3_402_complete : % ligne(s) sur 8 au texte attendu ; rien n''est écrit', v_avant;
  END IF;

  UPDATE public.__seo_gamme_conseil c SET sgc_content = t.texte
    FROM r3_402_complete t WHERE c.sgc_id::text = t.id AND c.sgc_pg_id::text = '402';

  -- Relecture : un déclencheur de la base peut réécrire des accents.
  SELECT count(*) INTO v_rows FROM r3_402_complete t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '402'
   WHERE md5(c.sgc_content) = t.md5_apres;
  IF v_rows <> 8 THEN
    RAISE EXCEPTION 'r3_402_complete : % ligne(s) sur 8 relues conformes ; rien n''est écrit', v_rows;
  END IF;
END
$r3_402_complete$;
