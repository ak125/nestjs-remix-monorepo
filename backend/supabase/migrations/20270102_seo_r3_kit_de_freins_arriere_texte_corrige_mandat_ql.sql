-- =============================================================================
-- Migration : kit de freins arrière (gamme 3859), texte servi de la page conseils R3 corrigé (mandat QL)
-- Date      : 2027-01-01, corrigée le 1er janvier 2027 après relecture de Codex
-- Scope     : public.__seo_gamme_conseil, gamme 3859, 11 lignes : sgc_title et sgc_content.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée. Titre et description Google inchangés.
-- =============================================================================
-- POURQUOI : dimensions, kilométrages, durées, « 15-20% moins cher », « 30% de l'effort » et prix sans deux sources,
--    compatibilité garantie, classement de marques, graisse au cuivre, « 4 identifiées », réponses coupées,
--    trois questions placées dans la liste des pièces, liste sans raison, liens sans numéro.
-- TEXTE : deux éditeurs indépendants par fait ; une précaution à une seule source est attribuée (« Selon … »).
--    Consignes de sécurité corrigées après la relecture de Codex.
-- ORDRE : après 20270101_seo_r3_kit_freins_arriere_danger_en_ligne (S2 et S4_REPOSE partent de ses textes) ;
--    avant ou après la R1, les textes Google et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, un champ NULL compté à part d'un champ vide. Déjà corrigées :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_kit_de_freins_arriere_texte_corrige_mandat_ql.down.sql, à la main.

DO $ql_kit_freins_arriere_r3$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; chr(2) tient lieu de NULL.
  CREATE TEMP TABLE ql_kit_freins_arriere_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ql_kit_freins_arriere_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-3859-S1', '3859', 'S1', '7fb8fe13548cd9d66089070dd295df8c', 'bfbc61479bb061f9f9b195cc33e0f37d',
     'Rôle et emplacement des pièces du kit de freins arrière :',
     $ql_txt$<p>Le kit de frein arrière sert à remettre en état, en une seule fois, les freins à tambour des roues arrière. Il rassemble les mâchoires et, selon la boîte, les cylindres de roue, les ressorts et le système de rattrapage.</p>
