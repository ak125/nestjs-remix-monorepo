-- =============================================================================
-- Migration : cylindre de roue, texte servi de la page conseils R3 corrigé (mandat OG)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil, gamme 277, 12 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_description. Titre Google inchangé.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : remontage qui faisait appuyer sur la pédale avant de rebrancher la conduite de frein,
--    cales absentes, diagnostic sans cause ni accents, chiffres sans deux sources, disque, étrier et
--    plaquette cités pour un frein à tambour, marques qui ne sont pas en vente.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Brembo »).
-- ORDRE : la ligne S3 est acceptée telle qu'elle est avant ou après la migration
--    20261226 du mandat OC (guide d'achat sans lien). Aucun autre état.
--    La ligne S2_DIAG est acceptée avec ou sans les accents que le déclencheur lui ajoute.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_cylindre_de_roue_texte_corrige_mandat_og.down.sql, à la main.

DO $og_cylindre_r3$
DECLARE
  v_total  constant integer := 12;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE og_cylindre_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO og_cylindre_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('205', '277', 'S1', 'fb4bc189ce0cf30bb81ad5c5cb3932c3', NULL, 'cc7703520236b9bcd1918f6ac2701ed0',
     'Rôle et fonctionnement du cylindre de roue :',
     $og_txt$<p>Le cylindre de roue est la pièce qui écarte les mâchoires dans un frein à tambour, le plus souvent à l'arrière de la voiture. Quand vous appuyez sur la pédale, le liquide de frein pousse ses pistons. Ils écartent les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>, qui appuient contre l'intérieur du <a href="/pieces/tambour-de-frein-123.html">tambour</a>, et la roue ralentit.</p>
<p>Le liquide arrive par les conduites et les <a href="/pieces/flexible-de-frein-83.html">flexibles de frein</a>. Des joints en caoutchouc le gardent à l'intérieur du cylindre. Quand vous relâchez la pédale, des ressorts ramènent les mâchoires et les pistons reculent.</p>
<p>Certains cylindres ont un régulateur de pression intégré, aussi appelé compensateur. Si votre voiture en est équipée, montez le même type de cylindre.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/cylindre-de-roue">définition du cylindre de roue</a>.</p>$og_txt$),
    ('207', '277', 'S2', '096cb83ea7f15c24049c2196de291c06', NULL, '42baffb4cab7534c0e7f9dbf07ee2c5b',
     'Quand changer le cylindre de roue :',
     $og_txt$<p>Un cylindre de roue se change dès qu'il fuit ou que ses pistons se bloquent. Agissez avant la panne : une fuite affaiblit le freinage et peut aller jusqu'à le supprimer.</p>
<p>Ces signes doivent vous alerter : un niveau de liquide de frein qui baisse vite, une pédale molle ou qui descend plus bas, une trace humide près d'une roue arrière, une voiture qui tire d'un côté au freinage.</p>
<p>Selon ATE, le liquide peut rester caché dans le tambour : aucune trace ne se voit alors de l'extérieur. Faites donc contrôler les cylindres à chaque changement de mâchoires.</p>
<p>Ne roulez pas avec une fuite, une pédale molle ou un niveau sous le repère MIN. Selon ATE, si le voyant rouge de frein s'allume en roulant, arrêtez-vous et ne reprenez pas la route.</p>$og_txt$),
    ('conseil-277-S2_DIAG-1775149363664', '277', 'S2_DIAG', '1c54c3d07ed0fd950fb7807e8695a1c4', 'c3a7b3d634f3e5a472dae6019d6652be', '79da306a40c72a2271aab663ce8315c5',
     'Diagnostic rapide du cylindre de roue :',
     $og_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Niveau de liquide de frein qui baisse vite</td><td>Fuite dans le circuit de freinage</td><td>Ne pas rouler et faire chercher la fuite. Rajouter du liquide ne la répare pas</td></tr><tr><td>Pédale molle, ou qui descend plus bas</td><td>Fuite de liquide, ou air dans le circuit</td><td>Ne pas rouler et faire contrôler les freins</td></tr><tr><td>Trace ou odeur de liquide de frein près d'une roue arrière</td><td>Fuite au cylindre de roue, au flexible ou à un raccord</td><td>Ne pas rouler et faire chercher la fuite</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Piston bloqué, ou garniture salie par une fuite</td><td>Faire contrôler les deux roues de l'essieu avant de reprendre la route</td></tr><tr><td>Roue arrière qui se bloque</td><td>Pièce cassée ou bloquée dans le tambour</td><td>Selon ZF, la voiture peut déraper : ne plus rouler et faire contrôler le frein</td></tr><tr><td>Bruit métallique à l'arrière au freinage</td><td>Garniture usée ou ressort fatigué</td><td>Faire contrôler les freins sans attendre</td></tr><tr><td>Liquide dans le tambour ou sur les mâchoires, vu au démontage</td><td>Cylindre de roue qui fuit</td><td>Changer le cylindre et les mâchoires salies, puis nettoyer le tambour</td></tr><tr><td>Mâchoires plus usées d'un côté, vu au démontage</td><td>Piston bloqué, ou mauvais réglage</td><td>Contrôler les cylindres et le réglage des deux roues</td></tr></tbody></table>$og_txt$),
    ('926ba038-bcfe-47ba-95a2-8fbaa59bd1f4', '277', 'S3', '8ac808ac66b16b10701583e6d459dee6', '0c6382fd9df52dca892667d3b073474c', '40dc392114161d1e3fb758c9069dab55',
     'Comment choisir votre cylindre de roue :',
     $og_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : le cylindre doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Système de frein</b> : votre voiture doit avoir des freins à tambour à l'arrière.</li>
<li><b>Diamètre du piston</b> : il doit être le même que celui du cylindre d'origine. Trop grand ou trop petit, il change la force du freinage.</li>
<li><b>Régulateur de pression</b> : si votre cylindre en a un intégré, reprenez le même type.</li>
<li><b>Raccord</b> : le filetage du cylindre doit correspondre à celui de la conduite de frein.</li>
<li><b>Quantité</b> : mieux vaut changer les cylindres des deux roues, gauche et droite.</li>
<li><b>Qualité</b> : c'est une pièce de sécurité. Choisissez une pièce de qualité d'origine, jamais une pièce sans marque.</li>
<li><b>Liquide de frein</b> : prévoyez du liquide neuf, du type demandé par le constructeur : la purge est obligatoire.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>.</p>$og_txt$),
    ('208', '277', 'S4_DEPOSE', 'efaf5a5bdf3980b640895f234ad75a26', NULL, 'baf406f553bab77fc142e887620bc7d2',
     'Démontage du cylindre de roue :',
     $og_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, une clé dynamométrique, une clé adaptée au raccord, les outils pour le tambour et les ressorts, un récipient, du papier absorbant, de l'eau, le matériel de purge, le nettoyant demandé par le fabricant et du liquide de frein neuf du type demandé par le constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein quand un tambour est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive. Évitez tout contact du liquide de frein avec la peau et les yeux.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Garez la voiture sur un sol plat et stable, puis calez les roues avant. Le frein à main sera relâché : il ne retiendra plus la voiture.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez les roues arrière.</li>
  <li>Vérifiez que les cales tiennent bien, puis relâchez complètement le frein à main.</li>
  <li>Démontez un seul côté à la fois. Selon Brembo, l'autre côté, encore monté, sert de modèle pour le remontage.</li>
  <li>Retirez les vis qui tiennent le tambour, s'il y en a, puis démontez-le sans forcer, avec l'outil et la méthode du constructeur. Sur certaines voitures, il contient le roulement de roue.</li>
  <li>Si le tambour reste bloqué, ne frappez jamais en son centre. Le système de rattrapage peut retenir les mâchoires : ramenez-le en position de départ avec la méthode du constructeur, ou appelez un professionnel.</li>
  <li>S'il y a du liquide, regardez d'où il vient : du cylindre, du raccord ou de la conduite.</li>
  <li>Prenez une photo, puis notez la place des mâchoires, des ressorts, des leviers et du câble.</li>
  <li>Démontez les ressorts avec l'outil adapté : ils sont tendus.</li>
  <li>Retirez les mâchoires et décrochez le câble du frein à main, dans l'ordre donné par le fabricant. Nos <a href="/blog-pieces-auto/conseils/machoires-de-frein">conseils sur les mâchoires de frein</a> détaillent ce travail.</li>
  <li>Placez du papier absorbant et un récipient sous le raccord, puis dévissez-le du cylindre. Selon Brembo, la conduite ne doit être ni abîmée ni déformée.</li>
  <li>Fermez aussitôt la conduite avec la méthode du constructeur, pour que le bocal de liquide ne se vide pas. Selon Delphi, ne mettez jamais de pince sur le flexible : écrasé, il peut se boucher ou fuir.</li>
  <li>Essuyez tout de suite le liquide qui coule, puis rincez à l'eau : il abîme la peinture. Selon Kia, en cas de projection dans les yeux, rincez aussitôt à grande eau et voyez un médecin.</li>
  <li>Retirez les vis ou l'agrafe qui tiennent le cylindre, puis sortez-le de son support.</li>
  <li>Nettoyez le support et le tambour avec le produit demandé par le fabricant, sans soulever de poussière. Il ne doit rester ni rouille ni liquide à la place du cylindre neuf.</li>
  <li>Contrôlez les mâchoires. Remplacez-les si elles sont usées, abîmées ou salies par du liquide. Selon ZF, sous 2 mm de garniture, il faut les remplacer sans délai.</li>
  <li>Contrôlez le tambour. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus.</li>
</ol>$og_txt$),
    ('209', '277', 'S4_REPOSE', '7da28bc7aaab3f80b6498f66a6252f6a', NULL, '96917b13f3209698610f4f7ed211a293',
     'Remontage du cylindre de roue : procédure complète',
     $og_txt$<p>Ne remontez pas les mâchoires tant qu'une fuite n'est pas réparée. Une garniture salie par du liquide de frein freine mal : elle se remplace.</p>
<ol>
  <li>Comparez le cylindre neuf avec l'ancien : forme, fixations, filetage du raccord et diamètre du piston.</li>
  <li>Gardez le cylindre propre. Ne mettez jamais d'huile ni de graisse minérale dessus : elles font gonfler ses joints en caoutchouc.</li>
  <li>Placez le cylindre sur son support, puis serrez ses vis au couple donné par le constructeur. Selon Brembo, montez un joint neuf entre le cylindre et le support.</li>
  <li>Contrôlez la conduite et le filetage du raccord. Une conduite rouillée ou un filetage abîmé peut fuir : remplacez la pièce avant de continuer.</li>
  <li>Retirez ce qui ferme la conduite et rebranchez-la sur le cylindre. Serrez son raccord peu à peu, au couple donné par le constructeur.</li>
  <li>Contrôlez le <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main</a>. Remplacez-le s'il est bloqué ou abîmé.</li>
  <li>Raccrochez le câble, placez les mâchoires, puis remettez les ressorts dans l'ordre donné par le fabricant. Ne mettez pas de graisse sur les garnitures.</li>
  <li>Vérifiez que les extrémités des mâchoires sont bien en place. Selon Brembo, un côté se pose sur le cylindre de roue et l'autre sur la butée du support.</li>
  <li>Vérifiez le système de rattrapage, puis réglez l'écart entre les mâchoires et le tambour avec la méthode du constructeur.</li>
  <li>Remontez le tambour sans forcer. S'il ne rentre pas, réduisez d'abord le réglage des mâchoires.</li>
  <li>Faites les mêmes gestes sur l'autre roue du même essieu. Les deux tambours doivent être remontés avant la purge.</li>
  <li><b>Purgez le circuit : c'est obligatoire.</b> Commencez en général par la roue la plus éloignée du maître-cylindre, mais suivez d'abord l'ordre du constructeur. Avec l'ABS ou l'ESP, un outil de diagnostic peut être nécessaire.</li>
  <li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>
  <li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal. Ne jetez pas le liquide usagé dans la nature.</li>
  <li>Appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle reste molle, refaites la purge et ne roulez pas.</li>
  <li>Réglez le frein à main avec la méthode du constructeur. Une fois le frein relâché, chaque roue doit tourner librement.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
</ol>$og_txt$),
    ('26f5082f-8b92-4e6b-a114-2afabf1f9ab9', '277', 'S5', 'c6060645fa2e39db717b2222b52a0a80', NULL, '1fdac7870d57213b6d94fa406b82ac87',
     'Erreurs à éviter avec le cylindre de roue :',
     $og_txt$<ol>
  <li><strong>Oublier la purge</strong> — l'air entré dans le circuit rend la pédale molle et le freinage dangereux → purger le circuit après chaque ouverture</li>
  <li><strong>Appuyer sur la pédale trop tôt</strong> — selon Brembo, il ne faut pas l'enfoncer pendant le travail → attendre que la conduite, les mâchoires et les tambours soient remontés</li>
  <li><strong>Laisser le bocal se vider pendant la purge</strong> — de l'air rentre dans le circuit → surveiller le niveau et rajouter du liquide neuf</li>
  <li><strong>Garder des mâchoires salies</strong> — une garniture mouillée par le liquide de frein freine mal → la changer en même temps que le cylindre</li>
  <li><strong>Remettre des mâchoires ou des ressorts usés</strong> — le freinage reste faible ou inégal → les contrôler pendant que le tambour est démonté, et les changer s'il le faut</li>
  <li><strong>Changer un seul côté</strong> — la voiture peut tirer d'un côté au freinage → changer les cylindres des deux roues de l'essieu</li>
  <li><strong>Choisir un mauvais diamètre de piston</strong> — la force du freinage change et la voiture peut freiner de façon inégale → vérifier le marquage du cylindre d'origine ou la référence du constructeur</li>
  <li><strong>Remonter un tambour sale</strong> — le liquide resté dedans salit les mâchoires neuves → le nettoyer avec le produit demandé par le fabricant</li>
  <li><strong>Serrer un raccord abîmé</strong> — il peut fuir quand vous freinez → contrôler le filetage, puis serrer au couple du constructeur</li>
  <li><strong>Prendre un liquide déjà ouvert ou d'un autre type</strong> — le freinage peut devenir moins sûr → utiliser du liquide neuf, du type demandé par le constructeur</li>
</ol>$og_txt$),
    ('conseil-277-S_GARAGE-1772764815521', '277', 'S_GARAGE', 'bd2ec9b30310c6197ddb699c5b089d7d', NULL, '60c3032d83924fa9b87359c2d1ecdfc1',
     'Quand confier le remplacement du cylindre de roue à un professionnel :',
     $og_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le tambour reste bloqué<br>- vous ne trouvez pas d'où vient la fuite<br>- la conduite de frein est rouillée, ou son raccord ne se dévisse pas<br>- vous n'avez pas le matériel pour purger le circuit<br>- votre voiture demande un outil de diagnostic pour la purge<br>- le frein de stationnement est électrique<br>- la pédale reste molle après la purge<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$og_txt$),
    ('c2c292d5-f611-42f3-9193-390e4196a096', '277', 'S6', '8c03eb8ea147af6decb1569f3767a83e', NULL, 'ef8891163e1914bbf235500acef2a1e1',
     'Vérifications après remplacement du cylindre de roue',
     $og_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et le rester. Si elle est molle ou s'enfonce, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Fuites</b> : moteur en marche et frein à main serré, appuyez fort sur la pédale, puis regardez autour des raccords et derrière les roues arrière. S'il y a une trace humide, ne roulez pas.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, faites chercher la fuite avant de rouler.</li>
<li><b>Roues arrière</b> : frein à main relâché, elles doivent tourner librement.</li>
<li><b>Frein à main</b> : il doit tenir la voiture à l'arrêt. Le nombre de crans prévu est dans la notice du constructeur.</li>
<li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit.</li>
<li><b>Après l'essai</b> : arrêtez-vous et cherchez de nouveau une fuite près des roues arrière.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous et faites contrôler les freins si la pédale devient molle, si du liquide coule, si la voiture tire d'un côté, si une roue chauffe ou si le frein à main ne tient pas.</li>
</ul>$og_txt$),
    ('210', '277', 'S7', 'ce4a930544fd8e567619baf9078f954f', NULL, 'f3c7a55ed0ae21729eb46a74bd85ec0c',
     'Pièces à contrôler et à remplacer avec le cylindre de roue',
     $og_txt$<p>Le tambour est démonté et le circuit est ouvert : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Si le cylindre a fui, le liquide a pu les salir. Remplacez-les alors sur les deux roues : une garniture salie freine mal.</li>
<li><strong><a href="/pieces/tambour-de-frein-123.html">Tambour de frein</a></strong> : Nettoyez-le avant le remontage. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Il amène le liquide vers la roue. Remplacez-le s'il est craquelé, gonflé ou s'il fuit.</li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong> : Il se décroche avec les mâchoires. Remplacez-le s'il est bloqué ou abîmé.</li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong> : Si les mâchoires sont aussi à changer, il peut réunir les mâchoires, les cylindres et les accessoires. Vérifiez la liste avant l'achat.</li>
<li><strong><a href="/pieces/maitre-cylindre-de-frein-258.html">Maître-cylindre de frein</a></strong> : Si la pédale reste molle ou descend trop loin après la purge, ne roulez pas et faites-le contrôler.</li>
</ul>$og_txt$),
    ('e2533563-3f34-4723-a89c-ec5c31723559', '277', 'S8', 'da4a593914c934113ba8010d475b20e7', NULL, '86aa6b3640a3ad7b994c6ad2b9a183ea',
     'Questions fréquentes sur le cylindre de roue :',
     $og_txt$<details><summary><b>Comment savoir si un cylindre de roue fuit ou est mort ?</b></summary><p>Le niveau de liquide de frein baisse, la pédale devient molle, ou une trace humide se voit près d'une roue arrière. Si la voiture tire d'un côté au freinage, un piston est peut-être bloqué. Il faut démonter le tambour pour en être sûr : du liquide sur les mâchoires montre une fuite.</p></details>

<details><summary><b>Peut-on rouler avec un cylindre de roue qui fuit ?</b></summary><p>Non. Le freinage faiblit et peut disparaître, et le liquide peut salir les garnitures. Selon ATE, il faut faire remorquer la voiture.</p></details>

<details><summary><b>Faut-il changer les cylindres de roue des deux côtés ?</b></summary><p>Oui, mieux vaut changer les deux cylindres du même essieu. Le freinage reste ainsi égal à gauche et à droite.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé un cylindre de roue ?</b></summary><p>Oui, toujours. De l'air entre dans le circuit dès qu'il est ouvert, et la pédale devient molle. Purgez avec du liquide neuf, du type demandé par le constructeur.</p></details>

<details><summary><b>Faut-il changer les mâchoires en même temps que le cylindre de roue ?</b></summary><p>Oui, si elles sont usées, abîmées ou salies par du liquide de frein. Sinon, faites contrôler l'épaisseur de leur garniture et comparez-la avec la limite du constructeur.</p></details>

<details><summary><b>Cylindre de roue neuf ou kit de réparation ?</b></summary><p>Un cylindre qui fuit ou dont les pistons sont bloqués se remplace. N'utilisez pas de kit de réparation si l'intérieur du cylindre est rayé ou rouillé.</p></details>

<details><summary><b>Tous les combien changer les cylindres de roue ?</b></summary><p>Aucun nombre de kilomètres ne vaut pour toutes les voitures. Le cylindre se change dès qu'il fuit ou se bloque. Faites-le contrôler à chaque changement de mâchoires.</p></details>

<details><summary><b>Peut-on changer un cylindre de roue soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, bien équipée pour lever la voiture et purger le circuit. Au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Quel est le prix d'un cylindre de roue ?</b></summary><p>Il dépend du véhicule, du type de cylindre et de la marque. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre et la purge s'ajoutent.</p></details>$og_txt$),
    ('ec865ef0-1f2c-4a70-b20c-eab404f6c67b', '277', 'META', '262ca311728c6afcc4390f5ea8e959f0', NULL, '4c4a8cc6ff0e188713be2e07507d391d',
     'Consulter aussi nos conseils sur le frein arrière :',
     $og_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/machoires-de-frein">Changer les mâchoires de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/tambour-de-frein">Changer le tambour de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cable-de-frein-a-main">Changer le câble de frein à main</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.$og_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM og_cylindre_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 14 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM og_cylindre_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14 AND p.skp_pg_id = 277;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '2a06d4e11c96c07a3646f0ec99b22cf9' THEN
    RAISE NOTICE 'mandat OG cylindre_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'd931cdd67ace73eac8d765e9b8aeb497' THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'd931cdd67ace73eac8d765e9b8aeb497' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM og_cylindre_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM og_cylindre_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM og_cylindre_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM og_cylindre_r3)) THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Cylindre de roue : symptômes de fuite, changement et purge'::text,
           'meta_description', 'Niveau qui baisse, pédale molle, trace près d''une roue : reconnaître un cylindre de roue qui fuit, le changer des deux côtés et purger les freins.'::text)
   WHERE p.skp_id = 14 AND p.skp_pg_id = 277
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'd931cdd67ace73eac8d765e9b8aeb497';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14)
     OR '2a06d4e11c96c07a3646f0ec99b22cf9' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14) THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$og_cylindre_r3$;
