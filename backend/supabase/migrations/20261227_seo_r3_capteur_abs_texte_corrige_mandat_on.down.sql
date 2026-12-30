-- =============================================================================
-- Retour de 20261227_seo_r3_capteur_abs_texte_corrige_mandat_on.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- La ligne S2 revient avec deux accents de plus (« complète », « endommagé ») : le déclencheur les ajoute.

DO $on_capteur_abs_r3_retour$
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
  CREATE TEMP TABLE on_capteur_abs_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO on_capteur_abs_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('304', '412', 'S1', 'dda0b8c12c7435a7c4b2fbaf48eee7e8', 'fa640651e10e641adecc65fcf76614bf',
     'Avant de commencer',
     $on_txt$Le <b>capteur ABS</b> nommé aussi <b>capteur de vitesse de roue</b> est placé au dessus de la roue d'impulsion qui est reliée au moyeu de roue ou à l'<b><a href="/pieces/cardan #LinkGamme_13#-13.html">arbre de transmission</a></b>. Son rôle est de déterminer la vitesse de la roue. La rotation du disque cible monté sur les moyeux de roue entraîne des variations du champ magnétique, ce phénomène va déclencher des signaux qui seront transmis au calculateur puis analysés. Le calculateur ABS détermine la vitesse des roues ainsi le glissement et il utilise ces paramètres pour permettre d'obtenir un freinage optimale sans bloquer les roues lors d'un freinage d'urgence.<br><b style="background-color: rgb(249, 249, 249);">Les capteurs ABS</b><span style="background-color: rgb(249, 249, 249);"> transmettent également les données qu'ils collectent à d'autres systèmes avancés au sein du véhicule suivant le niveau d'équipement de chaque voiture :</span><br><span style="background-color: rgb(249, 249, 249);">- Le stabilisateur électronique de trajectoire ESP.</span><br><span style="background-color: rgb(249, 249, 249);">- Le système anti-patinage ASR.</span><br><span style="background-color: rgb(249, 249, 249);">- Le régulateur de vitesse.</span><br><span style="background-color: rgb(249, 249, 249);">- Le système de navigation intégré.<br></span>Il existe deux types de <b>capteur ABS</b>&nbsp;:<br>- Capteur actif&nbsp;: il est activé par l'application d'une alimentation en tension et génère alors un signal de sortie.<br>- Capteur passif&nbsp;: il travaille sans alimentation en tension supplémentaire.<br><br><a href="/reference-auto/capteur-abs">En savoir plus : capteur abs — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-capteur-abs">Bruit Capteur ABS : causes et diagnostic</a></p><br><br><b>Capteur ABS et capteur ESP : la même pièce ?</b><br>Le <b>capteur ESP</b> (Electronic Stability Program) utilise les mêmes <b>capteurs de vitesse de roue</b> que le système ABS. En pratique, le capteur ABS et le capteur ESP sont <b>une seule et même pièce physique</b>. Lorsque le capteur de roue tombe en panne, les voyants ABS et ESP s'allument souvent simultanément au tableau de bord. Le système ESP utilise cependant des capteurs supplémentaires dédiés : le <b>capteur de lacet</b> (gyroscope mesurant la rotation du véhicule) et le <b>capteur d'angle de braquage</b>, qui sont des pièces distinctes.$on_txt$),
    ('306', '412', 'S2', '37b51ab09ee3ba91552d095e3facdf25', 'd0fb188fe2330d91dbecef6e4ed44a89',
     'Quand changer les capteur abs :',
     $on_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Voyant abs allume au tableau de bord<br>- Code defaut specifique a une roue<br>- Capteur visible endommagé ou couvert de crasse<br>- Cable du capteur coupe ou denude<br>- Abs qui se declenche a basse vitesse sans raison<br>- Bruit anormal lors du fonctionnement abs<br>- Freinage desequilibre avec abs actif<br>- Plus de 150 000 km sans verification capteurs

<br><br><b>Symptômes détaillés et vérifications — ABS et ESP</b><br>
Un <b>capteur ABS défaillant</b> peut également déclencher des alertes liées au système ESP. Voici l'ensemble des signaux à surveiller, du simple voyant à la perte de contrôle active&nbsp;:<br>
<ul>
<li><b>Voyant ABS allumé au tableau de bord&nbsp;:</b> signe le plus fréquent — le calculateur a détecté un signal anormal sur au moins un capteur de roue.</li>
<li><b>Code défaut spécifique à une roue&nbsp;:</b> un diagnostic OBD2 permet d'identifier précisément le capteur en cause (avant gauche, arrière droit, etc.).</li>
<li><b>Capteur visible endommagé ou couvert de crasse&nbsp;:</b> un capteur magnétique obstrué par de la boue ou un dépôt métallique peut générer des lectures erratiques sans être physiquement cassé.</li>
<li><b>Câble du capteur coupé ou dénudé&nbsp;:</b> le câble longe le train roulant et est exposé aux projections — une rupture partielle produit des défauts intermittents difficiles à reproduire.</li>
<li><b>ABS qui se déclenche à basse vitesse sans raison&nbsp;:</b> une roue qui envoie un signal de vitesse nul ou incohérent fait réagir le système de manière intempestive, ce qui allonge les distances de freinage.</li>
<li><b>Bruit anormal lors du fonctionnement ABS&nbsp;:</b> un claquement ou un battement de la pédale de frein hors situation de freinage d'urgence peut indiquer une lecture erronée d'un capteur.</li>
<li><b>Freinage déséquilibré avec ABS actif&nbsp;:</b> si une roue reçoit un signal erroné, le modulateur de pression peut sous-freiner ou sur-freiner sélectivement.</li>
<li><b>Voyant ESP allumé (capteur ESP défaillant)&nbsp;:</b> le système ESP utilise les mêmes capteurs de vitesse de roue que l'ABS — un capteur ABS HS éteint également l'ESP, augmentant le risque de perte de contrôle en virage.</li>
<li><b>Perte de stabilité en virage ou sur sol glissant&nbsp;:</b> sans données fiables de vitesse roue, le calculateur ESP ne peut pas moduler le freinage sélectif pour corriger une dérive.</li>
<li><b>Plus de 150&nbsp;000 km sans vérification des capteurs&nbsp;:</b> une inspection préventive est recommandée, notamment pour les véhicules exposés à la corrosion ou circulant souvent sur des pistes.</li>
</ul>
<br><b>Hypothèses à explorer</b><br>
Ces symptômes peuvent indiquer&nbsp;: un capteur physiquement endommagé, un encrassement de la cible magnétique ou de la roue phonique, une rupture du câble dans un gant de protection fissuré, ou une corrosion du connecteur. Un simple nettoyage suffit parfois si le capteur est intact.<br>
<br><b>Vérifications non-invasives (à faire soi-même)</b><br>
<ul>
<li>Brancher un outil de diagnostic OBD2&nbsp;: les codes P0500–P0509 et C-ABS permettent d'identifier immédiatement la roue concernée sans démontage.</li>
<li>Inspecter visuellement chaque capteur accessible derrière la jante&nbsp;: présence de crasse, de déformation mécanique (choc de carrosserie) ou de corrosion sur le connecteur.</li>
<li>Tester un freinage progressif sur sol sec à basse vitesse (zone sécurisée)&nbsp;: un déclenchement ABS prématuré avant 10 km/h confirme un signal aberrant sur un capteur.</li>
<li>Vérifier l'état de la roue phonique (couronne dentée solidaire du moyeu ou de la transmission)&nbsp;: une dent cassée ou encrassée peut simuler une vitesse nulle sur la roue.</li>
</ul>
<br>Pour un diagnostic personnalisé adapté à votre véhicule, utilisez notre <a href="/diagnostic-auto">outil de diagnostic gratuit</a>.$on_txt$),
    ('0572d53d-f608-43d8-ade6-ea7df345c0a2', '412', 'S3', 'acd30f39cc63fc524996b92c0de6e26a', '9c6da2f1a84357ce574299ab73bc9e59',
     'Comment choisir vos capteur abs :',
     $on_txt$<b>Critères essentiels pour choisir le bon capteur ABS :</b><br><br>
<b>1. Type de capteur :</b><br>
- <b>Capteur passif (inductif)</b> — génère un signal alternatif proportionnel à la vitesse. 2 fils, pas d'alimentation. Courant sur véhicules avant 2005.<br>
- <b>Capteur actif (magnétorésistif / effet Hall)</b> — signal carré numérique, plus précis à basse vitesse. 3 fils (alimentation + signal + masse). Standard sur véhicules récents.<br>
⚠️ Les deux types ne sont <b>pas interchangeables</b>. Vérifiez le nombre de broches du connecteur.<br><br>
<b>2. Longueur du câble :</b><br>
- Elle varie entre l'avant et l'arrière, et parfois entre gauche et droite. Un câble trop court ne rejoindra pas le connecteur du faisceau.<br><br>
<b>3. Entrefer (gap) :</b><br>
- Sur les capteurs passifs, l'entrefer entre le capteur et la roue dentée (cible) est critique : typiquement <b>0.3 à 1.0 mm</b>. Un entrefer trop grand = signal faible = code défaut.<br>
- Les capteurs actifs sont généralement auto-calibrés à l'entrefer.<br><br>
<b>4. OE vs adaptable :</b><br>
- Les capteurs adaptables de qualité (Bosch, ATE, Delphi) fonctionnent très bien et coûtent 30 à 50 % de moins que l'OE.<br>
- Vérifiez la <b>référence OE</b> de votre capteur d'origine pour garantir la compatibilité.<br><br>
<b>5. Compatibilité véhicule :</b><br>
- Renseignez votre <b>marque, modèle, année et motorisation</b> pour filtrer les références compatibles.
$on_txt$),
    ('307', '412', 'S4_DEPOSE', 'ecf3f25aa9bda93e2da1b49a70e1f305', '0d62285d9789873455fb2feb60750fa2',
     'Diagnostic des capteur abs :',
     $on_txt$<b>Procédure de diagnostic d'un capteur ABS :</b><br><br><b>1. Lecture du code défaut (OBD) :</b><br>Branchez une valise ou un lecteur OBD2. Les codes C0035-C0050 désignent un capteur spécifique (avant gauche, avant droit, arrière gauche, arrière droit). Notez la roue concernée.<br><br><b>2. Inspection visuelle du capteur :</b><br>- Vérifier l'état du <b>câble du capteur</b> — coupure, dénudage, traces de frottement sur les flexibles de frein.<br>- Vérifier le <b>connecteur</b> — oxydation, broches tordues, clips cassés.<br>- Vérifier que le capteur n'est pas couvert de <b>limaille ou de boue</b> (faux signal).<br><br><b>3. Contrôle de l'entrefer :</b><br>L'espace entre le capteur et la roue dentée (cible) doit être régulier. Un entrefer trop grand (capteur reculé) ou irrégulier (cible voilée) provoque un signal erratique.<br><br><b>4. Test de résistance (multimètre) :</b><br>Débrancher le capteur et mesurer la résistance aux bornes : typiquement 800 Ω à 2 000 Ω pour un capteur inductif. Hors plage = capteur HS.<br><br><b>5. Contrôle de la roue dentée (cible) :</b><br>Vérifier l'absence de dents cassées ou d'encrassement magnétique. Sur certains véhicules, la cible est intégrée au <a href="/pieces/roulement-de-roue">roulement de roue</a>.$on_txt$),
    ('308', '412', 'S4_REPOSE', '01c2c4c56b6f795d9df8f73eed9ee040', 'd9063c7fb64024da854b436bbc284c18',
     'Repose et remontage : capteur ABS',
     $on_txt$<p>Le remontage d'un capteur ABS est une opération accessible, mais plusieurs points de contrôle conditionnent l'efficacité du système après installation. L'entrefer entre le capteur et la cible (couronne dentée ou roulement encodeur) est particulièrement critique sur les capteurs actifs à effet Hall : un jeu hors tolérance génère des signaux erronés et déclenche le voyant ABS dès le premier roulage.</p>
<ol>
<li>Vérifiez que le <b>capteur ABS neuf</b> est identique à celui déposé : type inductif ou effet Hall, nombre de broches du connecteur (2 ou 3), longueur du câble et diamètre du corps. Une confusion entre les positions avant et arrière, ou gauche et droite, est la première source d'erreur.</li>
<li>Nettoyez soigneusement le <b>logement du capteur</b> dans le moyeu ou la platine de freinage : éliminez la rouille, la crasse et les résidus de l'ancien capteur à l'aide d'un chiffon non pelucheux et si nécessaire d'un dégrippant.</li>
<li>Contrôlez l'état de la <b>cible (couronne dentée)</b> : les dents doivent être intactes, sans déformation ni encrassement. Si la cible est intégrée au roulement de roue #LinkGamme_655#, vérifiez l'état du roulement.</li>
<li>Insérez le <b>capteur ABS</b> dans son logement sans forcer. S'il ne rentre pas, vérifiez l'absence de corps étranger dans l'alésage — ne jamais frapper sur le corps du capteur.</li>
<li>Serrez la <b>vis ou bride de fixation</b> au couple constructeur (généralement 7 à 10 Nm). Un sous-serrage laisse le capteur vibrer et génère des faux signaux ; un sur-serrage fissure le corps du capteur.</li>
<li>Si le capteur est réglable en entrefer, vérifiez la distance capteur/cible avec un calibre à lame selon la valeur constructeur (typiquement 0,2 à 1,5 mm). Ajustez avec la cale d'épaisseur fournie si nécessaire.</li>
<li>Guidez le <b>câble du capteur</b> dans son chemin de câblage d'origine. Clipez chaque attache-câble et vérifiez qu'il n'y a pas de contact avec les pièces mobiles (roue, bras de suspension #LinkGamme_273#, disque de frein #LinkGamme_82#).</li>
<li>Reconnectez le <b>connecteur électrique</b> jusqu'au clic de verrouillage. Vérifiez la continuité visuelle du câble sur toute sa longueur.</li>
<li>Remontez la <b>roue</b> et serrez les boulons de roue au couple constructeur (généralement 100 à 120 Nm). Abaissez le véhicule.</li>
<li>Rebranchez la <b>batterie</b>, puis effacez les codes défaut ABS avec la valise de diagnostic. Roulez à plus de 20 km/h pour que le calculateur recalibré valide le signal du nouveau capteur — le voyant ABS doit s'éteindre définitivement.</li>
</ol>$on_txt$),
    ('a80620dd-5d01-435c-b2dc-2db1b6220fbe', '412', 'S5', 'bd54f321efbbd2344f5625c65840c9d6', '0ea04417dde2bdd5cf2f7d5f9ece2d5f',
     'Erreurs à éviter avec les capteur abs :',
     $on_txt$<b>Erreurs fréquentes avec les capteurs ABS :</b><br><br>- ❌ <b>Forcer pour extraire un capteur grippé</b> — le corps du capteur est fragile (céramique ou plastique). Appliquer du dégrippant, chauffer légèrement le logement, puis tourner doucement.<br>- ❌ <b>Oublier de nettoyer la cible (roue dentée)</b> — la limaille s'accumule sur les capteurs magnétiques. Nettoyer au chiffon non abrasif.<br>- ❌ <b>Ne pas effacer le code défaut après remplacement</b> — le voyant ABS restera allumé tant que le défaut n'est pas effacé à la valise OBD.<br>- ❌ <b>Ignorer l'entrefer</b> — sur les capteurs réglables, un entrefer trop grand donne un signal faible. Respecter la cote constructeur (généralement 0,5 à 1,5 mm).<br>- ❌ <b>Confondre capteur inductif et capteur actif</b> — les capteurs actifs (Hall) ont 3 broches et ne sont pas interchangeables avec les inductifs (2 broches).$on_txt$),
    ('conseil-412-S_GARAGE-1773584580374', '412', 'S_GARAGE', '5de702615934014372b48e690a9b240b', 'c195c7058ffeb5e8b0284fecfc8585dc',
     'Quand confier le remplacement des capteur abs à un professionnel :',
     $on_txt$<div class="garage-callout"><p><strong>Quand confier le remplacement d'un capteur ABS à un professionnel :</strong></p><br>
- <b>Capteur grippé ou cassé dans son logement</b> — l'extraction d'un capteur corrodé demande un outillage spécifique (extracteur, chalumeau) pour ne pas endommager le moyeu ou le porte-fusée.<br>
- <b>Code défaut persistant après remplacement</b> — un capteur neuf qui déclenche encore le voyant ABS nécessite un diagnostic OBD approfondi : le problème peut venir du <a href="/pieces/agregat-de-freinage">bloc ABS (agrégat)</a>, du câblage ou du calculateur.<br>
- <b>Codage ou calibrage requis</b> — sur certains véhicules (VAG, BMW), le nouveau capteur doit être appairé au calculateur ABS avec un outil de diagnostic constructeur.<br>
- <b>Capteur arrière intégré au roulement</b> — sur de nombreux véhicules récents, la cible magnétique est intégrée au <a href="/pieces/roulement-de-roue">roulement de roue</a>. Le remplacement du capteur seul ne suffira pas si le roulement est en cause.<br><br>
<p>Un garagiste qualifié dispose de l'outillage OBD, des extracteurs et de l'expérience nécessaires pour un diagnostic fiable et un montage sûr.</p></div>$on_txt$),
    ('2c62401e-5f82-4868-9f6b-3e79da71e69d', '412', 'S6', '48eb83cc61e6e31511771caca20138be', '642070b7830dd27c09bc53e1c75b2613',
     'Vérification finale et essai routier',
     $on_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier le bon encliquetage du connecteur électrique</li>
<li>Contrôler que le câble est fixé dans tous ses clips et ne touche aucun élément mobile</li>
<li>Avec une valise OBD : effacer les codes défaut, vérifier que le capteur envoie un signal (vitesse de roue affichée)</li>
<li>Démarrer le moteur : le voyant ABS doit s'allumer puis s'éteindre après quelques secondes</li>
</ul>
<h4>Essai routier</h4>
<ul>
<li>Rouler à 20-30 km/h : le voyant ABS doit rester éteint</li>
<li>Freiner progressivement puis fermement : l'ABS doit s'activer normalement sur surface glissante (pulsation dans la pédale)</li>
<li>Effectuer des virages à basse vitesse : vérifier l'absence de voyant ESP/ABS intempestif</li>
</ul>
<div class="warning-box"><strong>⚠️ Consulter un atelier si :</strong> le voyant ABS reste allumé après effacement du code, le code défaut réapparaît immédiatement, pulsation anormale de la pédale en ligne droite.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-capteur-abs">Bruit Capteur ABS : causes et diagnostic</a></p>$on_txt$),
    ('309', '412', 'S7', '171bbb545ab1de679b35f09db1d01129', '8b1586643da8b15b97504f45db2623b8',
     'Pièces à contrôler et à remplacer avec le capteur ABS',
     $on_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Combien de capteurs ABS possède une voiture ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">La plupart des véhicules modernes possèdent <strong>4 capteurs ABS</strong>, un par roue. Certains véhicules plus anciens n'en ont que 3 (un par roue avant + un sur le différentiel arrière). Le code défaut OBD identifie précisément le capteur en cause.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Peut-on nettoyer un capteur ABS au lieu de le remplacer ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Oui, si le capteur est simplement encrassé (limaille, boue). Nettoyez avec un <strong>nettoyant frein</strong> et une brosse douce. Si le voyant persiste après nettoyage et effacement du code défaut, le capteur est défaillant et doit être remplacé.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quel est le prix d'un capteur ABS ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Un capteur ABS coûte entre <strong>15 € et 80 €</strong> selon le véhicule et la marque (Bosch, ATE, Febi). La main-d'œuvre varie de 30 à 90 minutes selon l'accessibilité — les capteurs arrière sont souvent plus longs à extraire (risque de grippage).</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Peut-on rouler avec un capteur ABS défaillant ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Oui, le freinage classique reste fonctionnel. En revanche, l'<strong>ABS sera désactivé</strong> : en cas de freinage d'urgence sur route mouillée, les roues peuvent bloquer. Le contrôle technique sanctionne un voyant ABS allumé en défaut majeur.</p>
</div></div>
</div>
<hr>
<p>Pièces du freinage et de la roue à contrôler en même temps :</p>
<ul>
<li><strong><a href="/pieces/agregat-de-freinage-415.html">Agrégat de freinage</a></strong></li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong></li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong></li>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong></li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong></li>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong></li>
<li><strong><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></strong></li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong></li>
</ul>
<p>Avec un capteur ABS en panne, vous pouvez encore freiner, mais l'ABS ne marche plus : les roues peuvent se bloquer en freinage d'urgence sur route mouillée. Faites réparer sans attendre.</p>$on_txt$),
    ('81af049e-2b04-4db4-bb31-1df47b3ef0a1', '412', 'S8', '30a8e4c685f0a332be62075d8d35cb02', 'cf9d33feb2db28e2cffcb639ab77a060',
     'Questions fréquentes sur les capteur abs :',
     $on_txt$<details><summary><b>Capteur ABS OE ou adaptable ?</b></summary><p>Les capteurs adaptables de qualité fonctionnent très bien. Vérifiez la longueur du câble et le type de connecteur (2 ou 3 broches).</p></details>
<details><summary><b>Comment savoir si mon capteur ABS est HS ?</b></summary><p>Voyant ABS allumé, code défaut capteur spécifique à une roue, capteur visible endommagé ou câble coupé.</p></details>
<details><summary><b>Tous les combien changer les capteurs ABS ?</b></summary><p>Pas de périodicité. C'est une pièce durable. Remplacez uniquement en cas de défaillance confirmée par diagnostic.</p></details>
<details><summary><b>Peut-on changer un capteur ABS soi-même ?</b></summary><p>Oui, opération simple. Débrancher le connecteur, dévisser le capteur, nettoyer le logement, monter le neuf. Effacer le défaut après.</p></details>
<details><summary><b>Quelle erreur éviter avec les capteurs ABS ?</b></summary><p>Ne pas forcer si le capteur est grippé (risque de casse). Nettoyer la cible (roue dentée). Respecter l'entrefer si réglable.</p></details>
<details><summary><b>Capteur ABS et capteur ESP, est-ce la même pièce ?</b></summary><p>Oui, le capteur de vitesse de roue est partagé entre le système ABS et le système ESP. Une seule pièce physique alimente les deux systèmes. Si le capteur tombe en panne, les voyants ABS et ESP s'allument ensemble.</p></details>
<details><summary><b>Pourquoi les voyants ABS et ESP s'allument en même temps ?</b></summary><p>Parce qu'ils utilisent le même capteur de roue. Un capteur défaillant coupe l'information aux deux systèmes simultanément. Un diagnostic OBD confirmera quel capteur est en cause.</p></details>$on_txt$),
    ('eb007ec3-4abb-48e7-bcd9-82b6853b2ca8', '412', 'META', '17029f88e2571b18f093c8b5840e5ccb', '2c664bdb1f1f17ec35a4774c98c724df',
     'Meta SEO',
     $on_txt${"og_title": "Capteur ABS défaillant : diagnostic voyant et remplacement", "meta_title": "Capteur ABS défaillant : voyant, diagnostic OBD et changement | AutoMecanik", "gate_report": "PASS", "schema_type": "Article", "og_description": "Voyant ABS allumé ? Capteur de roue défaillant. Guide entrefer, code défaut, compatibilité et remplacement étape par étape.", "primary_intent": "diagnostic", "char_count_desc": 153, "char_count_title": 55, "meta_description": "Voyant ABS allumé ? Capteur de roue défaillant probable. Vérifiez l'entrefer, lisez le code défaut et remplacez la bonne référence selon votre véhicule."}$on_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM on_capteur_abs_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 16 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM on_capteur_abs_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16 AND p.skp_pg_id = 412;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '405348674af0be1b56bb92646b58898d' THEN
    RAISE NOTICE 'mandat ON capteur_abs_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '16ef1507143d0936f6dfe1f706e94ea1' THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '16ef1507143d0936f6dfe1f706e94ea1' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_capteur_abs_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM on_capteur_abs_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM on_capteur_abs_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_capteur_abs_r3_retour)) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Capteur ABS / ESP : voyant allumé, diagnostic OBD'::text,
           'meta_description', 'Voyant ABS allumé ? Identifiez le capteur en cause via code défaut OBD, étapes de remplacement et extraction d''un capteur grippé. Guide complet.'::text)
   WHERE p.skp_id = 16 AND p.skp_pg_id = 412
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '16ef1507143d0936f6dfe1f706e94ea1';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16)
     OR '405348674af0be1b56bb92646b58898d' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$on_capteur_abs_r3_retour$;
