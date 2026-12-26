-- =============================================================================
-- Retour de 20261226_seo_r3_pieces_a_controler_groupe_m_mandat_ob.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ob_pieces_groupe_m_retour$
DECLARE
  v_total  constant integer := 17;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_pieces_groupe_m_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_pieces_groupe_m_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('794', '2', 'S7', 'dd441fd65065c50e43f368f81e0779d4', 'eaee03abc46b928ca3f1d5c4af673293',
     'Pièces à contrôler et à remplacer avec les démarreur :',
     $ob_txt$<p>Lors du remplacement d'un démarreur, profitez de l'accès au circuit électrique de démarrage pour vérifier systématiquement ces pièces connexes :</p>
<ul>
  <li><strong>Batterie</strong> — une batterie faible simule un démarreur défaillant. Mesurer la tension en charge (doit rester au-dessus de 9,6 V lors du démarrage) et le test de capacité (CCA) avant de conclure au remplacement du démarreur. Une batterie HS détruira prématurément le démarreur neuf.</li>
  <li><strong>Relais et solénoïde de démarrage</strong> — le solénoïde commande l'engagement du pignon bendix. Un relais de démarrage défaillant produit le même symptôme qu'un démarreur HS (claquement sans rotation). Tester la continuité du relais et mesurer la tension en amont avant commande.</li>
  <li><strong>Câbles et cosses de batterie</strong> — cosses oxydées ou câble de masse insuffisant créent une chute de tension qui grille le démarreur prématurément. Nettoyer les cosses et vérifier la résistance du câble de masse (doit être inférieure à 0,1 Ω).</li>
  <li><strong>Alternateur</strong> — l'alternateur assure la recharge de la batterie. Si la batterie se décharge régulièrement malgré un démarreur neuf, un alternateur défaillant ou sa poulie à roue libre usée en est souvent la cause.</li>
  <li><strong>Bougie d'allumage (essence) ou bougie de préchauffage (diesel)</strong> — un moteur difficile à lancer sollicite excessivement le démarreur. Avant de remplacer le démarreur, s'assurer que l'allumage ou le préchauffage est conforme : un temps de cranking prolongé endommagé le démarreur sur le long terme.</li>
  <li><strong>Couronne d'entraînement (volant moteur)</strong> — les dents de la couronne du volant moteur s'usent de pair avec le pignon bendix. Si un grincement persiste après montage du démarreur neuf, inspecter la couronne et la remplacer si des dents sont cassées ou émoussées.</li>
</ul>$ob_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', '13', 'S7', '4bfabce69954896b264f3d501214065b', '5cb8be43b70d45e4df6f0766759772fb',
     'Pièces à contrôler et à remplacer avec les cardan :',
     $ob_txt$<p>Lors du remplacement d'un cardan, l'accès à la transmission et à la roue permet d'inspecter simultanément ces pièces connexes :</p>
<ul>
  <li><strong>Soufflet de cardan</strong> — sur un cardan neuf les soufflets sont inclus, mais sur un cardan échange standard vérifier leur état avant montage. Un soufflet déchiré laisse entrer l'eau et la boue dans le joint homocinétique, réduisant sa durée de vie à quelques milliers de kilomètres.</li>
  <li><strong>Roulement de roue (moyeu)</strong> — un roulement usé crée du jeu radial qui accélère l'usure du cardan et génère un ronronnement proportionnel à la vitesse. Tester le jeu en secouant la roue levée de haut en bas : un jeu supérieur à 0,5 mm impose le remplacement.</li>
  <li><strong>Écrou de moyeu</strong> — l'écrou de moyeu est une pièce à usage unique sur la majorité des véhicules (auto-freiné ou à goupille). Le réutiliser après dépose compromet le serrage au couple constructeur (175 à 280 Nm selon modèle) et peut entraîner un desserrage en roulage.</li>
  <li><strong>Joint spy de boîte de vitesses</strong> — accessible une fois le cardan déposé, ce joint est souvent usé sur les véhicules à kilométrage élevé. Une fuite d'huile de boîte côté cardan contamine l'intérieur du soufflet et détruit la graisse du joint homocinétique.</li>
  <li><strong>Rotule de suspension</strong> — souvent accessible lors de la dépose du cardan, la rotule inférieure ou supérieure peut présenter du jeu. Un contrôle en levant la roue permet de détecter un jeu en quelques secondes, sans démontage supplémentaire.</li>
  <li><strong>Huile de boîte de vitesses</strong> — prévoir un appoint de 0,3 à 0,5 L car l'huile s'écoule au retrait du cardan. Vérifier que l'huile préconisée correspond aux spécifications constructeur (75W-80 ou 75W-90 selon le modèle) et profiter de l'intervention pour une vidange complète si le kilométrage le justifie.</li>
</ul>$ob_txt$),
    ('conseil-50-S7-1771439228488', '50', 'S7', 'c5b3a91084ef03d39dffb663f7bb3103', '58f5634db8a4af60e90188d796cab84b',
     'Pièces associées à vérifier lors du remplacement du rétroviseur extérieur',
     $ob_txt$<p>Le rétroviseur extérieur est un ensemble complexe intégrant plusieurs sous-composants indépendants. Selon la panne identifiée (miroir cassé, motorisation défaillante, dégivrage hors service, répétiteur de clignotant grillé), certains éléments peuvent être remplacés individuellement sans changer tout le rétroviseur. Voici les pièces associées à contrôler systématiquement.</p>
<ul>
<li><strong>Glace de rétroviseur (miroir seul)</strong> — Si seul le miroir est fissuré, cassé ou décollé sans dommage sur la coque ni le mécanisme électrique, la glace peut être remplacée seule. Elle se déclipse ou se colle selon le modèle. Nettement moins coûteux qu'un rétroviseur complet, vérifier la disponibilité de la glace seule pour votre véhicule.</li>
<li><strong>Coque de rétroviseur (couvercle extérieur)</strong> — En cas de choc avec dommage esthétique uniquement sur la coque (le mécanisme et le miroir sont intacts), la coque se remplace indépendamment sur la plupart des modèles. Elle se clipse sur le châssis du rétroviseur. Vérifier la correspondance de couleur (coque prête à peindre ou peinte en teinte d'origine).</li>
<li><strong>Moteur électrique de réglage du miroir</strong> — Si le réglage électrique du miroir est inopérant (miroir figé ou se déplace saccadé), le moteur de réglage peut être défaillant. Tester d'abord le fusible correspondant et le connecteur électrique. Si le moteur est hors service, son remplacement seul est possible sur certains modèles mais nécessite souvent le démontage complet du rétroviseur.</li>
<li><strong>Mécanisme de rabattage électrique</strong> — Le module de rabattage (moteur + engrenage) peut tomber en panne indépendamment du miroir. Symptôme typique : rétroviseur qui ne se replie plus, ou qui se replie partiellement et reste bloqué. Vérifier d'abord le fusible et contrôler que l'axe de pivot n'est pas cassé.</li>
<li><strong>Répétiteur de clignotant intégré</strong> — La plupart des rétroviseurs modernes intègrent un répétiteur LED ou à ampoule. Un répétiteur grillé constitue un défaut signalé au contrôle technique. Il peut être remplacé seul (ampoule ou module LED) sans changer le rétroviseur complet. Vérifier le type de connecteur.</li>
<li><strong>Élément dégivrant</strong> — La résistance de dégivrage intégrée dans le miroir peut brûler. Si le dégivrage ne fonctionne plus, vérifier d'abord le fusible dédié (souvent partagé avec la lunette arrière) avant d'envisager un remplacement. Sur certains modèles, le dégivrage est intégré dans la glace de rétroviseur et non remplaçable séparément.</li>
<li><strong>Connecteur et faisceau électrique</strong> — Un connecteur oxydé ou un fil rompu dans le faisceau du rétroviseur peut simuler une panne de motorisation ou de dégivrage. Avant tout remplacement coûteux, vérifier la continuité électrique du connecteur avec un multimètre.</li>
</ul>$ob_txt$),
    ('conseil-62-S7-1771439214172', '62', 'S7', 'fef86a1ea4b0840f449c10cb20a193e8', 'eb3ed9b0925dc543e8b6d44ac79c8f28',
     'Pièces à contrôler et à remplacer avec les feu clignotant :',
     $ob_txt$<p>Lors du remplacement d'un <strong>feu clignotant</strong>, l'accès au bloc optique est dégagé. Profitez-en pour inspecter ces pièces connexes :</p>
<ul>
<li><strong>Ampoule de clignotant (PY21W ou LED)</strong> — vérifier l'état du filament ou du module LED. Une ampoule noircie ou dont le flux lumineux a baissé doit être remplacée simultanément.</li>
<li><strong>Relais de clignotant</strong> — un hyperclignotement après remplacement du feu indique un relais inadapté ou une ampoule de puissance incorrecte. Vérifier la compatibilité.</li>
<li><strong>Connecteur et faisceau électrique</strong> — inspecter le connecteur du feu pour toute trace d'oxydation ou de corrosion (fréquent sur les feux exposés aux projections d'eau). Nettoyer ou remplacer si les broches sont vertes.</li>
<li><strong>Joint d'étanchéité du feu</strong> — le joint entre le bloc optique et la carrosserie empêche l'infiltration d'eau. Un joint écrasé ou absent provoque de la condensation interne qui dégrade les contacts.</li>
<li><strong>Commande de clignotant (commodo)</strong> — si le clignotant était intermittent avant le remplacement du feu, vérifier le contact du commodo sur la colonne de direction.</li>
</ul>$ob_txt$),
    ('98', '74', 'S7', '3f000c28261a07f4260ec1d475a9d41a', 'ef985fdc4110d4f34bc5a8a4aa3bb0a5',
     'Pièces à contrôler et à remplacer avec le servofrein :',
     $ob_txt$<p>Lors d'un remplacement de servo-frein, plusieurs pièces doivent être contrôlées ou remplacées systématiquement.</p>
<p><strong>Pièces à remplacer systématiquement :</strong></p>
<ul>
<li><strong>Clapet anti-retour de dépression</strong> : pièce économique (5-15 €), usure invisible. Un clapet défaillant annule l'assistance du servo neuf. Toujours remplacer.</li>
<li><strong>Durite de dépression</strong> : inspecter sur toute la longueur — craquelée, ramollie ou fissurée = à remplacer (10-30 €).</li>
<li><strong>Joint de tablier</strong> : joint d'étanchéité entre le servo et la cloison pare-feu. Remplacer s'il est écrasé ou déformé.</li>
<li><strong>Liquide de frein DOT 4</strong> : 1 L minimum pour la purge 4 roues obligatoire après démontage du maître-cylindre.</li>
</ul>
<p><strong>Pièces à inspecter selon l'état :</strong></p>
<ul>
<li><strong>Maître-cylindre de frein</strong> : fixé directement sur le servo. Si les joints internes fuient (traces humides, pédale molle), remplacer en même temps pour éviter une double intervention. Prix : 40-120 €.</li>
<li><strong>Disques et plaquettes de frein</strong> : profiter de l'intervention pour contrôler l'épaisseur. Un disque voilé ou des plaquettes usées dégradent le freinage même avec un servo neuf.</li>
<li><strong>Flexible de frein</strong> : vérifier l'état des flexibles — un flexible cloqué en interne provoque un freinage résiduel.</li>
<li><strong>Pompe à vide (diesel)</strong> : si le véhicule est diesel, vérifier la pompe à vide avant d'incriminer le servo. Une pompe défaillante produit exactement les mêmes symptômes (pédale dure).</li>
</ul>
<p><strong>Prix indicatifs :</strong></p>
<ul>
<li>Servo-frein : 150-450 € selon modèle et marque</li>
<li>Maître-cylindre de frein : 40-120 €</li>
<li>Clapet anti-retour : 5-15 €</li>
<li>Durite de dépression : 10-30 €</li>
<li>Liquide de frein DOT 4 (1 L) : 8-15 €</li>
</ul>
<p>Utiliser notre sélecteur véhicule pour trouver le servo-frein compatible avec votre motorisation et comparer les tarifs ATE, TRW, Bosch, FTE Automotive.</p>
<p><strong>Comment savoir si mon servo-frein est à changer ?</strong><br>La pédale dure moteur tournant est le signe principal. Effectuer le test de dépression (voir section vérification) avant de commander.</p>
<p><strong>Peut-on rouler avec un servo-frein défaillant ?</strong><br>Le freinage reste possible mais demande une force musculaire considérable — dangereux en situation d'urgence. Non conforme au contrôle technique. Intervention urgente.</p>$ob_txt$),
    ('104', '78', 'S7', '99f1f50830a79e3b53eec90a882d1160', '5de83a5fc05426a52c233fd06c9edee7',
     'Pièces à contrôler et à remplacer avec les étrier de frein :',
     $ob_txt$<p>L'étrier de frein s'inscrit dans un système hydraulique intégré. Son remplacement ou sa réparation impose de vérifier les éléments en amont et en aval dans le circuit de freinage pour garantir un freinage cohérent sur l'essieu.</p>

<h3>Plaquettes de frein — remplacement simultané fortement recommandé</h3>
<p>Si l'étrier était grippé, les plaquettes se sont usées de manière asymétrique : une garniture très usée, l'autre quasi intacte. Remplacez les deux plaquettes de l'essieu en même temps que l'étrier. Choisissez des plaquettes certifiées <strong>ECE R90</strong> — la norme européenne garantissant des performances homologuées proches de l'équipement d'origine. Évitez de mixer des matériaux différents sur le même essieu.</p>

<h3>Disques de frein — contrôler l'usure asymétrique</h3>
<p>Un étrier grippé génère une pression résiduelle unilatérale sur le disque : une face s'use plus vite que l'autre, et le disque peut se voiler ou développer des points de chaleur (glazing). Si l'épaisseur est irrégulière ou inférieure à la cote minimale, remplacez les disques de l'essieu par paire. Les disques en fonte grise standard résistent mieux à la chaleur avec un étrier fonctionnel.</p>

<h3>Flexible de frein — remplacement souvent associé</h3>
<p>Le flexible transmet la pression hydraulique depuis la canalisation rigide jusqu'à l'étrier. Un flexible dont la paroi interne est collapsée peut retenir l'étrier en position semi-fermée après relâchement de la pédale — symptôme identique à un étrier grippé. Si l'étrier dysfonctionnait depuis longtemps, le flexible associé a subi les mêmes contraintes thermiques. Remplacez-le en cas de doute.</p>

<h3>Maître-cylindre — si pédale anormale après remplacement</h3>
<p>Après remplacement de l'étrier et purge du circuit, si la pédale reste molle ou s'enfonce anormalement loin, vérifiez l'état du maître-cylindre. Un joint usé laisse passer le liquide en interne sans fuite visible. Diagnostic : pédale maintenue moteur éteint — une descente progressive indique un problème de maître-cylindre ou d'étrier.</p>

<h3>Capteur ABS — accessible lors du démontage</h3>
<p>Le capteur de vitesse de roue est fixé sur le porte-fusée à proximité de l'étrier. La dépose de l'étrier offre un accès facilité au capteur. Si un code défaut ABS était présent sur la roue concernée, c'est le bon moment pour intervenir.</p>

<h3>Liquide de frein — purge obligatoire</h3>
<p>Tout remplacement d'étrier nécessite une purge du circuit hydraulique : l'air entré lors de la dépose produit une pédale spongieuse dangereuse. Purgez par gravité ou avec un purgeur à dépression en commençant par la roue la plus éloignée du maître-cylindre. Vérifiez la teneur en eau du liquide : un <strong>DOT 4</strong> dépassant 3,5% d'humidité a un point d'ébullition insuffisant sous forte sollicitation.</p>$ob_txt$),
    ('conseil-243-S7-1771439201318', '243', 'S7', 'b63f58876f964c9b5776b17e701d2765', '70e092792d4a7935f2385cdc20f863ba',
     'Pièces à contrôler et à remplacer avec les bougie de préchauffage :',
     $ob_txt$<p>Lors du remplacement d'une bougie de préchauffage, l'accès à la culasse du moteur diesel permet d'inspecter simultanément ces pièces qui partagent les mêmes conditions de service :</p>
<ul>
  <li><strong>Boîtier de préchauffage (calculateur de préchauffage)</strong> — le boîtier pilote la durée et l'intensité du chauffage de chaque bougie. Un boîtier défaillant grille les bougies neuves par surtension ou maintient le voyant allumé malgré des bougies en bon état. Vérifier les courants bougie par bougie (doit être entre 6 et 18 A) avant de refermer.</li>
  <li><strong>Filtre à gasoil</strong> — un filtre colmaté ou chargé en eau dégrade la qualité du carburant injecté à froid et sollicite excessivement les bougies pour compenser. Vérifier la date du dernier remplacement et purger le séparateur d'eau si le filtre en est équipé.</li>
  <li><strong>Injecteurs diesel</strong> — des injecteurs qui pulvérisent mal (débit de retour excessif) entraînent une mauvaise combustion à froid que les bougies ne peuvent pas compenser seules. Un test de retour injecteurs est recommandé si les symptômes de démarrage difficile persistent après remplacement des bougies.</li>
  <li><strong>Batterie</strong> — le système de préchauffage consomme jusqu'à 100 A par bougie lors du cycle de préchauffage. Une batterie faible ne délivre pas la puissance nécessaire, ce qui réduit la température de la bougie et provoque de faux diagnostics de bougie HS. Tester la capacité en froid (CCA) avant l'hiver.</li>
  <li><strong>Alternateur</strong> — un alternateur dont la tension de charge chute en dessous de 13,8 V en régime stabilisé sous-alimente le circuit de préchauffage et peut simuler des bougies défaillantes. Mesurer la tension de charge à 2 000 tr/min lors du diagnostic électrique.</li>
  <li><strong>Capteur de température de liquide de refroidissement</strong> — ce capteur indique au boîtier de préchauffage si le moteur est froid et si les bougies doivent chauffer. Un capteur défaillant peut bloquer le préchauffage en mode "moteur chaud" même par grand froid, provoquant des démarrages difficiles sans code bougie.</li>
</ul>$ob_txt$),
    ('conseil-247-S7-1771439229748', '247', 'S7', 'be049e5570648a7b33fe307545222ef8', '8e2e53675ef06f8c144d44ea393a0354',
     'Pièces à contrôler et à remplacer avec les support moteur :',
     $ob_txt$<p>Lors du remplacement d'un <strong>support moteur</strong>, l'accès au berceau moteur est dégagé. Inspectez ces pièces connexes :</p>
<ul>
<li><strong>Support de boîte de vitesses</strong> — les supports moteur et boîte travaillent en couple. Si l'un est affaissé, l'autre compense et s'use prématurément. Remplacer les deux simultanément si le véhicule dépasse 150 000 km.</li>
<li><strong>Biellette anti-couple (torque rod)</strong> — la biellette limite le basculement du moteur à l'accélération. Une biellette avec un silent bloc fissuré provoque un claquement au passage des rapports.</li>
<li><strong>Durites de refroidissement et flexibles moteur</strong> — la levée du moteur pour accéder au support peut solliciter les durites. Vérifier l'absence de pliure, de fissure ou de fuite après repose.</li>
<li><strong>Câbles et faisceaux électriques</strong> — les faisceaux passant à proximité du support peuvent être pincés ou tirés lors de l'intervention. Vérifier le cheminement après remontage.</li>
<li><strong>Échappement (collecteur et flexible)</strong> — le mouvement du moteur lors du remplacement du support peut solliciter les fixations d'échappement. Vérifier le serrage des colliers et l'état du flexible.</li>
</ul>$ob_txt$),
    ('conseil-259-S7-1771439213446', '259', 'S7', '9b454c719d9753ef0122bba16bbba928', '501be7fed0c848a4100295009ca4aac0',
     'Pièces à contrôler et à remplacer avec les feu avant :',
     $ob_txt$<p>Lors du remplacement d'un <strong>feu avant</strong> (projecteur), l'accès au compartiment optique est dégagé. Inspectez ces pièces connexes :</p>
<ul>
<li><strong>Ampoules (H1, H4, H7, LED ou xénon D1S/D2S)</strong> — une ampoule noircie ou dont le flux a baissé doit être remplacée par paire pour garantir un éclairage homogène gauche/droite.</li>
<li><strong>Ballast xénon</strong> — si le véhicule est équipé de xénon, un phare qui clignote ou tarde à s'allumer indique un ballast en fin de vie. Tester en croisant les ballasts gauche/droite.</li>
<li><strong>Correcteur de portée (moteur de réglage)</strong> — le motoréducteur intégré au réflecteur ajuste la hauteur du faisceau. Un phare fixé malgré la commande indique un moteur HS — accessible uniquement phare déposé.</li>
<li><strong>Connecteur et faisceau électrique</strong> — inspecter les broches du connecteur principal du phare. L'oxydation des contacts est la première cause de panne intermittente d'éclairage.</li>
<li><strong>Joint d'étanchéité et capuchon arrière</strong> — le capuchon arrière du phare (accès ampoule) doit être parfaitement clipsé. Un capuchon mal fermé provoque condensation interne et corrosion des réflecteurs.</li>
</ul>$ob_txt$),
    ('conseil-307-S7-1771439220701', '307', 'S7', 'f2210dc28f2fdc822ee952c963276ced', '23119740d393f0f870a965a4396d43f5',
     'Pièces à contrôler et à remplacer avec les kit de distribution :',
     $ob_txt$<p>Le remplacement d'un <strong>kit de distribution</strong> donne accès à l'ensemble du train avant du moteur. Profitez de cette intervention lourde pour inspecter et remplacer ces pièces connexes :</p>
<ul>
<li><strong>Pompe à eau</strong> — entraînée par la courroie de distribution sur la majorité des moteurs. Son remplacement simultané évite une deuxième dépose complète en cas de fuite ultérieure. Coût marginal si intégrée au kit.</li>
<li><strong>Joint spi de vilebrequin (avant)</strong> — une fuite d'huile sur la courroie neuve la détruit en quelques milliers de km. Vérifier l'état du joint et le remplacer préventivement si le moteur dépasse 120 000 km.</li>
<li><strong>Joint spi d'arbre à cames</strong> — même logique que le vilebrequin. Une fuite d'huile côté distribution contamine la courroie et les galets.</li>
<li><strong>Thermostat</strong> — accessible lors de la dépose de la pompe à eau sur certains moteurs. Un thermostat vieillissant provoque des surchauffes intermittentes.</li>
<li><strong>Liquide de refroidissement</strong> — la vidange est obligatoire lors du remplacement de la pompe à eau. Remplir avec du liquide neuf (OAT ou G12 selon constructeur) et purger soigneusement.</li>
<li><strong>Galets tendeur et enrouleur</strong> — inclus dans le kit de distribution. Ne jamais réutiliser des galets d'origine lors d'un remplacement de courroie.</li>
</ul>$ob_txt$),
    ('conseil-429-S7-1771439203490', '429', 'S7', 'c17b096dc62b54841ab826805fb5aecc', '851694d52c4177dd8a3606b04212726f',
     'Pièces à contrôler et à remplacer avec les catalyseur :',
     $ob_txt$<p>Lors du remplacement d'un <strong>catalyseur</strong>, l'accès à la ligne d'échappement est dégagé. Inspectez ces pièces connexes :</p>
<ul>
<li><strong>Sonde lambda amont (avant catalyseur)</strong> — la sonde mesure la richesse des gaz entrant dans le catalyseur. Une sonde dégradée envoie un signal incorrect au calculateur, ce qui peut endommager un catalyseur neuf par surchauffe. Remplacer si > 120 000 km.</li>
<li><strong>Sonde lambda aval (après catalyseur)</strong> — cette sonde contrôle l'efficacité du catalyseur. Un catalyseur neuf avec une sonde aval défaillante maintiendra le voyant moteur allumé (codes P0420-P0430).</li>
<li><strong>Joints et colliers d'échappement</strong> — les joints entre le collecteur et le catalyseur sont à usage unique. Les colliers de serrage se déforment au démontage. Remplacer systématiquement pour éviter les fuites de gaz.</li>
<li><strong>Flexible d'échappement</strong> — le flexible absorbe les vibrations moteur. Un flexible fissuré génère un bruit d'échappement et des fuites de gaz chauds pouvant endommager les pièces adjacentes.</li>
<li><strong>Filtre à particules (FAP/DPF)</strong> — sur les véhicules diesel, vérifier l'état du FAP situé en aval du catalyseur. Un FAP colmaté crée une contre-pression qui réduit la durée de vie du catalyseur neuf.</li>
</ul>$ob_txt$),
    ('da0d52ba-5c79-4ece-99ca-7d8bad834c01', '655', 'S7', '5b47feeea429bf4da0504e63aaa08f81', '37e3ffc6f789dec963aed2df692d9e9e',
     'Pièces à contrôler et à remplacer avec les roulement de roue :',
     $ob_txt$<p>Lors du remplacement d'un <strong>roulement de roue</strong>, l'accès au train avant ou arrière est dégagé. C'est le moment de contrôler systématiquement ces pièces connexes pour éviter une deuxième intervention à court terme :</p>
<ul>
<li><strong>Écrou de moyeu</strong> — toujours remplacer par un écrou neuf (auto-freiné ou à créneaux + goupille). L'écrou d'origine perd son pouvoir freinant après le premier serrage à couple élevé.</li>
<li><strong>Capteur ABS</strong> — vérifier le câble sur toute sa longueur (pas de fissure ni d'écrasement), le connecteur (pas de corrosion) et nettoyer la portée magnétique si le capteur est de type séparé.</li>
<li><strong>Disque de frein</strong> — un roulement usé peut transmettre des vibrations au disque et provoquer un voilage ou un faux-rond. Vérifier le faux-rond (limite : 0,05 mm) pendant que le disque est accessible.</li>
<li><strong>Cardan et soufflet de transmission</strong> — le joint homocinétique côté roue est accessible lors de la dépose. Inspecter l'état du soufflet : toute fissure ou graisse projetée impose le remplacement du kit soufflet.</li>
<li><strong>Rotule de suspension</strong> — vérifier l'absence de jeu en sollicitant la rotule dans tous les axes. L'accès est dégagé, c'est le moment de la remplacer si nécessaire.</li>
<li><strong>Porte-moyeu (porte-fusée)</strong> — vérifier l'état du logement du roulement : absence d'ovalisation et de rayures profondes. Un logement dégradé annule le bénéfice du roulement neuf.</li>
</ul>
<p class="text-sm mt-2">Le prix d'un roulement de roue varie entre <strong>40 et 150 € pièce</strong> selon la marque et le type. Utilisez notre sélecteur de véhicule pour trouver le roulement compatible avec votre modèle et comparer les tarifs SKF, FAG, NTN-SNR et entrée de gamme.</p>$ob_txt$),
    ('456', '685', 'S7', '270ab6638e4eed869148c3f33c71ef1a', '92046754b5d316cf7a9bd230513bfd2a',
     'Pièces à contrôler et à remplacer avec les faisceau d''allumage :',
     $ob_txt$<p>Lors du remplacement d'un faisceau d'allumage, profitez de l'accès au système d'allumage pour inspecter ces pièces qui fonctionnent en circuit fermé avec les câbles haute tension :</p>
<ul>
  <li><strong>Bougies d'allumage</strong> — faisceaux et bougies ont des intervalles de remplacement identiques : 60 000 km pour les bougies standard, 80 000 à 100 000 km pour les câbles. Un faisceau neuf branché sur des bougies usées (électrodes érodées, gap trop large) annule le bénéfice du remplacement. Remplacer les deux simultanément est la pratique recommandée.</li>
  <li><strong>Bobine d'allumage</strong> — la bobine génère la haute tension (20 000 à 40 000 V) acheminée par le faisceau. Une bobine en fin de vie produit une étincelle faible qui dégrade le faisceau prématurément. Mesurer la résistance primaire et secondaire de la bobine au multimètre lors du même démontage.</li>
  <li><strong>Tête de délco et doigt de rotor (si équipé)</strong> — sur les moteurs avec allumeur rotatif, la tête de délco et le doigt de rotor distribuent la haute tension aux faisceaux. Un plot de délco oxydé ou une tête fissurée crée des arcs parasites même avec un faisceau neuf.</li>
  <li><strong>Filtre à air</strong> — un filtre colmaté appauvrit le mélange et provoque des ratés qui détruisent le faisceau par surchauffe. Vérifier l'état du filtre lors du même entretien garantit que le système d'allumage rénové fonctionne dans des conditions d'admission optimales.</li>
  <li><strong>Injecteurs (nettoyage)</strong> — des injecteurs partiellement obstrués génèrent des ratés d'allumage qui surchargent le faisceau. Si les ratés persistent après remplacement du faisceau et des bougies, un nettoyage des injecteurs aux ultrasons ou un additif nettoyant est à envisager.</li>
  <li><strong>Module d'allumage (si présent)</strong> — le module amplifie le signal du calculateur avant de l'envoyer à la bobine. Un module défaillant provoque des ratés aléatoires que le nouveau faisceau ne peut pas corriger. Vérifier l'absence de codes P0300 à P0312 persistent après remplacement.</li>
</ul>$ob_txt$),
    ('conseil-809-S7-1771439204692', '809', 'S7', '0fb12c40fbbfb16b78ad537ab05e9958', 'dc5e3a86afbe479ea1672b1e4e4d3f36',
     'Pièces à contrôler et à remplacer avec les commande d''éclairage :',
     $ob_txt$<p>Lors du remplacement d'une commande d'éclairage (commodo de phares), profitez de l'accès à la colonne de direction pour inspecter ces pièces connexes du système d'éclairage :</p>
<ul>
  <li><strong>Commande d'essuie-glace</strong> — souvent positionnée sur le même axe que la commande d'éclairage, sous le volant. Sur certains véhicules, les deux commodos forment un bloc unique. Vérifier le bon fonctionnement des essuie-glaces et du lave-glace lors du démontage, car le câblage traverse la même colonne.</li>
  <li><strong>Feux avant (ampoules de croisement et de route)</strong> — avant de conclure à une commande défaillante, toujours vérifier que les ampoules elles-mêmes fonctionnent. Une ampoule grillée sur les deux côtés simultanément peut signaler un problème de commande ou d'alimentation. Tester les feux avec un fil de test direct si le commodo est suspecté.</li>
  <li><strong>Feux arrière et feux de stop</strong> — la commande d'éclairage pilote également les feux arrière et de position. Un défaut sur les feux arrière (ampoule grillée ou connecteur oxydé) peut être confondu avec une commande HS. Inspecter les connecteurs arrière lors du diagnostic.</li>
  <li><strong>Feux clignotants et relais de clignotement</strong> — si les clignotants fonctionnent mal depuis la commande, vérifier le relais de clignotement (clignoteur électronique) avant de remplacer le commodo. Un clignoteur défaillant produit un clignotement rapide ou absent indépendamment de la commande.</li>
  <li><strong>Fusibles du circuit d'éclairage</strong> — un fusible grillé répétitivement signale un court-circuit dans le câblage d'éclairage, pas une commande défaillante. Identifier le circuit en cause (feux de croisement, de route, anti-brouillard) dans le schéma électrique avant toute commande de pièce.</li>
  <li><strong>Boîte à fusibles et relais d'éclairage</strong> — les relais d'alimentation des phares (relais feux de route, relais feux de croisement) sont souvent localisés à proximité de la commande. Un relais collé ou ouvert coupe un circuit entier malgré une commande parfaitement saine.</li>
</ul>$ob_txt$),
    ('31ec6770-1fcc-42ac-8176-734cc0872359', '854', 'S7', '4ffc2168c27c5466f0b9f59f60b384cf', 'ccf982a969e843442342cef11f288df6',
     'Pièces liées à vérifier',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un amortisseur ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver l'amortisseur compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si l'amortisseur est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un amortisseur défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr><p>Lors du remplacement des amortisseurs, inspectez systématiquement ces pièces connexes :</p><ul><li><strong>Coupelle d'amortisseur</strong> — le roulement de coupelle s'use et provoque des craquements en braquant, remplacer avec l'amortisseur</li><li><strong>Butée de suspension</strong> — absorbe les fins de course, se désagrège avec le temps, remplacer systématiquement</li><li><strong>Soufflet de protection</strong> — protège la tige chromée de la corrosion, inclus dans les kits de protection</li><li><strong>Ressort de suspension</strong> — vérifier l'absence de spire cassée et la hauteur (comparer les deux côtés)</li><li><strong>Biellette de barre stabilisatrice</strong> — souvent accessible lors de la dépose, vérifier le jeu des rotules</li><li><strong>Silent-blocs de bras</strong> — un silent-bloc usé transmet les chocs malgré un amortisseur neuf</li><li><strong>Roulement de roue</strong> — un jeu de roulement peut être confondu avec un bruit d'amortisseur</li></ul>$ob_txt$),
    ('1a72f0c7-1915-42ed-aabd-be469cfd7376', '2066', 'S7', '4b84783e41bd52a3681a2be7294ad24d', '13d4f33a99038b9a2c99dd17a150101c',
     'Pièces liées à vérifier',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un rotule de direction ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le rotule de direction compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon rotule de direction est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un rotule de direction défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr><p>Lors du remplacement d'une rotule de direction, inspectez ces pièces connexes :</p><ul><li><strong>Biellette de direction</strong> — si la biellette présente du jeu axial, remplacez-la en même temps que la rotule</li><li><strong>Barre de direction</strong> — vérifier l'absence de jeu dans les rotules intérieures de la crémaillère</li><li><strong>Soufflet de crémaillère</strong> — un soufflet déchiré expose la crémaillère à la corrosion</li><li><strong>Rotule de suspension</strong> — un jeu sur la rotule de suspension peut être confondu avec un jeu de direction</li><li><strong>Roulement de roue</strong> — vérifier l'absence de jeu radial, symptôme parfois similaire</li><li><strong>Pneus</strong> — contrôler l'usure : une usure asymétrique confirme un parallélisme décalé depuis longtemps</li></ul>$ob_txt$),
    ('7035953e-9ad5-43a4-8a06-e71b894f02e4', '2462', 'S7', 'fdd8a3c740cafde7393d7c8841c02302', '0c27d959d15e20631a603cca74dc9914',
     'Pièces liées à vérifier',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un rotule de suspension ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le rotule de suspension compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon rotule de suspension est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un rotule de suspension défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr><p>Lors du remplacement d'une rotule de suspension, inspectez ces pièces connexes :</p><ul><li><strong>Bras de suspension</strong> — si la rotule est intégrée, le bras complet doit être remplacé ; si séparée, vérifier les silentblocs du bras</li><li><strong>Roulement de roue</strong> — un jeu de roulement est souvent confondu avec un jeu de rotule, vérifier en latéral</li><li><strong>Rotule de direction</strong> — profiter de l'intervention pour vérifier le jeu à 9h-3h</li><li><strong>Biellette de barre stabilisatrice</strong> — souvent accessible lors de la dépose, vérifier les rotules</li><li><strong>Amortisseur</strong> — une fuite ou un amortisseur mou sollicite davantage la rotule</li><li><strong>Soufflet de rotule</strong> — inclus avec la rotule neuve, vérifier qu'il est bien positionné</li></ul>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_pieces_groupe_m_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_pieces_groupe_m_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB pieces_groupe_m_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_m_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_pieces_groupe_m_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_pieces_groupe_m_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_m_retour)) THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m_retour : une autre colonne a changé';
  END IF;
END
$ob_pieces_groupe_m_retour$;
