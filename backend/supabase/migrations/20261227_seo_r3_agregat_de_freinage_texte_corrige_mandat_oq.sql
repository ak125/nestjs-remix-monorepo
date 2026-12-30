-- =============================================================================
-- Migration : agrégat de freinage (bloc ABS), texte servi de la page conseils R3 corrigé (mandat OQ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 415, 10 lignes (S6 et S7 comprises) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : bloc hydraulique confondu avec tout le système ABS, conseils sur le reconditionné, codes,
--    couples, pressions et prix en euros sans deux sources, réponses coupées, liste de pièces sans raison,
--    circuit ouvert, cales et chandelles absents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon ATE », « Selon Brembo », « Selon Volkswagen », « Selon Toyota », « Selon Kia »).
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_agregat_de_freinage_texte_corrige_mandat_oq.down.sql, à la main.

DO $on_agregat_de_freinage_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE on_agregat_de_freinage_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO on_agregat_de_freinage_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('310', '415', 'S1', '2103e803872a6f66523cf17bf9221b11', '3b7c9dfea4b78cf1ec506ea63ee92c45',
     'Bloc ABS (agrégat de freinage) : rôle et emplacement',
     $oq_txt$<p>Le bloc ABS règle la pression du liquide de frein envoyée à chaque roue, pour éviter que les roues se bloquent quand vous freinez fort. On l'appelle aussi groupe hydraulique ABS ou, dans les catalogues, agrégat de freinage.</p>
<p>Il contient une pompe et des électrovannes, c'est-à-dire de petites vannes commandées par un calculateur. Quand une roue va se bloquer, elles baissent la pression de son frein, puis la font remonter. Avec l'ESP, le bloc peut aussi freiner une roue sans que vous touchiez à la pédale.</p>
<h3>Où se trouve le bloc ABS ?</h3>
<p>Le plus souvent sous le capot, sur les conduites de frein, entre le <a href="/blog-pieces-auto/conseils/maitre-cylindre-de-frein">maître-cylindre</a> et les freins des roues. Sa place exacte change selon le modèle.</p>
<h3>Bloc ABS, calculateur, capteur : quelle différence ?</h3>
<ul>
<li><b>Le bloc hydraulique</b> agit sur la pression du liquide de frein.</li>
<li><b>Le calculateur ABS</b> commande le bloc. Il est en général fixé dessus.</li>
<li><b>Le <a href="/blog-pieces-auto/conseils/capteur-abs">capteur ABS</a></b> mesure la vitesse d'une roue et l'envoie au calculateur.</li>
<li><b>Le maître-cylindre</b> envoie la pression aux freins quand vous appuyez sur la pédale. Le <b><a href="/blog-pieces-auto/conseils/servo-frein">servofrein</a></b> aide votre pied à appuyer. Ne les confondez pas avec le bloc ABS.</li>
</ul>
<p><a href="/reference-auto/agregat-de-freinage">En savoir plus : agrégat de freinage, définition et rôle mécanique</a></p>$oq_txt$),
    ('312', '415', 'S2', '70a8124bb0999f903c0401e493469abc', 'c3c94b14a7a5d69607a8757088496634',
     'Quand changer le bloc ABS : symptômes et voyant allumé',
     $oq_txt$<p>Changez le bloc ABS quand le diagnostic montre qu'il est en panne, ou s'il fuit. Un voyant ABS allumé ne suffit pas : un capteur, un câble, un fusible ou une batterie faible peuvent aussi être en cause.</p>
<h3>Quels sont les symptômes d'un bloc ABS HS ?</h3>
<ul>
<li><b>Voyant ABS ou ESP allumé</b> : il reste allumé après le démarrage ou s'allume en roulant. S'il s'allume quelques secondes au démarrage puis s'éteint, c'est normal.</li>
<li><b>Pédale qui vibre sans freinage fort</b> : l'ABS se déclenche sans raison. Faites contrôler les capteurs de roue et le bloc. Pendant un freinage d'urgence, cette vibration est normale.</li>
<li><b>Pédale molle ou qui s'enfonce</b> : il peut y avoir de l'air ou une fuite dans le circuit, ou une panne du maître-cylindre ou du bloc. Ne roulez pas.</li>
<li><b>Bruit anormal</b> : un bourdonnement ou un cliquetis vient du bloc.</li>
<li><b>Fuite de liquide de frein</b> : une trace humide apparaît autour du bloc ou de ses raccords. Ne roulez pas. Selon ATE, il faut faire remorquer la voiture.</li>
</ul>
<p>Si la voiture tire d'un côté ou freine moins bien, faites contrôler tous les freins sans attendre.</p>
<h3>Voyant ABS allumé : peut-on rouler ?</h3>
<p>Oui, mais prudemment et à vitesse modérée, jusqu'à un atelier, si le voyant ABS est allumé seul. Le freinage normal reste, mais sans antiblocage : en freinage fort, les roues peuvent se bloquer et la voiture ne répond plus au volant.</p>
<p><b>Si le voyant de frein rouge s'allume aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</b> Le freinage lui-même peut être touché. Appelez un professionnel.</p>
<h3>Que se passe-t-il si on attend ?</h3>
<p>Vous roulez sans antiblocage, et souvent sans ESP ni antipatinage. Le risque de perdre le contrôle augmente, surtout sur route mouillée ou glissante. Au contrôle technique, un voyant ABS allumé entraîne une contre-visite.</p>
<h3>Que contrôler avant d'accuser le bloc ABS ?</h3>
<p>Faites d'abord lire les codes défaut avec un appareil de diagnostic. Ils orientent la recherche, puis il faut contrôler :</p>
<ul>
<li><b>Les capteurs ABS</b> et la cible qui tourne en face d'eux.</li>
<li><b>Les câbles et les connecteurs</b> : fil coupé, contact oxydé.</li>
<li><b>Les fusibles</b> de l'ABS.</li>
<li><b>La batterie</b> : une tension trop faible peut allumer le voyant.</li>
<li><b>Le niveau du liquide de frein</b> et l'absence de fuite.</li>
</ul>$oq_txt$),
    ('conseil-415-S3-1771439197359', '415', 'S3', '88fe98a8d6ff6944bd01c4a08e4a5ffe', '2a4147240724d17777f6eddcae368070',
     'Comment choisir votre bloc ABS :',
     $oq_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Le véhicule</b> : marque, modèle, année et motorisation. Un même modèle peut avoir reçu des blocs différents. Le numéro d'identification du véhicule (VIN), en case E de la carte grise, aide à trouver la bonne référence.</li>
<li><b>La référence</b> : comparez celle du produit avec celle de la pièce d'origine. Une pièce qui lui ressemble ne suffit pas.</li>
<li><b>L'équipement</b> : ABS seul, ou ABS avec ESP. Ce ne sont pas les mêmes blocs.</li>
<li><b>Les raccords</b> : même nombre, même place et même filetage que sur l'ancien bloc.</li>
<li><b>Le connecteur</b> : mêmes broches et même forme.</li>
<li><b>Le calculateur</b> : regardez s'il est fourni avec le bloc. Selon le véhicule, il faut ensuite le coder avec un appareil de diagnostic.</li>
</ul>
<p>Les blocs prévus pour votre voiture sont sur la page <a href="/pieces/agregat-de-freinage-415.html">bloc ABS et agrégat de freinage</a>, une fois votre véhicule choisi.</p>$oq_txt$),
    ('313', '415', 'S4_DEPOSE', '8d26e3045088e098f85bb083ec7f9350', '95571c6b77bceaa6e8baaa214076b343',
     'Démontage du bloc ABS :',
     $oq_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée : une erreur de montage peut mettre les freins en panne. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> des gants, des lunettes de protection, une clé adaptée aux raccords, une clé dynamométrique, des chiffons qui ne peluchent pas, des bouchons propres pour les conduites, un récipient, de l'eau, un appareil de diagnostic adapté à la voiture, le matériel de purge et du liquide de frein neuf du type demandé par le constructeur. Pour purger aux roues, ajoutez un cric, des chandelles et des cales.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein tant que le circuit est ouvert. Selon ATE, n'utilisez pas d'air comprimé et ne déplacez pas la voiture tant qu'il est ouvert. Évitez tout contact du liquide de frein avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez aussitôt à grande eau et voyez un médecin.</p>
<ol>
  <li>Lisez et notez les codes défaut avant de débrancher quoi que ce soit. Sans cela, vous pouvez changer le bloc alors que la panne est ailleurs.</li>
  <li>Garez la voiture sur un sol plat et stable, puis serrez le frein à main et calez les roues.</li>
  <li>Coupez le contact, puis débranchez la batterie.</li>
  <li>Mettez les gants et les lunettes. Placez des chiffons sous le bloc et sur la peinture autour.</li>
  <li>Nettoyez l'extérieur du bloc et des raccords avant d'ouvrir, pour ne pas faire entrer de saleté dans le circuit.</li>
  <li>Débranchez le connecteur du calculateur et protégez-le : le liquide de frein ne doit pas couler dedans.</li>
  <li>Si la notice demande de bloquer la pédale de frein avec un outil, faites-le avant d'ouvrir le circuit.</li>
  <li>Repérez la place de chaque conduite avec une photo ou une étiquette, puis dévissez les raccords avec la clé adaptée. Tenez les conduites : selon Brembo, elles ne doivent être ni pliées ni déformées.</li>
  <li>Fermez aussitôt les conduites et les orifices du bloc avec des bouchons propres.</li>
  <li>Essuyez tout de suite le liquide qui coule, puis rincez la peinture à l'eau : il l'abîme.</li>
  <li>Retirez les fixations, puis sortez le bloc sans forcer. Ne séparez pas le calculateur du bloc, sauf si la notice le demande.</li>
</ol>$oq_txt$),
    ('314', '415', 'S4_REPOSE', 'bb5e52288e5a522ea979d7cd4c49f0cd', 'c271c00d7defb504a5f84266841d1a7f',
     'Remontage et purge du bloc ABS : procédure complète',
     $oq_txt$<p>Dès que le circuit est ouvert, de l'air y entre. S'il en reste, la pédale est molle et la voiture freine mal. Suivez toutes les étapes, dans l'ordre.</p>
<ol>
  <li>Comparez le bloc neuf avec l'ancien : référence, forme, fixations, nombre et place des raccords, connecteur. Si un point diffère, ne le montez pas.</li>
  <li>Laissez le bloc neuf dans son emballage jusqu'au montage. Ne montez pas un bloc qui est tombé ou qui a reçu un choc.</li>
  <li>Nettoyez l'emplacement du bloc et les filetages des conduites avec un chiffon propre. Faites remplacer une conduite ou un raccord abîmé.</li>
  <li>Placez le bloc sans forcer. Les trous de fixation doivent tomber en face : sinon, ce n'est pas la bonne pièce ou elle est mal placée.</li>
  <li>Rebranchez chaque conduite à sa place, sans la plier. Une inversion fausse le freinage des roues. Selon Volkswagen, retirez chaque bouchon du bloc neuf seulement au moment de brancher sa conduite : sinon, le bloc peut être mal purgé.</li>
  <li>Engagez les raccords à la main pour ne pas abîmer les filetages, puis serrez-les au couple donné par le constructeur : un raccord mal serré fuit.</li>
  <li>Serrez les fixations du bloc, elles aussi au couple donné par le constructeur.</li>
  <li>Rebranchez le connecteur, propre et sec, jusqu'au clic. Les fils ne doivent pas être tendus.</li>
  <li>Si la pédale de frein était bloquée avec un outil, retirez-le.</li>
  <li>Remplissez le bocal jusqu'au repère MAX avec du liquide neuf, du type demandé par le constructeur. Ne mélangez jamais deux types de liquide de frein.</li>
  <li>Rebranchez la batterie, mais n'allumez pas encore le contact. Allumez-le quand la notice le demande pour la purge.</li>
  <li>Si vous devez lever la voiture pour atteindre les vis de purge, laissez d'abord refroidir les freins. Selon Toyota, ils sont très chauds juste après un trajet. Calez les roues qui restent au sol et posez la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li><b>Purgez tout le circuit, sur toutes les roues : c'est obligatoire.</b> Selon le véhicule, un appareil de diagnostic doit ouvrir les électrovannes pour chasser l'air resté dans le bloc. Suivez l'ordre donné par le constructeur.</li>
  <li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>
  <li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal. Ne jetez pas le liquide usagé dans la nature.</li>
  <li>Appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme, puis gardez le pied dessus. Si elle est molle ou descend, ne roulez pas : refaites la purge ou faites contrôler le circuit.</li>
  <li>Si vous avez démonté des roues, remontez-les, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur.</li>
  <li>Avec l'appareil de diagnostic, codez le calculateur neuf et refaites les réglages si le constructeur le demande. Effacez ensuite les codes défaut, puis relisez-les.</li>
</ol>$oq_txt$),
    ('conseil-415-S5-1771439197406', '415', 'S5', '1a0d40f86f7aa0314c099e473505323d', '11172eb7a2f76bac69a349ebd657ef5b',
     'Erreurs à éviter avec le bloc ABS :',
     $oq_txt$<ol>
  <li><strong>Accuser le bloc trop vite</strong> — un capteur, un câble, un fusible ou la batterie peuvent allumer le même voyant → lire les codes défaut et contrôler ces pièces d'abord</li>
  <li><strong>Commander sans vérifier la référence</strong> — un bloc prévu pour une autre version peut ne pas fonctionner sur votre voiture → comparer la référence, l'équipement ABS ou ESP et le connecteur</li>
  <li><strong>Débrancher le connecteur avec le contact mis ou le moteur en marche</strong> — un court-circuit peut abîmer le calculateur → couper le contact et débrancher la batterie avant</li>
  <li><strong>Laisser le circuit ouvert</strong> — la saleté et l'air entrent dans le bloc et les conduites → tout boucher aussitôt</li>
  <li><strong>Inverser deux conduites</strong> — la pression n'arrive pas au bon frein → repérer chaque conduite avant de la dévisser</li>
  <li><strong>Oublier la purge ou la faire à moitié</strong> — l'air rend la pédale molle et la voiture freine mal → purger toutes les roues, avec un appareil de diagnostic si la notice le demande</li>
  <li><strong>Laisser le bocal se vider pendant la purge</strong> — de l'air rentre dans le circuit → surveiller le niveau et rajouter du liquide neuf</li>
  <li><strong>Rouler avec le voyant ABS encore allumé après le montage</strong> — l'antiblocage ne marche pas et les roues peuvent se bloquer → relire les codes défaut et faire contrôler la voiture</li>
</ol>$oq_txt$),
    ('conseil-415-S6-20260301', '415', 'S6', 'e4674bf1919bb55868f3f9468419d9f8', 'f49c854e8c483ca55432dc6868a1e99a',
     'Vérifications après remplacement du bloc ABS',
     $oq_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et le rester quand vous gardez le pied dessus. Si elle est molle ou s'enfonce, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Fuites</b> : moteur en marche et frein à main serré, appuyez fort sur la pédale. Regardez ensuite autour du bloc et de chaque raccord. S'il y a une trace humide, ne roulez pas.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, faites chercher la fuite avant de rouler.</li>
<li><b>Voyants</b> : au démarrage, les voyants ABS et ESP s'allument, puis s'éteignent après quelques secondes. Frein à main relâché, aucun voyant de frein ne doit rester allumé.</li>
<li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit.</li>
<li><b>Après l'essai</b> : arrêtez-vous, contrôlez de nouveau les raccords et le niveau, puis relisez les codes défaut. Aucun ne doit être revenu.</li>
<li><b>Déclenchement de l'ABS</b> : laissez cet essai à un professionnel, sur une zone dégagée et sans circulation.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous et faites contrôler les freins si la pédale devient molle ou descend, si du liquide coule, si un voyant de frein s'allume ou si la voiture tire d'un côté.</li>
</ul>$oq_txt$),
    ('conseil-415-S7-1771439197456', '415', 'S7', '8373bf0928e351b66c57b04868bdc9ea', '7470617b7355f49a28aca2e0a804b3be',
     'Pièces à contrôler et à remplacer avec le bloc ABS',
     $oq_txt$<p>Le circuit est ouvert et sera purgé : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : En panne, il allume le même voyant que le bloc. Contrôlez les capteurs et leurs câbles avant de commander le bloc.</li>
<li><strong><a href="/pieces/maitre-cylindre-de-frein-258.html">Maître-cylindre de frein</a></strong> : Il envoie le liquide sous pression au bloc. En panne, il laisse la pédale s'enfoncer, comme un bloc abîmé.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Il amène le liquide vers la roue. Remplacez-le s'il est craquelé, gonflé ou s'il fuit.</li>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong> : S'il fuit, la pédale devient molle. Contrôlez les étriers pendant la purge.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Il se trouve dans le frein à tambour, le plus souvent à l'arrière. S'il fuit, remplacez-le avant de purger le circuit.</li>
</ul>$oq_txt$),
    ('conseil-415-S8-1771439197511', '415', 'S8', 'be55a6b9cbbf1aab688c508cbbf10c07', '7b7f43951f460fe74468aad922a79f5c',
     'Questions fréquentes sur le bloc ABS :',
     $oq_txt$<details><summary><b>Comment savoir si le bloc ABS est HS ?</b></summary><p>Par un diagnostic. Un appareil lit les codes défaut, puis on contrôle les capteurs, les câbles, les fusibles et la batterie. Si tout est bon et que le voyant revient, il faut contrôler le bloc et son calculateur. Une fuite sur le bloc suffit à le mettre en cause.</p></details>

<details><summary><b>Peut-on rouler avec un bloc ABS défectueux ?</b></summary><p>Oui, prudemment et jusqu'à un atelier, si le voyant ABS est allumé seul et si la voiture freine normalement. Non si la pédale est molle, si du liquide coule ou si le voyant de frein rouge s'allume aussi : arrêtez-vous en lieu sûr et appelez un professionnel.</p></details>

<details><summary><b>Faut-il changer les deux côtés ?</b></summary><p>Non. Une voiture a un seul bloc ABS, relié aux freins des quatre roues.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé le bloc ABS ?</b></summary><p>Oui, toujours, et sur toutes les roues. De l'air entre dans le circuit dès qu'il est ouvert, et la pédale devient molle. Selon le véhicule, il faut un appareil de diagnostic pour chasser l'air du bloc. Même un bloc livré déjà rempli de liquide ne dispense pas de la purge.</p></details>

<details><summary><b>Peut-on changer un bloc ABS soi-même ?</b></summary><p>Mieux vaut le confier à un atelier. Il faut ouvrir le circuit de freinage, le purger, et souvent utiliser un appareil de diagnostic. Les fabricants réservent ce travail à des personnes qualifiées.</p></details>

<details><summary><b>Faut-il programmer un bloc ABS neuf ?</b></summary><p>Cela dépend du véhicule. Sur certains, le calculateur neuf doit être codé et des capteurs réglés avec un appareil de diagnostic. Vérifiez-le dans la notice du constructeur avant de commander.</p></details>

<details><summary><b>Peut-on réparer un bloc ABS ?</b></summary><p>Parfois. Cela dépend de la panne et du modèle, et il faut un atelier équipé pour tester le bloc. N'ouvrez pas le bloc vous-même : c'est une pièce de sécurité.</p></details>

<details><summary><b>Tous les combien changer le bloc ABS ?</b></summary><p>Il se change quand le diagnostic montre qu'il est en panne, ou s'il fuit.</p></details>

<details><summary><b>Faut-il changer autre chose en même temps que le bloc ABS ?</b></summary><p>Le liquide de frein, puisque le circuit est purgé avec du liquide neuf. Contrôlez aussi les <a href="/blog-pieces-auto/conseils/capteur-abs">capteurs ABS</a>, le maître-cylindre et les <a href="/blog-pieces-auto/conseils/flexible-de-frein">flexibles</a>, et remplacez seulement ceux qui sont abîmés.</p></details>$oq_txt$),
    ('conseil-415-META-20260321', '415', 'META', '0157b02da5889a07d15b3c04a4c53ea4', '73f80f1410eb8966f14937d31a32a9f5',
     'Consulter aussi nos conseils sur les freins :',
     $oq_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/capteur-abs">Changer le capteur ABS</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/maitre-cylindre-de-frein">Changer le maître-cylindre de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/servo-frein">Changer le servofrein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.$oq_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 150 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM on_agregat_de_freinage_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150 AND p.skp_pg_id = 415;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '0e20d1273d68d419a8c5818b27ea6e01' THEN
    RAISE NOTICE 'mandat OQ agregat_de_freinage_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '6abfcf8a1a5a8075387b85c7e124ea84' THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '6abfcf8a1a5a8075387b85c7e124ea84' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM on_agregat_de_freinage_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM on_agregat_de_freinage_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3)) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bloc ABS HS : symptômes, voyant allumé et remplacement'::text,
           'meta_description', 'Bloc ABS ou groupe hydraulique ABS : où il se trouve, symptômes d''une panne, contrôles avant de le changer, étapes du montage et purge des freins.'::text)
   WHERE p.skp_id = 150 AND p.skp_pg_id = 415
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '6abfcf8a1a5a8075387b85c7e124ea84';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150)
     OR '0e20d1273d68d419a8c5818b27ea6e01' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$on_agregat_de_freinage_r3$;
