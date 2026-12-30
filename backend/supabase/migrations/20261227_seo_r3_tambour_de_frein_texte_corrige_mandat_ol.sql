-- =============================================================================
-- Migration : tambour de frein, texte servi de la page conseils R3 corrigé (mandat OL)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 123, 12 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : démontage sans cales, sans freins refroidis, sans consigne sur la pédale ; chiffres sans
--    deux sources ; phrase interne ; titre et description Google sans accents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Brembo »). Rapport du mandat OL.
-- ORDRE : seule, avant ou après la R1 et le grand titre. Départ : l'état relevé le 26 décembre 2026,
--    après les migrations des mandats OB (S7) et OI (S2_DIAG).
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_tambour_de_frein_texte_corrige_mandat_ol.down.sql, à la main.

DO $ol_tambour_r3$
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
  CREATE TEMP TABLE ol_tambour_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ol_tambour_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('118', '123', 'S1', '11a0dee612286064ad972c832b5aaeb1', 'e42b676e223d04537f31cc8673cef003',
     'Tambour de frein : à quoi sert-il et où se trouve-t-il ?',
     $ol_txt$<p>Le tambour de frein est une pièce ronde et creuse, fixée avec la roue, qui sert à la ralentir. On l'appelle aussi tambour de roue. Sur une voiture, il se trouve le plus souvent à l'arrière et tourne avec la roue.</p>
<p>Quand vous appuyez sur la pédale, le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> écarte les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>. Elles frottent contre l'intérieur du tambour, et la roue ralentit. Ce frottement fait chauffer le tambour. Sur beaucoup de voitures, le frein à tambour sert aussi au frein à main.</p>
<p>Deux montages existent. Certains tambours contiennent le <a href="/pieces/roulement-de-roue-655.html">roulement de roue</a>. Sur les autres, le roulement est une pièce à part.</p>
<p>Un frein à tambour et un frein à <a href="/pieces/disque-de-frein-82.html">disque</a> sont deux systèmes différents : leurs pièces ne s'échangent pas.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/tambour-de-frein">définition du tambour de frein</a>.</p>$ol_txt$),
    ('120', '123', 'S2', 'b859a56f0046398b239e3a30a86357d2', '8c8653d1e2a8eb5206cf96210f842130',
     'Quand changer le tambour de frein ?',
     $ol_txt$<p>Un tambour de frein se change quand il dépasse le diamètre maximal marqué dessus, ou quand il est abîmé. À chaque freinage, les mâchoires enlèvent un peu de métal : l'intérieur du tambour s'élargit avec le temps.</p>
<p>Changez-le aussi s'il a des rayures profondes, de la rouille à l'intérieur, une fissure ou une déformation.</p>
<p>Ces signes doivent vous alerter : un bruit à l'arrière au freinage, des à-coups dans la pédale, une pédale qui descend plus bas, une voiture qui tire d'un côté ou un frein à main moins ferme. Un même signe peut avoir plusieurs causes : seul un contrôle, tambour démonté, le confirme.</p>
<p>Si vous tardez, le freinage peut devenir moins efficace. Faites contrôler les tambours au rythme donné par le constructeur, et à chaque changement de mâchoires.</p>$ol_txt$),
    ('conseil-123-S2_DIAG-1774724197307', '123', 'S2_DIAG', '4192010b68d32e274805c01dad625edb', 'b230450a9ac214830e36a257f4ac615f',
     'Diagnostic rapide du tambour de frein :',
     $ol_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Bruit métallique à l'arrière au freinage</td><td>Garniture usée ou ressort fatigué</td><td>Faire contrôler les freins sans attendre. Selon ATE, une garniture finie laisse le métal frotter et abîmer le tambour</td></tr><tr><td>À-coups dans la pédale ou vibrations au freinage</td><td>Tambour déformé à l'arrière, ou disque abîmé à l'avant</td><td>Faire contrôler les tambours et les disques avant de remplacer une pièce</td></tr><tr><td>Pédale qui descend plus bas</td><td>Écart trop grand entre la garniture et le tambour, ou fuite de liquide</td><td>Faire contrôler les freins. Si la pédale est molle ou s'enfonce, ne pas rouler</td></tr><tr><td>Frein à main qui ne tient plus, ou levier qui monte plus haut</td><td>Mâchoires ou tambour usés, câble abîmé ou mauvais réglage</td><td>Faire contrôler les mâchoires, le tambour, le câble et le réglage</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Mâchoire bloquée ou salie, ou usure différente entre les deux roues</td><td>Faire contrôler les deux roues de l'essieu avant de reprendre la route</td></tr><tr><td>Trace de liquide près d'une roue arrière</td><td>Fuite au cylindre de roue, au flexible ou à un raccord</td><td>Ne pas rouler et faire chercher la fuite</td></tr><tr><td>Roue arrière qui se bloque</td><td>Pièce cassée ou bloquée dans le tambour</td><td>Selon ZF, la voiture peut déraper : ne plus rouler et faire contrôler le frein</td></tr><tr><td>Roue arrière qui chauffe, odeur de brûlé</td><td>Mâchoires qui frottent sans arrêt, ou frein à main mal desserré</td><td>Ne pas rouler et faire contrôler le frein. Selon Toyota, ne pas toucher la roue ni les freins juste après avoir roulé</td></tr><tr><td>Tambour rayé, vu au démontage</td><td>Mâchoires usées trop longtemps</td><td>Changer les mâchoires. Remplacer aussi le tambour s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus</td></tr><tr><td>Diamètre intérieur au-delà du maximum, mesuré au démontage</td><td>Tambour trop usé</td><td>Remplacer les deux tambours du même essieu, sans les faire usiner</td></tr><tr><td>Taches de couleur dans le tambour, vues au démontage</td><td>Frein qui a trop chauffé</td><td>Faire contrôler le tambour et chercher ce qui a fait chauffer le frein</td></tr></tbody></table>$ol_txt$),
    ('2de5af0e-7e82-4307-8003-1cf32edf28ff', '123', 'S3', 'e4c5fb15f117a15b3300d0567a8aceee', '552e2fa89f223ede80e4b9b1ad878972',
     'Comment choisir votre tambour de frein :',
     $ol_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : le tambour doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Système de frein</b> : votre voiture doit avoir des freins à tambour à l'arrière.</li>
<li><b>Diamètre d'origine</b> : il doit être celui prévu pour votre voiture. Ne le confondez pas avec le diamètre maximal marqué sur la pièce, qui dit quand la changer.</li>
<li><b>Fixations</b> : la hauteur du tambour, le nombre de trous et leur écartement doivent être les mêmes que sur le tambour d'origine.</li>
<li><b>Roulement de roue</b> : il est intégré au tambour ou vendu à part, selon la voiture.</li>
<li><b>Capteur ABS</b> : si votre tambour porte une bague pour ce capteur, reprenez le même montage.</li>
<li><b>Quantité</b> : il faut deux tambours, un pour chaque roue du même essieu.</li>
<li><b>Mâchoires</b> : des fabricants conseillent de les changer avec les tambours.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a>.</p>$ol_txt$),
    ('121', '123', 'S4_DEPOSE', '48e367c24f64531570a76a42356dcee8', '78af019d688bd3f5c330f1e3d94ca10b',
     'Démontage du tambour de frein :',
     $ol_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, une clé dynamométrique, les outils pour le tambour, un outil pour mesurer son diamètre intérieur et le nettoyant demandé par le fabricant. Si le cylindre de roue est à changer, ajoutez le matériel de purge et du liquide de frein neuf du type demandé par le constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein quand un tambour est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Garez la voiture sur un sol plat et stable, puis calez les roues avant. Le frein à main sera relâché : il ne retiendra plus la voiture.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez les roues arrière.</li>
  <li>Vérifiez que les cales tiennent bien, puis relâchez complètement le frein à main.</li>
  <li>Démontez un seul côté à la fois. Selon Brembo, l'autre côté, encore monté, sert de modèle pour le remontage.</li>
  <li>Si le tambour contient le roulement de roue, retirez le cache et l'écrou du centre avec la méthode du constructeur.</li>
  <li>Retirez les vis qui tiennent le tambour, s'il y en a, puis démontez-le sans forcer, avec l'outil et la méthode du constructeur.</li>
  <li>Si le tambour reste bloqué, ne frappez jamais en son centre : le moyeu et le roulement peuvent s'abîmer. N'utilisez pas non plus de marteau en acier. Le système de rattrapage peut retenir les mâchoires : ramenez-le en position de départ avec la méthode du constructeur, ou appelez un professionnel.</li>
  <li>Contrôlez l'intérieur du tambour. S'il a des rayures profondes, de la rouille, une fissure ou une déformation, il se remplace.</li>
  <li>Mesurez son diamètre intérieur avec l'outil adapté, puis comparez-le avec le diamètre maximal marqué dessus. Au-delà, il se remplace. Selon ZF, ne remontez pas non plus un tambour trop proche de ce maximum.</li>
  <li>Regardez le cylindre de roue et les garnitures. S'il y a du liquide ou de la graisse, trouvez la fuite et réparez-la avant le remontage. Nos <a href="/blog-pieces-auto/conseils/cylindre-de-roue">conseils sur le cylindre de roue</a> détaillent ce travail.</li>
  <li>Contrôlez les mâchoires et leurs ressorts. Remplacez les mâchoires si elles sont usées, abîmées ou salies. Selon ZF, sous 2 mm de garniture, il faut les remplacer sans délai. Suivez alors nos <a href="/blog-pieces-auto/conseils/machoires-de-frein">conseils sur les mâchoires de frein</a>.</li>
  <li>Nettoyez le support des mâchoires avec le produit demandé par le fabricant, sans soulever de poussière.</li>
</ol>$ol_txt$),
    ('122', '123', 'S4_REPOSE', '33d6300c521bda56c712fc4ce8dcc53f', '06d6e39e9739734a644ad8cb3a94bbab',
     'Remontage du tambour de frein : procédure complète',
     $ol_txt$<p>Ne remontez rien tant qu'une fuite n'est pas réparée. Une garniture salie par du liquide de frein ou de la graisse freine mal : elle se remplace.</p>
<ol>
  <li>Comparez le tambour neuf avec l'ancien : hauteur, trous de fixation, roulement et bague du capteur ABS. Vérifiez aussi, avec la notice de la pièce, qu'il convient à votre voiture.</li>
  <li>Regardez si le tambour neuf porte un film d'huile contre la rouille. Selon Brembo, il faut enlever cette protection là où frottent les mâchoires, sauf indication contraire. Suivez la notice du tambour.</li>
  <li>Nettoyez le moyeu là où le tambour s'appuie : il ne doit rester ni rouille ni saleté, sinon le tambour se place mal.</li>
  <li>Si le roulement est intégré au tambour, montez-le et serrez-le avec la méthode du constructeur. Selon Brembo, un roulement ou une bague de capteur ABS ne se reprend que s'il n'a aucun défaut.</li>
  <li>Graissez seulement les points indiqués par le fabricant, avec la graisse qu'il demande. Ne mettez jamais de graisse sur les garnitures ni à l'intérieur du tambour.</li>
  <li>Contrôlez le <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main</a>. Remplacez-le s'il est bloqué ou abîmé.</li>
  <li>Réglez l'écart entre les mâchoires et le tambour avec la méthode du constructeur.</li>
  <li>Remontez le tambour sans forcer et bien au centre, puis remettez ses vis, s'il en a. S'il ne rentre pas, les mâchoires sont trop écartées : réduisez d'abord leur réglage.</li>
  <li>Faites les mêmes gestes sur l'autre roue du même essieu.</li>
  <li>Si le circuit de freinage a été ouvert, purgez-le avec le liquide demandé par le constructeur. Évitez tout contact de ce liquide avec la peau et les yeux.</li>
  <li>Les deux tambours remontés, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme et retrouve sa course normale.</li>
  <li>Réglez le frein à main avec la méthode du constructeur. Une fois le frein relâché, chaque roue doit tourner librement.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Avant de rouler, appuyez encore sur la pédale. Si elle est molle ou si du liquide coule, ne roulez pas et appelez un professionnel.</li>
</ol>$ol_txt$),
    ('30553f5a-b579-41e1-a369-c0486c95ff4f', '123', 'S5', '4ab34db4cae6b5f5eae048764320558b', '230b7e7eb622df13a4fd5274de852ff8',
     'Erreurs à éviter avec le tambour de frein :',
     $ol_txt$<ol>
  <li><strong>Changer un seul tambour</strong> — la voiture peut tirer d'un côté au freinage → remplacer les deux tambours du même essieu</li>
  <li><strong>Commander un mauvais diamètre</strong> — le tambour ne se monte pas, ou les mâchoires frottent tout le temps → vérifier le véhicule, la date et les dimensions</li>
  <li><strong>Garder un tambour trop usé</strong> — au-delà du diamètre maximal, il freine moins bien → le mesurer, puis le remplacer s'il dépasse la limite</li>
  <li><strong>Forcer ou frapper sur un tambour bloqué</strong> — le tambour, le moyeu et le roulement peuvent s'abîmer → revoir d'abord le réglage du système de rattrapage</li>
  <li><strong>Oublier de relâcher le frein à main</strong> — les mâchoires retiennent le tambour → caler les roues avant, puis le relâcher complètement</li>
  <li><strong>Laisser de l'huile dans un tambour neuf</strong> — la voiture freine mal si les mâchoires frottent dessus → suivre la notice du tambour pour l'enlever</li>
  <li><strong>Monter le tambour sur un moyeu rouillé</strong> — il se place mal → nettoyer d'abord l'endroit où il s'appuie</li>
  <li><strong>Laisser un cylindre de roue qui fuit</strong> — le liquide salit les garnitures et la roue freine mal → réparer la fuite avant de remonter le tambour</li>
  <li><strong>Inverser les deux mâchoires d'une roue</strong> — sur certaines voitures, elles sont différentes et le freinage peut être moins bon → noter leur place avant le démontage</li>
  <li><strong>Remettre des ressorts fatigués</strong> — le frein peut faire du bruit et freiner de façon inégale → les changer avec les mâchoires</li>
  <li><strong>Souffler les freins à l'air comprimé</strong> — leur poussière est nocive → mettre un masque et prendre le nettoyant demandé par le fabricant</li>
  <li><strong>Oublier les réglages</strong> — le frein à main peut mal tenir, ou le frein peut frotter tout le temps → régler les mâchoires, puis le frein à main, avec la méthode du constructeur</li>
</ol>$ol_txt$),
    ('conseil-123-S_GARAGE-1774724197307', '123', 'S_GARAGE', '72d5238b12148169a1afa7b2e554c360', '63e3a0e843c463462e578ad1f58d31aa',
     'Quand confier le remplacement du tambour de frein à un professionnel :',
     $ol_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le tambour reste bloqué<br>- une roue arrière s'est bloquée en roulant<br>- le roulement de roue est intégré au tambour et vous n'avez pas la méthode du constructeur<br>- le cylindre de roue fuit, ou vous n'avez pas le matériel pour purger le circuit<br>- la pédale reste molle ou descend trop bas après le remontage<br>- le frein de stationnement est électrique<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$ol_txt$),
    ('dab85d45-959c-4d7f-8257-b805ac8701d2', '123', 'S6', '98e4d2ec457f8f2fd2c7b5cb858e7730', '1362e650f91b3550e6c7a8178ff88bcf',
     'Vérifications après remplacement du tambour de frein',
     $ol_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et garder une course normale. Si elle est molle, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Roues arrière</b> : frein à main relâché, elles doivent tourner librement.</li>
<li><b>Frein à main</b> : il doit tenir la voiture à l'arrêt. Selon Kia, il doit la tenir seul, même dans une pente assez raide. Le nombre de crans prévu est dans la notice du constructeur.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, il peut y avoir une fuite : faites contrôler les freins avant de rouler.</li>
<li><b>Fuites</b> : regardez autour des cylindres de roue et derrière les roues arrière. S'il y a une trace humide, ne roulez pas.</li>
<li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Arrêtez-vous et faites contrôler les freins si la pédale devient molle, si la voiture tire d'un côté, si vous entendez un bruit métallique, si le frein à main ne tient pas, si une roue chauffe ou si vous sentez une odeur de brûlé.</li>
<li><b>Tambours neufs</b> : évitez les freinages brusques pendant les premiers trajets et suivez les consignes du fabricant.</li>
</ul>$ol_txt$),
    ('123', '123', 'S7', 'af661fab4513be79e5343c77decac23f', '2011b019281f6ab4ae2749920ad85727',
     'Pièces à contrôler avec le tambour de frein',
     $ol_txt$<p>Le tambour est démonté : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Remplacez-les si la garniture arrive à la limite du constructeur, si elle est abîmée ou si elle est salie par de la graisse ou du liquide de frein. Des fabricants conseillent de les changer avec les tambours.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : S'il fuit, le liquide salit les garnitures. Réparez la fuite avant de remonter le tambour, puis purgez le circuit.</li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : Il est parfois intégré au tambour. Remplacez-le s'il est abîmé.</li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong> : Si les mâchoires sont aussi à changer, il peut réunir les mâchoires, les cylindres et les ressorts. Des ressorts fatigués freinent de façon inégale. Vérifiez la liste avant l'achat.</li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong> : Remplacez-le s'il est bloqué ou abîmé : le frein à main tiendrait mal.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Certaines voitures en ont un près du tambour. Selon Brembo, il ne faut pas forcer sur le tambour, pour ne pas abîmer le capteur ni sa bague.</li>
<li><strong>Liquide de frein</strong> : Il absorbe l'humidité avec le temps, et le freinage peut alors baisser à chaud. Changez-le au rythme donné par le constructeur.</li>
</ul>$ol_txt$),
    ('1dc69a4f-12f9-4bda-a5be-ce013e2852eb', '123', 'S8', '0e28dec95b544b11d590c3a5315b9cf0', 'ef124de45c7cb24f2efa1363145fb7f9',
     'Questions fréquentes sur le tambour de frein :',
     $ol_txt$<details><summary><b>Comment savoir si un tambour de frein est usé ?</b></summary><p>Il faut mesurer son diamètre intérieur, tambour démonté, et le comparer avec le diamètre maximal marqué dessus. Au-delà, il se remplace. Des rayures profondes, une fissure ou une déformation imposent aussi de le changer.</p></details>

<details><summary><b>Peut-on rouler avec un tambour de frein usé ?</b></summary><p>Non, pas s'il dépasse le diamètre maximal, s'il est fendu ou s'il est déformé. Il freine moins bien et, selon AA1Car, un tambour trop mince peut casser. Faites-le remplacer avant de reprendre la route.</p></details>

<details><summary><b>Faut-il changer les tambours arrière des deux côtés ?</b></summary><p>Oui, toujours sur les deux roues du même essieu. Sinon, la voiture peut tirer d'un côté au freinage.</p></details>

<details><summary><b>Faut-il changer les mâchoires avec les tambours ?</b></summary><p>C'est conseillé par des fabricants. Changez-les en tout cas si leur garniture arrive à la limite du constructeur, si elle est abîmée ou salie par de la graisse ou du liquide de frein.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé un tambour ?</b></summary><p>Non, si le circuit est resté fermé. La purge est obligatoire si un cylindre de roue, un flexible ou une conduite a été démonté.</p></details>

<details><summary><b>Tambour de frein bloqué : que faire ?</b></summary><p>Ne forcez pas et ne frappez jamais en son centre. Vérifiez d'abord que le frein à main est bien relâché. Le système de rattrapage peut retenir les mâchoires : il faut le ramener en position de départ avec la méthode du constructeur, ou appeler un professionnel.</p></details>

<details><summary><b>Peut-on usiner un tambour de frein ?</b></summary><p>Parfois, si un professionnel peut enlever les rayures sans dépasser le diamètre maximal marqué dessus. L'usinage se fait alors sur les deux tambours du même essieu. Un tambour fendu ou déjà trop large se remplace.</p></details>

<details><summary><b>D'où vient un bruit de frein arrière à tambour ?</b></summary><p>Il peut venir d'une garniture usée ou d'un ressort fatigué. Faites contrôler les freins sans attendre. Selon ATE, une garniture finie laisse le métal frotter et abîmer le tambour.</p></details>

<details><summary><b>Pourquoi le frein à main ne tient plus après le changement ?</b></summary><p>Un mauvais réglage peut en être la cause. Faites contrôler l'écart entre les mâchoires et le tambour, le réglage du frein à main, puis son câble. Ne comptez pas sur ce frein en attendant.</p></details>

<details><summary><b>Quelle est la durée de vie d'un tambour de frein ?</b></summary><p>Aucun nombre de kilomètres ne vaut pour toutes les voitures. C'est le diamètre intérieur et l'état du tambour qui comptent. Faites-les contrôler à chaque changement de mâchoires.</p></details>

<details><summary><b>Quel diamètre de tambour de frein choisir ?</b></summary><p>Celui prévu pour votre voiture, selon sa marque, son modèle, sa motorisation et sa date. Un même modèle peut avoir reçu plusieurs systèmes de frein. Le diamètre maximal marqué sur l'ancien tambour n'est pas le diamètre à commander.</p></details>

<details><summary><b>Peut-on changer un tambour de frein soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, bien équipée pour lever la voiture et régler les freins. Au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Quel est le prix d'un tambour de frein ?</b></summary><p>Il dépend du véhicule, du type de tambour et de la marque. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute.</p></details>$ol_txt$),
    ('124', '123', 'META', 'b778f3605896044f5084f06f24395d6d', '272c4de960e96535cb6e680ac37b77dd',
     'Consulter aussi nos conseils sur le frein arrière :',
     $ol_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/machoires-de-frein">Changer les mâchoires de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cable-de-frein-a-main">Changer le câble de frein à main</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/roulement-de-roue">Changer le roulement de roue</a></b>.$ol_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ol_tambour_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 198 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ol_tambour_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198 AND p.skp_pg_id = 123;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'bcafef88f1af036a9864fa20fcac53ca' THEN
    RAISE NOTICE 'mandat OL tambour_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '20522af3a95772048fd865d010a13f2f' THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '20522af3a95772048fd865d010a13f2f' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ol_tambour_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ol_tambour_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ol_tambour_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ol_tambour_r3)) THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Tambour de frein : usure, diamètre maximal et changement'::text,
           'meta_description', 'Tambour de frein usé, bloqué ou bruyant : les signes, le diamètre maximal à ne pas dépasser, le démontage et le remontage des deux côtés.'::text)
   WHERE p.skp_id = 198 AND p.skp_pg_id = 123
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '20522af3a95772048fd865d010a13f2f';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198)
     OR 'bcafef88f1af036a9864fa20fcac53ca' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198) THEN
    RAISE EXCEPTION 'mandat OL tambour_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$ol_tambour_r3$;
