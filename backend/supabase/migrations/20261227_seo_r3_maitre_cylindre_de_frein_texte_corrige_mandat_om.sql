-- =============================================================================
-- Migration : maître-cylindre de frein, texte servi de la page conseils R3 corrigé (mandat OM)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 258, 11 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : aucune étape de démontage (la partie contenait un diagnostic), essai de freinage d'urgence,
--    vitesses, durées et kilométrages sans deux sources, mots anglais, mots sans accents, liens sans
--    numéro, pièces sans raison, réponses coupées, « échange standard 30-40% moins cher ».
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon ATE »).
-- ORDRE : seule, avant ou après la R1 et le grand titre. La ligne S2_DIAG, vide, n'est pas touchée.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_maitre_cylindre_de_frein_texte_corrige_mandat_om.down.sql, à la main.

DO $om_maitre_cylindre_r3$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE om_maitre_cylindre_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO om_maitre_cylindre_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('182', '258', 'S1', 'c53e8209fdaec46e42e7664926b634eb', '5a1a19b73c1350b05400d3430a7e44eb',
     'Rôle et fonctionnement du maître-cylindre de frein :',
     $om_txt$<p>Le maître-cylindre de frein est la pièce qui transforme l'appui de votre pied sur la pédale en pression dans le circuit de freinage. Cette pression pousse le liquide de frein vers les <a href="/pieces/etrier-de-frein-78.html">étriers</a> et, avec des freins à tambour, vers les <a href="/pieces/cylindre-de-roue-277.html">cylindres de roue</a>.</p>
<p><b>Où se trouve-t-il ?</b> Sous le capot, le plus souvent du côté du conducteur. Il est fixé sur le <a href="/pieces/servo-frein-74.html">servofrein</a>, et le bocal de liquide de frein est en général posé dessus.</p>
<p>Il alimente deux circuits séparés. Si l'un fuit, l'autre freine encore, mais moins fort. Cela aide à s'arrêter, pas à continuer la route. Une panne de cette pièce peut faire perdre une partie du freinage, ou tout le freinage.</p>
<p><b>Ne le confondez pas avec trois pièces voisines :</b></p>
<ul>
<li><b>Le servofrein</b> aide votre pied à appuyer. Le maître-cylindre, lui, envoie la pression aux freins.</li>
<li><b>Le cylindre de roue</b> se trouve près de la roue, dans un frein à tambour. C'est souvent lui que l'on cherche sous le nom de « maître-cylindre de frein arrière ».</li>
<li><b>L'émetteur d'embrayage</b> sert à la pédale d'embrayage. Sur certaines voitures, il partage le même bocal de liquide.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/maitre-cylindre-de-frein">définition du maître-cylindre de frein</a>.</p>$om_txt$),
    ('183', '258', 'S2', '3fb2bb06999f92e1eb67c772c672c7cb', '9a9d2ce4921ded0110e9dceb1ec73b4b',
     'Quand changer le maître-cylindre de frein :',
     $om_txt$<p>Un maître-cylindre de frein se change dès qu'il fuit, même si la fuite est cachée à l'intérieur. Ces signes doivent vous alerter :</p>
<ul>
<li><b>La pédale descend lentement</b> quand vous gardez le pied dessus : le liquide passe peut-être à l'intérieur de la pièce, sans aucune trace dehors.</li>
<li><b>La pédale est molle, ou descend plus bas que d'habitude</b> : il y a une fuite ou de l'air dans le circuit.</li>
<li><b>La pédale reste molle après une purge bien faite</b> : faites contrôler le maître-cylindre.</li>
<li><b>Le niveau du liquide baisse vite</b> : il y a une fuite dans le circuit. Une baisse lente peut venir de l'usure des <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a>.</li>
<li><b>Une trace humide</b> se voit entre le maître-cylindre et le bocal, près du servofrein ou autour des raccords.</li>
<li><b>Le voyant rouge de frein reste allumé</b> avec le frein à main relâché : le niveau de liquide est peut-être trop bas.</li>
</ul>
<p><b>Contrôle simple :</b> voiture à l'arrêt, appuyez sur la pédale et gardez le pied dessus. Si elle descend lentement, le maître-cylindre fuit peut-être à l'intérieur. Le bloc hydraulique de l'ABS peut donner le même signe : faites confirmer la panne avant de commander.</p>
<p>Si la voiture tire d'un côté au freinage, faites d'abord contrôler les freins des roues : <a href="/blog-pieces-auto/conseils/etrier-de-frein">étrier</a>, <a href="/blog-pieces-auto/conseils/flexible-de-frein">flexible</a> ou cylindre de roue.</p>
<p>Ne roulez pas avec une fuite, une pédale qui s'enfonce ou un niveau sous le repère MIN. Si vous attendez, la pédale peut aller jusqu'au plancher et la voiture ne plus freiner assez. Selon ATE, si le voyant rouge de frein s'allume en roulant, arrêtez-vous et ne reprenez pas la route.</p>$om_txt$),
    ('3c6d0db1-079a-4b1e-80fe-073f3ac12c18', '258', 'S3', '46a8bd2a7ea7315b4d37af181bcc908b', 'a2f1d2a5b1cd0f36c3f212950cd4497f',
     'Comment choisir votre maître-cylindre de frein :',
     $om_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : la pièce doit être prévue pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Diamètre du piston</b> : il doit être le même que celui de la pièce d'origine. Un autre diamètre change l'effort à la pédale et sa course.</li>
<li><b>Raccords</b> : leur nombre, leur place et leur filetage doivent correspondre aux conduites de frein de votre voiture.</li>
<li><b>Bocal</b> : regardez s'il est fourni ou s'il faut garder le vôtre.</li>
<li><b>ABS</b> : regardez si le produit précise un montage avec ou sans ABS.</li>
<li><b>Bonne pièce</b> : ne prenez pas un servofrein, un cylindre de roue ou un émetteur d'embrayage à la place.</li>
</ul>
<p>Le <a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre de frein</a> prévu pour votre voiture s'affiche une fois le véhicule choisi. En cas de doute, le numéro d'identification du véhicule (VIN), en case E de la carte grise, aide à trouver la bonne référence.</p>$om_txt$),
    ('185', '258', 'S4_DEPOSE', '55fb08e8111bcc584d7a4632379af5d8', 'fbac159833b6da5e0a5379914b2ba2c5',
     'Démontage du maître-cylindre de frein :',
     $om_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> des gants, des lunettes de protection, une clé adaptée aux raccords, une clé dynamométrique, des chiffons, des bouchons propres pour les conduites, un récipient, de l'eau, le matériel de purge et du liquide de frein neuf du type demandé par le constructeur. Pour purger aux roues, ajoutez un cric, des chandelles et des cales.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein tant que le circuit est ouvert. Évitez tout contact du liquide de frein avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez aussitôt à grande eau et voyez un médecin.</p>
<ol>
  <li>Garez la voiture sur un sol plat et stable, puis serrez le frein à main et calez les roues.</li>
  <li>Mettez les gants et les lunettes. Placez des chiffons sous le maître-cylindre et sur la peinture autour.</li>
  <li>Nettoyez le tour du bouchon et des raccords avant d'ouvrir, pour ne pas faire entrer de saleté dans le circuit.</li>
  <li>Débranchez les fils électriques du bocal ou du maître-cylindre, s'il y en a.</li>
  <li>Notez la place de chaque conduite de frein, puis dévissez leurs raccords avec la clé adaptée. Tenez les conduites : selon Brembo, elles ne doivent être ni pliées ni déformées.</li>
  <li>Fermez aussitôt les conduites avec des bouchons propres. Si le bocal sert aussi à l'embrayage, fermez aussi son tuyau.</li>
  <li>Essuyez tout de suite le liquide qui coule, puis rincez à l'eau : il abîme la peinture.</li>
  <li>Retirez les écrous qui tiennent le maître-cylindre sur le servofrein, puis sortez-le sans forcer. Retirez aussi l'ancien joint.</li>
  <li>Regardez l'entrée du servofrein. S'il y a du liquide à l'intérieur, faites contrôler le servofrein avant de monter la pièce neuve.</li>
</ol>$om_txt$),
    ('186', '258', 'S4_REPOSE', 'b300d517a8551e5456b111965bdeab49', '7f57a112310f914dd453962683be5bc9',
     'Remontage du maître-cylindre de frein : procédure complète',
     $om_txt$<p>Un maître-cylindre neuf contient de l'air. S'il en reste dans le circuit, la pédale est molle et la voiture freine mal. Suivez toutes les étapes, dans l'ordre.</p>
<ol>
  <li>Comparez la pièce neuve avec l'ancienne : fixations, diamètre du piston, longueur, nombre et place des raccords, bocal.</li>
  <li><b>Amorcez le maître-cylindre neuf</b>, c'est-à-dire chassez l'air qu'il contient. Cela se fait en général sur un établi, pièce à plat, avec du liquide neuf : poussez lentement le piston, plusieurs fois, jusqu'à ce qu'il n'y ait plus de bulles. Si le bocal est monté loin de la pièce, l'amorçage se fait sur la voiture. Suivez la notice de la pièce.</li>
  <li>Montez le joint fourni entre le maître-cylindre et le servofrein. Il doit être bien en place et sans défaut. Ne remettez pas l'ancien joint, et ne mettez ni huile ni graisse minérale dessus : elles font gonfler le caoutchouc.</li>
  <li>Placez le maître-cylindre sur le servofrein. La tige du servofrein doit entrer dans le piston sans forcer. Si la notice demande un réglage de cette tige, faites-le avant de continuer.</li>
  <li>Serrez les écrous peu à peu, au couple donné par le constructeur. Selon Brembo, il faut les remplacer s'ils sont abîmés.</li>
  <li>Retirez les bouchons, puis rebranchez chaque conduite à sa place, sans la plier. Serrez les raccords au couple donné par le constructeur : un raccord mal serré fuit.</li>
  <li>Rebranchez les fils électriques et, s'il y en a un, le tuyau de l'embrayage.</li>
  <li>Remplissez le bocal jusqu'au repère MAX avec du liquide neuf, du type demandé par le constructeur. Ne mélangez jamais deux types de liquide de frein.</li>
  <li>Si vous devez lever la voiture pour atteindre les vis de purge, laissez d'abord refroidir les freins. Selon Toyota, ils sont très chauds juste après un trajet. Calez les roues qui restent au sol et posez la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li><b>Purgez tout le circuit, sur toutes les roues : c'est obligatoire.</b> Commencez en général par la roue la plus éloignée du maître-cylindre, mais suivez d'abord l'ordre du constructeur. Avec l'ABS ou l'ESP, un outil de diagnostic peut être nécessaire.</li>
  <li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>
  <li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal. Ne jetez pas le liquide usagé dans la nature.</li>
  <li>Appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme, puis gardez le pied dessus. Si elle est molle ou descend, ne roulez pas : refaites la purge ou faites contrôler le circuit.</li>
  <li>Si vous avez démonté des roues, remontez-les, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur.</li>
</ol>$om_txt$),
    ('8c2975b7-4c96-4fe9-8461-dcabfa816992', '258', 'S5', 'e8aa7e4881dd371b77dfe0979bfdad5d', '7d52b79de7925ffc15c936322e534a65',
     'Erreurs à éviter avec le maître-cylindre de frein :',
     $om_txt$<ol>
  <li><strong>Oublier d'amorcer la pièce neuve</strong> — l'air resté dedans rend la pédale molle → chasser l'air du maître-cylindre avant de purger les roues</li>
  <li><strong>Purger une seule roue</strong> — il peut rester de l'air dans le reste du circuit → purger toutes les roues, dans l'ordre du constructeur</li>
  <li><strong>Laisser le bocal se vider pendant la purge</strong> — de l'air rentre dans le circuit → surveiller le niveau et rajouter du liquide neuf</li>
  <li><strong>Prendre un liquide déjà ouvert ou d'un autre type</strong> — le freinage peut devenir moins sûr → utiliser du liquide neuf, du type demandé par le constructeur, sans jamais faire de mélange</li>
  <li><strong>Laisser couler du liquide sur la peinture</strong> — il l'abîme → protéger le tour de la pièce, essuyer et rincer à l'eau tout de suite</li>
  <li><strong>Oublier le servofrein</strong> — s'il est abîmé, le maître-cylindre neuf peut fuir à son tour → le contrôler pendant que la pièce est démontée</li>
  <li><strong>Plier une conduite de frein</strong> — selon Brembo, elle ne doit pas être déformée → tenir la conduite pendant que vous dévissez son raccord</li>
  <li><strong>Choisir un mauvais diamètre de piston</strong> — la pédale devient plus dure ou descend plus bas → vérifier la référence du constructeur</li>
  <li><strong>Rajouter du liquide sans chercher la fuite</strong> — le niveau baissera encore → trouver la fuite avant de rouler</li>
</ol>$om_txt$),
    ('conseil-258-S_GARAGE-1772763702183', '258', 'S_GARAGE', '2460446d94a0cb2e0c87caf3b6f3d62c', '439b0bea9d5cfbabc25c8dbddc3188c6',
     'Quand confier le remplacement du maître-cylindre de frein à un professionnel :',
     $om_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous ne savez pas si la panne vient du maître-cylindre, du servofrein ou du bloc ABS<br>- vous ne trouvez pas d'où vient la fuite<br>- une conduite de frein est rouillée, ou son raccord ne se dévisse pas<br>- il y a du liquide de frein dans le servofrein<br>- votre voiture demande un outil de diagnostic pour la purge<br>- vous n'avez pas le matériel pour amorcer la pièce et purger le circuit<br>- la pédale reste molle après la purge<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$om_txt$),
    ('9ec79f5e-c299-4468-8524-96b5151f467a', '258', 'S6', '1c3d5ff16f50cc373faaac847d462469', 'bfb456ec45553a36d884204b63c1ee73',
     'Vérifications après remplacement du maître-cylindre de frein',
     $om_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et le rester quand vous gardez le pied dessus. Si elle est molle ou s'enfonce, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Fuites</b> : moteur en marche et frein à main serré, appuyez fort sur la pédale. Regardez ensuite autour des raccords, du bocal et du servofrein. S'il y a une trace humide, ne roulez pas.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, faites chercher la fuite avant de rouler.</li>
<li><b>Voyants</b> : frein à main relâché, aucun voyant de frein ne doit rester allumé.</li>
<li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit.</li>
<li><b>Après l'essai</b> : arrêtez-vous, puis contrôlez de nouveau les raccords et le niveau.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous et faites contrôler les freins si la pédale devient molle ou descend, si du liquide coule, si un voyant de frein s'allume ou si la voiture tire d'un côté.</li>
</ul>$om_txt$),
    ('187', '258', 'S7', 'fc83f165ddc24ff6040bbcbacc354757', '3495d55e8963d73593232a35f2a97f76',
     'Pièces à contrôler et à remplacer avec le maître-cylindre de frein',
     $om_txt$<p>Le circuit est ouvert et sera purgé : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/servo-frein-74.html">Servofrein</a></strong> : Le maître-cylindre est fixé dessus. S'il y a du liquide à l'intérieur, faites-le contrôler : abîmé, il peut faire fuir la pièce neuve.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Il amène le liquide vers la roue. Remplacez-le s'il est craquelé, gonflé ou s'il fuit.</li>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong> : S'il fuit, la pédale devient molle, comme avec un maître-cylindre abîmé. Contrôlez les étriers pendant la purge.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Il se trouve dans le frein à tambour, le plus souvent à l'arrière. S'il fuit, remplacez-le avant de purger le circuit.</li>
<li><strong><a href="/pieces/agregat-de-freinage-415.html">Agrégat de freinage</a></strong> : C'est le bloc hydraulique de l'ABS. Si la pédale descend encore avec un maître-cylindre neuf, faites-le contrôler.</li>
</ul>$om_txt$),
    ('6f9edf34-8bc5-4d8c-8a20-286095c80bb7', '258', 'S8', '5492c9de1bcab154c6a8104619ddbdad', 'cf72604ce47d368329359d947287b23b',
     'Questions fréquentes sur le maître-cylindre de frein :',
     $om_txt$<details><summary><b>Comment savoir si le maître-cylindre de frein est HS ?</b></summary><p>La pédale descend lentement quand vous gardez le pied dessus, ou elle reste molle même après une purge. Le niveau du liquide peut aussi baisser, avec ou sans trace visible. Faites confirmer la panne : le bloc de l'ABS ou de l'air dans le circuit peuvent donner des signes proches.</p></details>

<details><summary><b>Peut-on rouler avec un maître-cylindre de frein défectueux ?</b></summary><p>Non. La pédale peut descendre jusqu'au plancher et la voiture ne plus freiner assez. Selon ATE, il faut faire remorquer la voiture.</p></details>

<details><summary><b>Où se trouve le maître-cylindre de frein ?</b></summary><p>Sous le capot, le plus souvent du côté du conducteur. Cherchez le bocal de liquide de frein : le maître-cylindre est en général juste dessous, fixé sur le servofrein.</p></details>

<details><summary><b>Quelle différence entre le maître-cylindre et le servofrein ?</b></summary><p>Le <a href="/blog-pieces-auto/conseils/servo-frein">servofrein</a> aide votre pied à appuyer, et le maître-cylindre envoie la pression aux freins. Les deux pièces sont fixées l'une à l'autre. Si l'une est abîmée, faites contrôler l'autre.</p></details>

<details><summary><b>Y a-t-il un maître-cylindre de frein à l'arrière, ou un de chaque côté ?</b></summary><p>Non. Une voiture a un seul maître-cylindre de frein pour toutes les roues : il n'y a donc pas deux côtés à changer. À l'arrière, dans un frein à tambour, la pièce s'appelle le <a href="/blog-pieces-auto/conseils/cylindre-de-roue">cylindre de roue</a>.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé le maître-cylindre ?</b></summary><p>Oui, toujours, et sur toutes les roues. De l'air entre dans le circuit dès qu'il est ouvert, et la pédale devient molle. Amorcez d'abord la pièce neuve, puis purgez avec du liquide neuf, du type demandé par le constructeur.</p></details>

<details><summary><b>Peut-on réparer ou réviser un maître-cylindre de frein ?</b></summary><p>Mieux vaut le remplacer. S'il fuit, à l'intérieur ou à l'extérieur, les fabricants demandent de monter une pièce neuve.</p></details>

<details><summary><b>Faut-il changer autre chose en même temps que le maître-cylindre ?</b></summary><p>Oui, le liquide de frein et le joint entre le maître-cylindre et le servofrein. Faites aussi contrôler le servofrein, les flexibles, les étriers et les cylindres de roue.</p></details>

<details><summary><b>Tous les combien changer le maître-cylindre de frein ?</b></summary><p>Aucun nombre de kilomètres ne vaut pour toutes les voitures. La pièce se change dès qu'elle fuit ou que la pédale ne tient plus.</p></details>

<details><summary><b>Peut-on changer un maître-cylindre de frein soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée. Il faut amorcer la pièce, purger tout le circuit et parfois brancher un outil de diagnostic. Au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Quel est le prix d'un maître-cylindre de frein ?</b></summary><p>Il dépend du véhicule, du type de maître-cylindre et de la marque. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre et la purge s'ajoutent.</p></details>$om_txt$),
    ('4e869425-2668-4509-919b-7b4afdd960a8', '258', 'META', '08a51c62e58043d7ddd9d41b6cbb5f73', 'fcbb9d3ff6b5705296da7e99d55c773a',
     'Consulter aussi nos conseils sur les freins :',
     $om_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/servo-frein">Changer le servofrein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.$om_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM om_maitre_cylindre_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 41 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM om_maitre_cylindre_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41 AND p.skp_pg_id = 258;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '08a024052e0b08870ee949e0f70c1d24' THEN
    RAISE NOTICE 'mandat OM maitre_cylindre_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '3412bc84ad3bb0856b6dffc86077177f' THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '3412bc84ad3bb0856b6dffc86077177f' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM om_maitre_cylindre_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM om_maitre_cylindre_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM om_maitre_cylindre_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM om_maitre_cylindre_r3)) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Remplacer le maître-cylindre de frein : symptômes et purge'::text,
           'meta_description', 'Pédale qui s''enfonce, niveau qui baisse : reconnaître un maître-cylindre de frein HS, le remplacer pas à pas et purger tout le circuit de freinage.'::text)
   WHERE p.skp_id = 41 AND p.skp_pg_id = 258
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '3412bc84ad3bb0856b6dffc86077177f';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41)
     OR '08a024052e0b08870ee949e0f70c1d24' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$om_maitre_cylindre_r3$;