<p><b>Où se trouvent ces pièces ?</b> Elles sont cachées dans le tambour, derrière chaque roue arrière. On ne les voit que tambour démonté, lors d'un contrôle :</p>
<ul>
<li><b>Le <a href="/pieces/tambour-de-frein-123.html">tambour</a></b> : c'est la cloche en métal qui tourne avec la roue. Il couvre toutes les autres pièces.</li>
<li><b>Les <a href="/pieces/machoires-de-frein-70.html">mâchoires</a></b> : il y en a deux par roue. Leur garniture, la matière qui frotte, appuie contre l'intérieur du tambour pour ralentir la roue.</li>
<li><b>Le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a></b> : il est entre les extrémités des deux mâchoires. Il les écarte quand vous appuyez sur la pédale.</li>
<li><b>Les ressorts</b> : ils ramènent les mâchoires quand vous relâchez la pédale.</li>
<li><b>Le système de rattrapage</b> : il rapproche les mâchoires du tambour quand la garniture s'use.</li>
<li><b>Le <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main</a></b> : il s'accroche à une mâchoire, pour tenir la voiture à l'arrêt.</li>
</ul>
<p>Ce kit ne convient pas à des freins arrière à disque. Certaines voitures ont aussi de petites mâchoires réservées au frein de stationnement, ou un frein de stationnement électrique. Ce sont d'autres montages : suivez la notice du constructeur, pas les étapes de cette page.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/kit-de-freins-arriere">définition du kit de freins arrière</a>.</p>$ql_txt$),
    ('conseil-3859-S2', '3859', 'S2', '3ada50eb4623d1dc3e4307a1dedf9584', '863e3fcaa0ed063fcb09ae9b777c5ccf',
     'Quand changer les freins arrière à tambour :',
     $ql_txt$<p>Les freins arrière se changent quand la garniture des mâchoires arrive à la limite donnée par le constructeur, ou quand un cylindre de roue fuit. Aucun nombre de kilomètres ne vaut pour toutes les voitures.</p>
<p>Selon ZF, sous 2 mm de garniture, il faut remplacer les mâchoires sans délai. Si le constructeur demande un changement plus tôt, suivez sa limite.</p>
<p><b>Les signes qui doivent vous alerter, et ce qui peut les causer :</b></p>
<ul>
<li><b>Frein à main qui ne tient plus, ou levier qui monte plus haut</b> : mâchoires usées, câble abîmé ou mauvais réglage. Si ce frein ne tient plus, ne roulez pas et faites-le réparer.</li>
<li><b>Bruit métallique à l'arrière au freinage</b> : garniture usée ou ressort fatigué. Le bruit seul ne dit pas la cause. Selon ATE, une garniture finie laisse le métal frotter et abîmer le tambour. Faites contrôler les freins avant de reprendre la route.</li>
<li><b>Trace de liquide près d'une roue arrière</b> : fuite au cylindre de roue, au flexible ou à un raccord. En cas de fuite, ne roulez pas et faites dépanner la voiture. Ne cherchez jamais une fuite avec les doigts.</li>
<li><b>Pédale molle ou qui descend plus bas</b> : fuite, air dans le circuit, ou écart trop grand entre les mâchoires et le tambour. Si la pédale est molle ou s'enfonce, ne roulez pas et faites dépanner la voiture.</li>
<li><b>Voiture qui tire d'un côté au freinage</b> : mâchoire bloquée ou salie, ou usure différente entre les deux roues. Arrêtez-vous en sécurité et faites contrôler les deux roues de l'essieu avant de repartir.</li>
<li><b>Roue arrière qui chauffe, odeur de brûlé</b> : mâchoires qui frottent sans arrêt, ou frein à main mal desserré. Arrêtez-vous en sécurité, ne repartez pas et faites contrôler le frein. Selon Toyota, ne touchez pas la roue ni les freins juste après avoir roulé.</li>
</ul>
<p><b>Et si on attend ?</b> Le freinage baisse. Selon ATE, des mâchoires usées allongent la distance d'arrêt. Une fuite affaiblit aussi le freinage et peut aller jusqu'à le supprimer.</p>
<p>Un même signe peut avoir plusieurs causes, et l'usure ne se voit pas de l'extérieur : seul un contrôle, tambour démonté, dit quelles pièces changer.</p>$ql_txt$),
    ('conseil-3859-S3', '3859', 'S3', '67cf69f00087b7882d70e2367bf9eb79', 'cfd27dd8eead1769197d26e16fc4df57',
     'Comment choisir votre kit de freins arrière :',
     $ql_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Système de frein</b> : votre voiture doit avoir des freins à tambour à l'arrière.</li>
<li><b>Véhicule</b> : le kit doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Dimensions</b> : le diamètre du tambour et la largeur de la garniture doivent être ceux de votre voiture.</li>
<li><b>Cylindres de roue</b> : certains kits les contiennent, d'autres non. Faites contrôler ceux des deux roues, même si le kit n'en contient pas. S'ils fuient ou si leurs pistons sont bloqués, ne roulez pas : prenez un kit avec cylindres, ou commandez-les à part.</li>
<li><b>Ressorts et accessoires</b> : mieux vaut les changer avec les mâchoires. Regardez s'ils sont dans la boîte.</li>
<li><b>Montage</b> : un kit prémonté arrive avec ses pièces déjà assemblées, ce qui réduit le risque d'erreur. Un kit à assembler demande de remettre chaque ressort à sa place.</li>
<li><b>Quantité</b> : il faut les pièces des deux roues, gauche et droite.</li>
<li><b>Homologation</b> : choisissez des mâchoires homologuées ECE R90, le règlement européen des garnitures de frein de rechange.</li>
</ul>
<p>Les tambours se choisissent à part. Sélectionnez votre voiture sur la page <a href="/pieces/kit-de-freins-arriere-3859.html">kit de freins arrière</a>, puis vérifiez le montage, les dimensions et le contenu du kit sur la fiche du produit.</p>$ql_txt$),
    ('conseil-3859-S4_DEPOSE', '3859', 'S4_DEPOSE', 'bb54885ce5d7ccf2c7d58210db8fc1ad', '7c5912fa9f38d8a88848e0bd9870f8d3',
     'Changer un kit de frein arrière : démontage',
     $ql_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>Circuit sous pression :</b> sur certaines voitures, le circuit de freinage peut garder de la pression ou se remettre en pression tout seul. Le liquide peut jaillir et des pièces du frein peuvent pincer les mains. Débrancher la batterie ne prouve pas que la pression est tombée. Si votre voiture a ce type de freinage, ou si vous ne le savez pas, ne suivez pas ces étapes : confiez tout le travail à un professionnel formé. Avant toute ouverture du circuit, faites mettre le système de freinage en sécurité et hors pression par un professionnel selon la procédure du constructeur.</p>
<p><b>Faut-il changer les cylindres de roue ?</b> Faites contrôler les cylindres des deux roues, même si le kit n'en contient pas. En cas de fuite, de piston bloqué ou de doute, ne roulez pas et faites réparer le freinage.</p>
<p><b>Si vous gardez les cylindres :</b> laissez les conduites raccordées et maintenez selon la notice leurs pistons, qui poussent les mâchoires. Sautez seulement les étapes marquées « Cylindre à changer » et « Cylindre changé ». <b>Si vous les changez :</b> le circuit de freinage est ouvert, puis il doit être purgé.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, des lunettes de protection, une clé dynamométrique, les outils pour le tambour et les ressorts, le nettoyant et la graisse demandés par le fabricant. Si les cylindres de roue sont à changer, ajoutez une clé adaptée au raccord, un récipient, du papier absorbant, de l'eau, le matériel de purge et du liquide de frein neuf du type demandé par le constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein quand un tambour est démonté. N'y touchez pas non plus quand une conduite est débranchée. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive. Évitez tout contact du liquide de frein avec la peau et les yeux.</p>
<ol>
  <li>Garez la voiture sur un sol plat et stable, coupez le moteur, puis calez les roues avant. Le frein à main sera relâché : il ne retiendra plus la voiture.</li>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants, le masque et les lunettes, puis démontez les roues arrière.</li>
  <li>Vérifiez que les cales tiennent bien, puis relâchez complètement le frein à main.</li>
  <li>Démontez un seul côté à la fois. Selon Brembo, l'autre côté, encore monté, sert de modèle pour le remontage.</li>
  <li>Retirez les vis qui tiennent le tambour, s'il y en a, puis démontez-le sans forcer, avec l'outil et la méthode du constructeur. Sur certaines voitures, il contient le roulement de roue.</li>
  <li>Si le tambour reste bloqué, ne forcez pas et ne le frappez pas. Le système de rattrapage peut retenir les mâchoires. Suivez la méthode du constructeur, ou confiez ce démontage à un professionnel.</li>
  <li>Regardez le cylindre de roue et les garnitures. S'il y a du liquide, si un piston est bloqué ou si vous avez un doute, arrêtez-vous et faites réparer le freinage. Ne roulez pas avant.</li>
  <li>Photographiez la position des ressorts et des agrafes avant de les démonter. Notez aussi la place des mâchoires, des leviers et du câble. Au remontage, vérifiez-la avec la notice, même avec un kit prémonté.</li>
  <li>Gardez les lunettes de protection et démontez les ressorts avec l'outil prévu : ils sont tendus.</li>
  <li><b>Si vous gardez le cylindre de roue :</b> maintenez ses pistons selon la notice avant de retirer les mâchoires, et laissez sa conduite raccordée.</li>
  <li>Retirez les mâchoires et décrochez le câble du frein à main, dans l'ordre donné par le fabricant. Contrôlez ce câble : remplacez-le s'il est usé, bloqué ou abîmé.</li>
  <li><b>Cylindre à changer :</b> n'ouvrez aucun raccord tant que le système de freinage n'a pas été mis en sécurité et hors pression par un professionnel. Placez du papier absorbant et un récipient sous le raccord, puis dévissez-le du cylindre. Selon Brembo, la conduite ne doit être ni abîmée ni déformée. Si le raccord résiste ou si son filetage est abîmé, arrêtez-vous et appelez un professionnel.</li>
  <li><b>Cylindre à changer :</b> fermez aussitôt la conduite avec la méthode du constructeur, pour que le bocal de liquide ne se vide pas. Selon Delphi, ne mettez jamais de pince sur le flexible : écrasé, il peut se boucher ou fuir.</li>
  <li><b>Cylindre à changer :</b> essuyez tout de suite le liquide qui coule, puis rincez à l'eau : il abîme la peinture. Selon Kia, en cas de projection dans les yeux, rincez aussitôt à grande eau et voyez un médecin.</li>
  <li><b>Cylindre à changer :</b> retirez les vis ou l'agrafe qui tiennent le cylindre, puis sortez-le de son support.</li>
  <li>Nettoyez le support, ses points d'appui et le tambour selon la notice, sans souffler ni soulever la poussière. Si une conduite est débranchée, laissez-la fermée. Il ne doit rester ni rouille ni liquide à la place des pièces neuves. Faites réparer toute fuite avant de les monter.</li>
  <li>Contrôlez le tambour. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus. Selon ZF, ne remontez pas non plus un tambour trop proche de ce maximum.</li>
</ol>$ql_txt$),
    ('675', '3859', 'S4_REPOSE', 'c7417b5171b1cfb76e531bde6d19df90', '5182f600b557f256dcaa0099164de7fd',
     'Remontage du kit de frein arrière : procédure complète',
     $ql_txt$<p>Ne remontez rien tant qu'une fuite n'est pas réparée. Une garniture salie par du liquide de frein ou de la graisse freine mal : elle se remplace.</p>
<p>Si vous avez gardé les cylindres de roue et laissé leurs conduites raccordées, sautez seulement les étapes marquées « Cylindre changé ». La purge reste nécessaire si de l'air a pu entrer dans le circuit.</p>
<p><b>Pendant tout le remontage :</b> laissez la voiture sur les chandelles et les roues avant calées. Gardez les gants, le masque et les lunettes. Selon Brembo, n'appuyez pas sur la pédale de frein quand un tambour est démonté. N'y touchez pas non plus quand une conduite est débranchée. Ne soufflez pas les freins à l'air comprimé. Évitez tout contact du liquide de frein avec la peau et les yeux.</p>
<ol>
  <li>Vérifiez que toutes les pièces du kit sont là, et que ses dimensions sont celles de votre voiture. Comparez les pièces neuves avec les anciennes et avec la notice. Si une pièce manque ou ne correspond pas, arrêtez-vous. Ne mélangez pas les pièces de kits différents, sauf si le fabricant confirme qu'elles vont ensemble. Ne remontez pas de pièces usées ou rouillées.</li>
  <li>Repérez la position de chaque mâchoire et vérifiez son sens dans la notice. Sur certaines voitures, les deux mâchoires d'une roue sont différentes, et les inverser peut affaiblir le freinage. Selon Brembo, elles doivent retrouver leur place d'origine.</li>
  <li><b>Si vous avez gardé le cylindre de roue :</b> vérifiez que ses pistons sont à leur place et qu'il n'y a aucune trace de liquide. Sinon, arrêtez-vous et faites réparer le freinage. Ce qui les maintient se retire au moment donné par la notice.</li>
  <li><b>Cylindre changé :</b> gardez le cylindre neuf propre. Ne mettez jamais d'huile ni de graisse minérale dessus : elles font gonfler ses joints en caoutchouc.</li>
  <li><b>Cylindre changé :</b> si le montage comporte un joint entre le cylindre et le support, remplacez-le selon la notice. Placez le cylindre sur son support, puis fixez-le. Serrez ses vis au couple donné par le constructeur.</li>
  <li>Contrôlez la conduite de frein et son raccord, même si vous n'avez rien débranché. Si la conduite est rouillée ou si le raccord est abîmé, ils peuvent fuir : arrêtez-vous et faites-les remplacer.</li>
  <li><b>Cylindre changé :</b> retirez ce qui ferme la conduite. Engagez son raccord à la main dans le cylindre, sans tordre la conduite. Si le filetage est abîmé ou si le raccord résiste pendant le vissage à la main, arrêtez le montage et faites contrôler le raccord par un professionnel. Sinon, serrez-le au couple donné par le constructeur.</li>
  <li>Graissez seulement les points indiqués par le fabricant, avec la graisse qu'il demande. Ne mettez jamais de graisse sur les garnitures ni à l'intérieur du tambour. Tenez les garnitures avec des gants propres.</li>
  <li>Lisez d'abord la notice du kit et celle de la voiture : l'ordre de montage change selon les freins. Gardez les lunettes de protection et prenez l'outil prévu pour les ressorts : ils sont tendus.</li>
  <li><b>Avec un kit prémonté comme celui que Brembo montre en exemple :</b> raccrochez le câble du frein à main sans forcer. Placez les mâchoires sur le cylindre de roue, puis sur la butée du support, et remettez les ressorts d'appui. Pour un autre montage, suivez sa notice.</li>
  <li><b>Avec un kit à assembler :</b> remettez le câble du frein à main, les mâchoires et les ressorts dans l'ordre donné par la notice, sans forcer.</li>
  <li>Vérifiez avec la notice que les extrémités des mâchoires sont bien en place. Sur le kit montré par Brembo, un côté se pose sur le cylindre de roue et l'autre sur la butée du support.</li>
  <li>Vérifiez que le câble du frein à main est bien accroché, puis la place de chaque pièce du système de rattrapage. Selon HELLA, sur certaines voitures, une agrafe d'arrêt montée à la verticale peut rendre le freinage trop faible.</li>
  <li>Réglez l'écart entre les mâchoires et le tambour avec la méthode du constructeur.</li>
  <li>Remontez le tambour. S'il ne rentre pas, ne forcez pas. Faites vérifier la référence et la position des pièces, le câble et le système de rattrapage avant de modifier le réglage. Suivez la méthode de réglage du constructeur. Serrez les fixations du tambour selon la notice, puis vérifiez qu'il tourne sans point dur. En cas de blocage ou de doute, ne roulez pas et faites contrôler le montage.</li>
  <li>Sur un tambour à moyeu intégré, faites réaliser et contrôler la fixation du moyeu, le réglage éventuel du roulement et son verrouillage dans l'ordre prescrit avant de reposer la roue.</li>
  <li>Faites le démontage, puis le remontage, sur l'autre roue du même essieu, avec les mêmes protections. Les deux tambours doivent être remontés avant la purge et avant de toucher à la pédale.</li>
  <li><b>Si le circuit a été ouvert, ou si de l'air a pu y entrer, la purge est obligatoire.</b> Faites-la faire selon l'ordre et la procédure du constructeur, avec le matériel prescrit, y compris pour l'ABS ou l'ESP. Un outil de diagnostic peut être nécessaire.</li>
  <li>Pour la purge, il faut du liquide neuf, du type demandé par le constructeur. Surveillez le niveau pendant toute la purge : ne laissez jamais le bocal se vider.</li>
  <li>En cas de doute sur la purge, de fuite ou de pédale anormale, ne roulez pas et faites dépanner la voiture.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal. Ne jetez pas le liquide usagé dans la nature.</li>
  <li>Les deux tambours remontés et le circuit refermé, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme et retrouve sa course normale. Si elle reste molle, arrêtez-vous et ne roulez pas.</li>
  <li>Réglez le frein à main avec la méthode du constructeur. Une fois ce frein relâché, chaque tambour doit tourner librement. Sinon, ne roulez pas et faites contrôler le montage.</li>
  <li>Remontez les roues. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher. Mettez les vis à la main, puis serrez-les un peu.</li>
  <li>Sans passer dessous, levez la voiture avec le cric, retirez les chandelles et reposez-la au sol. Gardez les roues avant calées. Serrez ensuite les vis de roue en croix, au couple donné par le constructeur.</li>
  <li>Avant de rouler, appuyez encore sur la pédale. Si elle est molle ou si du liquide coule, ne roulez pas et appelez un professionnel. Ne cherchez jamais une fuite avec les doigts.</li>
</ol>$ql_txt$),
    ('conseil-3859-S5', '3859', 'S5', 'b07325be039f37d784188df9e2c5c9f0', 'f514b91ee314571c2cea20fbd1f95dad',
     'Erreurs à éviter avec le kit de freins arrière :',
     $ql_txt$<ol>
  <li><strong>Commander sans lire la liste des pièces</strong> — il peut manquer les cylindres de roue ou les ressorts → vérifier le contenu du kit avant l'achat</li>
  <li><strong>Oublier les cylindres de roue</strong> — un cylindre qui fuit ou dont les pistons sont bloqués est dangereux, même si le kit n'en contient pas → faire contrôler ceux des deux roues et, au moindre doute, ne pas rouler</li>
  <li><strong>Changer un seul côté</strong> — la voiture peut tirer d'un côté au freinage → changer les freins des deux roues de l'essieu</li>
  <li><strong>Démonter sans repère</strong> — une pièce remise à la mauvaise place peut affaiblir le freinage → photographier les ressorts et les agrafes, garder l'autre côté monté comme modèle, puis vérifier avec la notice</li>
  <li><strong>Remettre des ressorts fatigués</strong> — le frein peut faire du bruit et freiner de façon inégale → les changer avec les mâchoires</li>
  <li><strong>Oublier la purge après avoir changé les cylindres de roue</strong> — l'air entré dans le circuit rend la pédale molle et le freinage dangereux → faire purger le circuit après chaque ouverture, selon la méthode du constructeur</li>
  <li><strong>Appuyer sur la pédale trop tôt</strong> — selon Brembo, il ne faut pas l'enfoncer pendant le travail → attendre que la conduite, les mâchoires et les tambours soient remontés</li>
  <li><strong>Forcer le tambour ou un raccord</strong> — une pièce mal placée ou un filetage abîmé rend le frein dangereux → s'arrêter et faire contrôler les pièces et leur position</li>
  <li><strong>Souffler les freins à l'air comprimé</strong> — leur poussière est nocive → mettre un masque et prendre le nettoyant demandé par le fabricant</li>
  <li><strong>Salir les garnitures</strong> — avec de la graisse ou du liquide de frein, la voiture freine mal → garder les mains et les gants propres, et changer les garnitures salies</li>
  <li><strong>Garder un tambour trop usé</strong> — au-delà du diamètre maximal, il freine moins bien → le faire mesurer, puis le remplacer s'il dépasse la limite</li>
  <li><strong>Oublier les réglages</strong> — le frein à main peut mal tenir, ou le frein peut frotter tout le temps → régler les mâchoires, puis le frein à main, avec la méthode du constructeur</li>
</ol>$ql_txt$),
    ('conseil-3859-S6', '3859', 'S6', '157367e380246bdc353dc6e8592cd550', '2a16a9deb7a92b94d6ac40af08b5ab66',
     'Vérifications après remplacement du kit de freins arrière',
     $ql_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Faites contrôler l'étanchéité et l'efficacité des freins avant de rouler. Au moindre doute, ne roulez pas.</p><p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et le rester. Si elle est molle ou s'enfonce, ne roulez pas et faites dépanner la voiture : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Fuites</b> : voiture immobilisée et frein à main serré, appuyez fort sur la pédale, puis relâchez-la et coupez le moteur. Regardez ensuite depuis le côté, sans passer dessous et sans rien toucher, s'il y a du liquide derrière les roues arrière. Ne cherchez jamais une fuite avec les doigts. S'il y a une trace humide, ne roulez pas et faites dépanner la voiture.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, ne roulez pas et faites chercher la fuite.</li>
<li><b>Roues arrière</b> : elles doivent tourner librement, frein à main relâché. Faites faire ce contrôle en atelier, sur des appuis adaptés.</li>
<li><b>Frein à main</b> : il doit tenir la voiture à l'arrêt. Selon Kia, il doit la tenir seul, même dans une pente assez raide. N'en faites pas un essai en pente : faites contrôler sa tenue en atelier. Le nombre de crans prévu est dans la notice du constructeur.</li>
<li><b>Premier essai</b> : seulement si tous ces contrôles sont bons. Si le circuit a été ouvert ou purgé, confiez cet essai à un professionnel. Il se fait à basse vitesse, sur une route dégagée, en freinant doucement. La voiture doit freiner droit.</li>
<li><b>Après l'essai</b> : stationnez en sécurité, immobilisez la voiture et coupez le moteur. Sans passer dessous ni toucher les freins chauds, regardez s'il y a des traces de liquide. Ne cherchez jamais une fuite avec les doigts. En cas de fuite ou de doute, ne repartez pas et faites dépanner la voiture.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous en sécurité, ne repartez pas et faites dépanner la voiture si la pédale devient molle, si du liquide coule, si la voiture tire d'un côté, si une roue chauffe ou si le frein à main ne tient pas.</li>
<li><b>Pièces neuves</b> : suivez les consignes du fabricant pendant les premiers trajets. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.</li>
</ul>$ql_txt$),
    ('conseil-3859-S_GARAGE-1773272677583', '3859', 'S_GARAGE', '6de2c159516591ca1d6a6b482ee9ad98', '38dcabbfe4d1facbffb42ac3a17ab413',
     'Quand confier le remplacement du kit de freins arrière à un professionnel :',
     $ql_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le tambour reste bloqué<br>- un cylindre de roue fuit, a un piston bloqué ou vous laisse un doute<br>- le circuit de freinage doit être ouvert ou purgé<br>- le circuit de freinage peut rester sous pression, ou vous ne le savez pas<br>- la conduite de frein est rouillée, son filetage est abîmé ou son raccord résiste<br>- le tambour neuf ou nettoyé ne rentre pas sans forcer<br>- votre voiture demande un outil de diagnostic pour la purge<br>- le frein de stationnement est électrique<br>- la pédale reste molle après le montage ou la purge<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$ql_txt$),
    ('676', '3859', 'S7', '0dd3e60d0f242a681a91e75381f43b04', 'fe31697cda077f8afbac70772eaa1a43',
     'Pièces à contrôler et à remplacer avec le kit de freins arrière',
     $ql_txt$<p>Le kit ne contient pas tout. Tant que le tambour est démonté, contrôlez aussi ces pièces.</p>
<ul>
<li><strong><a href="/pieces/tambour-de-frein-123.html">Tambour de frein</a></strong> : Nettoyez-le avant le remontage, sans souffler la poussière. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Faites contrôler ceux des deux roues, même s'ils ne sont pas dans le kit. En cas de fuite ou de piston bloqué, ne roulez pas et faites-les remplacer : le liquide salirait aussi les garnitures neuves.</li>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Vous pouvez les acheter séparément du kit. Remplacez le jeu complet des deux roues du même essieu.</li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong> : Il se décroche avec les mâchoires. Remplacez-le s'il est bloqué ou abîmé : le frein à main tiendrait mal.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Il amène le liquide vers la roue. Faites-le remplacer s'il est craquelé, gonflé ou s'il fuit, et ne roulez pas avant.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Certaines voitures en ont un près du tambour. Selon Brembo, il ne faut pas forcer sur le tambour, pour ne pas abîmer le capteur ni sa bague.</li>
<li><strong>Liquide de frein</strong> : Il absorbe l'humidité avec le temps, et le freinage peut alors baisser à chaud. Changez-le au rythme donné par le constructeur.</li>
</ul>$ql_txt$),
    ('66717274-8c12-4e68-a770-e8a4960b9658', '3859', 'S8', '9d0ebcc157ff31aa0ca629eb796d1ee8', '22b7f3cab876af363b5f7f24be47f25d',
     'Questions fréquentes sur le kit de freins arrière :',
     $ql_txt$<details><summary><b>Kit complet ou pièces séparées : que choisir ?</b></summary><p>Prenez le kit quand plusieurs pièces du frein sont usées : les mâchoires, les ressorts et, s'ils sont dans la boîte, les cylindres de roue sont changés ensemble. Vous pouvez aussi acheter les mâchoires séparément du kit. Dans ce cas, remplacez le jeu complet des deux roues du même essieu, et faites contrôler les cylindres de roue.</p></details>

<details><summary><b>Kit de mâchoires arrière ou kit de frein arrière : est-ce la même chose ?</b></summary><p>Les deux noms se ressemblent, mais ils ne disent pas ce que contient la boîte. Certains kits de mâchoires contiennent aussi les cylindres de roue. Fiez-vous à la liste des pièces, pas au nom.</p></details>

<details><summary><b>Comment savoir si le kit de frein arrière est à changer ?</b></summary><p>Un frein à main moins ferme, un bruit métallique à l'arrière, une pédale qui descend plus bas ou une trace de liquide près d'une roue doivent vous alerter. En cas de fuite, de pédale anormale ou de frein à main qui ne tient plus, ne roulez pas. Seul un contrôle, tambour démonté, dit quelles pièces changer.</p></details>

<details><summary><b>Peut-on rouler avec des freins arrière usés ?</b></summary><p>Non. Ne roulez pas si du liquide de frein fuit, si la pédale est molle, si une roue chauffe ou se bloque, ou si le frein à main ne tient plus. Arrêtez-vous en sécurité et faites dépanner la voiture.</p></details>

<details><summary><b>Tous les combien changer les freins arrière à tambour ?</b></summary><p>Aucun nombre de kilomètres ne vaut pour toutes les voitures. C'est l'épaisseur de la garniture qui compte. Faites-la contrôler au rythme donné par le constructeur : la limite est dans la notice du véhicule.</p></details>

<details><summary><b>Faut-il changer les freins arrière des deux côtés ?</b></summary><p>Oui, sur les deux roues du même essieu. Sinon, la voiture peut tirer d'un côté au freinage.</p></details>

<details><summary><b>Faut-il changer les tambours avec le kit ?</b></summary><p>Cela dépend de leur état. Un tambour se remplace s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus. Les deux tambours du même essieu se changent ensemble.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé le kit ?</b></summary><p>Oui, si le circuit a été ouvert, par exemple pour changer les cylindres de roue, ou si de l'air a pu y entrer. L'air rend la pédale molle. Faites purger le circuit selon l'ordre et la procédure du constructeur, y compris pour l'ABS ou l'ESP. Dans tous les cas, la pédale doit être ferme avant de rouler. Sinon, ne roulez pas et faites dépanner la voiture.</p></details>

<details><summary><b>Peut-on changer un kit de frein arrière soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, bien équipée pour lever la voiture et purger le circuit. Si le circuit de freinage de votre voiture peut rester sous pression, ou si vous ne le savez pas, confiez tout le travail à un professionnel. Faites de même au moindre doute.</p></details>

<details><summary><b>Quel est le prix d'un kit de frein arrière ?</b></summary><p>Il dépend du véhicule, de la marque et du contenu de la boîte. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute.</p></details>$ql_txt$),
    ('eff5a65f-15bc-4602-a593-0278b6b086bc', '3859', 'META', 'ec66da1c832d24368855b87df419370e', '037cd40a3b3bd6138a1595daea2f983e',
     'Consulter aussi nos conseils sur le frein arrière :',
     $ql_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/machoires-de-frein">Changer les mâchoires de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/tambour-de-frein">Changer le tambour de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cable-de-frein-a-main">Changer le câble de frein à main</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.$ql_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ql_kit_freins_arriere_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QL kit_freins_arriere_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ql_kit_freins_arriere_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ql_kit_freins_arriere_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3)) THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3 : une autre colonne a changé';
  END IF;
END
$ql_kit_freins_arriere_r3$;
