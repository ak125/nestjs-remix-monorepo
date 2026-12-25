-- Retour arrière du lot transversal du mandat NU : remet les textes d'origine. Seule différence :
-- gamme 596, « aspire » devient « aspiré » (déclencheur d'accents de la table). À la main seulement.
-- S'arrête sans rien écrire si une ligne a changé depuis.

DO $nu_transversal_retour$
DECLARE
  v_total  constant integer := 31;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_transversal_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_transversal_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('2', '2', 'ca7167582663f35468d89e092b98581c', '60e211495585b3800c1794ac34c92a1b',
     $nu_txt$<h2>Démarreur voiture : rôle, types et références compatibles</h2>
<p>Le <strong>démarreur</strong> est le moteur électrique qui applique une rotation initiale au moteur thermique pour déclencher le démarrage. Alimenté par la batterie, il entraîne le volant moteur via un pignon qui s'engage et se désengage automatiquement (lanceur). Le démarreur ne fonctionne que quelques secondes à chaque démarrage, mais les contraintes mécaniques et électriques sont considérables — courant de démarrage de 100 à 400 ampères.</p>
<p>Un démarreur défaillant se manifeste par un <strong>claquement sec sans entraînement</strong> (lanceur usé), un démarrage laborieux (balais usés) ou un silence complet (solénoïde HS). Sa durée de vie est de <strong>150 000 à 300 000 démarrages</strong>. Sur AutoMecanik, nous proposons plus de <strong>71 000 références</strong> de démarreurs neufs et reconditionnés.</p>

<h2>Démarreur : trouvez la référence compatible avec votre véhicule</h2>
<p>Le démarreur est une pièce aux <strong>caractéristiques électriques et mécaniques spécifiques</strong> à chaque motorisation. La puissance (en kW), le nombre de dents du pignon, le sens de rotation et le type de fixation varient selon le moteur.</p>
<ul>
<li><strong>Puissance</strong> : 0,8 kW (citadine essence) à 3 kW+ (diesel, utilitaire)</li>
<li><strong>Tension</strong> : 12V (tourisme) ou 24V (poids lourds)</li>
<li><strong>Nombre de dents du pignon</strong> : doit correspondre à la couronne du volant moteur (9, 10, 11, 13 dents)</li>
<li><strong>Fixation</strong> : 2 ou 3 boulons, orientation spécifique au bloc moteur</li>
<li><strong>Système stop & start</strong> : certains véhicules récents utilisent un démarreur renforcé ou un alterno-démarreur</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher uniquement les démarreurs <strong>100 % compatibles</strong>.</p>

<h2>Marques de démarreurs : Bosch, Valeo, Denso</h2>
<p>Le démarreur est un composant de précision électromécanique. Le choix de la marque impacte la <strong>fiabilité de démarrage</strong> et la durée de vie :</p>
<ul>
<li><strong>Bosch</strong> — Leader mondial. Fournisseur OE de la majorité des constructeurs européens. Gamme neuve et reconditionnée (échange standard). Fiabilité éprouvée sur des millions de véhicules.</li>
<li><strong>Valeo</strong> — Fournisseur OE de PSA, Renault, Hyundai/Kia. Spécialiste des systèmes stop & start (démarreur renforcé i-StARS). Excellent pour les véhicules français.</li>
<li><strong>Denso</strong> — Équipementier japonais premium. Fournisseur OE de Toyota, Honda. Démarreurs compacts et silencieux à haut rendement.</li>
<li><strong>Hella</strong> — Spécialiste électrique (groupe FORVIA). Gamme aftermarket étendue, bon rapport qualité-prix.</li>
</ul>
<p>Pour un usage standard, Bosch ou Valeo en échange standard offrent le meilleur rapport qualité-prix. Consultez la <a href="/reference-auto/demarreur">fiche technique démarreur</a>.</p>

<h2>Démarreur prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un démarreur varie de <strong>85 € à 334 €</strong> selon la marque et l'état (neuf ou reconditionné) :</p>
<ul>
<li><strong>Démarreur reconditionné (échange standard)</strong> : 85 à 150 € — démonté, contrôlé, remis à neuf (balais, solénoïde, lanceur, roulements) et testé. Idéal pour les véhicules de plus de 5 ans.</li>
<li><strong>Démarreur neuf équipementier</strong> : 150 à 250 € — Bosch, Valeo, Denso. Qualité OE complète, aucun historique.</li>
<li><strong>Démarreur stop & start / renforcé</strong> : 250 à 334 € — pour véhicules avec système start-stop (milliers de démarrages par trajet).</li>
</ul>
<p>En échange standard, vous renvoyez votre ancien démarreur (consigne remboursée). Vérifiez aussi l'état de la batterie et de la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a>. Notre <a href="/blog-pieces-auto/guide-achat/demarreur">guide d'achat démarreur</a> détaille les critères.</p>

<h2>Types de démarreurs : classique, renforcé et alterno-démarreur</h2>
<ul>
<li><strong>Démarreur classique</strong> — Moteur à courant continu avec lanceur à engrenage. Le plus répandu. Conçu pour 50 000 à 100 000 démarrages.</li>
<li><strong>Démarreur renforcé (stop & start)</strong> — Version durcie pour les systèmes start-stop : jusqu'à 500 000 démarrages. Balais et solénoïde renforcés, pignon à engrenage silencieux.</li>
<li><strong>Alterno-démarreur (ISG/BSG)</strong> — Machine réversible qui sert à la fois de démarreur et d'alternateur. Utilisé sur les véhicules mild-hybrid. Remplacement par un spécialiste uniquement.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le démarreur (lance le moteur) avec l'<a href="/pieces/alternateur-4.html">alternateur</a> (recharge la batterie moteur tournant). Un problème de démarrage n'est pas toujours lié au démarreur — vérifiez d'abord la batterie et le <a href="/pieces/contacteur-demarreur-682.html">contacteur démarreur</a>.</p>

<h2>Commander votre démarreur en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours. Sélectionnez votre véhicule, comparez neuf vs reconditionné, et ajoutez au panier.</p>
<p>Après montage, vérifiez que le démarreur tourne librement sans bruit anormal. Contrôlez la tension de la batterie (12,6V minimum au repos). Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-demarreur">guide conseils démarreur</a> détaille les vérifications.</p>

<h2>Questions fréquentes sur le démarreur</h2>
<details><summary>Comment savoir si mon démarreur est HS ?</summary>
<p>Claquement sec au contact sans entraînement du moteur, démarrage lent malgré une batterie chargée, ou silence complet. Testez la batterie d'abord — si elle est bonne (>12,4V) et que le démarreur ne réagit pas, il est en cause.</p>
</details>
<details><summary>Démarreur neuf ou reconditionné ?</summary>
<p>Le reconditionné (Bosch, Valeo) offre une qualité OE vérifiée à 30-50 % moins cher. Chaque pièce d'usure est remplacée et testée. Idéal pour les véhicules de plus de 5 ans.</p>
</details>
<details><summary>Peut-on changer un démarreur soi-même ?</summary>
<p>Oui si le démarreur est accessible (souvent sous le collecteur d'admission ou derrière le moteur). Débrancher la batterie, dévisser 2-3 boulons, débrancher le câble d'alimentation. Comptez 1 à 2 heures selon l'accessibilité.</p>
</details>
<details><summary>Tous les combien changer le démarreur ?</summary>
<p>Pas de périodicité fixe. Durée de vie de 150 000 à 300 000 démarrages (10 à 20 ans en usage normal). Remplacement uniquement sur panne ou signe de faiblesse.</p>
</details>
<details><summary>Mon démarreur tourne dans le vide : que faire ?</summary>
<p>Le lanceur (pignon) ne s'engage plus correctement dans la couronne du volant moteur. Le démarreur doit être remplacé. Vérifiez aussi l'état de la couronne — si elle est usée, le nouveau démarreur patinera aussi.</p>
</details>$nu_txt$,
     'Démarreur : sélectionnez votre véhicule | AutoMecanik',
     'Démarreur : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Démarreur | Bosch, Valeo, Denso | AutoMecanik',
     'Démarreur dès 85€. Bosch, Valeo, Denso — 71 000+ références compatibles. Neuf ou reconditionné. Livraison 24-48h.'),
    ('3', '4', '9083860212f5a8290731ae8380d1b492', 'c574ed83c02ea5684957daf09bf85a4c',
     $nu_txt$<h2>Alternateur voiture : rôle, types et références compatibles</h2>
<p>L'<strong>alternateur</strong> est le générateur électrique du véhicule. Entraîné par la courroie d'accessoire, il recharge la <strong>batterie</strong> et alimente tous les équipements électriques (phares, climatisation, autoradio, capteurs moteur) dès que le moteur tourne. Sans alternateur fonctionnel, la batterie se vide en quelques dizaines de minutes de conduite — le véhicule finit par caler.</p>
<p>L'alternateur est une pièce à longue durée de vie (<strong>150 000 à 300 000 km</strong> en moyenne), mais ses composants internes (régulateur de tension, roulements, balais de charbon, diodes) s'usent progressivement. Un remplacement préventif avant l'hiver, lorsque les premiers signes de faiblesse apparaissent, évite la panne en bord de route. Sur AutoMecanik, nous proposons plus de <strong>107 000 références</strong> d'alternateurs neufs et reconditionnés.</p>

<h2>Alternateur : trouvez la référence compatible avec votre véhicule</h2>
<p>L'alternateur est une pièce aux <strong>caractéristiques électriques et mécaniques spécifiques</strong> à chaque motorisation. Un même modèle de véhicule peut utiliser des alternateurs différents selon la puissance moteur, la présence de la climatisation ou le type de poulie (fixe ou débrayable). Voici les critères essentiels :</p>
<ul>
<li><strong>Ampérage</strong> : de 70A (citadine essence) à 220A+ (SUV diesel avec équipements). Doit correspondre à la consommation électrique du véhicule</li>
<li><strong>Tension</strong> : 12V (véhicules de tourisme) ou 24V (poids lourds, utilitaires)</li>
<li><strong>Type de poulie</strong> : fixe (standard) ou débrayable / à roue libre (OAP/OAD) — absorbe les à-coups du moteur diesel</li>
<li><strong>Fixation et connectique</strong> : position de montage, nombre de gorges de la poulie, type de connecteur</li>
<li><strong>Régulateur intégré ou séparé</strong> : selon le modèle, le régulateur peut être remplaçable seul ou intégré à l'alternateur</li>
</ul>
<p>Notre sélecteur filtre parmi les 107 000+ références pour ne vous montrer que les alternateurs <strong>100 % compatibles</strong> avec votre motorisation.</p>

<h2>Marques d'alternateurs : Bosch, Valeo, Denso</h2>
<p>L'alternateur est un composant de précision avec des tolérances électriques strictes. Le choix de la marque impacte directement la <strong>fiabilité de charge</strong> et la durée de vie :</p>
<ul>
<li><strong>Bosch</strong> — Leader mondial des alternateurs OE. Fournisseur de la majorité des constructeurs européens. Gamme neuve et reconditionnée (échange standard) avec contrôle qualité OE. Plus de 9 000 références disponibles.</li>
<li><strong>Valeo</strong> — Équipementier français de premier plan. Fournisseur OE de PSA, Renault et de nombreux constructeurs asiatiques. Expertise reconnue sur les poulies débrayables et les alternateurs réversibles (systèmes mild-hybrid).</li>
<li><strong>Denso</strong> — Équipementier japonais premium. Fournisseur OE de Toyota, Honda et Subaru. Alternateurs compacts à haut rendement, faible bruit.</li>
<li><strong>Hella</strong> — Spécialiste de l'électricité automobile (groupe FORVIA). Gamme étendue avec un bon rapport qualité-prix pour le marché de remplacement.</li>
</ul>
<p>Pour un usage quotidien, Bosch ou Valeo en échange standard offrent un excellent rapport qualité-prix. Pour un véhicule japonais, Denso est le choix naturel. Consultez la <a href="/reference-auto/alternateur">fiche technique alternateur</a> pour les spécifications détaillées.</p>

<h2>Alternateur prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un alternateur varie de <strong>61 € à 441 €</strong> selon la marque, l'ampérage et l'état (neuf ou reconditionné) :</p>
<ul>
<li><strong>Alternateur reconditionné (échange standard)</strong> : 61 à 180 € — pièce démontée, contrôlée, remise à neuf (roulements, régulateur, balais, diodes) et testée. La meilleure option pour les véhicules de plus de 5 ans.</li>
<li><strong>Alternateur neuf équipementier</strong> : 180 à 350 € — Bosch, Valeo, Denso. Aucun historique d'usage, garantie constructeur complète.</li>
<li><strong>Alternateur neuf haute puissance</strong> : 350 à 441 € — 180A+, poulies débrayables, véhicules récents à forte consommation électrique (stop & start, hybride léger).</li>
</ul>
<p>En échange standard, vous recevez un alternateur reconditionné et renvoyez votre ancien (consigne remboursée). C'est la solution la plus économique et la plus écologique. Vérifiez aussi l'état de la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a> et de la <a href="/pieces/poulie-d-alternateur-1108.html">poulie d'alternateur</a> — une poulie débrayable défaillante détruit un alternateur neuf en quelques mois.</p>

<h2>Types d'alternateurs : neuf, reconditionné et haute puissance</h2>
<p>Plusieurs options s'offrent à vous selon votre véhicule et votre budget :</p>
<ul>
<li><strong>Alternateur neuf OE/OES</strong> — Pièce identique à l'origine. Garantie complète. Idéal pour les véhicules récents ou sous garantie constructeur.</li>
<li><strong>Alternateur reconditionné (échange standard)</strong> — Solution plébiscitée par les professionnels. Chaque unité est démontée, contrôlée poste par poste (régulateur, stator, rotor, roulements, diodes, balais), remplacée si nécessaire et testée en charge. Qualité OE vérifiée à 30-50 % moins cher.</li>
<li><strong>Alternateur haute puissance</strong> — Pour véhicules équipés de systèmes stop & start, mild-hybrid ou avec une forte consommation électrique. Ampérage supérieur au standard, poulie débrayable intégrée.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas l'alternateur (recharge la batterie moteur tournant) avec le <a href="/pieces/demarreur-2.html">démarreur</a> (lance le moteur au démarrage) ni avec la batterie (stocke l'énergie). Un voyant batterie allumé ne signifie pas forcément que la batterie est en cause — c'est souvent l'alternateur. Consultez notre <a href="/blog-pieces-auto/guide-achat/alternateur">guide d'achat alternateur</a>.</p>

<h2>Commander votre alternateur en stock — livraison rapide</h2>
<p>Tous nos alternateurs sont expédiés depuis la France. Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours pour toute pièce non montée.</p>
<p>Sélectionnez votre véhicule, comparez les options (neuf vs reconditionné), vérifiez l'ampérage et le type de poulie, et ajoutez au panier. Pour les pièces en échange standard, la consigne est remboursée au retour de votre ancienne pièce.</p>
<p>Après montage, contrôlez la <strong>tension de charge au multimètre</strong> : entre 13,5V et 14,5V moteur tournant au ralenti. Une tension en dehors de cette plage signale un problème de régulateur ou de câblage. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-alternateur">guide conseils alternateur</a> détaille les vérifications post-montage.</p>

<h2>Questions fréquentes sur l'alternateur</h2>
<details><summary>Alternateur OE, OES ou échange standard : que choisir ?</summary>
<p>Les alternateurs OES (Bosch, Valeo, Denso) sont de qualité première monte. L'échange standard est la solution la plus économique : alternateur reconditionné avec garantie équivalente, à 30-50 % moins cher que le neuf.</p>
</details>
<details><summary>Comment savoir si mon alternateur est HS ?</summary>
<p>Voyant batterie allumé moteur tournant, batterie qui se décharge en roulant, phares qui faiblissent, équipements électriques qui dysfonctionnent. Confirmez avec un multimètre : la tension doit être entre 13,5V et 14,5V moteur au ralenti.</p>
</details>
<details><summary>Tous les combien changer l'alternateur ?</summary>
<p>Pas de périodicité fixe. Durée de vie moyenne de 150 000 à 300 000 km. Vérifier la charge régulièrement, surtout avant l'hiver. Si la tension est instable ou inférieure à 13,5V, un remplacement est à prévoir.</p>
</details>
<details><summary>Peut-on changer l'alternateur soi-même ?</summary>
<p>Oui si l'alternateur est accessible. Débrancher la batterie, détendre la courroie d'accessoire, dévisser les fixations, débrancher les connecteurs. Comptez 1h à 3h selon le véhicule. Attention : toujours débrancher la batterie en premier.</p>
</details>
<details><summary>Quelle erreur éviter avec l'alternateur ?</summary>
<p>Ne pas inverser les polarités (destruction immédiate des diodes). Vérifier la tension de la courroie neuve. Contrôler aussi la poulie d'alternateur — une poulie débrayable défaillante provoque un claquement et une usure prématurée.</p>
</details>$nu_txt$,
     'Alternateur : sélectionnez votre véhicule | AutoMecanik',
     'Alternateur : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Alternateur | Bosch, Valeo, Denso | AutoMecanik',
     'Alternateur dès 61€. Bosch, Valeo, Denso — 107 000+ références compatibles. Neuf ou reconditionné. Livraison 24-48h.'),
    ('8', '12', '6eccabb334259a95e88c3dd16e50e83a', '9c1b683536391c21e39916e898277f0b',
     $nu_txt$<h2>Pompe de direction assistée : l'effort réduit pour braquer</h2>
<p>La pompe de direction assistée fournit la <strong>pression hydraulique</strong> nécessaire pour réduire l'effort au volant. Entraînée par la courroie d'accessoire, elle met sous pression l'huile de direction (ATF ou fluide spécifique) qui agit sur le piston de la crémaillère. Les véhicules récents utilisent une direction assistée électrique (EPAS) sans pompe hydraulique.</p>
<p>Une pompe défaillante rend la <strong>direction très dure</strong>, surtout à basse vitesse et en manœuvre. Un gémissement qui varie avec le braquage indique un problème de pompe ou un niveau d'huile bas.</p>

<h2>Pompe de direction assistée : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la pompe est spécifique (débit, pression, fixation, poulie)</li>
<li><strong>Type</strong> : à palettes (la majorité), à engrenages (utilitaires) — non interchangeables</li>
<li><strong>Avec ou sans poulie</strong> : certaines pompes sont vendues sans poulie (réutiliser l'ancienne)</li>
</ul>

<h2>Marques : TRW, Bosch, Febi</h2>
<ul>
<li><strong>OE/OES (250-467 €)</strong> : TRW (ZF) — leader mondial de la direction. Bosch — gamme OE complète.</li>
<li><strong>Équipementier (150-300 €)</strong> : Febi, Meyle — aftermarket fiable.</li>
<li><strong>Échange standard (100-250 €)</strong> : pompe reconditionnée. Bon compromis sur les références coûteuses.</li>
</ul>

<h2>Pompe de direction prix : de 100 € à 467 €</h2>
<p>Pièce coûteuse. L'échange standard divise le prix par 2. Après remplacement : <strong>purger le circuit</strong> (tourner le volant butée à butée plusieurs fois moteur tournant) et vérifier le niveau d'huile. Contrôler les <a href="/pieces/soufflet-de-direction">soufflets</a> et la <a href="/pieces/cremailliere-de-direction">crémaillère</a>.</p>

<h2>Commander votre pompe de direction — en stock</h2>
<ul>
<li><a href="/pieces/cremailliere-de-direction">Crémaillère de direction</a> — vérifier si fuite</li>
<li><a href="/reference-auto/pompe-de-direction-assistee">Fiche technique pompe de direction</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Direction qui durcit en braquant : pompe ou crémaillère ?</summary>
<p>Direction dure + gémissement = pompe (manque de pression). Direction dure + fuite d'huile sur la crémaillère = joints de crémaillère. Vérifiez d'abord le niveau d'huile de direction : un niveau bas cause les deux symptômes.</p>
</details>$nu_txt$,
     'Pompe de direction assistée : sélectionnez votre véhicule | AutoMecanik',
     'Pompe de direction assistée : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Pompe de direction assistée : prix, marques | AutoMecanik',
     'Pompe de direction assistée. TRW, Bosch, Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('9', '13', '84e97afb00556252aba159cb65a8ff33', '54e9c60985498255881b28eaa1a578e3',
     $nu_txt$<h2>Cardan voiture : rôle, types et références compatibles</h2>
<p>Le <strong>cardan</strong> (arbre de transmission ou demi-arbre) transmet le couple moteur depuis la boîte de vitesses vers les roues motrices tout en permettant les mouvements de suspension et de direction. Chaque roue motrice est reliée par un cardan équipé de deux joints homocinétiques — un joint côté boîte (tripode) et un joint côté roue (Rzeppa). Ces joints permettent au cardan de fléchir et de tourner simultanément.</p>
<p>Un cardan défaillant se manifeste par des <strong>claquements en braquant</strong>, surtout en marche avant à faible allure. Si un soufflet de protection est déchiré, la graisse s'échappe et les impuretés pénètrent dans le joint — la destruction est alors rapide. La durée de vie d'un cardan est de <strong>150 000 à 250 000 km</strong> si les soufflets restent intacts. Sur AutoMecanik, nous proposons plus de <strong>85 000 références</strong> de cardans.</p>

<h2>Cardan : trouvez la référence compatible avec votre véhicule</h2>
<p>Le cardan est une pièce aux <strong>dimensions et cannelures spécifiques</strong> à chaque motorisation et boîte de vitesses. Un même modèle peut utiliser des cardans différents selon la puissance, le type de boîte (manuelle, auto, DSG) et la transmission (traction, propulsion, intégrale).</p>
<ul>
<li><strong>Côté</strong> : gauche ou droit — longueurs souvent différentes (un côté plus long que l'autre)</li>
<li><strong>Nombre de cannelures</strong> : varie selon la boîte de vitesses (21, 25, 28, 33 cannelures)</li>
<li><strong>Type de joint côté boîte</strong> : tripode (coulissant) ou Rzeppa (fixe)</li>
<li><strong>Avec ou sans ABS</strong> : certains cardans intègrent une roue dentée ABS côté roue</li>
<li><strong>Longueur totale</strong> : spécifique au véhicule, dépend de l'empattement et de la largeur de voie</li>
</ul>
<p>Sélectionnez votre véhicule dans notre sélecteur pour afficher uniquement les cardans <strong>100 % compatibles</strong>.</p>

<h2>Marques de cardans : SKF, GKN/Spidan, Febi, Meyle</h2>
<p>Le cardan est une pièce fortement sollicitée — le choix de la marque détermine la <strong>qualité des joints homocinétiques</strong> et la durabilité de l'ensemble :</p>
<ul>
<li><strong>SKF</strong> — Leader mondial des roulements et transmissions. Joints homocinétiques de haute précision, graisse longue durée. Fournisseur OE de nombreux constructeurs.</li>
<li><strong>GKN / Spidan</strong> — Inventeur du joint homocinétique moderne. Premier fabricant mondial de cardans OE. La référence absolue en qualité de transmission.</li>
<li><strong>Febi</strong> — Équipementier allemand, gamme complète pour le parc européen. Bon rapport qualité-prix, joints pré-graissés.</li>
<li><strong>Meyle</strong> — Gamme HD renforcée avec garantie 4 ans. Bonne alternative pour les véhicules allemands.</li>
</ul>
<p>Pour un remplacement fiable, SKF ou GKN/Spidan sont les choix de référence. Consultez la <a href="/reference-auto/cardan">fiche technique cardan</a> pour les détails.</p>

<h2>Cardan prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un cardan complet varie de <strong>100 € à 350 €</strong> selon la marque et le véhicule :</p>
<ul>
<li><strong>Cardan aftermarket standard</strong> : 100 à 180 € — Febi, Meyle. Convient à la majorité des véhicules pour un usage quotidien.</li>
<li><strong>Cardan équipementier OE</strong> : 180 à 280 € — SKF, GKN/Spidan. Qualité identique à la pièce d'origine, joints haute performance.</li>
<li><strong>Cardan véhicule premium / fort couple</strong> : 280 à 350 € — pour motorisations puissantes (diesel HDi/TDI, V6) ou transmissions intégrales.</li>
</ul>
<p>Si seul le soufflet est déchiré mais que le joint n'a pas de jeu, vous pouvez remplacer uniquement le <a href="/pieces/soufflet-de-cardan-193.html">soufflet de cardan</a> (15-40 €) — beaucoup plus économique que le cardan complet. Vérifiez aussi la <a href="/pieces/bague-d-etancheite-cardan-624.html">bague d'étanchéité cardan</a> côté boîte.</p>

<h2>Types de cardans : complet, joint seul et soufflet</h2>
<p>Plusieurs niveaux de remplacement sont possibles :</p>
<ul>
<li><strong>Cardan complet (demi-arbre)</strong> — L'arbre avec ses deux joints homocinétiques et soufflets pré-montés. Solution la plus fiable : tout est neuf et pré-graissé.</li>
<li><strong>Joint homocinétique seul</strong> — Remplacement du joint côté roue (Rzeppa) ou côté boîte (tripode) sans changer l'arbre. Économique mais nécessite un outillage spécifique (presse, extracteur).</li>
<li><strong>Soufflet de cardan seul</strong> — Si le soufflet est déchiré mais le joint encore bon (pas de jeu ni de bruit). À remplacer rapidement car un joint sans graisse se détruit en quelques centaines de kilomètres.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le cardan (demi-arbre de roue) avec l'<a href="/pieces/joint-arbre-longitudinal-1427.html">arbre de transmission longitudinal</a> (relie la boîte au pont arrière sur les propulsions). Consultez notre <a href="/blog-pieces-auto/guide-achat/cardan">guide d'achat cardan</a>.</p>

<h2>Commander votre cardan en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours. Sélectionnez votre véhicule, vérifiez le côté (gauche/droit) et le nombre de cannelures, puis ajoutez au panier.</p>
<p>Après remplacement du cardan, vidangez la boîte de vitesses si de l'huile s'est écoulée au démontage. Vérifiez le serrage de l'écrou de moyeu au couple prescrit. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-cardan">guide conseils cardan</a> détaille la procédure.</p>

<h2>Questions fréquentes sur le cardan</h2>
<details><summary>Comment savoir si mon cardan est HS ?</summary>
<p>Claquements réguliers en tournant le volant (surtout en manœuvre), vibrations à l'accélération, graisse visible sur la jante intérieure (soufflet déchiré). Si le bruit augmente en braquant, le joint côté roue est en cause.</p>
</details>
<details><summary>Peut-on rouler avec un soufflet de cardan déchiré ?</summary>
<p>Très risqué. Sans graisse, le joint se détruit en quelques centaines de kilomètres. Remplacez le soufflet dès la détection — c'est une réparation simple et peu coûteuse (15-40 € la pièce).</p>
</details>
<details><summary>Cardan complet ou joint seul ?</summary>
<p>Si le joint a du jeu ou fait du bruit, remplacez le cardan complet — c'est plus fiable et souvent plus rapide. Le remplacement du joint seul nécessite un outillage spécifique (presse, extracteur).</p>
</details>
<details><summary>Faut-il changer les 2 cardans en même temps ?</summary>
<p>Non obligatoire. Remplacez le côté défaillant. Mais si les deux ont le même kilométrage élevé (>200 000 km), le deuxième suivra probablement.</p>
</details>
<details><summary>Peut-on changer un cardan soi-même ?</summary>
<p>Possible pour un bricoleur expérimenté. Nécessite cric, chandelles, écrou de moyeu (fort couple : 200-300 Nm), arrache-rotule. Comptez 2 à 3 heures par côté. Attention à la vidange de boîte au démontage.</p>
</details>$nu_txt$,
     'Cardan : sélectionnez votre véhicule | AutoMecanik',
     'Cardan : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Cardan | SKF, GKN/Spidan | AutoMecanik',
     'Cardan voiture dès 100€. SKF, GKN, Febi — 85 000+ références compatibles. Sélectionnez votre véhicule. Livraison 24-48h.'),
    ('seo_26', '26', 'b249a12e599d0144276d4127ee4f7fe6', 'a1547a0c9219b78c155aaf1dfd1ff603',
     $nu_txt$<h2>Silencieux d'échappement : réduire le bruit, préserver l'environnement</h2>
<p>Le silencieux (ou pot d'échappement) atténue le bruit des gaz de combustion sortant du moteur. Un véhicule en comporte généralement 2 : le <strong>silencieux intermédiaire</strong> (premier, sous le plancher) et le <strong>silencieux arrière</strong> (final, visible à l'arrière). Chacun contient des chicanes et des matériaux absorbants qui réduisent les ondes sonores.</p>
<p>Un silencieux percé se reconnaît par un <strong>bruit d'échappement anormal</strong> (grondement, claquement métallique) et peut entraîner un refus au contrôle technique pour niveau sonore excessif ou émissions non conformes.</p>

<h2>Silencieux : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le silencieux est spécifique (longueur, diamètre entrée/sortie, fixations)</li>
<li><strong>Position</strong> : intermédiaire (milieu) ou arrière (final) — pièces distinctes</li>
<li><strong>Nombre de sorties</strong> : simple, double, ovale — respecter le montage d'origine</li>
</ul>

<h2>Marques : Walker, Bosal, Valeo</h2>
<ul>
<li><strong>OE/OES (60-212 €)</strong> : Walker (Tenneco) — leader mondial de l'échappement aftermarket.</li>
<li><strong>Équipementier (40-150 €)</strong> : Bosal, Valeo — gamme complète, fixations incluses.</li>
<li><strong>Adaptable (6-80 €)</strong> : Ridex — fonctionnel, épaisseur de tôle parfois inférieure (corrosion plus rapide).</li>
</ul>

<h2>Silencieux prix : de 6 € à 212 €</h2>
<p>Remplacement en garage : 1 à 2h (fixations souvent grippées par la rouille). Pensez à vérifier les <strong>colliers</strong>, <strong>joints d'échappement</strong> et <strong>silent-blocs de suspension d'échappement</strong> lors de l'intervention.</p>

<h2>Commander votre silencieux — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/tube-d-echappement">Tube d'échappement</a> — vérifier l'état entre catalyseur et silencieux</li>
<li><a href="/pieces/catalyseur">Catalyseur</a> — en amont du silencieux</li>
<li><a href="/reference-auto/silencieux">Fiche technique silencieux</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Silencieux percé : contrôle technique refusé ?</summary>
<p>Oui, un silencieux percé provoque un niveau sonore supérieur à la norme et potentiellement des émissions non conformes. Le contrôle technique classe ça en défaillance majeure avec contre-visite obligatoire.</p>
</details>$nu_txt$,
     'Silencieux : sélectionnez votre véhicule | AutoMecanik',
     'Silencieux : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Silencieux échappement : prix, marques | AutoMecanik',
     'Silencieux. Walker. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'),
    ('12', '48', 'f0d1d789dbbacc5bb9d512609a68ee21', '1e3b6873a029552b6bb3f3d92fcaba59',
     $nu_txt$<h2>Butée d'embrayage : le roulement qui commande le débrayage</h2>
<p>La butée d'embrayage est un roulement à billes qui appuie sur le diaphragme du mécanisme d'embrayage lorsque vous enfoncez la pédale. Elle fait le lien entre la commande fixe (fourchette ou récepteur hydraulique) et le mécanisme tournant. C'est une pièce d'usure sollicitée à chaque changement de rapport.</p>
<p>Une butée usée produit un <strong>sifflement ou grincement</strong> caractéristique quand vous appuyez sur la pédale d'embrayage (bruit qui disparaît en relâchant). Ignorée, elle peut se bloquer et endommager le mécanisme d'embrayage.</p>

<h2>Butée d'embrayage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la butée est spécifique (diamètre, type de commande, épaisseur)</li>
<li><strong>Type</strong> : mécanique (fourchette) ou hydraulique (récepteur concentrique CSC) — non interchangeables</li>
<li><strong>Incluse dans le kit</strong> : la butée est incluse dans les kits d'embrayage 3 pièces. Disponible aussi seule.</li>
</ul>

<h2>Marques : LuK, Sachs, Valeo</h2>
<ul>
<li><strong>OE/OES (40-116 €)</strong> : LuK, Sachs — roulement de précision, fournisseurs OE.</li>
<li><strong>Équipementier (26-70 €)</strong> : Valeo, SKF — qualité aftermarket.</li>
<li><strong>Adaptable (15-40 €)</strong> : Ridex — convient pour remplacement isolé sur véhicule ancien.</li>
</ul>

<h2>Butée d'embrayage prix : de 15 € à 116 €</h2>
<p>Si la butée est à remplacer, le <a href="/pieces/kit-d-embrayage">kit d'embrayage complet</a> est souvent plus économique (pièce incluse + une seule dépose boîte). La butée seule se justifie si l'embrayage est récent et en bon état.</p>

<h2>Commander votre butée d'embrayage — en stock</h2>
<ul>
<li><a href="/pieces/kit-d-embrayage">Kit d'embrayage</a> — remplacement groupé recommandé</li>
<li><a href="/pieces/emetteur-d-embrayage">Émetteur d'embrayage</a> — vérifier le circuit hydraulique</li>
<li><a href="/reference-auto/butee-d-embrayage">Fiche technique butée d'embrayage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Bruit en appuyant sur la pédale d'embrayage : butée ?</summary>
<p>Sifflement ou grincement qui apparaît quand vous enfoncez la pédale et disparaît quand vous la relâchez → butée d'embrayage usée. Bruit permanent même pédale relâchée → ce n'est pas la butée (vérifier roulement de boîte).</p>
</details>
<details><summary>Changer la butée seule ou le kit complet ?</summary>
<p>La dépose de la boîte de vitesses (4-8h) est identique dans les deux cas. Si le disque a plus de 80 000 km, le kit complet est recommandé — la butée seule ne se justifie que si l'embrayage est récent.</p>
</details>$nu_txt$,
     'Butée d''embrayage : sélectionnez votre véhicule | AutoMecanik',
     'Butée d''embrayage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Butée d''embrayage : prix, marques, compatibilité | AutoMecanik',
     'Butée d''embrayage. LuK. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('13', '50', '6b5f2a504233ee7eaecf7f70fba243c4', '65d49f551af616dc350e2451872c3a6c',
     $nu_txt$<h2>Rétroviseur extérieur voiture : rôle, types et références compatibles</h2>
<p>Le <strong>rétroviseur extérieur</strong> assure la visibilité latérale et arrière du conducteur, indispensable pour les manœuvres, les changements de voie et le stationnement. C'est un élément de <strong>sécurité passive réglementaire</strong> — rouler avec un rétroviseur cassé ou manquant est une infraction passible d'amende et d'un refus au contrôle technique.</p>
<p>Les rétroviseurs modernes intègrent de nombreuses fonctionnalités : dégivrage électrique, rabattement électrique, éclairage d'accompagnement, répétiteur de clignotant, angle mort et caméra. Le remplacement doit correspondre exactement à l'équipement d'origine. Sur AutoMecanik, plus de <strong>62 000 références</strong> de rétroviseurs extérieurs sont disponibles.</p>

<h2>Rétroviseur extérieur : trouvez la référence compatible avec votre véhicule</h2>
<p>Le rétroviseur est une pièce aux <strong>caractéristiques spécifiques</strong> à chaque modèle, millésime et niveau d'équipement. Un même véhicule peut avoir plusieurs versions de rétroviseur selon les options.</p>
<ul>
<li><strong>Côté</strong> : gauche (conducteur) ou droit (passager) — forme et fonctions souvent asymétriques</li>
<li><strong>Réglage</strong> : manuel (câble/joystick) ou électrique (moteur intégré)</li>
<li><strong>Rabattement</strong> : manuel ou électrique (bouton au tableau de bord)</li>
<li><strong>Dégivrage</strong> : avec ou sans résistance chauffante intégrée</li>
<li><strong>Options</strong> : répétiteur de clignotant LED, capteur d'angle mort, éclairage d'accueil, miroir asphérique</li>
<li><strong>Couleur de coque</strong> : apprêtée (à peindre), noire brute ou chromée</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher uniquement les rétroviseurs <strong>100 % compatibles</strong>.</p>

<h2>Rétroviseur extérieur prix : fourchettes selon le type</h2>
<p>Le prix d'un rétroviseur extérieur varie selon la complexité de l'équipement :</p>
<ul>
<li><strong>Rétroviseur manuel simple</strong> : 25 à 60 € — véhicules d'entrée de gamme, réglage par câble</li>
<li><strong>Rétroviseur électrique chauffant</strong> : 60 à 150 € — le standard sur la majorité des véhicules actuels</li>
<li><strong>Rétroviseur électrique rabattable + clignotant</strong> : 150 à 350 € — gamme supérieure, intégration LED</li>
</ul>
<p>Si seul le miroir (glace) est cassé, vous pouvez remplacer uniquement la glace (10 à 40 €) sans changer le boîtier complet — beaucoup plus économique.</p>

<h2>Types de rétroviseurs : manuel, électrique et rabattable</h2>
<ul>
<li><strong>Manuel</strong> — Réglage par câble ou joystick interne. Présent sur les véhicules d'entrée de gamme et utilitaires.</li>
<li><strong>Électrique</strong> — Réglage par moteur commandé depuis le tableau de bord. Souvent chauffant (résistance intégrée pour le dégivrage).</li>
<li><strong>Électrique rabattable</strong> — Se replie électriquement (bouton ou automatique à la fermeture). Protège le rétroviseur en stationnement serré.</li>
<li><strong>Avec capteur d'angle mort</strong> — Intègre un voyant lumineux dans la glace pour alerter d'un véhicule dans l'angle mort. Remplacement spécifique (connecteur supplémentaire).</li>
</ul>

<h2>Commander votre rétroviseur en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours. Vérifiez bien le côté (gauche/droit), le type de réglage et les options avant de commander.</p>
<p>Le remplacement est simple : déclipser le cache intérieur de porte, débrancher le connecteur électrique (si équipé), dévisser 2-3 vis de fixation. Comptez 30 minutes.</p>

<h2>Questions fréquentes sur le rétroviseur extérieur</h2>
<details><summary>Peut-on remplacer uniquement la glace du rétroviseur ?</summary>
<p>Oui, si le boîtier et le mécanisme sont intacts. La glace se déclipse. Coût : 10 à 40 € au lieu de 60 à 350 € pour le rétroviseur complet.</p>
</details>
<details><summary>Mon rétroviseur ne se rabat plus électriquement ?</summary>
<p>Le moteur de rabattement est probablement HS. Il faut remplacer le rétroviseur complet car le moteur est intégré au boîtier.</p>
</details>
<details><summary>Puis-je monter un rétroviseur sans dégivrage si l'original était chauffant ?</summary>
<p>Oui techniquement, mais vous perdez la fonction. Le connecteur électrique restera inutilisé. Pas de risque pour le véhicule.</p>
</details>
<details><summary>Rétroviseur cassé : est-ce un refus au contrôle technique ?</summary>
<p>Oui. Un rétroviseur extérieur manquant ou très endommagé côté conducteur entraîne une contre-visite. Le rétroviseur passager est aussi contrôlé.</p>
</details>$nu_txt$,
     'Rétroviseur  extérieur : sélectionnez votre véhicule | AutoMecanik',
     'Rétroviseur  extérieur : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Rétroviseur extérieur | 62 000+ références | AutoMecanik',
     'Rétroviseur extérieur dès 25€. Manuel, électrique, rabattable — 62 000+ références compatibles. Livraison 24-48h.'),
    ('15', '70', 'a1d3c9246fa1d736a64fb21789ffca80', '12a1e1d3b12c787cd8742dd990357b9c',
     $nu_txt$<h2>Mâchoires de frein voiture : rôle, types et références compatibles</h2>
<p>Les <strong>mâchoires de frein</strong> sont les garnitures de friction du système de freinage à tambour. Elles s'écartent sous la pression du cylindre de roue pour frotter contre la paroi interne du tambour et ralentir la roue. On les trouve principalement sur l'<strong>essieu arrière</strong> des citadines, berlines compactes et utilitaires légers.</p>
<p>Des mâchoires usées allongent la distance de freinage arrière et rendent le frein de stationnement inefficace — motif de refus au contrôle technique. Leur durée de vie est de <strong>60 000 à 100 000 km</strong>. Sur AutoMecanik, plus de <strong>48 000 références</strong> disponibles.</p>

<h2>Mâchoires de frein : trouvez la référence compatible</h2>
<ul>
<li><strong>Diamètre du tambour</strong> : 180, 200, 228, 254 mm — imposé par le constructeur</li>
<li><strong>Largeur de garniture</strong> : variable selon le véhicule</li>
<li><strong>Avec ou sans kit de montage</strong> : ressorts de rappel, clips, régleur automatique</li>
</ul>
<p>Sélectionnez votre véhicule pour les mâchoires <strong>100 % compatibles</strong>.</p>

<h2>Marques de mâchoires : TRW, Bosch, ATE, Ferodo</h2>
<ul>
<li><strong>TRW</strong> — Leader du freinage OE. Mâchoires pré-rodées, montage immédiat.</li>
<li><strong>Bosch</strong> — Qualité premium, garnitures sans amiante.</li>
<li><strong>ATE</strong> — Spécialiste allemand, tests de performance rigoureux.</li>
<li><strong>Ferodo</strong> — Inventeur de la garniture de frein. Gamme étendue.</li>
</ul>

<h2>Mâchoires de frein prix : fourchettes</h2>
<ul>
<li><strong>Jeu standard (4 mâchoires, 1 essieu)</strong> : 15 à 40 € — couvre la majorité des citadines</li>
<li><strong>Kit complet avec ressorts et régleur</strong> : 40 à 80 € — tout inclus pour le montage</li>
</ul>
<p>Vérifiez aussi le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a> et le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>. Un tambour rayé use les mâchoires neuves prématurément.</p>

<h2>Commander vos mâchoires en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison 24-48h</strong>. Toujours remplacer par jeu complet (4 mâchoires, 1 essieu).</p>

<h2>Questions fréquentes sur les mâchoires de frein</h2>
<details><summary>Mâchoires ou plaquettes : quelle différence ?</summary>
<p>Les mâchoires fonctionnent dans un tambour (freinage par expansion). Les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> fonctionnent avec un disque (freinage par pression). Les deux ne sont pas interchangeables.</p>
</details>
<details><summary>Mon frein à main ne tient plus : mâchoires ou câble ?</summary>
<p>Si le levier monte très haut sans bloquer : câble détendu. Si les roues bloquent mais glissent : mâchoires usées. Vérifiez aussi le régleur automatique du tambour.</p>
</details>
<details><summary>Tous les combien changer les mâchoires ?</summary>
<p>Entre 60 000 et 100 000 km. L'usure est plus lente que les plaquettes avant car l'arrière freine moins fort. Contrôle visuel au démontage du tambour recommandé.</p>
</details>$nu_txt$,
     'Mâchoires de frein : sélectionnez votre véhicule | AutoMecanik',
     'Mâchoires de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Mâchoires de frein | TRW, Bosch, ATE | AutoMecanik',
     'Mâchoires de frein dès 15€ le jeu. TRW, Bosch, ATE — 48 000+ références. Livraison 24-48h.'),
    ('18', '78', '649c2ac350deb8808f695126941cdcba', '0a574f68a9755beca4086fd9d19e4ebb',
     $nu_txt$<h2>Étrier de frein voiture : rôle, types et références compatibles</h2>
<p>L'<strong>étrier de frein</strong> est le composant hydraulique qui presse les plaquettes contre le disque pour freiner le véhicule. Fixé au porte-fusée, il reçoit la pression du liquide de frein via le maître-cylindre et la convertit en force de serrage mécanique. C'est une pièce de <strong>sécurité active critique</strong> : un étrier grippé, fuyant ou fissuré compromet directement l'efficacité du freinage et peut entraîner une usure asymétrique des plaquettes et du disque.</p>
<p>Chaque véhicule utilise des étriers spécifiques par essieu — les étriers avant sont plus volumineux (70 % de l'effort de freinage) que les étriers arrière. Sur AutoMecanik, nous proposons plus de <strong>116 000 références</strong> d'étriers de frein. Sélectionnez votre véhicule pour afficher uniquement les pièces 100 % compatibles.</p>

<h2>Étrier de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>L'étrier de frein est une pièce aux <strong>dimensions et fixations spécifiques</strong> à chaque modèle et motorisation. Un même véhicule peut utiliser des étriers différents selon l'essieu, la taille du disque et le type de montage (fixe ou flottant). Voici les critères de sélection essentiels :</p>
<ul>
<li><strong>Essieu</strong> : avant (étrier plus gros, 1 ou 2 pistons) ou arrière (plus compact, souvent avec frein de parking intégré)</li>
<li><strong>Côté</strong> : gauche ou droit — les raccords hydrauliques et les fixations sont souvent asymétriques</li>
<li><strong>Type</strong> : flottant (le plus courant, coulisse sur des axes) ou fixe (performance, 2 à 6 pistons opposés)</li>
<li><strong>Nombre de pistons</strong> : 1 piston (standard), 2 pistons (SUV/utilitaires), 4 à 6 pistons (sport/performance)</li>
<li><strong>Frein de parking</strong> : certains étriers arrière intègrent un mécanisme de frein de stationnement mécanique ou électrique</li>
</ul>
<p>Notre sélecteur filtre parmi les 116 000+ références pour ne vous montrer que les étriers <strong>compatibles à 100 %</strong> avec votre montage.</p>

<h2>Marques d'étriers de frein : Brembo, ATE, TRW, Bosch</h2>
<p>L'étrier de frein est un composant de <strong>sécurité active</strong> — le choix de la marque ne doit pas se faire uniquement sur le prix. Un étrier de mauvaise qualité peut gripper, fuir ou se fissurer sous contrainte thermique.</p>
<ul>
<li><strong>Brembo</strong> — Référence mondiale en freinage haute performance. Étriers en aluminium, pistons traités anti-corrosion. Fournisseur OE de Ferrari, Porsche, BMW M, AMG.</li>
<li><strong>ATE</strong> — Spécialiste allemand du freinage OE (groupe Continental). Étriers rigoureusement testés en fatigue et corrosion. Idéal pour les véhicules allemands.</li>
<li><strong>TRW</strong> — Leader mondial du freinage OE. Gamme complète neuve et reconditionnée. Étriers testés à plus de 200 000 cycles de freinage.</li>
<li><strong>Bosch</strong> — Équipementier généraliste premium. Programme d'échange standard avec étriers reconditionnés aux normes OE — qualité contrôlée à prix réduit.</li>
<li><strong>Budweg / NK</strong> — Spécialiste danois du reconditionnement d'étriers. Chaque pièce est démontée, contrôlée, remplacée (joints, pistons) et testée avant expédition.</li>
</ul>
<p>Pour un usage quotidien, TRW ou un étrier reconditionné Bosch offrent un excellent rapport qualité-prix. Pour la conduite sportive, Brembo reste la référence. Consultez la <a href="/reference-auto/etrier-de-frein">fiche technique étrier de frein</a> pour plus de détails.</p>

<h2>Étrier de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un étrier de frein varie de <strong>68 € à 262 € l'unité</strong> selon la marque, le type et le véhicule :</p>
<ul>
<li><strong>Étrier reconditionné (échange standard)</strong> : 68 à 120 € — étrier repris, contrôlé et retraité aux normes OE. La meilleure option qualité/prix pour un véhicule de plus de 5 ans.</li>
<li><strong>Étrier neuf équipementier</strong> : 120 à 200 € — TRW, ATE, Bosch. Qualité OE garantie, aucun historique d'usage.</li>
<li><strong>Étrier premium / performance</strong> : 200 à 262 € — Brembo, étriers fixes multi-pistons. Pour véhicules sportifs ou conduite exigeante.</li>
</ul>
<p>L'étrier se remplace rarement seul — profitez de l'intervention pour vérifier vos <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a>, <a href="/pieces/disque-de-frein-82.html">disques de frein</a> et <a href="/pieces/flexible-de-frein-83.html">flexibles de frein</a>. Un flexible vieilli peut provoquer un grippage de l'étrier neuf.</p>

<h2>Types d'étriers de frein : flottant, fixe et reconditionné</h2>
<p>L'architecture de l'étrier détermine sa performance et son coût :</p>
<ul>
<li><strong>Étrier flottant (coulissant)</strong> — Le plus courant. Un seul piston pousse la plaquette intérieure ; l'étrier coulisse sur des axes pour appliquer la plaquette extérieure. Simple, léger, économique. Présent sur 90 % des véhicules de tourisme.</li>
<li><strong>Étrier fixe</strong> — 2, 4 ou 6 pistons opposés qui serrent les deux plaquettes simultanément. Freinage plus puissant et plus homogène. Utilisé en sport et sur les véhicules haut de gamme (Brembo, AP Racing).</li>
<li><strong>Étrier avec frein de parking intégré</strong> — Étrier arrière équipé d'un mécanisme de stationnement mécanique (câble) ou électrique (moteur). Plus complexe à remplacer.</li>
<li><strong>Étrier reconditionné (échange standard)</strong> — Étrier d'occasion démonté, contrôlé, remis à neuf (joints, pistons, traitement anti-corrosion) et testé. Qualité OE vérifiée à 30-40 % moins cher que le neuf.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas l'étrier de frein (presse les plaquettes) avec le <a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre</a> (génère la pression hydraulique depuis la pédale) ni avec le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> (équivalent de l'étrier dans un système à tambour). Consultez notre <a href="/blog-pieces-auto/guide-achat/etrier-de-frein">guide d'achat étrier de frein</a>.</p>

<h2>Commander votre étrier de frein en stock — livraison rapide</h2>
<p>Nos étriers sont expédiés depuis la France. Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours pour toute pièce non montée.</p>
<p>Pour les étriers en échange standard, vous recevez un étrier reconditionné et renvoyez votre ancien étrier (consigne remboursée). C'est la solution la plus économique et écologique.</p>
<p>Après remplacement d'un étrier, une <strong>purge du circuit de frein</strong> est obligatoire pour éliminer l'air. Vérifiez aussi l'état du <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a> côté concerné. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-etrier-de-frein">guide conseils étrier de frein</a> détaille la procédure.</p>

<h2>Questions fréquentes sur l'étrier de frein</h2>
<details><summary>Quand faut-il remplacer un étrier de frein ?</summary>
<p>L'étrier n'a pas de périodicité fixe. Remplacez-le en cas de fuite de liquide, de grippage (usure asymétrique des plaquettes), de fissure ou si le piston ne rentre plus. En moyenne, un étrier dure 150 000 à 200 000 km.</p>
</details>
<details><summary>Étrier neuf ou reconditionné : que choisir ?</summary>
<p>Un étrier reconditionné par un spécialiste (Bosch, Budweg) offre une qualité OE vérifiée à 30-40 % moins cher. Idéal pour les véhicules de plus de 5 ans. Pour un véhicule récent sous garantie, privilégiez le neuf.</p>
</details>
<details><summary>Peut-on changer un étrier de frein soi-même ?</summary>
<p>Possible pour un bricoleur expérimenté, mais le freinage est un élément de sécurité critique. La purge du circuit est obligatoire après remplacement. En cas de doute, confiez l'intervention à un professionnel.</p>
</details>
<details><summary>Pourquoi mon étrier de frein grippe-t-il ?</summary>
<p>Causes fréquentes : corrosion des axes de coulissement (défaut de graissage), joint de piston dégradé (perte d'étanchéité), flexible de frein écrasé (ne relâche pas la pression). Un étrier grippé chauffe en permanence et détruit le disque et les plaquettes.</p>
</details>
<details><summary>Faut-il changer les 2 étriers en même temps ?</summary>
<p>Pas obligatoire si un seul est défaillant. Mais si l'un grippe, vérifiez l'autre — ils ont le même kilométrage. Sur un véhicule de plus de 150 000 km, le remplacement par paire est recommandé pour un freinage symétrique.</p>
</details>$nu_txt$,
     'Étrier de frein : sélectionnez votre véhicule | AutoMecanik',
     'Étrier de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Étrier de frein | Brembo, ATE, TRW | AutoMecanik',
     'Étrier de frein dès 68€. Brembo, ATE, TRW — 116 000+ références compatibles. Neuf ou reconditionné. Livraison 24-48h.'),
    ('19', '82', '751e9f6b0b4ed9e41f6a4cff09290cb1', 'b0d97e77019bded9f150cd61a6139dfe',
     $nu_txt$<h2>Disque de frein voiture : rôle, types et références compatibles</h2>
<p>Le <strong>disque de frein</strong> est le plateau métallique fixé au moyeu de roue contre lequel les plaquettes de frein exercent une pression pour ralentir le véhicule. En transformant l'énergie cinétique en chaleur par friction, il assure un freinage <strong>stable et répétable</strong> sur chaque essieu. Les disques avant absorbent environ 70 % de l'effort de freinage et chauffent bien davantage que les disques arrière — c'est pourquoi ils sont presque toujours ventilés, tandis que l'arrière peut être plein selon le modèle.</p>
<p>Un disque usé ou voilé allonge la distance de freinage, transmet des vibrations au volant et détruit prématurément les plaquettes neuves. Sa durée de vie moyenne est de <strong>60 000 à 80 000 km</strong> en usage mixte, mais peut varier selon le style de conduite et le poids du véhicule. Chez AutoMecanik, nous proposons plus de <strong>137 000 références</strong> de disques de frein — sélectionnez votre véhicule pour afficher uniquement les pièces 100 % compatibles.</p>

<h2>Disque de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>Chaque véhicule utilise des disques de frein aux <strong>dimensions, épaisseur et type spécifiques</strong>. Un même modèle peut avoir des diamètres différents selon la motorisation, le millésime ou l'étrier installé en usine. C'est pourquoi il est indispensable de sélectionner votre marque, modèle et motorisation exacte avant de commander.</p>
<ul>
<li><strong>Essieu</strong> : avant (ventilé standard, 70 % de l'effort de freinage) ou arrière (plein ou ventilé selon le véhicule)</li>
<li><strong>Type</strong> : plein, ventilé, perforé (sport/circuit) ou rainuré (sport/utilitaire chargé)</li>
<li><strong>Diamètre et épaisseur</strong> : spécifiques au véhicule, imposés par le constructeur</li>
<li><strong>Bague ABS</strong> : certains véhicules nécessitent une bague ABS intégrée au disque — notre sélecteur le détecte automatiquement</li>
<li><strong>Traitement anti-corrosion</strong> : recommandé si le véhicule stationne souvent à l'extérieur (couche protectrice sur les surfaces non-frottantes)</li>
</ul>
<p>Toujours commander par <strong>paire</strong> sur le même essieu. Un disque neuf d'un côté et un disque usé de l'autre crée un déséquilibre de freinage dangereux qui fait tirer le véhicule d'un côté.</p>

<h2>Marques de disques de frein : Brembo, ATE, TRW, Bosch</h2>
<p>Le choix de la marque impacte directement la <strong>résistance thermique</strong>, la longévité et le confort de freinage. Toutes les références vendues sur AutoMecanik sont conformes à la norme <strong>ECE R90</strong>, garantissant des performances proches de l'équipement d'origine constructeur.</p>
<ul>
<li><strong>Brembo</strong> — Marque premium italienne, référence en compétition et première monte. Disques traités anti-corrosion UV, tolérances de fabrication serrées. Idéal pour les conducteurs exigeants.</li>
<li><strong>ATE</strong> — Équipementier OE allemand (groupe Continental). Spécialiste du disque ventilé haute performance. Fournisseur d'origine de nombreux constructeurs allemands (BMW, Mercedes, VW).</li>
<li><strong>TRW</strong> — Leader mondial du freinage OE. Gamme complète couvrant 98 % du parc européen. Disques robustes à prix compétitif.</li>
<li><strong>Bosch</strong> — Équipementier généraliste premium. Disques à couche anti-corrosion, bonne tenue dans le temps. 9 000+ références disponibles.</li>
<li><strong>Valeo</strong> — Équipementier français, bon rapport qualité-prix. Gamme étendue pour les véhicules français et européens.</li>
<li><strong>Ferodo</strong> — Inventeur historique de la garniture de frein. Disques et plaquettes conçus pour fonctionner ensemble.</li>
</ul>
<p>Pour un usage quotidien, les disques TRW ou Bosch offrent un excellent rapport qualité-prix. Pour la conduite sportive ou le remorquage, privilégiez Brembo ou ATE performance. En savoir plus sur les <a href="/reference-auto/disque-de-frein">spécifications techniques du disque de frein</a>.</p>

<h2>Disque de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un disque de frein varie de <strong>31 € à 145 € l'unité</strong> selon la marque, le type et le véhicule. En comptant la paire (obligatoire), le budget se situe entre 62 € et 290 € par essieu :</p>
<ul>
<li><strong>Usage urbain / standard</strong> : 31 à 60 € l'unité — disques ventilés ou pleins de marques TRW, Valeo ou NK. Adaptés à la conduite quotidienne.</li>
<li><strong>Haute capacité / montagne</strong> : 60 à 100 € l'unité — disques renforcés ou traités anti-corrosion (Bosch, ATE). Pour véhicules lourds ou descentes prolongées.</li>
<li><strong>Sport / performance</strong> : 100 à 145 € l'unité — disques perforés ou rainurés haute température (Brembo, Ferodo). Pour conduite sportive ou circuit.</li>
</ul>
<p>Ajoutez 100 à 200 € de main-d'œuvre si vous passez par un garage. Pensez à vérifier vos <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> au même moment : des disques neufs avec des plaquettes usées ne freinent pas correctement. Le remplacement conjoint est fortement recommandé.</p>

<h2>Types de disques de frein : plein, ventilé, perforé et rainuré</h2>
<p>Le type de disque est déterminé par le constructeur en fonction du poids du véhicule, de la puissance moteur et de la position (avant ou arrière). Voici les 4 types principaux :</p>
<ul>
<li><strong>Disque plein</strong> — Utilisé principalement à l'arrière ou sur les petits véhicules. Construction simple, moins cher. Suffisant pour un effort de freinage modéré.</li>
<li><strong>Disque ventilé</strong> — Le standard pour l'avant. Deux plateaux séparés par des ailettes internes qui évacuent la chaleur. Résistance au fading supérieure. Équipe la majorité des véhicules modernes.</li>
<li><strong>Disque perforé</strong> — Disque ventilé avec des trous traversants. Évacue les gaz de friction et l'eau. Utilisé en compétition ou conduite sportive. Plus cher et usure des plaquettes légèrement accélérée.</li>
<li><strong>Disque rainuré</strong> — Disque avec des rainures en surface qui évacuent les résidus de garniture. Utilisé sur les utilitaires chargés ou les véhicules sportifs. Combinable avec la ventilation.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le disque de frein avec le <a href="/pieces/machoires-de-frein-70.html">tambour de frein</a> (système fermé avec mâchoires internes) ni avec la <a href="/pieces/plaquette-de-frein-402.html">plaquette de frein</a> (la garniture qui frotte contre le disque, pas le disque lui-même). Consultez notre <a href="/blog-pieces-auto/guide-achat/disque-de-frein">guide d'achat disques de frein</a> pour choisir le bon type.</p>

<h2>Commander vos disques de frein en stock — livraison rapide</h2>
<p>Toutes nos pièces sont expédiées depuis la France. Les commandes passées avant 15h sont expédiées le jour même pour une <strong>livraison sous 24 à 48h</strong>. Vous bénéficiez de 30 jours pour retourner une pièce non montée.</p>
<p>Le processus est simple : sélectionnez votre véhicule, choisissez l'essieu (avant ou arrière), comparez les marques et ajoutez au panier. Toujours commander par paire pour le même essieu. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-disque-de-frein">guide conseils disques de frein</a> vous accompagne pour le remplacement.</p>
<p>Si vous changez vos disques, vérifiez aussi l'état de l'<a href="/pieces/etrier-de-frein-78.html">étrier de frein</a> et du <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a>. Un étrier grippé détruit un disque neuf en quelques milliers de kilomètres.</p>

<h2>Questions fréquentes sur les disques de frein</h2>
<details><summary>Faut-il changer les disques et les plaquettes ensemble ?</summary>
<p>Oui dans la plupart des cas. Des plaquettes neuves sur des disques usés ne freinent pas de manière optimale — le contact est irrégulier. Prévoyez le remplacement conjoint pour un freinage homogène dès le premier kilomètre.</p>
</details>
<details><summary>Disque plein ou ventilé : lequel choisir ?</summary>
<p>Pour l'avant, ventilé (standard sur la quasi-totalité des véhicules). Pour l'arrière, respectez le type d'origine de votre véhicule. Notre sélecteur indique automatiquement le bon type après sélection de votre motorisation.</p>
</details>
<details><summary>Combien de temps durent les disques de frein ?</summary>
<p>En moyenne 60 000 à 80 000 km en usage mixte. La durée de vie dépend du poids du véhicule, du style de conduite et de la qualité des plaquettes utilisées. Contrôle visuel recommandé tous les 15 000 km ou à chaque changement de plaquettes.</p>
</details>
<details><summary>Quelle différence entre un disque à 30 € et un à 100 € ?</summary>
<p>Le prix reflète la qualité des matériaux (fonte grise vs alliages), la précision de fabrication (tolérances, équilibrage) et les traitements de surface (anti-corrosion). Un disque de marque reconnue offre un freinage plus constant, moins de vibrations et une meilleure durée de vie.</p>
</details>
<details><summary>Peut-on changer ses disques de frein soi-même ?</summary>
<p>Le remplacement est accessible à un bricoleur équipé (cric, chandelles, clé dynamométrique, pied à coulisse). Comptez 1 à 2 heures par essieu. Le freinage est un élément de sécurité critique : en cas de doute, confiez le montage à un professionnel. Prévoyez 200 km de rodage avec freinages progressifs.</p>
</details>
<details><summary>Faut-il changer les 2 disques en même temps ?</summary>
<p>Oui, toujours par paire sur le même essieu. Un disque neuf d'un côté et un disque usé de l'autre crée un déséquilibre de freinage qui fait tirer le véhicule latéralement — dangereux en situation d'urgence.</p>
</details>$nu_txt$,
     'Disques de frein : sélectionnez votre véhicule | AutoMecanik',
     'Disques de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Ventilé ou plein, avant ou arrière. Livraison 24-48h.',
     'Disque de frein | Brembo, ATE, TRW, Bosch | AutoMecanik',
     'Disque de frein dès 31€. Brembo, ATE, TRW — 137 000+ références compatibles. Sélectionnez votre véhicule. En stock, livraison 24-48h.'),
    ('20', '83', '4a93a2b0c5403c8fe59c6cf0f6aa4162', '54e7311402e0ddc63157fba9c3547fa6',
     $nu_txt$<h2>Flexible de frein voiture : rôle, types et références compatibles</h2>
<p>Le <strong>flexible de frein</strong> est le tuyau souple en caoutchouc renforcé qui transmet la pression hydraulique du circuit de frein rigide vers l'étrier ou le cylindre de roue. Il permet aux roues de bouger (suspension, direction) tout en maintenant l'étanchéité du circuit sous haute pression (jusqu'à 150 bars). C'est un élément de <strong>sécurité critique</strong> — un flexible éclaté provoque une perte de freinage immédiate.</p>
<p>Avec le temps, le caoutchouc vieillit : le flexible gonfle sous pression (effet "éponge" qui ramollit la pédale), se fissure ou se bouche (provoquant le grippage de l'étrier). Durée de vie : <strong>100 000 à 150 000 km</strong> ou 8-10 ans. Sur AutoMecanik, plus de <strong>55 000 références</strong> disponibles.</p>

<h2>Flexible de frein : trouvez la référence compatible</h2>
<ul>
<li><strong>Position</strong> : avant gauche, avant droit, arrière gauche, arrière droit — longueurs et raccords différents</li>
<li><strong>Raccords</strong> : filetage mâle/femelle, type banjo — spécifiques au véhicule</li>
<li><strong>Longueur</strong> : imposée par l'architecture de la suspension et du circuit de frein</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher les flexibles <strong>100 % compatibles</strong>.</p>

<h2>Marques de flexibles de frein : ATE, TRW, Bosch</h2>
<ul>
<li><strong>ATE</strong> — Spécialiste du circuit de frein OE. Flexibles testés en fatigue et pression.</li>
<li><strong>TRW</strong> — Leader mondial du freinage. Gamme complète avec raccords pré-montés.</li>
<li><strong>Bosch</strong> — Qualité premium, couverture étendue du parc européen.</li>
</ul>

<h2>Flexible de frein prix : fourchettes</h2>
<ul>
<li><strong>Flexible standard</strong> : 8 à 25 € l'unité — caoutchouc renforcé, raccords acier</li>
<li><strong>Flexible tressé inox (sport)</strong> : 25 à 60 € — ne gonfle pas sous pression, pédale plus ferme</li>
</ul>
<p>Vérifiez aussi l'état des <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a>, <a href="/pieces/disque-de-frein-82.html">disques</a> et <a href="/pieces/etrier-de-frein-78.html">étrier</a>. Une purge du <a href="/pieces/liquide-de-frein">liquide de frein</a> est obligatoire après remplacement du flexible.</p>

<h2>Commander vos flexibles en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison 24-48h</strong>. Retours 30 jours. Toujours purger le circuit après remplacement.</p>

<h2>Questions fréquentes sur le flexible de frein</h2>
<details><summary>Comment savoir si un flexible de frein est HS ?</summary>
<p>Pédale de frein molle ou spongieuse, fuite de liquide visible au niveau de la roue, véhicule qui tire d'un côté au freinage (flexible bouché), craquelures visibles sur le caoutchouc.</p>
</details>
<details><summary>Faut-il changer les 4 flexibles en même temps ?</summary>
<p>Pas obligatoire. Remplacez celui qui est défaillant. Mais si le véhicule a plus de 150 000 km ou 10 ans, remplacez-les tous — ils ont la même usure.</p>
</details>
<details><summary>Flexible tressé inox : utile ou gadget ?</summary>
<p>Utile pour la conduite sportive : la pédale est plus ferme car le flexible ne gonfle pas. Pour un usage quotidien, le flexible caoutchouc standard suffit.</p>
</details>$nu_txt$,
     'Flexible de frein : sélectionnez votre véhicule | AutoMecanik',
     'Flexible de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Flexible de frein | ATE, TRW, Bosch | AutoMecanik',
     'Flexible de frein dès 8€. ATE, TRW, Bosch — 55 000+ références compatibles. Livraison 24-48h.'),
    ('22', '124', '2193d26db49f483caf0aa9b75922f7d6', '60ce9d6997b93b627c1a17414f456809',
     $nu_txt$<h2>Câble de frein à main : rôle, types et références compatibles</h2>
<p>Le <strong>câble de frein à main</strong> transmet la commande du frein de stationnement depuis le levier (ou la pédale) jusqu'aux mâchoires ou étriers arrière. C'est un câble métallique gainé qui doit coulisser librement dans sa gaine. Avec le temps, le câble s'oxyde, se grippe ou s'allonge — le frein de stationnement ne tient plus sur les pentes, ce qui représente un <strong>risque de sécurité</strong> et un motif de refus au contrôle technique.</p>
<p>Sur AutoMecanik, plus de <strong>52 000 références</strong> de câbles de frein à main sont disponibles. Sélectionnez votre véhicule pour afficher les pièces compatibles.</p>

<h2>Câble de frein à main : trouvez la référence compatible</h2>
<ul>
<li><strong>Position</strong> : câble principal (levier → répartiteur), câble secondaire gauche ou droit (répartiteur → roue)</li>
<li><strong>Longueur et type de fixation</strong> : spécifiques au véhicule et au type de frein arrière (tambour ou disque)</li>
<li><strong>Frein de parking intégré à l'étrier</strong> : certains véhicules récents utilisent un câble spécifique pour l'étrier arrière</li>
</ul>

<h2>Câble de frein à main prix : fourchettes</h2>
<ul>
<li><strong>Câble principal</strong> : 15 à 40 € — relie le levier au répartiteur</li>
<li><strong>Câble secondaire (par côté)</strong> : 10 à 30 € — relie le répartiteur à la roue</li>
</ul>
<p>Vérifiez aussi l'état des <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a> ou de l'<a href="/pieces/etrier-de-frein-78.html">étrier arrière</a>.</p>

<h2>Commander votre câble en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison 24-48h</strong>. Retours 30 jours.</p>

<h2>Questions fréquentes sur le câble de frein à main</h2>
<details><summary>Mon frein à main ne tient plus : câble ou mâchoires ?</summary>
<p>Si le levier monte très haut (plus de 7 clics) sans bloquer les roues, le câble est détendu ou grippé. Si les roues bloquent mais glissent, ce sont les mâchoires qui sont usées.</p>
</details>
<details><summary>Câble de frein à main : refus au contrôle technique ?</summary>
<p>Oui. Un frein de stationnement inefficace entraîne une contre-visite. Le câble doit être en bon état et correctement réglé.</p>
</details>$nu_txt$,
     'Câble de frein à main : sélectionnez votre véhicule | AutoMecanik',
     'Câble de frein à main : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Câble de frein à main | 52 000+ références | AutoMecanik',
     'Câble de frein à main dès 10€. 52 000+ références compatibles. Sélectionnez votre véhicule. Livraison 24-48h.'),
    ('25', '188', '2324bb7f780e6b5f7afebb0b4b94a51c', '29a3e1c55942dcdadbd686d8ff1b8162',
     $nu_txt$<h2>Ressort de suspension voiture : rôle, types et références compatibles</h2>
<p>Le <strong>ressort de suspension</strong> supporte le poids du véhicule et maintient la hauteur de caisse. Il stocke et restitue l'énergie des irrégularités de la route, permettant aux roues de suivre le profil du sol sans transmettre les chocs à l'habitacle. Associé à l'<a href="/pieces/amortisseur-854.html">amortisseur</a>, il forme le tandem fondamental de la suspension — le ressort absorbe, l'amortisseur freine le rebond.</p>
<p>Un ressort cassé ou affaissé entraîne un <strong>déséquilibre de la caisse</strong>, une modification de la géométrie des roues et une usure asymétrique des pneus. Sa durée de vie dépend de l'environnement (sel, corrosion) et du chargement du véhicule. Sur AutoMecanik, plus de <strong>70 000 références</strong> de ressorts de suspension sont disponibles.</p>

<h2>Ressort de suspension : trouvez la référence compatible avec votre véhicule</h2>
<p>Le ressort de suspension est une pièce aux <strong>dimensions, raideur et profil spécifiques</strong> à chaque modèle. Un même véhicule peut utiliser des ressorts différents selon la motorisation (poids moteur) et le niveau d'équipement (suspension standard ou sport).</p>
<ul>
<li><strong>Essieu</strong> : avant (supporte le poids moteur) ou arrière (charge variable passagers/coffre)</li>
<li><strong>Raideur</strong> : exprimée en N/mm — spécifique au poids du véhicule et au tarage de l'amortisseur associé</li>
<li><strong>Longueur et diamètre</strong> : imposés par l'architecture de la suspension (McPherson, multibras, essieu semi-rigide)</li>
<li><strong>Profil</strong> : linéaire (standard), progressif (2 raideurs, confort + charge) ou conique (compact)</li>
<li><strong>Code couleur</strong> : certains constructeurs marquent les ressorts avec un code peinture identifiant la raideur</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher uniquement les ressorts <strong>100 % compatibles</strong>.</p>

<h2>Marques de ressorts de suspension : Sachs, Eibach, Lesjöfors, KYB</h2>
<p>La qualité du ressort impacte directement la <strong>hauteur de caisse</strong>, le confort et le comportement du véhicule. Un ressort de mauvaise qualité s'affaisse prématurément :</p>
<ul>
<li><strong>Sachs (ZF)</strong> — Fournisseur OE de VW, Audi, BMW, Mercedes. Ressorts en acier haute résistance avec traitement anti-corrosion. La référence pour le parc allemand.</li>
<li><strong>Eibach</strong> — Spécialiste allemand du ressort de suspension. Gamme OE (Pro-Kit OE) et sport (Pro-Kit -30 mm). Acier breveté haute performance.</li>
<li><strong>Lesjöfors</strong> — Fabricant suédois, gamme OE étendue. Spécialiste des véhicules nordiques et européens. Bon rapport qualité-prix.</li>
<li><strong>KYB</strong> — Gamme K-Flex, ressorts calibrés pour fonctionner avec les amortisseurs KYB. Couverture large du parc européen et asiatique.</li>
<li><strong>Monroe</strong> — Gamme SP (Sport Performance). Ressorts sport avec abaissement modéré (-20 à -40 mm). Pour une conduite plus dynamique.</li>
<li><strong>Suplex</strong> — Fabricant européen spécialisé, bon rapport qualité-prix pour le parc français.</li>
</ul>
<p>Pour un remplacement à l'identique, Sachs ou Lesjöfors sont les choix les plus fiables. Consultez la <a href="/reference-auto/ressort-de-suspension">fiche technique ressort de suspension</a>.</p>

<h2>Ressort de suspension prix : fourchettes selon le type</h2>
<p>Le prix d'un ressort de suspension varie de <strong>47 € à 69 € l'unité</strong> pour les modèles standard :</p>
<ul>
<li><strong>Ressort standard OE</strong> : 47 à 69 € — raideur et longueur identiques à l'origine. Pour un remplacement conforme sans modification.</li>
<li><strong>Ressort sport / abaissé</strong> : 50 à 90 € l'unité — Eibach Pro-Kit, Monroe SP. Abaissement de 20 à 40 mm, raideur augmentée. Nécessite des amortisseurs courts adaptés.</li>
<li><strong>Ressort renforcé / utilitaire</strong> : 60 à 120 € — pour véhicules chargés en permanence (artisans, camping-cars). Raideur supérieure au standard.</li>
</ul>
<p>Toujours remplacer par <strong>paire sur le même essieu</strong>. Vérifiez l'état des <a href="/pieces/amortisseur-854.html">amortisseurs</a> et des <a href="/pieces/kit-de-butee-de-suspension-1632.html">butées de suspension</a> — ces pièces travaillent ensemble et s'usent au même rythme. Notre <a href="/blog-pieces-auto/guide-achat/ressort-de-suspension">guide d'achat ressort de suspension</a> détaille les critères.</p>

<h2>Types de ressorts de suspension : hélicoïdal, progressif et sport</h2>
<ul>
<li><strong>Ressort hélicoïdal standard (linéaire)</strong> — Le plus courant. Raideur constante sur toute la course. Équipe la majorité des véhicules de tourisme. Profil cylindrique ou conique.</li>
<li><strong>Ressort progressif</strong> — Spires de pas variable : souple en début de course (confort) et ferme en fin de course (charge). Idéal pour les véhicules à usage mixte (vide/chargé).</li>
<li><strong>Ressort sport / abaissé</strong> — Plus court et plus raide que l'OE. Abaisse le centre de gravité de 20 à 40 mm. Améliore la tenue de route mais réduit le confort sur routes dégradées.</li>
<li><strong>Ressort pneumatique</strong> — Coussin d'air remplaçant le ressort hélicoïdal sur certains SUV et berlines haut de gamme. Hauteur de caisse ajustable. Remplacement spécifique (pas couvert ici).</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le ressort de suspension (supporte le poids) avec l'<a href="/pieces/amortisseur-854.html">amortisseur</a> (freine le rebond) ni avec la <a href="/pieces/butee-elastique-d-amortisseur-1182.html">butée élastique</a> (limite la course en compression).</p>

<h2>Commander vos ressorts de suspension en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours. Sélectionnez votre véhicule, choisissez l'essieu, et ajoutez au panier.</p>
<p>Le remplacement du ressort nécessite un <strong>compresseur de ressort</strong> (outil dangereux sans expérience). Après montage, une géométrie est indispensable. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-ressort-de-suspension">guide conseils ressort de suspension</a> détaille les précautions.</p>

<h2>Questions fréquentes sur le ressort de suspension</h2>
<details><summary>Comment savoir si un ressort de suspension est cassé ?</summary>
<p>Le véhicule penche d'un côté à l'arrêt, un bruit de claquement métallique sur les bosses, la hauteur de caisse est inégale gauche/droite. Inspection visuelle : une spire cassée est généralement visible.</p>
</details>
<details><summary>Faut-il changer les 2 ressorts en même temps ?</summary>
<p>Oui, toujours par paire sur le même essieu. Un ressort neuf d'un côté et un ressort affaissé de l'autre crée un déséquilibre de la caisse et modifie la géométrie.</p>
</details>
<details><summary>Faut-il changer les amortisseurs avec les ressorts ?</summary>
<p>Recommandé si les amortisseurs ont plus de 80 000 km. Un ressort neuf sur un amortisseur fatigué rebondira de manière incontrôlée. L'inverse est aussi vrai — c'est pourquoi on les change souvent ensemble.</p>
</details>
<details><summary>Ressort standard ou sport ?</summary>
<p>Standard pour conserver le confort d'origine. Sport pour une conduite plus dynamique (-20 à -40 mm d'abaissement). Attention : les ressorts sport nécessitent des amortisseurs courts adaptés.</p>
</details>
<details><summary>Peut-on changer un ressort de suspension soi-même ?</summary>
<p>Déconseillé sans compresseur de ressort professionnel — un ressort sous tension qui se libère peut causer des blessures graves. Comptez 1 à 2 heures par essieu en atelier. Géométrie obligatoire après montage.</p>
</details>$nu_txt$,
     'Ressort de suspension : sélectionnez votre véhicule | AutoMecanik',
     'Ressort de suspension : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Ressort de suspension | Sachs, Eibach, KYB | AutoMecanik',
     'Ressort de suspension dès 47€. Sachs, Eibach, KYB — 70 000+ références compatibles. Sélectionnez votre véhicule. Livraison 24-48h.'),
    ('27', '193', 'b378f7f1936416b99578cc792f8fbb58', 'f3c060db812d6b073d6fe2c4eb55f051',
     $nu_txt$<h2>Soufflet de cardan : la protection du joint homocinétique</h2>
<p>Le soufflet de cardan est une gaine en caoutchouc (ou thermoplastique) qui protège le joint homocinétique du cardan contre les projections d'eau, de boue et de poussière. Il retient la <strong>graisse spéciale</strong> nécessaire à la lubrification du joint. Chaque cardan possède deux soufflets : un côté roue (plus grand) et un côté boîte (plus petit).</p>
<p>Un soufflet fendu est une panne à traiter en urgence : sans graisse, le joint homocinétique se détruit en <strong>quelques milliers de kilomètres</strong>. Le remplacement d'un soufflet coûte 10-25 € ; celui d'un cardan complet : 50-250 €.</p>

<h2>Soufflet de cardan : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le soufflet est spécifique (diamètre du joint, longueur, colliers)</li>
<li><strong>Position</strong> : côté roue (extérieur) ou côté boîte (intérieur) — dimensions différentes</li>
<li><strong>Matériau</strong> : caoutchouc (OE, durable) ou thermoplastique (montage plus facile, fendu en 2 demi-coquilles)</li>
</ul>

<h2>Soufflet de cardan prix : de 10 € à 25 €</h2>
<ul>
<li><strong>Soufflet caoutchouc classique</strong> : 10 à 20 € — nécessite la dépose du cardan</li>
<li><strong>Soufflet thermoplastique (clip)</strong> : 15 à 25 € — se monte sans déposer le cardan (fendu en 2 + colle spéciale)</li>
</ul>
<p>La main-d'œuvre dépend du type : 30 min pour un thermoplastique, 1-2h pour un caoutchouc (dépose cardan nécessaire). Pensez à remplacer la graisse et les <strong>colliers de serrage</strong>.</p>

<h2>Commander votre soufflet de cardan — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/cardan">Cardan complet</a> — si le joint est déjà endommagé</li>
<li><a href="/reference-auto/soufflet-de-cardan">Fiche technique soufflet de cardan</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Soufflet fendu mais pas de bruit : faut-il changer ?</summary>
<p>Oui, immédiatement. Le joint homocinétique perd sa graisse et s'abîme silencieusement. Si vous attendez les claquements, le joint est détruit et c'est le cardan complet à remplacer (5 à 10x plus cher).</p>
</details>$nu_txt$,
     'Soufflet de Cardan : sélectionnez votre véhicule | AutoMecanik',
     'Soufflet de Cardan : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Soufflet de cardan : prix, marques, compatibilité | AutoMecanik',
     'Soufflet de cardan. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'),
    ('28', '234', 'b1e54c9355f122fab7f8b2be31032887', 'cb75b29f8ba713862810f2eadaa52cbb',
     $nu_txt$<h2>Émetteur d'embrayage : la commande hydraulique de la pédale</h2>
<p>L'émetteur d'embrayage (ou maître-cylindre d'embrayage) convertit la pression de votre pied sur la pédale en pression hydraulique transmise au récepteur d'embrayage. Fixé sur la cloison pare-feu côté habitacle, il pousse le liquide hydraulique dans le circuit pour actionner le mécanisme de débrayage.</p>
<p>Un émetteur défaillant se manifeste par une <strong>pédale d'embrayage molle</strong>, qui tombe au plancher ou qui ne revient pas en position. Une fuite de liquide (visible sur la cloison pare-feu ou sous la pédale) confirme le diagnostic.</p>

<h2>Émetteur d'embrayage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : l'émetteur est spécifique au modèle (diamètre du piston, fixation, raccord hydraulique)</li>
<li><strong>Ne pas confondre</strong> avec le <a href="/pieces/recepteur-d-embrayage">récepteur d'embrayage</a> (côté boîte de vitesses)</li>
</ul>

<h2>Marques d'émetteur d'embrayage : LuK, Sachs, Valeo</h2>
<ul>
<li><strong>OE/OES (50-292 €)</strong> : LuK, Sachs — fournisseurs de première monte. Joint d'étanchéité haute qualité.</li>
<li><strong>Équipementier (30-150 €)</strong> : Valeo, Febi, Meyle — qualité aftermarket éprouvée.</li>
<li><strong>Adaptable (20-80 €)</strong> : Ridex — convient pour véhicules anciens.</li>
</ul>

<h2>Émetteur d'embrayage prix : de 20 € à 292 €</h2>
<p>Pièce généralement accessible et remplacement rapide (30 min à 1h). Pensez à <strong>purger le circuit hydraulique</strong> après remplacement. Si l'émetteur fuit, vérifiez aussi le récepteur — les deux pièces ont souvent le même âge.</p>

<h2>Commander votre émetteur d'embrayage — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/recepteur-d-embrayage">Récepteur d'embrayage</a> — à vérifier en même temps</li>
<li><a href="/pieces/kit-d-embrayage">Kit d'embrayage</a> — si le problème va au-delà du circuit hydraulique</li>
<li><a href="/reference-auto/emetteur-d-embrayage">Fiche technique émetteur d'embrayage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Pédale d'embrayage molle : émetteur ou récepteur ?</summary>
<p>Vérifiez où se trouve la fuite : sous le tableau de bord / cloison pare-feu → émetteur. Sous la boîte de vitesses → récepteur. Si pas de fuite visible, le problème peut aussi être une bulle d'air dans le circuit (purge nécessaire).</p>
</details>
<details><summary>Faut-il purger après remplacement ?</summary>
<p>Oui, obligatoirement. Le circuit hydraulique d'embrayage fonctionne comme celui des freins. Toute bulle d'air rend la pédale molle et l'embrayage inefficace. Purge par le purgeur du récepteur (comme pour les freins).</p>
</details>$nu_txt$,
     'Emetteur d''embrayage : sélectionnez votre véhicule | AutoMecanik',
     'Émetteur d''embrayage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Émetteur d''embrayage : prix, marques, compatibilité | AutoMecanik',
     'Émetteur d''embrayage. LuK. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('29', '243', 'dd01f828dfa9f7de37eb9f000e24eb2e', '5b900db3f61fd1bfbb0de5e08ca7a2a0',
     $nu_txt$<h2>Bougie de préchauffage : le démarrage à froid du diesel</h2>
<p>La bougie de préchauffage chauffe la chambre de combustion des moteurs diesel pour faciliter l'<strong>allumage du gazole à froid</strong>. Chaque cylindre possède sa bougie (4 à 6 selon le moteur). Le voyant de préchauffage au tableau de bord s'allume quelques secondes avant le démarrage — ce temps permet aux bougies d'atteindre 800 à 1000°C.</p>
<p>Des bougies défaillantes rendent le <strong>démarrage difficile par temps froid</strong>, provoquent des ratés et une fumée blanche à l'échappement pendant les premières minutes. Sur les diesels modernes, elles restent actives après le démarrage pour réduire les émissions.</p>

<h2>Bougie de préchauffage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la bougie est spécifique (longueur, filetage, voltage, type de chauffage)</li>
<li><strong>Type</strong> : standard (10-30 sec), rapide (4-7 sec), ou céramique (<2 sec, véhicules récents)</li>
<li><strong>Remplacement par jeu complet</strong> : toujours remplacer les 4 (ou 6) bougies en même temps</li>
</ul>

<h2>Marques : Bosch, NGK, Denso</h2>
<ul>
<li><strong>OE/OES (15-23 €/pièce)</strong> : Bosch Duraterm, NGK — temps de chauffe certifié, résistance calibrée.</li>
<li><strong>Équipementier (10-18 €/pièce)</strong> : Beru, Delphi — qualité aftermarket reconnue.</li>
<li><strong>Adaptable (8-12 €/pièce)</strong> : Ridex — fonctionnel, durée de vie parfois moindre.</li>
</ul>

<h2>Bougie de préchauffage prix : de 8 € à 23 € par pièce</h2>
<p>Soit 32 à 92 € pour un jeu de 4. Remplacement simple (15-30 min) sauf si la bougie est grippée dans la culasse (risque de casse — extraction spéciale en garage). Pensez à appliquer de la <strong>graisse cuivrée</strong> sur le filetage neuf pour faciliter le prochain remplacement.</p>

<h2>Commander vos bougies de préchauffage — en stock</h2>
<ul>
<li><a href="/pieces/bobine-d-allumage">Bobine d'allumage</a> — équivalent pour moteur essence</li>
<li><a href="/reference-auto/bougie-de-prechauffage">Fiche technique bougie de préchauffage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Voyant préchauffage qui clignote : bougies ou autre ?</summary>
<p>Un voyant qui clignote (au lieu de s'allumer fixe puis s'éteindre) signale un défaut moteur détecté par le calculateur, pas forcément les bougies. Diagnostic OBD nécessaire. Les codes P0380-P0384 concernent spécifiquement le circuit de préchauffage.</p>
</details>$nu_txt$,
     'Bougie de préchauffage : sélectionnez votre véhicule | AutoMecanik',
     'Bougie de préchauffage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Bougie de préchauffage : prix, marques | AutoMecanik',
     'Bougie de préchauffage. Bosch, NGK. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('33', '273', '05cbf0f50e7594e1159a2accd37257e9', '4f84e3bff3d2d54485273b364c61d30b',
     $nu_txt$<h2>Bras de suspension voiture : rôle, types et références compatibles</h2>
<p>Le <strong>bras de suspension</strong> est l'élément structurel qui relie le moyeu de roue au châssis du véhicule. Sa fonction principale : maintenir la géométrie de la roue et supporter les efforts verticaux, latéraux et longitudinaux transmis par la route. C'est une pièce <strong>essentielle à la tenue de route</strong> et à la sécurité — un bras usé modifie l'alignement des roues, provoque une usure irrégulière des pneus et dégrade le comportement en virage.</p>
<p>Chaque véhicule possède entre 2 et 6 bras de suspension par essieu selon l'architecture (triangle simple, double triangulation, multibras). Sur AutoMecanik, nous proposons plus de <strong>122 000 références</strong> de bras de suspension issues des meilleurs équipementiers. Sélectionnez votre véhicule pour afficher uniquement les pièces compatibles avec votre montage.</p>

<h2>Bras de suspension : trouvez la référence compatible avec votre véhicule</h2>
<p>Le bras de suspension est une pièce aux <strong>dimensions et géométrie spécifiques</strong> à chaque modèle. Un même véhicule peut utiliser des bras différents selon le côté (gauche/droit), la position (supérieur/inférieur, avant/arrière du train) et le type de rotule (intégrée ou séparée). C'est pourquoi il est indispensable de sélectionner votre marque, modèle et motorisation exacte.</p>
<ul>
<li><strong>Position</strong> : bras inférieur (le plus sollicité, supporte le poids), bras supérieur (guidage angulaire), bras arrière de train (longitudinal)</li>
<li><strong>Côté</strong> : gauche ou droit — souvent asymétriques, non interchangeables</li>
<li><strong>Rotule</strong> : intégrée (bras + rotule en un seul bloc) ou séparée (rotule vissée, remplaçable seule). Vérifiez avant de commander.</li>
<li><strong>Silentblocs</strong> : en caoutchouc (standard) ou polyuréthane (sport/renforcé). Les silentblocs sont la pièce d'usure du bras.</li>
</ul>
<p>Notre sélecteur filtre automatiquement parmi les 122 000+ références. Vous commandez en toute confiance la bonne pièce pour votre véhicule.</p>

<h2>Marques de bras de suspension : Lemförder, TRW, Meyle, MOOG</h2>
<p>Le choix de la marque impacte directement la <strong>durabilité</strong> du bras et la qualité des silentblocs intégrés. Un bras de mauvaise qualité développe du jeu en quelques milliers de kilomètres et oblige à refaire la géométrie.</p>
<ul>
<li><strong>Lemförder</strong> — Référence absolue en liaisons au sol. Fournisseur OE de BMW, Mercedes, Audi, VW. Silentblocs calibrés aux spécifications constructeur. Le choix des professionnels.</li>
<li><strong>TRW</strong> — Spécialiste du châssis et du freinage OE. Gamme complète couvrant 95 % du parc européen. Bras robustes avec rotules pré-graissées.</li>
<li><strong>Meyle HD</strong> — Gamme renforcée ("Heavy Duty") avec silentblocs plus durables que l'OE. Garantie 4 ans. Excellent rapport qualité-prix pour les véhicules allemands.</li>
<li><strong>MOOG</strong> — Spécialiste américain des pièces de direction et suspension. Bras forgés, rotules à lubrification permanente. Particulièrement adapté aux véhicules lourds ou à usage intensif.</li>
<li><strong>Febi</strong> — Équipementier allemand, bon compromis qualité-prix. Gamme étendue pour le parc européen et asiatique.</li>
</ul>
<p>Pour un usage quotidien, les bras TRW ou Febi offrent un excellent rapport qualité-prix. Pour les véhicules allemands haut de gamme (BMW, Audi, Mercedes), privilégiez Lemförder ou Meyle HD. En savoir plus sur les <a href="/reference-auto/bras-de-suspension">spécifications techniques du bras de suspension</a>.</p>

<h2>Bras de suspension prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un bras de suspension varie de <strong>9 € à 95 € l'unité</strong> selon la marque, le type et le véhicule :</p>
<ul>
<li><strong>Bras simple (biellette, tirant)</strong> : 9 à 30 € — pièces légères sans rotule intégrée, pour trains arrière ou liaisons secondaires</li>
<li><strong>Bras triangulaire standard</strong> : 30 à 60 € — bras inférieur avec rotule intégrée, le plus courant (TRW, Febi, Meyle)</li>
<li><strong>Bras triangulaire premium</strong> : 60 à 95 € — aluminium forgé, rotule pré-graissée, silentblocs renforcés (Lemförder, MOOG)</li>
</ul>
<p>Sur les véhicules multibras (BMW Série 3, Audi A4, Mercedes Classe C), un train avant complet peut nécessiter 4 à 8 bras — prévoyez un budget de 200 à 600 € en pièces. Pensez à vérifier l'état des <a href="/pieces/rotule-de-suspension-2462.html">rotules de suspension</a> et des <a href="/pieces/biellette-de-barre-stabilisatrice-3230.html">biellettes de barre stabilisatrice</a> au même moment.</p>

<h2>Types de bras de suspension : triangulaire, multibras et tirant</h2>
<p>L'architecture de la suspension détermine le type et le nombre de bras utilisés :</p>
<ul>
<li><strong>Bras triangulaire (triangle)</strong> — Le plus courant sur les trains avant. Forme en A ou en L. Un pivot fixe (silentblocs) côté châssis, une rotule côté moyeu. Supporte les efforts verticaux et guide la roue en direction.</li>
<li><strong>Bras multibras</strong> — Architecture haut de gamme (BMW, Audi, Mercedes). 4 à 5 bras par roue, chacun contrôlant un axe de mouvement. Tenue de route excellente mais remplacement plus complexe et coûteux.</li>
<li><strong>Tirant / bras longitudinal</strong> — Bras droit reliant le train arrière au châssis dans l'axe du véhicule. Contrôle le recul de la roue au freinage. Plus simple et moins cher qu'un triangle.</li>
<li><strong>Bras transversal arrière</strong> — Relie le train arrière au châssis latéralement. Contrôle la géométrie arrière en virage. Souvent en tôle emboutie ou en aluminium.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le bras de suspension (liaison au sol) avec la <a href="/pieces/barre-stabilisatrice-274.html">barre stabilisatrice</a> (anti-roulis) ni avec la <a href="/pieces/cremailliere-de-direction-286.html">crémaillère de direction</a> (direction assistée). Consultez notre <a href="/blog-pieces-auto/guide-achat/bras-de-suspension">guide d'achat bras de suspension</a> pour approfondir.</p>

<h2>Commander votre bras de suspension en stock — livraison rapide</h2>
<p>Toutes nos pièces sont expédiées depuis la France. Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours pour toute pièce non montée.</p>
<p>Sélectionnez votre véhicule, identifiez la position du bras (inférieur/supérieur, gauche/droit), comparez les marques et ajoutez au panier. Après remplacement, une <strong>géométrie des trains roulants est indispensable</strong> — sans cela, les pneus s'useront de manière irrégulière. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-bras-de-suspension">guide conseils bras de suspension</a> détaille les points de contrôle.</p>
<p>Pensez à vérifier l'état de l'<a href="/pieces/amortisseur-854.html">amortisseur</a> et du <a href="/pieces/ressort-de-suspension-188.html">ressort de suspension</a> au démontage. Un bras neuf sur un amortisseur fatigué ne corrige pas le problème de tenue de route.</p>

<h2>Questions fréquentes sur le bras de suspension</h2>
<details><summary>Bras de suspension OE ou adaptable : que choisir ?</summary>
<p>Les bras OES (Lemförder, TRW) offrent une qualité identique à l'OE à prix inférieur. Les bras Meyle HD sont souvent plus durables que l'OE grâce à des silentblocs renforcés. Vérifiez si la rotule est intégrée ou séparée avant de commander.</p>
</details>
<details><summary>Comment savoir si mon bras de suspension est usé ?</summary>
<p>Claquements sur routes dégradées, direction qui tire d'un côté au freinage, usure anormale des pneus (épaules intérieures), vibrations au volant à certaines vitesses. Un contrôle visuel des silentblocs (fissures, décollement) confirme le diagnostic.</p>
</details>
<details><summary>Tous les combien changer le bras de suspension ?</summary>
<p>Pas de périodicité fixe — entre 100 000 et 200 000 km selon l'usage. Plus tôt en conduite sportive ou sur routes dégradées. Contrôle visuel des silentblocs à chaque révision recommandé.</p>
</details>
<details><summary>Peut-on changer le bras de suspension soi-même ?</summary>
<p>Possible mais technique. Nécessite un pont ou chandelles, un arrache-rotule et parfois une presse pour les silentblocs. Comptez 2 heures par côté. La géométrie en atelier après remplacement est obligatoire.</p>
</details>
<details><summary>Faut-il changer les 2 côtés en même temps ?</summary>
<p>Recommandé mais pas obligatoire. Si un bras est usé, l'autre a généralement le même kilométrage. Remplacer les deux garantit un comportement symétrique et évite un retour en atelier rapide.</p>
</details>$nu_txt$,
     'Bras de suspension : sélectionnez votre véhicule | AutoMecanik',
     'Bras de suspension : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Bras de suspension | Lemförder, TRW, Meyle | AutoMecanik',
     'Bras de suspension dès 9€. Lemförder, TRW, Meyle — 122 000+ références compatibles. Sélectionnez votre véhicule. En stock, livraison 24-48h.'),
    ('43', '310', 'b2b5fd946c2d351bcdc71abd28763740', 'bc5a895c9fa7f62bf73050ee0a9ff1ff',
     $nu_txt$<h2>Galet tendeur de courroie d'accessoire : la tension juste pour la courroie</h2>
<p>Le galet tendeur maintient la <strong>tension optimale</strong> de la courroie d'accessoire tout au long de sa durée de vie. Équipé d'un ressort ou d'un vérin, il compense automatiquement l'allongement de la courroie. Sans tension correcte, la courroie patine (sifflement, perte de charge alternateur) ou se détend (risque de sortie de poulie).</p>

<h2>Galet tendeur : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le galet est spécifique au moteur (diamètre, type de fixation, ressort intégré ou non)</li>
<li><strong>Remplacement avec la courroie</strong> : toujours remplacer le galet tendeur en même temps que la courroie d'accessoire</li>
</ul>

<h2>Marques : SKF, INA, Gates</h2>
<ul>
<li><strong>OE/OES (30-84 €)</strong> : SKF, INA (Schaeffler) — roulement de précision, ressort calibré.</li>
<li><strong>Équipementier (20-50 €)</strong> : Gates, Dayco — qualité aftermarket.</li>
<li><strong>Adaptable (15-30 €)</strong> : Ridex — roulement correct mais ressort parfois moins durable.</li>
</ul>

<h2>Galet tendeur prix : de 15 € à 84 €</h2>
<p>Pièce peu coûteuse mais critique. Un galet fatigué détruit la courroie neuve en quelques milliers de km. Remplacez toujours le <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur</a> en même temps. <a href="/pieces/courroie-d-accessoire">Courroie d'accessoire</a> — commander le kit complet.</p>

<h2>Questions fréquentes</h2>
<details><summary>Galet tendeur qui grogne : danger ?</summary>
<p>Un bruit de roulement en provenance du galet indique un roulement usé. Risque : blocage du galet → casse de la courroie → perte immédiate de l'alternateur, direction assistée et climatisation. Remplacement urgent.</p>
</details>$nu_txt$,
     'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
     'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Galet tendeur courroie accessoire : prix, marques | AutoMecanik',
     'Galet tendeur courroie d''accessoire. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('52', '402', '56a1ac437cec00cd203d5ef9824b995c', '282f6466cf6f4baf51ac15016e3cb74f',
     $nu_txt$<h2>Plaquette de frein voiture : rôle, types et références compatibles</h2>
<p>La <strong>plaquette de frein</strong> est la garniture de friction pressée contre le disque par l'étrier hydraulique pour ralentir le véhicule de manière progressive et répétable. C'est un élément de <strong>sécurité critique</strong> : lorsqu'elle est usée, la distance de freinage s'allonge dangereusement et le disque de frein peut être endommagé de manière irréversible. Sur votre véhicule, les plaquettes avant absorbent environ 70 % de l'effort de freinage, tandis que les plaquettes arrière assurent la stabilité directionnelle. Elles se vendent par jeu de 4 — soit un essieu complet — et doivent être remplacées entre <strong>30 000 et 50 000 km</strong> selon le style de conduite et le type de garniture.</p>
<p>Chez AutoMecanik, nous proposons plus de <strong>148 000 références</strong> de plaquettes de frein issues des meilleurs équipementiers : <strong>BOSCH</strong>, <strong>TRW</strong>, <strong>BREMBO</strong>, ATE, Ferodo, Textar. Sélectionnez votre véhicule dans le sélecteur ci-dessus pour afficher uniquement les plaquettes 100 % compatibles avec votre montage.</p>

<h2>Plaquette de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>Chaque véhicule utilise des plaquettes de frein aux <strong>dimensions et spécifications spécifiques</strong>. Un même modèle — par exemple une Peugeot 308 ou une Renault Clio 4 — peut avoir plusieurs montages différents selon la motorisation, l'année de production et le type d'étrier installé en usine. C'est pourquoi il est indispensable de sélectionner votre marque, modèle et motorisation exacte avant de commander.</p>
<ul>
<li><strong>Essieu concerné</strong> : avant (supporte 70 % de l'effort de freinage) ou arrière (stabilité)</li>
<li><strong>Dimensions et référence OE</strong> : propres au véhicule et à l'étrier de frein</li>
<li><strong>Matériau de garniture</strong> : semi-métallique (polyvalent), céramique (silencieux, peu de poussière) ou organique (souple, confort)</li>
<li><strong>Présence d'un capteur d'usure</strong> : certains véhicules sont équipés d'un témoin électronique intégré à la plaquette</li>
</ul>
<p>Notre sélecteur filtre automatiquement parmi les 148 000+ références pour ne vous montrer que les plaquettes <strong>compatibles à 100 %</strong> avec votre véhicule. Vous commandez en toute confiance.</p>

<h2>Marques de plaquettes de frein : BOSCH, TRW, BREMBO</h2>
<p>Le choix de la marque impacte directement la <strong>performance de freinage</strong>, la longévité et le confort. Toutes les plaquettes vendues sur AutoMecanik sont conformes à la norme <strong>ECE R90</strong>, qui garantit des performances de freinage proches de l'équipement d'origine constructeur.</p>
<ul>
<li><strong>BOSCH</strong> — 9 325 références disponibles. Équipementier première monte pour de nombreux constructeurs européens. Garnitures polyvalentes, bon compromis silence et performance.</li>
<li><strong>TRW</strong> — 7 437 références. Spécialiste du freinage OE, fournisseur historique de constructeurs allemands. Plaquettes robustes, faible usure des disques.</li>
<li><strong>BREMBO</strong> — 5 159 références. Marque premium italienne, référence en compétition automobile. Performance maximale, résistance aux hautes températures.</li>
<li><strong>ATE</strong> — Équipementier OE allemand (groupe Continental). Plaquettes céramiques silencieuses, idéales pour la conduite urbaine.</li>
<li><strong>Ferodo</strong> — Inventeur historique de la garniture de frein. Gamme étendue couvrant du standard au sport.</li>
<li><strong>Textar</strong> — Premier fabricant mondial de plaquettes OE. Qualité identique à la pièce d'origine.</li>
</ul>
<p>Pour un usage quotidien en ville, les plaquettes BOSCH ou TRW offrent un excellent rapport qualité-prix. Pour la conduite sportive ou le remorquage, privilégiez BREMBO ou Ferodo haute capacité. En savoir plus sur les <a href="/reference-auto/plaquette-de-frein">spécifications techniques des plaquettes de frein</a>.</p>

<h2>Plaquette de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un jeu de plaquettes de frein (4 plaquettes, 1 essieu) varie de <strong>20 € à 120 €</strong> selon la marque, le matériau et le véhicule :</p>
<ul>
<li><strong>Usage urbain / standard</strong> : 20 à 50 € le jeu — plaquettes semi-métalliques ou organiques de marques comme BOSCH, Valeo ou Ridex</li>
<li><strong>Haute capacité / montagne</strong> : 50 à 80 € le jeu — garnitures renforcées pour véhicules lourds ou conduite en descente prolongée (TRW, ATE)</li>
<li><strong>Sport / performance</strong> : 80 à 120 € le jeu — matériaux haute température, résistance au fading (BREMBO, Ferodo Racing)</li>
</ul>
<p>Un jeu de plaquettes avant coûte généralement plus cher que l'arrière, car les dimensions sont plus grandes et les sollicitations plus intenses. Pensez à vérifier l'état de vos <a href="/pieces/disque-de-frein-82.html">disques de frein</a> au même moment : des plaquettes neuves sur des disques usés ne freinent pas correctement.</p>

<h2>Types de plaquettes de frein : semi-métallique, céramique et organique</h2>
<p>Il existe principalement trois types de garnitures, chacune adaptée à un usage spécifique :</p>
<ul>
<li><strong>Plaquettes semi-métalliques</strong> — Les plus polyvalentes. Composées de fibres métalliques et de résine, elles offrent un bon freinage à toutes les températures. Idéales pour un usage mixte (ville + route). Légèrement bruyantes à froid.</li>
<li><strong>Plaquettes céramiques</strong> — Silencieuses et peu génératrices de poussière sur les jantes. Performantes en conduite urbaine. Prix plus élevé, mais durée de vie supérieure. Moins efficaces sous très haute température.</li>
<li><strong>Plaquettes organiques</strong> — Composées de fibres naturelles (kevlar, verre, carbone). Freinage souple et progressif, idéal pour le confort. Usure plus rapide que les semi-métalliques.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas la plaquette de frein avec le <a href="/pieces/disque-de-frein-82.html">disque de frein</a> (le plateau métallique fixé au moyeu) ni avec la <a href="/pieces/machoires-de-frein-70.html">mâchoire de frein</a> (spécifique au système à tambour, pas au système à disque). Consultez notre <a href="/blog-pieces-auto/guide-achat/plaquette-de-frein">guide d'achat plaquettes de frein</a> pour approfondir.</p>

<h2>Commander vos plaquettes de frein en stock — livraison rapide</h2>
<p>Toutes nos plaquettes de frein sont expédiées depuis notre entrepôt en France. Les commandes passées avant 15h sont expédiées le jour même pour une <strong>livraison sous 24 à 48h</strong>. Vous bénéficiez de 30 jours pour retourner une pièce non montée.</p>
<p>Le processus est simple : sélectionnez votre véhicule, choisissez l'essieu (avant ou arrière), comparez les marques disponibles et ajoutez au panier. Si vous avez un doute sur la référence, notre <a href="/blog-pieces-auto/conseils/comment-changer-un-plaquette-de-frein">guide conseils plaquettes de frein</a> vous accompagne pas à pas.</p>
<p>Nous recommandons de toujours commander un jeu complet par essieu (4 plaquettes). Mélanger des garnitures de matériaux différents sur un même essieu déséquilibre le freinage et peut provoquer un tirage latéral dangereux.</p>

<h2>Questions fréquentes sur les plaquettes de frein</h2>
<details><summary>Faut-il changer les 4 plaquettes en même temps ?</summary>
<p>On remplace les plaquettes par essieu (les 4 d'un même essieu). Il n'est pas nécessaire de changer avant et arrière simultanément, sauf si les deux sont usés. Contrôlez toujours l'épaisseur des deux côtés avant de commander.</p>
</details>
<details><summary>Plaquettes céramiques ou semi-métalliques : que choisir ?</summary>
<p>Les céramiques sont plus silencieuses et génèrent moins de poussière sur les jantes. Les semi-métalliques offrent un meilleur freinage à haute température (descentes, autoroute). Pour un usage urbain standard, les deux conviennent. Privilégiez le céramique si le bruit vous gêne.</p>
</details>
<details><summary>Combien de temps durent les plaquettes de frein ?</summary>
<p>Entre 30 000 et 50 000 km en usage mixte. La durée de vie dépend du style de conduite, du poids du véhicule et du type de garniture. En conduite urbaine intensive avec freinages fréquents, l'usure peut être 30 % plus rapide.</p>
</details>
<details><summary>Peut-on changer ses plaquettes de frein soi-même ?</summary>
<p>Le remplacement est accessible à un bricoleur équipé (cric, chandelles, clé dynamométrique). Comptez 30 minutes à 1 heure par essieu. Cependant, le freinage est un élément de sécurité critique : en cas de doute, confiez le montage à un professionnel.</p>
</details>
<details><summary>Quel est le prix d'un changement de plaquettes de frein ?</summary>
<p>Le jeu de plaquettes coûte entre 20 et 120 € selon la marque et le type. Ajoutez 40 à 80 € de main-d'œuvre en garage. Soit un budget total de 60 à 200 € par essieu, pièces et pose comprises.</p>
</details>$nu_txt$,
     'Plaquette de frein : sélectionnez votre véhicule | AutoMecanik',
     'Plaquette de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Plaquette de frein | BOSCH, TRW, BREMBO | AutoMecanik',
     'Plaquette de frein dès 20€ le jeu. BOSCH, TRW, BREMBO — 148 000+ références compatibles. Sélectionnez votre véhicule. En stock, livraison 24-48h.'),
    ('55', '415', '32c011b12747647ef3f72250f52cd74d', 'b0edd2b3db9334058cc1d388b3bbd402',
     $nu_txt$<h2>Agrégat de freinage : variantes et montages</h2>
<p>Selon votre véhicule, le montage se décline en plusieurs versions : dimensions, position et spécifications varient d'un véhicule à l'autre — <a href="/reference-auto/agregat-de-freinage">en savoir plus sur agrégat de freinage</a>.</p>

<h2>Pourquoi sélectionner votre véhicule ?</h2>
<ul>
<li>Un même modèle peut avoir plusieurs montages selon la motorisation et la finition</li>
<li>Une pièce incompatible ne pourra pas être montée ou ne fonctionnera pas correctement</li>
<li>Le sélecteur affiche uniquement les références compatibles</li>
</ul>

<h2>Trouvez votre véhicule rapidement</h2>
<p>Sélectionnez marque → modèle → motorisation. En cas de doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d'identifier la motorisation.</p>
<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/agregat-de-freinage">Guide d'achat agrégat de freinage : comment choisir la bonne référence</a></p>
<p>🚨 <a href="/diagnostic-auto/bruit-agregat-de-freinage">Bruit Agrégat de freinage : causes et diagnostic</a></p>$nu_txt$,
     'Agregat de freinage : sélectionnez votre véhicule | AutoMecanik',
     'Agrégat de freinage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     NULL,
     NULL),
    ('57', '429', 'ffa61ca9eb037df07fdffc6eecb1b158', '65ec444b1cd186e690a34512c29b20de',
     $nu_txt$<h2>Catalyseur : la dépollution des gaz d'échappement</h2>
<p>Le catalyseur (pot catalytique) transforme les gaz toxiques produits par le moteur en gaz moins nocifs : <strong>CO → CO₂</strong>, <strong>HC → H₂O + CO₂</strong>, <strong>NOx → N₂</strong>. Composé d'un corps céramique ou métallique recouvert de métaux précieux (platine, palladium, rhodium), il fonctionne à haute température (300-800°C). Obligatoire depuis 1993 (Euro 1).</p>
<p>Un catalyseur bouché provoque une <strong>perte de puissance sévère</strong> (le moteur "étouffe") et un voyant moteur allumé (code P0420/P0430). Un catalyseur percé augmente les émissions et le bruit → refus au contrôle technique.</p>

<h2>Catalyseur : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : filtrez parmi <strong>21 000 références</strong></li>
<li><strong>Norme Euro</strong> : respecter la norme d'origine (Euro 3, 4, 5, 6) pour le contrôle technique</li>
<li><strong>Position</strong> : pré-catalyseur (collecteur) ou catalyseur principal</li>
</ul>

<h2>Catalyseur prix : de 80 € à 800 €</h2>
<p>Pièce coûteuse en raison des métaux précieux. Les catalyseurs aftermarket (homologués Euro) sont 30-50% moins chers que l'OE. Remplacement en garage : 1-2h. Vérifier les <a href="/pieces/sonde-lambda">sondes lambda</a> (avant et après le catalyseur).</p>
<p><a href="/pieces/fap">FAP (filtre à particules)</a> · <a href="/reference-auto/catalyseur">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Catalyseur bouché ou sonde lambda HS ?</summary>
<p>Le code P0420 peut indiquer les deux. Sonde lambda paresseuse → signal erroné → code P0420 sans que le catalyseur soit réellement HS. Remplacer d'abord la sonde (30-150 €) avant le catalyseur (80-800 €). Si le code revient → catalyseur.</p>
</details>$nu_txt$,
     'Catalyseur : sélectionnez votre véhicule | AutoMecanik',
     'Catalyseur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Catalyseur : prix, marques, compatibilité | AutoMecanik',
     'Catalyseur. Sélectionnez votre véhicule pour la référence compatible. Expédié sous 24-48h.'),
    ('59', '447', '4405b39588899526f79e734696b0d932', '716d463ddb08de2186cbadcc3f8de23b',
     $nu_txt$<h2>Compresseur de climatisation : le cœur du circuit de froid</h2>
<p>Le compresseur de climatisation met sous pression le gaz réfrigérant (R134a ou R1234yf) pour alimenter le circuit de climatisation. Entraîné par la <strong>courroie d'accessoire</strong> via un embrayage magnétique, il comprime le gaz basse pression en gaz haute pression qui circule vers le condenseur. C'est la pièce la plus coûteuse du circuit de climatisation.</p>
<p>Un compresseur défaillant produit un <strong>bruit de claquement</strong> à l'enclenchement de la clim, une climatisation qui ne refroidit plus ou un embrayage qui ne s'enclenche pas (pas de clic).</p>

<h2>Compresseur de climatisation : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : filtrez parmi <strong>41 000 références</strong></li>
<li><strong>Type de gaz</strong> : R134a (avant 2017) ou R1234yf (après 2017) — ne pas mélanger</li>
<li><strong>Type de compresseur</strong> : à pistons axiaux, rotatif ou scroll — respecter l'origine</li>
</ul>

<h2>Marques : Denso, Valeo, Delphi</h2>
<ul>
<li><strong>OE/OES (383-610 €)</strong> : Denso — leader mondial. Valeo — OE PSA, Renault.</li>
<li><strong>Équipementier (250-450 €)</strong> : Delphi, NRF, Hella — aftermarket certifié.</li>
<li><strong>Reconditionné (200-350 €)</strong> : compresseur remis à neuf. Vérifier la garantie.</li>
</ul>

<h2>Compresseur de climatisation prix : de 200 € à 610 €</h2>
<p>Intervention <strong>obligatoirement par un professionnel agréé</strong> (récupération du gaz réglementée). Remplacement : 2-4h. Lors de l'intervention : remplacer le <strong>filtre déshydrateur</strong> et faire le <strong>vide + recharge</strong> du circuit.</p>
<p><a href="/pieces/condenseur-de-climatisation">Condenseur</a> · <a href="/pieces/filtre-d-habitacle">Filtre d'habitacle</a> · <a href="/reference-auto/compresseur-de-climatisation">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Climatisation qui ne refroidit plus : compresseur ?</summary>
<p>Pas forcément. Causes par ordre de fréquence : manque de gaz (fuite), compresseur HS, condenseur bouché, détendeur bloqué. Un diagnostic pression (manomètre HP/BP) permet d'identifier la panne. Le compresseur est la cause la plus coûteuse mais pas la plus fréquente.</p>
</details>$nu_txt$,
     'Compresseur de climatisation : sélectionnez votre véhicule | AutoMecanik',
     'Compresseur de climatisation : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Compresseur de climatisation : prix, marques | AutoMecanik',
     'Compresseur de climatisation. Delphi. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('62', '458', 'd3436f50e48920f466f45594e553ca43', 'f3796ac88b6ae511489ed90aec28f07d',
     $nu_txt$<h2>Pompe à carburant : l'alimentation du moteur en essence ou diesel</h2>
<p>La pompe à carburant achemine le carburant depuis le réservoir jusqu'au système d'injection. Sur les moteurs à injection, elle fonctionne sous pression (3 à 6 bars en essence, jusqu'à 2000 bars en diesel common rail via la pompe haute pression). Immergée dans le réservoir (pompe électrique) ou montée sur le moteur (pompe mécanique sur anciens modèles), elle doit fournir un débit constant quelle que soit la demande du moteur.</p>
<p>Une pompe à carburant défaillante provoque des <strong>pertes de puissance à haut régime</strong>, des calages, des difficultés de démarrage à chaud et un bourdonnement anormal provenant du réservoir.</p>

<h2>Pompe à carburant : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la pompe est spécifique (débit, pression, connecteur, dimensions du module)</li>
<li><strong>Type</strong> : immergée (dans le réservoir, la majorité) ou externe (en ligne, anciens véhicules)</li>
<li><strong>Module complet ou pompe seule</strong> : le module intègre pompe + jauge + régulateur</li>
</ul>

<h2>Marques : Bosch, Delphi, Pierburg</h2>
<ul>
<li><strong>OE/OES (80-224 €)</strong> : Bosch, Delphi — pompes identiques à l'origine, débit et pression certifiés.</li>
<li><strong>Équipementier (50-150 €)</strong> : Pierburg, VDO — qualité aftermarket reconnue.</li>
<li><strong>Adaptable (29-100 €)</strong> : Ridex — fonctionnel, durabilité moindre sur les circuits haute pression.</li>
</ul>

<h2>Pompe à carburant prix : de 29 € à 224 €</h2>
<p>La dépose nécessite souvent de retirer la banquette arrière pour accéder au réservoir. Comptez 1 à 2h de main-d'œuvre. <strong>Ne jamais rouler en réserve</strong> : la pompe immergée est refroidie par le carburant — un niveau bas provoque une surchauffe et accélère l'usure.</p>

<h2>Commander votre pompe à carburant — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/filtre-a-carburant">Filtre à carburant</a> — à remplacer en même temps</li>
<li><a href="/reference-auto/pompe-a-carburant">Fiche technique pompe à carburant</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Pompe à carburant qui bourdonne : normal ?</summary>
<p>Un léger bourdonnement à la mise du contact (2 secondes) est normal — la pompe met le circuit en pression. Un bourdonnement fort et continu, ou un bruit qui change à chaud, indique une pompe fatiguée.</p>
</details>$nu_txt$,
     'Pompe à carburant : sélectionnez votre véhicule | AutoMecanik',
     'Pompe à carburant : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Pompe à carburant : prix, marques, compatibilité | AutoMecanik',
     'Pompe à carburant. Bosch, Delphi. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('66', '470', '53d03000999210c0ed991e07274b9002', '1d2f767daa6f1856036c509a5cfa91c4',
     $nu_txt$<h2>Radiateur de refroidissement voiture : rôle, types et références compatibles</h2>
<p>Le <strong>radiateur de refroidissement</strong> dissipe la chaleur du liquide de refroidissement après son passage dans le moteur. C'est un échangeur thermique composé d'un faisceau de tubes en aluminium et d'ailettes. Le liquide chaud entre par le haut, traverse le faisceau où il est refroidi par l'air extérieur (aidé par le ventilateur), et ressort par le bas pour retourner au moteur.</p>
<p>Un radiateur percé ou colmaté provoque une <strong>surchauffe moteur</strong> pouvant entraîner un joint de culasse claqué ou une déformation de la culasse — des réparations coûteuses (1 000 à 3 000 €). Sur AutoMecanik, plus de <strong>52 000 références</strong> de radiateurs sont disponibles.</p>

<h2>Radiateur : trouvez la référence compatible avec votre véhicule</h2>
<ul>
<li><strong>Dimensions</strong> : largeur, hauteur et épaisseur du faisceau — spécifiques au véhicule</li>
<li><strong>Matériau</strong> : aluminium brasé (standard moderne) ou cuivre/laiton (anciens véhicules)</li>
<li><strong>Boîte de collecteur</strong> : aluminium ou plastique selon le modèle</li>
<li><strong>Transmission automatique</strong> : certains radiateurs intègrent un échangeur huile/eau pour la boîte auto</li>
</ul>
<p>Sélectionnez votre véhicule pour afficher les radiateurs <strong>100 % compatibles</strong>.</p>

<h2>Marques de radiateurs : Valeo, NRF, Nissens, Hella</h2>
<ul>
<li><strong>Valeo</strong> — Fournisseur OE de PSA, Renault. Radiateurs en aluminium brasé haute performance.</li>
<li><strong>NRF</strong> — Spécialiste néerlandais du refroidissement. Gamme étendue, bon rapport qualité-prix.</li>
<li><strong>Nissens</strong> — Fabricant danois, qualité OE. Plus de 10 000 références de radiateurs.</li>
<li><strong>Hella/Behr</strong> — Fournisseur OE BMW, Mercedes, VW. Qualité premium pour véhicules allemands.</li>
</ul>

<h2>Radiateur prix : fourchettes selon le véhicule</h2>
<ul>
<li><strong>Citadine / berline compacte</strong> : 60 à 150 € — faisceau standard</li>
<li><strong>Berline / SUV</strong> : 150 à 300 € — faisceau large, parfois avec échangeur BVA</li>
<li><strong>Véhicule premium / utilitaire</strong> : 300 à 500 € — grande surface d'échange</li>
</ul>
<p>Vérifiez aussi l'état de la <a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a>, du <a href="/pieces/thermostat-316.html">thermostat</a> et des <a href="/pieces/durite-de-refroidissement-475.html">durits de refroidissement</a>.</p>

<h2>Types de radiateurs : aluminium, cuivre et avec échangeur BVA</h2>
<ul>
<li><strong>Aluminium brasé</strong> — Le standard moderne. Léger, efficace, résistant à la corrosion. 95 % des véhicules actuels.</li>
<li><strong>Cuivre/laiton</strong> — Anciens véhicules. Plus lourd, réparable en atelier spécialisé.</li>
<li><strong>Avec échangeur BVA intégré</strong> — Pour les véhicules à boîte automatique. Le liquide de BVA est refroidi dans un faisceau séparé intégré au radiateur.</li>
</ul>

<h2>Commander votre radiateur en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison 24-48h</strong>. Retours 30 jours. Après remplacement, faites le plein de liquide et purgez le circuit de refroidissement.</p>

<h2>Questions fréquentes sur le radiateur de refroidissement</h2>
<details><summary>Comment savoir si mon radiateur est percé ?</summary>
<p>Niveau de liquide qui baisse sans raison, traces de liquide verdâtre ou rosé sous le véhicule, surchauffe moteur. Un test de pression en atelier confirme la fuite.</p>
</details>
<details><summary>Peut-on réparer un radiateur percé ?</summary>
<p>Les radiateurs en cuivre peuvent être soudés. Les radiateurs en aluminium sont rarement réparables — le remplacement est la solution fiable.</p>
</details>
<details><summary>Faut-il changer le thermostat avec le radiateur ?</summary>
<p>Recommandé si le thermostat a plus de 100 000 km. Un thermostat bloqué ouvert empêche le moteur de monter en température ; bloqué fermé, il provoque la surchauffe.</p>
</details>$nu_txt$,
     'Radiateur de refroidissement : sélectionnez votre véhicule | AutoMecanik',
     'Radiateur de refroidissement : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Radiateur de refroidissement | Valeo, NRF, Nissens | AutoMecanik',
     'Radiateur de refroidissement dès 60€. Valeo, NRF, Nissens — 52 000+ références. Livraison 24-48h.'),
    ('70', '479', '38ebae7be5371d9e30debf5ad705daa2', '15c4c2839440f1f03ad299786a1ffb36',
     $nu_txt$<h2>Kit d'embrayage voiture : rôle, composition et références compatibles</h2>
<p>Le <strong>kit d'embrayage</strong> assure la transmission du couple moteur vers la boîte de vitesses et permet la séparation temporaire de ces deux organes lors du passage des vitesses. Il se compose de trois pièces principales : le <strong>disque d'embrayage</strong> (garnitures de friction), le <strong>mécanisme / plateau de pression</strong> (diaphragme qui serre le disque) et la <strong>butée d'embrayage</strong> (roulement qui actionne le diaphragme via la pédale).</p>
<p>Un embrayage usé se manifeste par un patinage (le moteur monte en régime sans que le véhicule accélère), une pédale dure ou molle, des à-coups au démarrage ou une odeur de brûlé. Sa durée de vie varie entre <strong>100 000 et 200 000 km</strong> selon le style de conduite et le type de véhicule. Sur AutoMecanik, plus de <strong>84 000 références</strong> de kits d'embrayage sont disponibles.</p>

<h2>Kit d'embrayage : trouvez la référence compatible avec votre véhicule</h2>
<p>Le kit d'embrayage est une pièce aux <strong>dimensions et spécifications strictement liées</strong> au moteur et à la boîte de vitesses. Un même modèle peut utiliser des kits différents selon la puissance moteur, le type de boîte (manuelle 5 ou 6 vitesses) et la présence d'un volant moteur bimasse.</p>
<ul>
<li><strong>Diamètre du disque</strong> : de 180 mm (citadine) à 280 mm+ (utilitaire, diesel puissant)</li>
<li><strong>Nombre de cannelures</strong> : varie selon l'arbre primaire de la boîte (10, 20, 23 cannelures)</li>
<li><strong>Type de butée</strong> : hydraulique (auto-réglable) ou mécanique (câble ou fourchette)</li>
<li><strong>Volant moteur</strong> : certains kits incluent le volant moteur bimasse (kit 4 pièces) — vérifiez si nécessaire</li>
</ul>
<p>Notre sélecteur filtre parmi les 84 000+ références pour ne vous montrer que les kits <strong>100 % compatibles</strong> avec votre motorisation.</p>

<h2>Marques de kits d'embrayage : LuK, Sachs, Valeo, Exedy</h2>
<p>L'embrayage est une pièce fortement sollicitée — le choix de la marque impacte directement la <strong>durabilité</strong>, la progressivité de la pédale et le confort de conduite :</p>
<ul>
<li><strong>LuK</strong> — Inventeur du diaphragme d'embrayage et du volant moteur bimasse. Fournisseur OE n°1 mondial. Gamme RepSet (kit complet prêt à monter). La référence pour les véhicules VW/Audi, BMW, Ford.</li>
<li><strong>Sachs (ZF)</strong> — Fournisseur OE de Mercedes, BMW, PSA. Kits complets avec butée hydraulique intégrée. Qualité OE irréprochable, embrayage progressif et silencieux.</li>
<li><strong>Valeo</strong> — Fournisseur OE de PSA, Renault, Hyundai/Kia. Kits 3 et 4 pièces (avec volant moteur). Gamme étendue pour le parc français et européen. Excellent rapport qualité-prix.</li>
<li><strong>Exedy</strong> — Spécialiste japonais, fournisseur OE de Toyota, Honda, Subaru. Kits fiables et durables pour les véhicules japonais.</li>
</ul>
<p>Pour un véhicule français (Renault, Peugeot, Citroën), Valeo est le choix naturel. Pour un véhicule allemand, LuK ou Sachs. Consultez la <a href="/reference-auto/kit-d-embrayage">fiche technique kit d'embrayage</a>.</p>

<h2>Kit d'embrayage prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un kit d'embrayage varie de <strong>76 € à 1 070 €</strong> selon la composition du kit, la marque et le véhicule :</p>
<ul>
<li><strong>Kit 3 pièces (disque + mécanisme + butée)</strong> : 76 à 300 € — suffisant si le volant moteur est en bon état. Couvre la majorité des citadines et berlines.</li>
<li><strong>Kit 4 pièces (3 pièces + volant moteur bimasse)</strong> : 300 à 700 € — recommandé pour les diesel à fort couple. Le volant moteur bimasse se remplace systématiquement au-delà de 150 000 km.</li>
<li><strong>Kit premium / véhicule puissant</strong> : 700 à 1 070 € — pour les motorisations V6, les utilitaires chargés ou les véhicules de remorquage.</li>
</ul>
<p>Ajoutez 300 à 600 € de main-d'œuvre en garage (l'intervention nécessite la dépose de la boîte de vitesses). Vérifiez aussi l'état de la <a href="/pieces/butee-d-embrayage-48.html">butée d'embrayage</a> et du <a href="/pieces/volant-moteur-577.html">volant moteur</a> — ces pièces doivent être contrôlées systématiquement. Notre <a href="/blog-pieces-auto/guide-achat/kit-d-embrayage">guide d'achat kit d'embrayage</a> détaille les critères de choix.</p>

<h2>Types de kits d'embrayage : 3 pièces, 4 pièces et renforcé</h2>
<p>Le contenu du kit détermine le périmètre de remplacement :</p>
<ul>
<li><strong>Kit 3 pièces</strong> — Disque + mécanisme + butée. Le standard. Suffisant si le volant moteur est en bon état (pas de jeu, pas de bruit de claquement au ralenti).</li>
<li><strong>Kit 4 pièces (avec volant moteur)</strong> — Kit 3 pièces + volant moteur bimasse neuf. Recommandé pour les diesel > 100 000 km ou si le volant présente du jeu. Solution complète qui évite un retour en atelier.</li>
<li><strong>Kit renforcé (sport/compétition)</strong> — Disque à garnitures céramique ou carbone, mécanisme à pression renforcée. Pour les véhicules préparés ou les couples supérieurs à 400 Nm. Pédale plus ferme.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le kit d'embrayage (transmission manuelle) avec le <a href="/pieces/convertisseur-de-couple">convertisseur de couple</a> (boîte automatique). Vérifiez aussi si votre véhicule nécessite un <a href="/pieces/emetteur-d-embrayage-234.html">émetteur d'embrayage</a> ou un <a href="/pieces/recepteur-d-embrayage-620.html">récepteur d'embrayage</a> (commande hydraulique).</p>

<h2>Commander votre kit d'embrayage en stock — livraison rapide</h2>
<p>Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours. Sélectionnez votre véhicule, vérifiez la composition du kit (3 ou 4 pièces) et ajoutez au panier.</p>
<p>Le remplacement de l'embrayage est une opération lourde (dépose de la boîte) — profitez de l'intervention pour remplacer aussi le <a href="/pieces/cable-d-embrayage-478.html">câble d'embrayage</a> ou le récepteur hydraulique si usé. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-kit-d-embrayage">guide conseils kit d'embrayage</a> vous accompagne.</p>

<h2>Questions fréquentes sur le kit d'embrayage</h2>
<details><summary>Faut-il changer le volant moteur avec l'embrayage ?</summary>
<p>Sur les véhicules diesel avec volant moteur bimasse : oui, recommandé au-delà de 150 000 km ou si vous entendez un claquement au ralenti. Le surcoût est rentable car la main-d'œuvre est la même. Sur les véhicules essence avec volant moteur rigide : non, sauf s'il est endommagé.</p>
</details>
<details><summary>Combien de temps dure un embrayage ?</summary>
<p>Entre 100 000 et 200 000 km en usage mixte. La durée de vie dépend beaucoup du style de conduite : conduite en ville (embouteillages, démarrages en côte) use l'embrayage plus vite que la route.</p>
</details>
<details><summary>Peut-on changer un embrayage soi-même ?</summary>
<p>Très complexe. Nécessite la dépose de la boîte de vitesses (cric de boîte, outillage spécifique, centreur d'embrayage). Comptez une journée de travail. Intervention à confier à un professionnel dans la plupart des cas.</p>
</details>
<details><summary>Kit 3 pièces ou 4 pièces : que choisir ?</summary>
<p>Si votre véhicule est diesel et a plus de 100 000 km, prenez le kit 4 pièces (avec volant moteur bimasse). Sinon, le kit 3 pièces suffit. Vérifiez le volant moteur au démontage dans tous les cas.</p>
</details>
<details><summary>Mon embrayage patine : est-il forcément à changer ?</summary>
<p>Oui. Un embrayage qui patine (le moteur monte en régime sans que le véhicule accélère) a des garnitures usées. Le remplacement est inévitable — rouler en patinage accélère la destruction du volant moteur.</p>
</details>$nu_txt$,
     'Kit d''embrayage : sélectionnez votre véhicule | AutoMecanik',
     'Kit d''embrayage : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Kit d''embrayage | LuK, Sachs, Valeo | AutoMecanik',
     'Kit d''embrayage dès 76€. LuK, Sachs, Valeo — 84 000+ références compatibles. Kit 3 ou 4 pièces. Livraison 24-48h.'),
    ('76', '596', 'a3a7e8b876c06dc07207643fc7cfbe72', 'e8d69fb908db491d0368a611dacab96e',
     $nu_txt$<h2>Pompe à huile : la lubrification du moteur</h2>
<p>La pompe à huile aspiré l'huile du carter et la met sous pression (3-5 bars) pour alimenter tous les paliers, les poussoirs et le turbo. Sans pression d'huile, le moteur se détruit en <strong>quelques secondes</strong>. La pompe est entraînée par le vilebrequin (chaîne ou engrenage). Défaillance rare mais critique — le voyant d'huile est le signal d'alerte.</p>
<h2>Pompe à huile prix : de 40 € à 200 €</h2>
<p>Remplacement 2-4h (dépose du carter). Vérifier le <a href="/pieces/pressostat-d-huile">pressostat d'huile</a> et le <a href="/pieces/filtre-a-huile">filtre à huile</a>.</p>
<p><a href="/reference-auto/pompe-a-huile">Fiche technique</a></p>$nu_txt$,
     'Pompe à huile : sélectionnez votre véhicule | AutoMecanik',
     'Pompe à huile : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Pompe à huile : prix | AutoMecanik',
     'Pompe à huile de 40 à 200€. Sélectionnez votre véhicule. Livraison 24-48h.'),
    ('78', '620', '1450093322a47599782be7fd17abe0ee', 'c0663f7d53961eefa16e9310c38828cd',
     $nu_txt$<h2>Récepteur d'embrayage : la commande côté boîte de vitesses</h2>
<p>Le récepteur d'embrayage (ou cylindre récepteur) reçoit la pression hydraulique de l'émetteur et actionne la fourchette de débrayage ou pousse directement la butée (récepteur concentrique CSC). Fixé sur la boîte de vitesses, il convertit la pression hydraulique en mouvement mécanique pour séparer le disque d'embrayage du volant moteur.</p>
<p>Un récepteur qui fuit provoque une <strong>pédale d'embrayage qui s'enfonce</strong> progressivement, une perte de course et à terme l'impossibilité de débrayer. Fuite visible : trace d'huile sous la boîte de vitesses.</p>

<h2>Récepteur d'embrayage : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le récepteur est spécifique (diamètre, type externe ou concentrique, raccord)</li>
<li><strong>Type externe</strong> : fixé à l'extérieur de la boîte, actionne une fourchette — remplacement sans déposer la boîte</li>
<li><strong>Type concentrique (CSC)</strong> : intégré autour de l'arbre primaire — remplacement nécessite la dépose de la boîte</li>
</ul>

<h2>Marques : LuK, Sachs, Valeo</h2>
<ul>
<li><strong>OE/OES (50-165 €)</strong> : LuK, Sachs — joint haute qualité, course calibrée.</li>
<li><strong>Équipementier (26-100 €)</strong> : Valeo, Febi — fiable en aftermarket.</li>
<li><strong>Adaptable (15-50 €)</strong> : Ridex — fonctionnel pour récepteurs externes simples.</li>
</ul>

<h2>Récepteur d'embrayage prix : de 15 € à 165 €</h2>
<p>Pensez à <strong>purger le circuit hydraulique</strong> après remplacement. Si le récepteur est concentrique (CSC), profitez de la dépose de la boîte pour vérifier le <a href="/pieces/kit-d-embrayage">kit d'embrayage</a>.</p>

<h2>Commander votre récepteur d'embrayage — en stock</h2>
<ul>
<li><a href="/pieces/emetteur-d-embrayage">Émetteur d'embrayage</a> — vérifier en même temps</li>
<li><a href="/pieces/kit-d-embrayage">Kit d'embrayage</a> — si dépose boîte nécessaire</li>
<li><a href="/reference-auto/recepteur-d-embrayage">Fiche technique récepteur d'embrayage</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Récepteur externe ou concentrique : comment savoir ?</summary>
<p>Récepteur externe : visible sur le côté de la boîte, relié par une durite à l'émetteur, actionne une fourchette. Concentrique (CSC) : invisible de l'extérieur, entourant l'arbre primaire de la boîte. Le CSC nécessite la dépose complète de la boîte pour remplacement.</p>
</details>$nu_txt$,
     'Récepteur d''embrayage : sélectionnez votre véhicule | AutoMecanik',
     'Récepteur d''embrayage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Récepteur d''embrayage : prix, marques | AutoMecanik',
     'Récepteur d''embrayage. LuK. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('79', '655', 'b1cef5cee4a4fa36167bfef2d2cb7c29', '2441efda2d8e96e92f3b0b9742d590e6',
     $nu_txt$<h2>Roulement de roue : la rotation libre et silencieuse de vos roues</h2>
<p>Le roulement de roue permet à la roue de tourner librement sur son axe avec un minimum de friction. Composé de <strong>billes ou de rouleaux</strong> en acier trempé dans une cage graissée, il supporte à la fois le poids du véhicule et les forces latérales en virage. Chaque roue possède un roulement (4 au total), et certains intègrent le capteur ABS.</p>
<p>Un roulement usé se manifeste par un <strong>bourdonnement sourd</strong> qui augmente avec la vitesse et change de tonalité en virage. C'est l'un des bruits de roulement les plus caractéristiques en automobile.</p>

<h2>Roulement de roue : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le roulement est spécifique (dimensions, avec ou sans ABS intégré, essieu avant/arrière)</li>
<li><strong>Type</strong> : roulement seul (à presser), moyeu complet (avec flasque, boulonné), ou kit avec bague et écrou</li>
<li><strong>Avec capteur ABS</strong> : si votre véhicule a l'ABS, le roulement doit intégrer la bague magnétique ou le capteur</li>
</ul>

<h2>Marques : SKF, FAG/INA, SNR/NTN</h2>
<ul>
<li><strong>OE/OES (40-155 €)</strong> : SKF, FAG (Schaeffler), SNR (NTN) — les 3 leaders mondiaux du roulement, fournisseurs de tous les constructeurs.</li>
<li><strong>Équipementier (25-80 €)</strong> : Febi, Meyle — qualité aftermarket fiable.</li>
<li><strong>Adaptable (16-50 €)</strong> : Ridex — convient pour véhicules anciens ou petit budget.</li>
</ul>

<h2>Roulement de roue prix : de 16 € à 155 €</h2>
<ul>
<li><strong>Roulement seul</strong> : 16 à 60 € — nécessite une presse hydraulique pour le montage</li>
<li><strong>Kit moyeu complet</strong> : 50 à 155 € — montage boulonné, plus simple</li>
</ul>
<p>Main-d'œuvre : 1 à 2h par roue. Le remplacement d'un roulement pressé nécessite un <strong>outillage spécifique</strong> (presse, extracteur) — intervention en garage recommandée.</p>

<h2>Commander votre roulement de roue — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/disque-de-frein">Disque de frein</a> — profiter du démontage pour vérifier l'état</li>
<li><a href="/reference-auto/roulement-de-roue">Fiche technique roulement de roue</a></li>
<li><a href="/blog-pieces-auto/guide-achat/roulement-de-roue">Guide d'achat roulement de roue</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Comment savoir quel roulement est usé ?</summary>
<p>Roulez en ligne droite à 60-80 km/h : si le bourdonnement diminue en tournant le volant à gauche, c'est le roulement droit qui est usé (déchargé en virage). Inversement pour le côté gauche. En atelier : lever la roue et vérifier le jeu latéral à la main.</p>
</details>
<details><summary>Peut-on rouler avec un roulement qui bourdonne ?</summary>
<p>Sur quelques centaines de kilomètres oui, mais le risque augmente avec l'usure : surchauffe du roulement → blocage de la roue ou perte de roue dans les cas extrêmes. À remplacer dès que le bruit est confirmé.</p>
</details>$nu_txt$,
     'Roulement de roue : sélectionnez votre véhicule | AutoMecanik',
     'Roulement de roue : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Roulement de roue : prix, marques, compatibilité | AutoMecanik',
     'Roulement de roue. SNR. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'),
    ('87', '830', '14a85889caaf910ba903ecbf86ccc264', 'cc41e233f473a92b34796992e8992c5c',
     $nu_txt$<h2>Sonde de refroidissement : le thermomètre du moteur</h2>
<p>La sonde de température de refroidissement (CTS) mesure la température du liquide de refroidissement et transmet l'information au <strong>calculateur moteur</strong>. Cette donnée est essentielle pour le dosage du carburant, le déclenchement du ventilateur et l'affichage au tableau de bord. Une sonde défaillante provoque une surconsommation, un démarrage à froid difficile ou un ventilateur qui tourne en permanence.</p>

<h2>Sonde de refroidissement : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : la sonde est spécifique (résistance, connecteur, filetage)</li>
<li><strong>Attention</strong> : ne pas confondre sonde moteur (pour calculateur) et sonde tableau de bord (pour jauge) — deux pièces distinctes sur certains véhicules</li>
</ul>

<h2>Marques : Bosch, Hella, Febi</h2>
<ul>
<li><strong>OE/OES (10-31 €)</strong> : Bosch, Hella — calibration précise, courbe de résistance conforme.</li>
<li><strong>Équipementier (8-20 €)</strong> : Febi, Meyle, FAE — fiable en aftermarket.</li>
<li><strong>Adaptable (6-12 €)</strong> : Ridex — fonctionnel, précision ±2°C acceptable.</li>
</ul>

<h2>Sonde de refroidissement prix : de 6 € à 31 €</h2>
<p>Pièce peu coûteuse et remplacement rapide (15-30 min). Vidange partielle du circuit nécessaire. Pensez à vérifier le <a href="/pieces/thermostat">thermostat</a> et les <a href="/pieces/durite-de-refroidissement">durites</a>.</p>

<h2>Questions fréquentes</h2>
<details><summary>Sonde de refroidissement HS : quels symptômes ?</summary>
<p>Ventilateur qui tourne en permanence (valeur par défaut du calculateur), surconsommation de carburant à froid, jauge de température erratique, code défaut P0115-P0118. Test au multimètre : résistance doit varier avec la température (ex: 2500Ω à 20°C, 300Ω à 80°C).</p>
</details>$nu_txt$,
     'Sonde de refroidissement : sélectionnez votre véhicule | AutoMecanik',
     'Sonde de refroidissement : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Sonde de refroidissement : prix, marques | AutoMecanik',
     'Sonde de refroidissement. Bosch, Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'),
    ('90', '854', '4de5655d0d8aa90f114296536b41444d', '6ad153501800558157e54da956c44dbc',
     $nu_txt$<h2>Amortisseur voiture : rôle, types et références compatibles</h2>
<p>L'<strong>amortisseur</strong> contrôle les oscillations du ressort de suspension et stabilise la roue en contact avec la route. Il dissipe l'énergie des irrégularités de la chaussée sous forme de chaleur, assurant un <strong>confort de conduite</strong> et une <strong>tenue de route optimale</strong>. Sans amortisseurs fonctionnels, le véhicule rebondit de manière incontrôlée — la distance de freinage s'allonge jusqu'à 20 %, le comportement en virage devient imprévisible et les pneus s'usent irrégulièrement.</p>
<p>Un amortisseur se remplace entre <strong>80 000 et 120 000 km</strong> selon l'usage et l'état des routes. Sur AutoMecanik, nous proposons plus de <strong>100 000 références</strong> d'amortisseurs des meilleurs équipementiers. Sélectionnez votre véhicule pour afficher les pièces compatibles.</p>

<h2>Amortisseur : trouvez la référence compatible avec votre véhicule</h2>
<p>L'amortisseur est une pièce aux <strong>caractéristiques spécifiques</strong> à chaque modèle : longueur, diamètre, type de fixation (tige/œillet, broche/chape) et tarage varient selon le véhicule, l'essieu et la motorisation.</p>
<ul>
<li><strong>Essieu</strong> : avant (jambe McPherson ou amortisseur séparé) ou arrière (vertical ou incliné selon architecture)</li>
<li><strong>Type de fixation haute</strong> : tige filetée + écrou (McPherson), œillet (fixation directe au châssis)</li>
<li><strong>Type de fixation basse</strong> : broche traversante, chape, silent-bloc intégré</li>
<li><strong>Tarage</strong> : standard (confort), sport (ferme), réglable (adaptable)</li>
<li><strong>Gaz ou huile</strong> : monotube gaz (sport, meilleure réactivité) ou bitube huile (confort, prix inférieur)</li>
</ul>
<p>Notre sélecteur filtre parmi les 100 000+ références. Toujours commander par <strong>paire</strong> sur le même essieu pour un comportement symétrique.</p>

<h2>Marques d'amortisseurs : Bilstein, Sachs, KYB, Monroe</h2>
<p>Le choix de la marque impacte directement le <strong>confort</strong>, la tenue de route et la durée de vie. Chaque marque a son profil :</p>
<ul>
<li><strong>Bilstein</strong> — Référence premium allemande. Amortisseurs monotube gaz, technologie B4 (OE) et B6 (sport). Fournisseur OE de BMW, Porsche, Mercedes. Tenue de route exceptionnelle.</li>
<li><strong>Sachs (ZF)</strong> — Fournisseur OE de VW, Audi, BMW. Technologie twin-tube et monotube. Excellent compromis confort/tenue. Gamme Super Touring pour la conduite dynamique.</li>
<li><strong>KYB</strong> — Premier fabricant mondial d'amortisseurs. Fournisseur OE de Toyota, Nissan, Renault. Gamme Excel-G (standard), Gas-A-Just (sport). Rapport qualité-prix imbattable.</li>
<li><strong>Monroe</strong> — Marque américaine historique. Gamme Original (OE), Reflex (confort amélioré), OESpectrum (adaptative). Large couverture du parc européen.</li>
<li><strong>Meyle</strong> — Équipementier allemand, gamme HD renforcée. Bonne alternative pour les véhicules allemands hors garantie.</li>
</ul>
<p>Pour un usage quotidien, KYB Excel-G ou Monroe Original offrent le meilleur rapport qualité-prix. Pour les amateurs de conduite dynamique, Bilstein B6 ou Sachs Super Touring. Consultez la <a href="/reference-auto/amortisseur">fiche technique amortisseur</a>.</p>

<h2>Amortisseur prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un amortisseur varie de <strong>46 € à 651 € l'unité</strong> — une fourchette large qui s'explique par la diversité des technologies et des véhicules :</p>
<ul>
<li><strong>Bitube huile (standard)</strong> : 46 à 80 € l'unité — KYB Excel-G, Monroe Original. Convient à 80 % des véhicules pour un usage quotidien.</li>
<li><strong>Monotube gaz (sport/premium)</strong> : 80 à 200 € l'unité — Bilstein B4/B6, Sachs. Meilleure réactivité, résistance à l'échauffement supérieure.</li>
<li><strong>Amortisseur adaptatif / pilotable</strong> : 200 à 651 € l'unité — amortisseurs à contrôle électronique (EDC, MagneRide, DCC). Réservés aux véhicules équipés d'usine.</li>
</ul>
<p>Le budget pour un essieu complet (2 amortisseurs) se situe entre 92 € et 400 € en pièces. Pensez à vérifier l'état des <a href="/pieces/ressort-de-suspension-188.html">ressorts de suspension</a> et des <a href="/pieces/kit-de-butee-de-suspension-1632.html">butées de suspension</a> au même moment — ces pièces s'usent ensemble.</p>

<h2>Types d'amortisseurs : bitube, monotube et adaptatif</h2>
<p>Les amortisseurs se distinguent par leur technologie interne :</p>
<ul>
<li><strong>Bitube (twin-tube)</strong> — Deux cylindres concentriques avec de l'huile et une poche de gaz basse pression. Le plus courant. Confortable, silencieux, prix accessible. Convient à la majorité des usages.</li>
<li><strong>Monotube</strong> — Un seul cylindre avec piston séparateur huile/gaz haute pression. Meilleure dissipation thermique, réactivité supérieure. Privilégié en conduite sportive et pour les véhicules chargés.</li>
<li><strong>Amortisseur adaptatif (pilotable)</strong> — Amortisseur dont le tarage varie en temps réel via un calculateur. Technologies : huile magnétorhéologique (MagneRide), valves électroniques (EDC, DCC). Réservé aux véhicules équipés d'usine.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas l'amortisseur (dissipe l'énergie, contrôle le rebond) avec le <a href="/pieces/ressort-de-suspension-188.html">ressort de suspension</a> (supporte le poids du véhicule) ni avec la <a href="/pieces/butee-elastique-d-amortisseur-1182.html">butée élastique d'amortisseur</a> (limite la course en fin de compression). Consultez notre <a href="/blog-pieces-auto/guide-achat/amortisseur">guide d'achat amortisseur</a>.</p>

<h2>Commander vos amortisseurs en stock — livraison rapide</h2>
<p>Nos amortisseurs sont expédiés depuis la France. Commandes avant 15h = expédition le jour même, <strong>livraison sous 24 à 48h</strong>. Retours sous 30 jours.</p>
<p>Sélectionnez votre véhicule, choisissez l'essieu, comparez les marques et ajoutez au panier. Toujours commander par <strong>paire sur le même essieu</strong> — un amortisseur neuf d'un côté et un amortisseur fatigué de l'autre déséquilibre le comportement du véhicule. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-amortisseur">guide conseils amortisseur</a> détaille les vérifications.</p>

<h2>Questions fréquentes sur les amortisseurs</h2>
<details><summary>Comment savoir si mes amortisseurs sont usés ?</summary>
<p>Le véhicule rebondit après un dos-d'âne, la tenue de route se dégrade en virage, les pneus s'usent irrégulièrement (facettes), ou une fuite d'huile est visible sur le corps de l'amortisseur. Un test : appuyez fort sur un coin du véhicule et relâchez — il ne doit rebondir qu'une seule fois.</p>
</details>
<details><summary>Tous les combien changer les amortisseurs ?</summary>
<p>Entre 80 000 et 120 000 km en usage mixte. L'usure est progressive et souvent imperceptible au quotidien — d'où l'importance du contrôle régulier.</p>
</details>
<details><summary>Faut-il changer les 2 amortisseurs en même temps ?</summary>
<p>Oui, toujours par paire sur le même essieu. Un amortisseur neuf d'un côté et un amortisseur fatigué de l'autre provoque un déséquilibre dangereux en freinage et en virage.</p>
</details>
<details><summary>Amortisseur gaz ou huile ?</summary>
<p>Gaz (monotube) : meilleure réactivité, résistance à l'échauffement, conduite dynamique. Huile (bitube) : plus souple, plus confortable, plus silencieux, moins cher. Pour un usage quotidien standard, le bitube suffit.</p>
</details>
<details><summary>Peut-on changer ses amortisseurs soi-même ?</summary>
<p>Possible mais technique. Nécessite compresseur de ressort (dangereux sans expérience), cric, chandelles et clé dynamométrique. Comptez 2 à 3 heures par essieu. La géométrie en atelier après remplacement est recommandée.</p>
</details>$nu_txt$,
     'Amortisseur : sélectionnez votre véhicule | AutoMecanik',
     'Amortisseur : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Amortisseur | Bilstein, Sachs, KYB, Monroe | AutoMecanik',
     'Amortisseur dès 46€. Bilstein, Sachs, KYB — 100 000+ références compatibles. Sélectionnez votre véhicule. Livraison 24-48h.'),
    ('106', '1389', '8b02ecb870fb520f00f955563d78d7f6', '75bfc53c3483beaa697315d15eb2b8e5',
     $nu_txt$<h2>Kit de chaîne de distribution : la synchronisation moteur en version durable</h2>
<p>Le kit de chaîne de distribution remplace la courroie par une <strong>chaîne métallique</strong> pour synchroniser vilebrequin et arbres à cames. Conçue pour durer la vie du moteur, la chaîne peut néanmoins <strong>s'allonger avec le temps</strong> (usure des maillons), provoquant un décalage de calage, un claquement à froid et potentiellement une casse moteur.</p>
<p>Un kit complet comprend : chaîne(s), tendeur hydraulique, patin(s) de guidage et rails. Sur les moteurs modernes (TSI, TDI, EB), la chaîne est souvent positionnée côté boîte (accès difficile = main-d'œuvre élevée).</p>

<h2>Kit chaîne de distribution : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le kit est spécifique au moteur (nombre de chaînes, nombre de maillons, type de tendeur)</li>
<li><strong>Kit complet</strong> : chaîne + tendeur + patins — ne jamais remplacer la chaîne seule</li>
</ul>

<h2>Marques : INA, Febi, SKF</h2>
<ul>
<li><strong>OE/OES (80-160 €)</strong> : INA (Schaeffler) — fournisseur OE VAG, BMW. Chaîne et tendeur calibrés ensemble.</li>
<li><strong>Équipementier (50-120 €)</strong> : Febi, SKF — kits complets aftermarket de qualité.</li>
<li><strong>Adaptable (11-80 €)</strong> : Ridex — attention à la qualité du tendeur hydraulique.</li>
</ul>

<h2>Kit chaîne prix : de 11 € à 160 €</h2>
<p>La pièce est abordable mais la <strong>main-d'œuvre est très élevée</strong> (6 à 12h sur les moteurs avec chaîne côté boîte). Budget total posé : 800 à 2500 € selon le véhicule. Intervenir dès les premiers bruits de chaîne évite la casse moteur.</p>

<h2>Commander votre kit de chaîne — en stock, livraison rapide</h2>
<ul>
<li><a href="/pieces/kit-de-distribution">Kit courroie de distribution</a> — alternative si votre moteur a une courroie</li>
<li><a href="/reference-auto/kit-de-chaine-de-distribution">Fiche technique kit de chaîne</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Chaîne de distribution qui claque à froid : urgent ?</summary>
<p>Oui. Le claquement à froid indique un tendeur de chaîne fatigué ou une chaîne allongée. Risque de saut de dent au démarrage suivant → calage décalé → casse moteur sur moteur à interférence. À traiter sans attendre.</p>
</details>$nu_txt$,
     'Kit de chaîne de distribution : sélectionnez votre véhicule | AutoMecanik',
     'Kit de chaîne de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Kit chaîne de distribution : prix, marques | AutoMecanik',
     'Kit chaîne de distribution. Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_transversal_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_transversal_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU transversal (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU transversal (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_transversal_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_transversal_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU transversal (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_transversal_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU transversal (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_transversal_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU transversal (retour) : une autre colonne a changé';
  END IF;
END
$nu_transversal_retour$;
