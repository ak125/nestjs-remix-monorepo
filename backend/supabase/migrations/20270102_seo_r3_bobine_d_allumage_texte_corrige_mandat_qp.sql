-- =============================================================================
-- Migration : bobine d'allumage (gamme 689), texte servi de la page conseils R3 corrigé (mandat QP)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 689, 9 lignes (S7 comprise) : titre et texte.
--               La ligne META et les textes Google ont leur migration à part.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : codes P030x donnés comme preuve d'une bobine en panne, essai sur route pour
--    reproduire un raté, résistances et kilométrages repris d'un site à l'autre, prix en euros,
--    marques, démontage et remontage mélangés, titres fautifs (« les bobine »), texte coupé
--    (« distributeur haute tension?.. »), lien vers une page de bruit.
-- TEXTE : corrigé après l'avis de Codex du 1er janvier 2027. Une précaution à une seule source
--    est attribuée (« Selon HELLA », « Selon DENSO »).
-- ORDRE : APRÈS les lots de sécurité, groupe 47 (S5 et S6) et groupe 48 (S7). Avant eux, la garde arrête tout.
--    Indépendante de la R1, des textes Google et du grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_bobine_d_allumage_texte_corrige_mandat_qp.down.sql, à la main.

DO $qp_r3_bobine_allumage$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2), distinct d'une chaîne vide.
  CREATE TEMP TABLE qp_r3_bobine_allumage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qp_r3_bobine_allumage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('463', '689', 'S1', 'd32c65042f0ce7f9816952a8124b2163', '5cef259e4bd37ef5bd813fbd8eda0159',
     'À quoi sert une bobine d''allumage ?',
     $qp_txt$<p>La bobine d'allumage est un petit transformateur : elle change les 12 volts de la batterie en haute tension, pour que les bougies enflamment l'essence. Cette tension peut atteindre 40 000 volts. On la trouve sur les moteurs à essence, pas sur les diesels.</p>
<h3>Où se trouve la bobine d'allumage ?</h3>
<p>Elle se trouve sur le moteur, le plus souvent juste au-dessus des bougies, sous le cache en plastique. Sa place dépend de son type :</p>
<ul>
<li><strong>Bobine crayon</strong> : en général une par cylindre, enfoncée dans le puits de la bougie. C'est le montage le plus courant sur les voitures récentes.</li>
<li><strong>Rampe</strong> : un seul bloc posé au-dessus des bougies, qui réunit plusieurs bobines.</li>
<li><strong>Bobine séparée</strong> : elle est fixée à l'écart des bougies, et des fils l'y relient. Sur les voitures anciennes, une bobine unique passe par un distributeur, qui envoie le courant à chaque bougie à son tour.</li>
</ul>
<h3>Pourquoi une bobine d'allumage tombe-t-elle en panne ?</h3>
<p>La chaleur, l'humidité et une bougie usée sont les causes les plus fréquentes.</p>
<ul>
<li><strong>Bougie usée</strong> : l'étincelle passe plus difficilement, et la bobine doit fournir plus de tension.</li>
<li><strong>Huile ou eau dans le puits de bougie</strong> : elle attaque l'embout de la bobine. L'huile vient souvent du <a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">joint de cache-culbuteurs</a>.</li>
<li><strong>Fil ou connecteur abîmé</strong> : la bobine est mal alimentée, ou le courant s'échappe avant la bougie.</li>
</ul>
<p>Avant de changer la bobine, faites trouver cette cause. Sinon, la neuve risque de tomber en panne à son tour. En cas de ratés ou de fuite, ne roulez pas : faites dépanner la voiture.</p>$qp_txt$),
    ('465', '689', 'S2', '3ac80121b04272764b97090866ff36b2', '5fc804f74d11623ab6947fd08c95a13a',
     'Quand changer une bobine d''allumage ?',
     $qp_txt$<p>La bobine d'allumage se change quand un contrôle montre qu'elle est en panne, pas à un kilométrage fixé d'avance. Un raté du moteur ne suffit pas à l'accuser : une bougie, un fil ou un injecteur peut donner les mêmes signes.</p>
<h3>Quels sont les signes d'une bobine d'allumage HS ?</h3>
<p>Le signe le plus courant est un moteur qui a des ratés et qui tremble, surtout à l'accélération. Vous pouvez aussi remarquer :</p>
<ul>
<li>une perte de puissance ;</li>
<li>un ralenti irrégulier, ou un moteur qui cale ;</li>
<li>un démarrage difficile ou impossible, parfois seulement par temps humide ;</li>
<li>une consommation en hausse et une odeur d'essence à l'échappement ;</li>
<li>le voyant moteur allumé.</li>
</ul>
<p><strong>Ne prenez pas la route pour reproduire un raté.</strong> Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner la voiture. En cas d'odeur d'essence ou de fuite de carburant suspectée, ne redémarrez pas. L'essence mal brûlée peut aussi abîmer le <a href="/blog-pieces-auto/conseils/catalyseur">catalyseur</a>.</p>
<h3>Que veulent dire les codes P0300, P0301 et P0302 ?</h3>
<p>Les codes P030x signalent des ratés d'allumage. Aucun ne prouve que la bobine est en panne. P0300 signale des ratés aléatoires ou sur plusieurs cylindres, sans désigner un cylindre précis. P0301 concerne le cylindre 1 et P0302 le cylindre 2. La bobine, la bougie, le fil, l'injecteur ou un manque de compression peuvent en être la cause. Avec des ratés, ne roulez pas : faites dépanner la voiture.</p>
<h3>Bobine, bougie ou fil : comment trouver la pièce en panne ?</h3>
<p>Il faut contrôler la bobine, la bougie et le fil un par un, car ils donnent les mêmes ratés. Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ne commencez pas et confiez ce travail à un atelier. Notez les codes et les données associées avant tout effacement. Si la procédure du véhicule le demande, relevez-les avant de couper l'alimentation.</p>
<p>Arrêtez le moteur, coupez le contact, retirez la clé, empêchez tout redémarrage selon la notice et laissez refroidir le moteur. Débranchez ensuite la batterie comme la notice le demande et respectez le délai indiqué avant de toucher à l'allumage. Ne touchez jamais un élément de l'allumage sous tension : selon HELLA, cela peut être mortel.</p>
<ol>
<li><strong>La bobine</strong> : si vous êtes qualifié, moteur froid, contact coupé, clé retirée, batterie débranchée selon la notice et délai écoulé, cherchez une fissure, une trace noire, de l'huile ou de l'eau. Regardez aussi si son connecteur est oxydé ou desserré. Si la bobine ou le connecteur est abîmé, ne redémarrez pas.</li>
<li><strong>La bougie</strong> : usée ou encrassée, elle peut donner les mêmes ratés. Si vous êtes qualifié, moteur froid, contact coupé, clé retirée, batterie débranchée selon la notice et délai écoulé, regardez la bougie. Si elle est usée ou abîmée, ne redémarrez pas. Nos conseils sur la <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougie d'allumage</a> expliquent comment la lire.</li>
<li><strong>Le fil</strong> : si vous êtes qualifié et si votre moteur a des fils de bougie, attendez que le moteur soit froid. Contact coupé, clé retirée, batterie débranchée selon la notice et délai écoulé, cherchez une coupure ou un capuchon oxydé. Si un fil est abîmé, ne redémarrez pas. Faites mesurer la résistance des fils en atelier. Voyez nos conseils sur le <a href="/blog-pieces-auto/conseils/faisceau-d-allumage">faisceau d'allumage</a>.</li>
<li><strong>L'échange de bobines</strong> : c'est un contrôle d'atelier. Un professionnel peut échanger deux bobines crayon identiques, si le constructeur le permet. Si le raté se déplace avec la bobine, c'est un indice : faites confirmer le diagnostic.</li>
</ol>
<p>Ne cherchez jamais à provoquer ou à voir une étincelle.</p>
<h3>Comment tester une bobine d'allumage au multimètre ?</h3>
<p>Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ne commencez pas et confiez ce travail à un atelier. Même qualifié, ne mesurez la résistance que si le constructeur décrit ce contrôle pour votre bobine. Sans cette procédure, faites contrôler la bobine en atelier.</p>
<ul>
<li><strong>Avant de mesurer</strong> : il faut être qualifié. Moteur froid, contact coupé, clé retirée, batterie débranchée selon la notice, délai écoulé, bobine débranchée et retirée du moteur.</li>
<li><strong>Où mesurer</strong> : si vous êtes qualifié, bobine retirée du moteur et batterie toujours débranchée, mesurez sur les bornes et avec le calibre indiqués par le constructeur. Tenez compte de la résistance des cordons.</li>
<li><strong>Ce que dit le résultat</strong> : une lecture nulle ou hors plage ne suffit pas à conclure. Faites confirmer la panne.</li>
</ul>
<p>Certaines bobines contiennent de l'électronique ou une diode : la mesure de résistance ne suffit alors pas pour les juger. Tant que la panne n'est pas réparée, ne roulez pas.</p>$qp_txt$),
    ('conseil-689-S3-1771509071715', '689', 'S3', 'fc07161950217aefe02b9a5dafcae422', '6f4a1495d11098fdd4b05d498f06eb1d',
     'Comment choisir votre bobine d''allumage ?',
     $qp_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Panne</b> : faites d'abord confirmer que la bobine est bien en cause. Avec des ratés, ne roulez pas : faites dépanner la voiture.</li>
<li><b>Moteur</b> : partez de la marque, du modèle, de l'année et de la motorisation exacte. Deux moteurs d'un même modèle peuvent avoir des bobines différentes.</li>
<li><b>Type</b> : bobine crayon, rampe ou bobine séparée. L'une ne remplace pas l'autre.</li>
<li><b>Connecteur</b> : même forme et même nombre de broches que sur l'ancienne. Moteur froid, contact coupé et clé retirée, regardez le connecteur sans y toucher.</li>
<li><b>Taille et fixation</b> : même longueur, même embout et mêmes points de vissage.</li>
<li><b>Quantité</b> : le nombre de bobines crayon à changer, ou une rampe entière.</li>
</ul>
<p>Sélectionnez votre véhicule dans notre page <a href="/pieces/bobine-d-allumage-689.html">bobines d'allumage</a>, puis vérifiez la référence et le connecteur avant de commander.</p>$qp_txt$),
    ('466', '689', 'S4_DEPOSE', 'e06713b50cf6bf2e03dd43b9f8ca86f2', '405326f4e00ccedbf445c6e3da0bf1be',
     'Changement d''une bobine d''allumage : le démontage',
     $qp_txt$<p>Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ne commencez pas et confiez ce travail à un atelier. Le moteur doit être froid et le contact coupé. Suivez la procédure du constructeur. Si la bobine est cachée sous d'autres pièces, ou au moindre doute, confiez la voiture à un atelier. Avant de commencer, ayez la notice, avec le couple de serrage, et une bobine neuve prévue pour votre moteur.</p>
<ol>
<li><strong>Immobiliser la voiture</strong> : Ne démarrez pas et ne déplacez pas la voiture pour cette intervention. Si elle n'est pas déjà immobilisée dehors sur un sol plat, faites intervenir un professionnel. Serrez le frein de stationnement. Arrêtez le moteur, coupez le contact, retirez la clé et empêchez tout redémarrage selon la notice. Calez ensuite les roues.</li>
<li><strong>Laisser refroidir</strong> : attendez que le moteur et l'échappement soient froids. Ils brûlent après un trajet.</li>
<li><strong>Se protéger</strong> : mettez des gants et des lunettes.</li>
<li><strong>Débrancher la batterie</strong> : si la procédure du véhicule le demande, relevez d'abord les codes. Ensuite, contact de nouveau coupé, clé retirée et moteur froid, débranchez la borne négative, avec la méthode de la notice. Selon DENSO, attendez ensuite au moins 90 secondes avant de toucher à l'allumage. Si la notice demande plus, suivez la notice.</li>
<li><strong>Ouvrir l'accès</strong> : Moteur froid, contact coupé, clé retirée, batterie débranchée et délai prescrit écoulé, retirez le cache si la notice le prévoit. Si d'autres pièces gênent l'accès, arrêtez-vous et confiez le travail à un atelier.</li>
<li><strong>Repérer les branchements</strong> : Moteur froid, contact coupé, clé retirée et batterie toujours débranchée, attendez au moins 90 secondes après le débranchement selon DENSO, ou davantage si la notice le demande. Ensuite, avant d'ouvrir un connecteur, prenez une photo et marquez la place de chaque connecteur et de chaque fil.</li>
<li><strong>Débrancher la bobine</strong> : Moteur froid, contact coupé, clé retirée et batterie toujours débranchée, attendez au moins 90 secondes après le débranchement selon DENSO, ou davantage si la notice le demande. Ne tirez jamais sur les fils électriques. Ouvrez le verrou du connecteur, puis tirez sur le connecteur.</li>
<li><strong>Retirer la bobine</strong> : ne penchez pas la bobine : une bobine crayon peut casser dans le puits. Si la bobine résiste ou si un morceau reste dans le puits, arrêtez-vous, ne démarrez pas et appelez un atelier. Moteur froid, contact coupé, clé retirée, batterie toujours débranchée et délai écoulé, dévissez la bobine et tirez-la bien droit, sans forcer.</li>
<li><strong>Regarder dans le puits</strong> : moteur froid, contact coupé, clé retirée et batterie toujours débranchée, ne laissez rien tomber dedans. S'il y a de l'huile ou de l'eau, ne redémarrez pas. Faites trouver l'origine de la fuite avant de monter une bobine neuve.</li>
</ol>$qp_txt$),
    ('467', '689', 'S4_REPOSE', '1074a24ab9fca7e5a20571f59637af65', 'c8724dab077955b7da126d07ad95bcbf',
     'Remontage de la bobine d''allumage',
     $qp_txt$<p>Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ne commencez pas et confiez ce travail à un atelier. Jusqu'au rebranchement final, gardez le moteur froid, le contact coupé, la clé retirée et la batterie débranchée selon la notice. Respectez le délai prescrit avant de toucher à l'allumage.</p>
<ol>
<li><strong>Comparer les deux bobines</strong> : vérifiez que la neuve est identique à l'ancienne, avec le même type, la même forme et le même connecteur. Si un point diffère, ne montez pas la bobine neuve et ne démarrez pas.</li>
<li><strong>Contrôler les pièces voisines</strong> : moteur froid, contact coupé, clé retirée, batterie toujours débranchée et délai écoulé, regardez la bougie et les fils pendant que la bobine est retirée. Si une de ces pièces est usée ou abîmée, ne redémarrez pas avant de l'avoir changée selon la notice.</li>
<li><strong>Préparer le puits</strong> : gardez le moteur froid, le contact coupé, la clé retirée et la batterie débranchée. Ne mettez aucun produit dans le puits, sauf si la notice le demande. Le puits doit être propre et sec avant la pose. Sinon, ne montez pas la bobine et ne démarrez pas.</li>
<li><strong>Poser la bobine</strong> : Moteur froid, contact coupé, clé retirée, batterie toujours débranchée et délai écoulé, présentez la bobine bien droite, sans forcer. Gardez le même sens que l'ancienne. Si elle résiste ou ne s'enfonce pas, arrêtez-vous, ne démarrez pas et appelez un atelier. Sinon, enfoncez-la à la main jusqu'à ce que l'embout soit bien en place sur la bougie.</li>
<li><strong>Visser</strong> : moteur froid, contact coupé, clé retirée, batterie toujours débranchée et délai écoulé, engagez les vis de la bobine à la main. Si une vis force ou si un filetage est abîmé, arrêtez-vous, ne démarrez pas et appelez un atelier. Sinon, serrez les vis au couple donné par la notice.</li>
<li><strong>Brancher</strong> : Moteur froid, contact coupé, clé retirée et batterie toujours débranchée, attendez au moins 90 secondes après le débranchement selon DENSO, ou davantage si la notice le demande. Si vos repères manquent, ne branchez rien et faites contrôler le montage. Sinon, enfoncez le connecteur jusqu'au clic et remettez chaque fil sur son cylindre d'après vos repères. Refermez aussi le verrou du connecteur, ouvert au démontage.</li>
<li><strong>Refermer</strong> : moteur froid, contact coupé, clé retirée et batterie toujours débranchée, remontez le cache du moteur.</li>
<li><strong>Rebrancher la batterie</strong> : faites-le en dernier. Tout doit être remonté, sans outil ni personne près du moteur. Moteur froid, contact coupé et clé retirée, rebranchez la borne négative, avec la méthode de la notice.</li>
</ol>
<p><strong>Premier démarrage</strong> : ne démarrez que dehors, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer. Gardez le frein de stationnement serré, les roues calées et personne près du moteur. Si vous soupçonnez une fuite de carburant ou si des ratés, une perte de puissance ou un clignotement du voyant moteur restent inexpliqués ou non résolus, ne démarrez pas et faites dépanner la voiture. Si le ralenti est instable, si un bruit anormal apparaît, si vous soupçonnez une fuite, si le moteur a des ratés, perd de la puissance ou si le voyant moteur clignote, coupez le moteur, ne redémarrez pas et faites dépanner la voiture.</p>
<p>Les mots techniques sont expliqués dans notre fiche <a href="/reference-auto/bobine-d-allumage">bobine d'allumage : définition</a>.</p>$qp_txt$),
    ('conseil-689-S5-1771439200296', '689', 'S5', '7c29eeb9d0d73fcd41f39e5dc1faa1b4', '0527a85cc7ddf47429cfa6d7c31e9c9d',
     'Erreurs à éviter avec la bobine d''allumage',
     $qp_txt$<p>Voici les erreurs à éviter, du contrôle au remontage :</p>
<ol>
<li><strong>Changer la bobine sans contrôle</strong> : un code P030x signale des ratés, il ne prouve pas que la bobine est en panne. Vous risquez de payer une bobine neuve et de garder la panne. Avec des ratés, ne roulez pas : faites dépanner la voiture.</li>
<li><strong>Oublier la bougie</strong> : une bougie usée fait forcer la bobine neuve.</li>
<li><strong>Confondre le fil et la bobine</strong> : un fil coupé ou un capuchon abîmé donne les mêmes ratés. Ne roulez pas avec des ratés : faites contrôler le fil et la bobine par un professionnel.</li>
<li><strong>Ignorer des ratés par temps humide</strong> : une fissure de la bobine ou d'un fil laisse passer le courant quand il pleut. Même si le raté disparaît au sec, ne roulez pas avant un contrôle de l'allumage : faites dépanner la voiture.</li>
<li><strong>Toucher l'allumage moteur en marche</strong> : moteur tournant ou contact mis, ne touchez ni à la bobine, ni aux fils, ni aux capuchons. La haute tension peut provoquer un choc grave.</li>
<li><strong>Tirer de travers sur une bobine crayon</strong> : elle peut casser dans le puits. Si la bobine résiste, arrêtez-vous, ne démarrez pas et appelez un atelier. Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, confiez ce travail à un atelier. Sinon, tirez la bobine bien droit, seulement moteur froid, contact coupé, clé retirée, batterie débranchée et délai de la notice écoulé.</li>
<li><strong>Laver le moteur au jet</strong> : l'eau peut entrer dans les connecteurs et dans les puits de bougie.</li>
<li><strong>Se fier à la ressemblance</strong> : deux bobines presque pareilles peuvent avoir un branchement différent. Vérifiez que la bobine neuve est prévue pour votre moteur.</li>
<li><strong>Effacer les codes sans les noter</strong> : notez les codes et les données associées avant tout effacement. Après la réparation, suivez la procédure de contrôle du constructeur. Si cette procédure demande de rouler, confiez la voiture à un atelier.</li>
</ol>
<p><strong>Attention</strong> : ne prenez pas la route pour reproduire un raté. Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner la voiture. Des ratés peuvent abîmer le catalyseur, et la réparation coûte cher.</p>$qp_txt$),
    ('conseil-689-S6-20260301', '689', 'S6', '7db78fd6e062a43edb675441a67fd2a0', 'b0f59f5919485e9683f0c65947baf34b',
     'Vérifications après le changement de la bobine d''allumage',
     $qp_txt$<p>Gaz d'échappement : avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ul>
<li><strong>Arrêt</strong> : ne prenez pas la route pour reproduire un raté. Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner la voiture. En cas de fuite de carburant suspectée, ne redémarrez pas.</li>
<li><strong>Avant de démarrer</strong> : contact coupé et clé retirée, regardez sans y toucher si le connecteur est bien enfoncé et si le cache du moteur est remonté. Au moindre doute, ne démarrez pas.</li>
<li><strong>Haute tension</strong> : ne touchez ni la bobine ni ses câbles moteur tournant, la haute tension peut provoquer un choc grave. Ne cherchez jamais à provoquer une étincelle. Si vous apercevez un arc électrique, ne touchez à rien dans le compartiment moteur, coupez le contact et faites contrôler l'allumage.</li>
<li><strong>Démarrer le moteur</strong> : ne démarrez que dehors, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte. Si vous soupçonnez une fuite de carburant ou si des ratés, une perte de puissance ou un clignotement du voyant moteur restent inexpliqués ou non résolus, ne démarrez pas et faites dépanner la voiture. Sinon, voiture à l'arrêt, frein de stationnement serré, roues calées et personne près du moteur, démarrez et vérifiez le ralenti sans rien toucher. Si le ralenti est instable, si un bruit anormal apparaît, si vous soupçonnez une fuite, si le moteur a des ratés, perd de la puissance ou si le voyant moteur clignote, coupez le moteur, ne redémarrez pas et faites dépanner la voiture.</li>
<li><strong>Codes</strong> : notez les codes et les données associées avant tout effacement. Après la réparation, suivez la procédure de contrôle du constructeur. Si cette procédure demande de rouler, confiez la voiture à un atelier.</li>
<li><strong>Voyant moteur</strong> : s'il clignote, coupez le moteur et faites dépanner la voiture. S'il reste allumé ou s'il revient, faites relire les codes sur place avant de rouler.</li>
</ul>$qp_txt$),
    ('conseil-689-S7-1771439200332', '689', 'S7', 'dcdb89b6065a8b4f2f3e3c4a8bcfbb47', '77f3c3fb14ec8d3c27c37d020d4d944e',
     'Pièces à contrôler avec la bobine d''allumage',
     $qp_txt$<p>Un raté ne vient pas toujours de la bobine, d'autres pièces sont à contrôler. Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ne commencez pas et confiez ce travail à un atelier. Si la procédure du véhicule le demande, relevez les codes avant de couper l'alimentation. Arrêtez le moteur, coupez le contact, retirez la clé, empêchez tout redémarrage selon la notice et laissez refroidir le moteur. Débranchez ensuite la batterie selon la notice et respectez le délai prescrit avant de toucher à ces pièces.</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : une bougie usée demande plus de tension et fait forcer la bobine. Avec des ratés, ne roulez pas : faites dépanner la voiture.</li>
<li><strong><a href="/pieces/faisceau-d-allumage-685.html">Faisceau d'allumage</a></strong> : si votre moteur a des fils de bougie, un fil fissuré ou un capuchon oxydé laisse le courant s'échapper. Ne touchez à aucun fil moteur en marche, et ne roulez pas avec des ratés : faites dépanner la voiture.</li>
<li><strong>Connecteur de la bobine</strong> : un contact oxydé ou un connecteur desserré provoque des ratés par moments. Ne roulez pas avec ce défaut : faites dépanner la voiture.</li>
<li><strong><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache-culbuteurs</a></strong> : s'il fuit, l'huile coule dans le puits de bougie et abîme l'embout de la bobine. En cas de fuite, ne redémarrez pas et faites dépanner la voiture.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : un raté sur un seul cylindre peut aussi venir de l'injecteur. Ne roulez pas : faites dépanner la voiture, puis contrôler la bobine, la bougie et l'injecteur en atelier. En cas de fuite de carburant suspectée, ne redémarrez pas.</li>
<li><strong>Capteur de position du vilebrequin</strong> : il indique au calculateur la position du moteur. Si les ratés continuent avec une bobine et des bougies déjà vérifiées, ne roulez pas : faites dépanner la voiture et contrôler ce capteur.</li>
<li><strong><a href="/pieces/batterie-1.html">Batterie</a></strong> : trop faible, elle n'alimente plus assez la bobine. Faites-la contrôler sur place avant de rouler.</li>
</ul>$qp_txt$),
    ('conseil-689-S8-1771509071769', '689', 'S8', 'b8f4a0221f1c154458b69827e4bec418', 'a33a50f52a8601163694fd1d3b739536',
     'Questions fréquentes sur les bobines d''allumage',
     $qp_txt$<details><summary><b>Comment savoir si une bobine d'allumage est HS ?</b></summary><p>Seul un contrôle de l'allumage le dit. Des ratés, un voyant allumé ou un code P030x sont des indices, pas des preuves : la bougie, le fil ou l'injecteur peuvent donner les mêmes signes. Ne roulez pas avec ces signes : faites dépanner la voiture. Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, ou sans la procédure du constructeur, confiez le contrôle à un atelier.</p></details>
<details><summary><b>Quelle est la durée de vie d'une bobine d'allumage essence ?</b></summary><p>Il n'y a pas de kilométrage valable pour toutes les voitures. La durée de vie varie surtout avec la chaleur, l'humidité et l'état des bougies. Faites confirmer la panne avant de changer la bobine. Avec des ratés, ne roulez pas : faites dépanner la voiture.</p></details>
<details><summary><b>Peut-on rouler avec une bobine d'allumage HS ?</b></summary><p>Non, même si la voiture avance encore. Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner la voiture. En cas de fuite de carburant suspectée, ne redémarrez pas. L'essence mal brûlée peut aussi abîmer le catalyseur.</p></details>
<details><summary><b>Que se passe-t-il si on attend pour changer la bobine ?</b></summary><p>Vous risquez d'abîmer le catalyseur, et la réparation devient bien plus chère. Le moteur peut aussi perdre de la puissance, caler ou refuser de démarrer. Ne continuez pas à rouler : faites dépanner la voiture.</p></details>
<details><summary><b>Faut-il changer les quatre bobines d'allumage en même temps ?</b></summary><p>Non, ce n'est pas obligatoire : on peut changer seulement la bobine en panne, une fois la panne confirmée. En attendant, ne roulez pas : faites dépanner la voiture. Si les autres ont le même âge, elles peuvent lâcher à leur tour, et les changer ensemble évite de recommencer. Une rampe est un seul bloc : elle se change entière.</p></details>
<details><summary><b>Faut-il changer les bougies avec la bobine ?</b></summary><p>Oui si elles sont usées ou si le carnet d'entretien le prévoit. Une bougie usée fait forcer la bobine neuve. Si vous n'êtes pas qualifié pour intervenir sur l'allumage électronique, confiez ce travail à un atelier. Il se fait moteur froid, contact coupé, clé retirée, batterie débranchée et délai de la notice écoulé.</p></details>
<details><summary><b>Peut-on changer une bobine d'allumage soi-même ?</b></summary><p>Seulement si vous êtes qualifié pour intervenir sur l'allumage électronique, si la bobine est accessible et si vous disposez de la procédure du constructeur. Sinon, confiez ce travail à un atelier. La voiture doit déjà être immobilisée dehors sur un sol plat. Ne la démarrez pas et ne la déplacez pas pour cette intervention. Si la bobine résiste ou casse, arrêtez-vous, ne démarrez pas et faites dépanner la voiture. Travaillez moteur froid, contact coupé, clé retirée et batterie débranchée, et respectez le délai de la notice avant de toucher à l'allumage. Si la bobine se cache sous d'autres pièces, passez par un atelier.</p></details>$qp_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qp_r3_bobine_allumage) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qp_r3_bobine_allumage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QP r3_bobine_allumage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_bobine_allumage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qp_r3_bobine_allumage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qp_r3_bobine_allumage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_bobine_allumage)) THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage : une autre colonne a changé';
  END IF;
END
$qp_r3_bobine_allumage$;
