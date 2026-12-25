-- =============================================================================
-- Retour de 20261226_seo_r3_pieces_a_controler_groupe_c_mandat_ob.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ob_pieces_groupe_c_retour$
DECLARE
  v_total  constant integer := 29;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_pieces_groupe_c_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_pieces_groupe_c_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-10-S7-1771439208049', '10', 'S7', '63f94a9893c610a75369006eedc7bd5f', '13b7fa661ebf948f7cfabb639bed66e3',
     'Pièces à contrôler et à remplacer avec les courroie d''accessoire :',
     $ob_txt$<p>Lors du remplacement de la courroie d'accessoire, plusieurs organes mécaniques méritent une inspection systématique : la courroie entraîne en continu l'alternateur, la pompe de direction assistée et parfois la pompe à eau, ce qui soumet l'ensemble du circuit à des contraintes similaires. Un remplacement partiel expose au risque d'une deuxième intervention rapprochée.</p>
<ul>
  <li><b><a href="/pieces/galet-tendeur-de-courroie-accessoire">Galet tendeur de courroie d'accessoire</a></b> — Le galet tendeur maintient la tension de la courroie tout au long de sa durée de vie. S'il présente un jeu radial, un bruit de roulement ou une résistance irrégulière à la rotation, remplacez-le en même temps que la courroie : son usure est synchrone et son démontage est déjà effectué lors de l'intervention.</li>
  <li><b><a href="/pieces/galet-enrouleur-de-courroie-accessoire">Galet enrouleur (ou déviation)</a></b> — Le galet enrouleur guide la courroie sur son trajet et absorbe les vibrations. Un roulement usé provoque un sifflement caractéristique et, à terme, la rupture de la courroie par contact abrasif. Il s'inspecte visuellement et à la main : tout jeu ou point dur justifie le remplacement immédiat.</li>
  <li><b><a href="/pieces/pompe-de-direction-assistee">Pompe de direction assistée</a></b> — Entraînée directement par la courroie sur les motorisations à direction hydraulique, la pompe de direction subit les mêmes cycles de traction. Lors du remplacement de la courroie, vérifier l'absence de fuite au niveau des joints de la pompe et contrôler le bruit au volant après remontage.</li>
  <li><b><a href="/pieces/alternateur">Alternateur</a></b> — L'alternateur est le premier récepteur de la courroie d'accessoire. Une poulie débrayable (découpleur d'alternateur) défectueuse génère des vibrations et accélère l'usure de la courroie. Faire tourner la poulie à la main pour détecter un point dur ou un claquement avant de refermer.</li>
  <li><b><a href="/pieces/poulie-d-alternateur">Poulie découpleur d'alternateur</a></b> — La poulie découpleur amortit les à-coups du moteur et protège la courroie. Sur les véhicules après 2005, elle est souvent la première cause de sifflement et de bris de courroie. À inspecter ou remplacer préventivement lors de chaque changement de courroie d'accessoire.</li>
  <li><b><a href="/pieces/pompe-a-eau">Pompe à eau (si entraînée par la courroie d'accessoire)</a></b> — Sur certaines motorisations, la pompe à eau est entraînée par la courroie d'accessoire et non par la courroie de distribution. Vérifier l'absence de fuite au niveau du joint d'étanchéité et le libre tournement de la turbine lors de l'accès à la courroie.</li>
</ul>$ob_txt$),
    ('87', '70', 'S7', 'df4026adf9cb52ca315b3b4773eaad0d', 'c770bbc64640672c1098c2969d2fd40a',
     'Pièces à contrôler et à remplacer avec les mâchoires de frein :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un mâchoires de frein ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le mâchoires de frein compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon mâchoires de frein est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un mâchoires de frein défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></b>.<br>- <b><a href="/pieces/boulon-de-roue-657.html">Boulon de roue</a></b>.<br>- <b><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></b>.<br>- <b><a href="/pieces/accessoires-de-machoire-1502.html">Accessoires de mâchoire</a></b>.
<p class="text-sm mt-3">📖 <a href="/reference-auto/machoires-de-frein">Fiche technique Mâchoires de frein</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('123', '123', 'S7', 'cd762d7cb1700d5add169a97980bb142', '13e4137d07cc23a553477a44781914e7',
     'Pièces associées au tambour de frein',
     $ob_txt$<p>Le remplacement des tambours de frein est l'occasion de vérifier et de remplacer les pièces du système de freinage arrière qui subissent le même niveau d'usure.</p>
<ul>
<li><a href="/pieces/machoires-de-frein"><strong>Mâchoires de frein</strong></a> — à remplacer systématiquement si la garniture est inférieure à 2 mm ou si les mâchoires présentent des traces de contamination (huile, liquide de frein). Les tambours et mâchoires s'usent ensemble : monter des tambours neufs sur des mâchoires usées accélère l'usure des tambours.</li>
<li><a href="/pieces/kit-de-freins-arriere"><strong>Kit de freins arrière complet</strong></a> — comprend les ressorts de rappel et les tendeurs de réglage. Les ressorts fatigués ne rappellent plus correctement les mâchoires, provoquant un freinage résiduel et une surchauffe du tambour.</li>
<li><a href="/pieces/cylindre-de-roue"><strong>Cylindre de roue</strong></a> — vérifier l'absence de fuite de liquide de frein derrière le plateau de frein. Un cylindre qui fuit souille la garniture des mâchoires neuves et doit être remplacé avant la repose du tambour.</li>
<li><a href="/pieces/cable-de-frein-a-main"><strong>Câble de frein à main</strong></a> — contrôler l'état et la mobilité du câble. Un câble étiré ou gainé fissuré ne permettra pas un freinage de stationnement efficace même avec un tambour et des mâchoires neufs.</li>
<li><a href="/pieces/capteur-abs"><strong>Capteur ABS arrière</strong></a> — si le tambour intègre une bague magnétique ABS, vérifier que le capteur est propre et en bon état lors de la dépose.</li>
<li><a href="/pieces/liquide-de-frein"><strong>Liquide de frein</strong></a> — contrôler la date de la dernière vidange. Le liquide de frein absorbe l'humidité au fil du temps, ce qui abaisse son point d'ébullition et peut provoquer une perte de freinage à chaud.</li>
</ul>$ob_txt$),
    ('130', '124', 'S7', '422f5fdede2954b21377da79e4024ee4', 'bd09d2ac8d8abf3c23519a9e3f27f4ce',
     'Pièces à contrôler et à remplacer avec le câble de frein à main :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un câble de frein à main ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le câble de frein à main compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon câble de frein à main est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un câble de frein à main défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></b>.<br>- <b><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></b>.
<p class="text-sm mt-3">📖 <a href="/reference-auto/cable-de-frein-a-main">Fiche technique Câble de frein à main</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('783', '234', 'S7', 'd5ae3fd3d04ea42a1eab9c09313f8bfb', '9ca16d8de4d3d1cf2cb9abeaaee074ee',
     'Pièces et consommables à prévoir',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quelle est la différence entre émetteur et récepteur d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">L'<strong>émetteur</strong> (ou maître-cylindre d'embrayage) est fixé sur la pédale, côté habitacle. Il convertit l'appui sur la pédale en pression hydraulique. Le <strong>récepteur</strong> (ou cylindre récepteur) est fixé sur la boîte de vitesses — il reçoit cette pression et actionne la fourchette d'embrayage. Une fuite sur l'un des deux provoque une pédale molle.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quel est le prix d'un émetteur d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">La pièce coûte entre <strong>25 € et 120 €</strong> selon le véhicule et la marque (LuK, Sachs, Valeo). La main-d'œuvre est de 1 à 2 heures (30 à 100 €). Prévoyez aussi 500 mL de <strong>liquide de frein DOT 4</strong> pour la purge du circuit, obligatoire après le remplacement.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Faut-il purger le circuit après le remplacement de l'émetteur ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text"><strong>Oui, obligatoirement.</strong> Toute ouverture du circuit hydraulique d'embrayage introduit de l'air. Sans purge, la pédale reste molle ou spongieuse. La purge se fait comme un circuit de frein : bocal plein → pédale pompée → vis de purge ouverte sur le récepteur → fermer quand le liquide coule sans bulle.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Peut-on rouler avec un émetteur d'embrayage qui fuit ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">C'est fortement déconseillé. Une fuite progressive vide le réservoir de liquide de frein (partagé avec le freinage sur certains véhicules). Vous risquez de ne <strong>plus pouvoir débrayer</strong> en roulant, rendant l'arrêt du véhicule dangereux. Remplacez dès les premiers signes de fuite.</p>
</div></div>
</div>
<hr>
<b>Pièces associées à l'émetteur d'embrayage :</b><br><ul>
<li><strong>Kit d'embrayage</strong> (disque + mécanisme + butée) — à contrôler si le kilométrage dépasse 120 000 km.</li>
<li><strong>Conduite hydraulique</strong> — remplacez si rigide, fissurée ou gonflée sous pression.</li>
<li><strong>Liquide de frein DOT 4</strong> — 500 mL à 1 L pour la purge complète du circuit.</li>
<li><strong>Fourchette d'embrayage</strong> — vérifiez l'usure du point de contact avec le récepteur.</li>
<li><strong>Joint de passe-cloison</strong> — peut être endommagé lors de la dépose de l'émetteur.</li>
</ul>
<p class="text-sm mt-3">📖 <a href="/reference-auto/emetteur-d-embrayage">Fiche technique Émetteur d'embrayage</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('conseil-298-S7-1771439200048', '298', 'S7', '1da02dd6dffaad43f4cabfcf96492ab2', '50f19b9fc92444529e0cbe346e4dd96f',
     'Pièces à contrôler et à remplacer avec les balais d''essuie-glace :',
     $ob_txt$- <b><a href="/pieces/Bras d'essuie-glace (vérifier deformation si balai sautille)">Bras d'essuie glace (vérifier déformation si balai sautille)</a></b><br>- <b><a href="/pieces/Liquide lave-glace (utiliser liquide special, pas d'eau seule)">Liquide lave glace (utiliser liquide spécial, pas d'eau seule)</a></b><br>- <b><a href="/pieces/Commande d'essuie-glace (vérifier si essuie-glace ne fonctionne plus du tout)">Commande d'essuie glace (vérifier si essuie glace ne fonctionne plus du tout)</a></b>
<p>Un bras déformé cause des sautillements même avec un balai neuf — vérifiez son état lors du remplacement.</p>$ob_txt$),
    ('259', '312', 'S7', '965d5aacfbea87ae2ededdeec8a122f2', '047a3229ca87499b7527608d49c04951',
     'Pièces à contrôler et à remplacer avec le galet enrouleur de courroie d''accessoires :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un galet enrouleur de courroie d'accessoire ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le galet enrouleur de courroie d'accessoire compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon galet enrouleur de courroie d'accessoire est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un galet enrouleur de courroie d'accessoire défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire #LinkGamme_10#</a></b>.<br>- <b><a href="/pieces/poulie-tendeur-de-courroie-d-accessoire-310.html">Poulie tendeur de courroie d'accessoire</a></b>.
<p class="text-sm mt-3">📖 <a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">Fiche technique Galet enrouleur de courroie d'accessoire</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('conseil-316-S7-1771438093479', '316', 'S7', '4692db25b40c680b53ec742573b2f1e2', 'dbec6b6fe7b293f134cb3373efbe4684',
     'Pièces associées au thermostat',
     $ob_txt$<p>Lors d'un remplacement de thermostat, plusieurs composants du circuit de refroidissement méritent une inspection systématique. Un thermostat neuf posé sur un circuit dégradé ne résout pas durablement le problème thermique.</p>
<ul>
<li><strong><a href="/pieces/pompe-a-eau">Pompe à eau</a></strong> — assure la circulation forcée du liquide de refroidissement. Si la pompe présente un jeu sur l'axe ou une fuite par le trou témoin, la remplacer en même temps que le thermostat pour ne pas refaire l'intervention.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement">Radiateur de refroidissement</a></strong> — dissipe la chaleur vers l'extérieur. Un radiateur colmaté ou fissuré empêche le refroidissement même avec un thermostat neuf.</li>
<li><strong><a href="/pieces/durite-de-refroidissement">Durites de refroidissement</a></strong> — assurent la circulation entre le moteur, le thermostat et le radiateur. Inspecter la rigidité et les fissures lors de tout remplacement de thermostat : une durite craquelée fuit sous pression après le remontage.</li>
<li><strong><a href="/pieces/vase-d-expansion">Vase d'expansion</a></strong> — maintient la pression du circuit et permet la dilatation du liquide. Vérifier l'absence de fissures et le bon tarage du bouchon de pression.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement">Ventilateur de refroidissement</a></strong> — refroidit le radiateur à l'arrêt ou en embouteillage. Si le ventilateur ne se déclenche pas vers 95-100 °C, la surchauffe persiste malgré un thermostat neuf.</li>
</ul>
<p><strong>Consommables à prévoir lors du remplacement :</strong></p>
<ul>
<li>Joint de boîtier thermostat neuf (ne jamais réutiliser l'ancien)</li>
<li>Liquide de refroidissement neuf conforme aux préconisations constructeur (G11, G12, G13 selon le véhicule)</li>
<li>Eau déminéralisée pour le mélange antigel</li>
</ul>$ob_txt$),
    ('309', '412', 'S7', '8b1586643da8b15b97504f45db2623b8', '2059bb18d99aed376447e604e117a502',
     'Pièces à contrôler et à remplacer avec les capteur abs :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">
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
<b>Pièces associées au capteur ABS :</b><br>- <b><a href="/pieces/agregat-de-freinage">agrégat de freinage</a></b><br>- <b><a href="/pieces/cable-de-frein-a-main">câble de frein à main</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein #LinkGamme_82#</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/kit-de-freins-arriere">kit de freins arrière</a></b><br>- <b><a href="/pieces/machoires-de-frein">mâchoires de frein</a></b><br>- <b><a href="/pieces/plaquette-de-frein">plaquette de frein #LinkGamme_402#</a></b><br>- <b><a href="/pieces/roulement-de-roue">roulement de roue #LinkGamme_655#</a></b>$ob_txt$),
    ('conseil-416-S7', '416', 'S7', '4b7411ab457f5cc8492fd383269068d3', '6886de3b03877e1180949dd286e69b76',
     'Pièces associées : filtre de boîte automatique',
     $ob_txt$<p>Ces pièces se contrôlent ou se remplacent en même temps que le filtre de boîte automatique :</p>
<ul>
<li><strong><a href="/pieces/boite-automatique">Boîte automatique</a></strong> — si le fond du carter contient des morceaux de métal, changer le filtre ne suffit pas : faites contrôler la boîte par un spécialiste.</li>
<li><strong><a href="/pieces/huile-bva">Huile de boîte automatique (ATF)</a></strong> — elle se remplace avec le filtre. Utilisez uniquement l'huile demandée par le constructeur, sans mélange.</li>
<li><strong>Joint de carter de boîte automatique</strong> — il se remplace à chaque démontage du carter. Prévoyez-le dans la commande.</li>
<li><strong>Radiateur d'huile de boîte automatique</strong> — il refroidit l'huile de la boîte. Faites contrôler le circuit de refroidissement lors de la vidange.</li>
</ul>$ob_txt$),
    ('conseil-447-S7-1771439205802', '447', 'S7', '0ec624a0325fd19ea765c826cd1ab8e7', '81f5666e7ab982fe2d01ca4ef9b430e0',
     'Pièces à contrôler et à remplacer avec les compresseur de climatisation :',
     $ob_txt$<p>Le compresseur de climatisation est le composant le plus sollicité du circuit frigorigène. Sa défaillance — notamment en cas de projection de limaille — peut contaminer l'ensemble du circuit. Un remplacement isolé du compresseur sans inspecter les pièces associées conduit fréquemment à une récidive rapide. Voici les composants à examiner systématiquement lors de cette intervention.</p>
<ul>
  <li><b><a href="/pieces/filtre-deshydrateur-climatisation">Filtre déshydrateur (bouteille déshydratante)</a></b> — Le filtre déshydrateur absorbe l'humidité et les particules en suspension dans le circuit frigorigène. Lors de toute ouverture du circuit — et a fortiori lors d'un remplacement de compresseur — il est contaminé par l'humidité extérieure et doit être remplacé. Sur un compresseur en fin de vie qui a généré de la limaille, le filtre est de surcroît saturé de particules métalliques qui endommageraient le nouveau compresseur.</li>
  <li><b><a href="/pieces/detendeur-climatisation">Détendeur thermostatique</a></b> — Le détendeur régule la quantité de fluide frigorigène admise dans l'évaporateur. La limaille issue d'un compresseur usé peut obstruer partiellement le clapet du détendeur, provoquant une climatisation qui souffle insuffisamment froid ou qui court-circuite l'évaporateur. Vérifier ou remplacer le détendeur lors du remplacement du compresseur pour garantir un cycle frigorigène correct.</li>
  <li><b><a href="/pieces/condenseur-climatisation">Condenseur</a></b> — Le condenseur est le premier composant traversé par le fluide chaud et comprimé en sortie du compresseur. En cas de compresseur défaillant par abrasion interne, les particules métalliques se déposent en priorité dans le condenseur. Un condenseur contaminé par la limaille doit être remplacé avec le compresseur : son nettoyage est impossible en dehors du circuit.</li>
  <li><b><a href="/pieces/huile-pag-climatisation">Huile PAG (lubrifiant compresseur)</a></b> — Le compresseur de climatisation est lubrifié par une huile PAG qui circule dans le circuit frigorigène. Lors du remplacement du compresseur, la quantité d'huile introduite dans le circuit doit être précisément dosée selon les recommandations constructeur. Un sous-dosage provoque la saisie du compresseur neuf, un surdosage dégrade l'efficacité du cycle thermique.</li>
  <li><b><a href="/pieces/joints-raccords-climatisation">Joints toriques et raccords</a></b> — Chaque raccord du circuit frigorigène est équipé de joints toriques qui assurent l'étanchéité du circuit sous pression. Lors du démontage du compresseur, tous les joints déposés sont à usage unique. Les oublier ou les réutiliser conduit à une fuite immédiate ou différée, avec perte de charge et remplissage nécessaire.</li>
  <li><b><a href="/pieces/courroie-d-accessoire">Courroie d'accessoire</a></b> — Le compresseur est entraîné par la courroie d'accessoire via son embrayage électromagnétique. Un compresseur qui a grippé fait patiner ou déchirer la courroie. Inspecter systématiquement la courroie d'accessoire et les galets lors du remplacement du compresseur : une courroie marquée ou effilochée doit être remplacée en même temps.</li>
</ul>$ob_txt$),
    ('conseil-458-S7-1771439222334', '458', 'S7', '502167e27d83bf33ae91cc4ff87d9c2d', '058b1caf4551a314715f55e1207eca0c',
     'Pièces associées à la pompe à carburant',
     $ob_txt$<p>Lors du remplacement de la pompe à carburant, plusieurs composants fonctionnellement liés méritent d'être vérifiés et remplacés si nécessaire pour éviter une seconde intervention dans le réservoir à court terme — une opération qui nécessite souvent la dépose de la banquette arrière.</p>
<ul>
<li><a href="/pieces/filtre-a-carburant"><strong>Filtre à carburant</strong></a> — à remplacer impérativement si non changé récemment. Un filtre colmaté fait forcer la pompe neuve et réduit significativement sa durée de vie. Sur les véhicules modernes, le filtre est souvent intégré au module de pompe dans le réservoir sous forme de crépine d'aspiration.</li>
<li><a href="/pieces/capteur-pression-de-carburant"><strong>Capteur de pression carburant</strong></a> — situé sur la rampe d'injection, il mesure la pression délivrée par la pompe. Un capteur défaillant peut fausser le diagnostic et provoquer des codes défaut erronés liés à la pression carburant.</li>
<li><a href="/pieces/regulateur-de-pression-de-carburant"><strong>Régulateur de pression de carburant</strong></a> — maintient la pression nominale dans le circuit en renvoyant l'excès de carburant vers le réservoir. Sa défaillance produit des symptômes similaires à ceux d'une pompe à débit insuffisant.</li>
<li><a href="/pieces/durite-carburant"><strong>Durites de carburant</strong></a> — vérifier l'état des durites d'alimentation et de retour lors de la dépose. Un durite rigidifié, fissuré ou dont les raccords rapides sont desserrés peut provoquer une fuite de carburant sous pression.</li>
<li><a href="/pieces/relais-pompe-a-carburant"><strong>Relais pompe à carburant</strong></a> — vérifier le relais en priorité avant tout remplacement de pompe. Un relais défaillant produit exactement les mêmes symptômes qu'une pompe HS (pas d'amorçage, moteur qui refuse de démarrer) et coûte infiniment moins cher à remplacer.</li>
<li><a href="/pieces/joint-module-reservoir"><strong>Joint d'étanchéité de module réservoir</strong></a> — toujours remplacer le joint de module par un joint neuf lors de la repose. Un joint réutilisé ou mal positionné provoque une fuite de vapeurs de carburant dans l'habitacle — inacceptable en termes de sécurité.</li>
</ul>$ob_txt$),
    ('355', '467', 'S7', 'dacdd82facc2ed9f0f02461bf89cc499', '9f5589a73aaa178c485316e14bed7064',
     'Pièces associées au radiateur de chauffage',
     $ob_txt$<p>Le remplacement du radiateur de chauffage, qui nécessite la dépose du tableau de bord, est l'occasion de vérifier et de remplacer les pièces fonctionnellement associées au circuit de chauffage et de ventilation.</p>
<ul>
<li><a href="/pieces/durite-de-refroidissement"><strong>Durites de chauffage</strong></a> — vérifier l'état des durites reliant le radiateur de chauffage au circuit moteur (souplesse, absence de fissures, état des colliers). Des durites de 10 ans ou plus méritent un remplacement préventif lors de l'intervention.</li>
<li><a href="/pieces/thermostat"><strong>Thermostat</strong></a> — un thermostat bloqué en position ouverte empêche le moteur d'atteindre sa température de fonctionnement, ce qui réduit l'efficacité du chauffage. À contrôler si le chauffage est insuffisant malgré un radiateur en bon état.</li>
<li><a href="/pieces/pulseur-d-air-d-habitacle"><strong>Pulseur d'air d'habitacle</strong></a> — profiter de l'accès au boîtier de chauffage pour vérifier l'état du moteur de pulseur (débit d'air, absence de bruit de frottement).</li>
<li><a href="/pieces/filtre-d-habitacle"><strong>Filtre d'habitacle</strong></a> — un filtre encrassé réduit le débit d'air et, par conséquent, l'efficacité du chauffage. À remplacer si non changé depuis plus de 20 000 km.</li>
<li><a href="/pieces/vase-d-expansion"><strong>Vase d'expansion</strong></a> — vérifier l'état du bouchon de vase et du vase lui-même lors de la vidange du circuit de refroidissement.</li>
<li><a href="/pieces/liquide-de-refroidissement"><strong>Liquide de refroidissement</strong></a> — purger et remplacer le liquide si la dernière vidange dépasse 5 ans. Un liquide dégradé (pH acide) corrode les tubes aluminium du radiateur de chauffage.</li>
</ul>$ob_txt$),
    ('conseil-470-S7-1771439227803', '470', 'S7', '4497a937721dcaa65e2510f6cc8ae663', 'df741b6539c20e08926b19b146a06a91',
     'Pièces associées au radiateur de refroidissement',
     $ob_txt$<p>Lors du remplacement d'un radiateur de refroidissement, plusieurs composants adjacents méritent une inspection ou un remplacement préventif pour éviter une récidive rapide.</p>
<ul>
<li><strong><a href="/pieces/thermostat">Thermostat</a></strong> — un thermostat bloqué fermé ou ouvert peut causer une surchauffe identique à celle d'un radiateur défaillant. Contrôler le thermostat lors de tout remplacement de radiateur (durite haute chaude = thermostat ouvert = circuit fonctionne).</li>
<li><strong><a href="/pieces/pompe-a-eau">Pompe à eau</a></strong> — assure la circulation du liquide dans le radiateur. Vérifier l'absence de jeu sur l'axe et de fuite par le trou témoin lors de la dépose du radiateur.</li>
<li><strong><a href="/pieces/durite-de-refroidissement">Durites de refroidissement</a></strong> — connectent le radiateur au moteur. Inspecter la rigidité et les fissures : une durite craquelée fuit sous pression après remontage, même si le radiateur est neuf.</li>
<li><strong><a href="/pieces/vase-d-expansion">Vase d'expansion et bouchon</a></strong> — maintient la pression du circuit. Vérifier le bon tarage du bouchon (0,9 à 1,3 bar selon le véhicule) — un bouchon défaillant favorise les ébullitions locales même avec un circuit étanche.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement">Ventilateur de refroidissement</a></strong> — refroidit le radiateur à l'arrêt et en embouteillage. Si le ventilateur ne se déclenche pas vers 95-100 °C, la surchauffe persiste malgré un radiateur neuf.</li>
</ul>
<p><strong>Consommables à prévoir :</strong></p>
<ul>
<li>Liquide de refroidissement neuf conforme aux préconisations constructeur (G11, G12, G13 selon le véhicule — ne pas mélanger les types)</li>
<li>Eau déminéralisée pour le mélange antigel</li>
<li>Colliers de durites neufs si les anciens sont rouillés ou déformés</li>
</ul>$ob_txt$),
    ('384', '475', 'S7', '3a73d6182a125620d91a2f695ae6db1a', 'e2b47f52e5661b387f1845c135e49e31',
     'Pièces à contrôler et à remplacer avec les durite de refroidissement :',
     $ob_txt$<p>La durite de refroidissement est l'élément de liaison entre tous les composants du circuit de refroidissement. Sa dégradation est rarement isolée : le vieillissement thermique et chimique du liquide de refroidissement affecte simultanément les durites, les joints du thermostat, les raccords du vase d'expansion et les colliers de serrage. Une inspection globale lors du remplacement prévient les fuites successives.</p>
<ul>
  <li><b><a href="/pieces/thermostat">Thermostat</a></b> — Le thermostat régule la température du moteur en ouvrant et fermant la circulation vers le radiateur. Un thermostat bloqué ouvert maintient le moteur à basse température (surconsommation, usure) ; bloqué fermé, il provoque la surchauffe. Lors de la dépose d'une durite principale, le thermostat et son boîtier sont directement accessibles. Son joint torique est à remplacer systématiquement lors de l'ouverture du boîtier.</li>
  <li><b><a href="/pieces/radiateur-de-refroidissement">Radiateur de refroidissement</a></b> — Le radiateur est en bout de circuit côté durite principale haute (départ moteur). S'il présente des traces de corrosion sur les coudes d'entrée/sortie ou une légère coloration du liquide (rouille), c'est le signal d'une dégradation interne qui accélère l'usure des durites. Vérifier l'absence de fuite sur les boîtes à eau et les raccords lors du remplacement de la durite.</li>
  <li><b><a href="/pieces/vase-d-expansion">Vase d'expansion</a></b> — Le vase d'expansion maintient la pression du circuit et compense les variations de volume du liquide avec la température. Un bouchon de vase défaillant (soupape de pression hors tolérance) crée des surpressions qui accélèrent l'usure des durites et des joints. Tester la pression du bouchon lors du remplacement de la durite et remplacer le vase si son niveau ne reste pas stable après refroidissement.</li>
  <li><b><a href="/pieces/pompe-a-eau">Pompe à eau</a></b> — La pompe à eau fait circuler le liquide dans les durites. Une pompe dont la roue est en cours de dégradation (cavitation, fuites au niveau du joint mécanique) provoque une circulation insuffisante qui soumet les durites à des à-coups de pression. Si une durite gonfle localement, vérifier la pression de refoulement de la pompe avant de conclure à une durite seule défaillante.</li>
  <li><b><a href="/pieces/liquide-de-refroidissement">Liquide de refroidissement</a></b> — Le liquide de refroidissement contient des inhibiteurs de corrosion qui protègent l'aluminium du moteur et le caoutchouc des durites. Un liquide vieilli (plus de 2 ans ou dégradé à l'analyse) attaque les durites de l'intérieur, accélérant leur durcissement et leur fissuration. Rincer et recharger le circuit avec un liquide conforme lors de tout remplacement de durite.</li>
  <li><b><a href="/pieces/collier-de-durite">Colliers de serrage</a></b> — Les colliers de serrage (colliers à vis ou à oreilles) assurent l'étanchéité aux raccordements. Ils se fragilisent sous l'effet des vibrations et des cycles thermiques : un collier à vis desserré ou un collier à oreilles déformé provoque une micro-fuite qui peut passer inaperçue jusqu'à la rupture de la durite. Remplacer tous les colliers lors du changement de durite — leur coût est négligeable comparé au risque d'une surchauffe moteur.</li>
</ul>$ob_txt$),
    ('conseil-478-S7-1771439202173', '478', 'S7', '536271a1117f02afb03352a59249864f', '80ba8c72868c9d399adbc133f1b76c65',
     'Pièces à contrôler et à remplacer avec les câble d''embrayage :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Comment régler un câble d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Le réglage se fait via l'<strong>écrou de réglage</strong> situé sur la fourchette d'embrayage (côté boîte de vitesses) ou au niveau de la pédale. Tournez l'écrou pour obtenir un jeu de <strong>1 à 2 cm</strong> en haut de course de pédale. Sur les câbles à rattrapage automatique, appuyez à fond sur la pédale 10 fois puis vérifiez le point de patinage — il doit être au tiers inférieur de la course.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Câble ou commande hydraulique : quelle différence ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Le <strong>câble</strong> est mécanique (gaine + câble acier) — simple, léger, pas de purge. La <strong>commande hydraulique</strong> utilise un émetteur + récepteur + liquide de frein — plus douce mais nécessite une purge en cas d'intervention. Les véhicules récents (post-2005) utilisent majoritairement l'hydraulique. Le câble reste courant sur les utilitaires et les citadines d'entrée de gamme.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quel est le prix d'un câble d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Un câble d'embrayage coûte entre <strong>15 € et 60 €</strong> selon le véhicule. La main-d'œuvre est de 30 minutes à 1h30 selon l'accessibilité. Au total, comptez <strong>50 à 150 €</strong> tout compris. C'est l'une des réparations d'embrayage les moins chères.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quels sont les signes d'un câble d'embrayage à remplacer ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Les signes typiques : <strong>pédale dure ou qui accroche</strong>, point de patinage très haut, pédale qui ne revient pas seule, bruits de frottement. Un câble effiloché peut lâcher sans prévenir — si vous sentez des à-coups à la pédale ou des brins visibles sur la gaine, remplacez sans attendre.</p>
</div></div>
</div>
<hr>
<b>Pièces à contrôler lors du remplacement du câble d'embrayage :</b><br><br>- <b><a href="/pieces/butee-d-embrayage">Butée d'embrayage</a></b> — si le câble était dur, la butée a pu être sollicitée en excès. Vérifier l'état et le jeu axial.<br>- <b><a href="/pieces/kit-d-embrayage">Kit d'embrayage</a></b> — si le câble a cassé en roulant, le disque et le mécanisme ont subi un choc. Inspecter l'usure.<br>- <b><a href="/pieces/volant-moteur">Volant moteur</a></b> — sur les véhicules à volant bi-masse, un à-coup d'embrayage peut révéler un volant fatigué.<br>- <b>Fourchette d'embrayage</b> — vérifier l'usure de la rotule d'appui et l'absence de fissure. Pièce souvent oubliée.<br>- <b>Pédalier et axe</b> — vérifier que l'axe de pédale n'est pas grippé (cause fréquente de pédale dure attribuée à tort au câble).$ob_txt$),
    ('401', '508', 'S7', '526a65826f88747fe587471defb7b8c0', '1492fb50f9182a4a4ebc18fcc1c34273',
     'Pièces à contrôler et à remplacer avec les ventilateur de refroidissement :',
     $ob_txt$<p>Le ventilateur de refroidissement intervient dans un circuit thermique complexe où chaque composant conditionne les autres. Sa panne produit une surchauffe uniquement au ralenti ou en circulation urbaine, laissant le moteur en température normale sur route. Les pièces ci-dessous partagent le même circuit et méritent une inspection lors du remplacement du ventilateur.</p>
<ul>
  <li><b><a href="/pieces/motoventilateur-resistance">Résistance de ventilateur (module de commande)</a></b> — La résistance de ventilateur, ou son remplaçant électronique (module PWM), pilote les différentes vitesses du ventilateur. Une résistance défaillante bloque souvent le ventilateur en grande vitesse uniquement ou l'empêche de démarrer à faible régime. Si le ventilateur ne tourne pas à la vitesse attendue, tester le module de commande avant d'incriminer le moteur du ventilateur lui-même.</li>
  <li><b><a href="/pieces/thermocontact-ventilateur">Thermocontact / sonde de commande ventilateur</a></b> — Sur les circuits non pilotés électroniquement, le thermocontact commande la mise en route du ventilateur en fonction de la température du liquide. Un thermocontact dérivant déclenche le ventilateur trop tard ou pas du tout. Lors du remplacement du ventilateur, vérifier le thermocontact à l'aide d'un thermomètre et d'un ohmmètre : il se teste hors véhicule en le plongeant dans de l'eau chauffée progressivement.</li>
  <li><b><a href="/pieces/radiateur-de-refroidissement">Radiateur de refroidissement</a></b> — Le ventilateur force le passage de l'air à travers le radiateur. Si le radiateur est partiellement obstrué (calcaire, insectes dans l'alvéolage), le ventilateur compense en tournant en continu et s'use prématurément. Nettoyer l'alvéolage du radiateur à l'air comprimé (souffler de l'arrière vers l'avant) lors du remplacement du ventilateur pour ne pas surcharger le nouveau moteur.</li>
  <li><b><a href="/pieces/thermostat">Thermostat</a></b> — Un thermostat bloqué fermé fait monter la température rapidement et sollicite le ventilateur de manière continue et intensive, pouvant brûler son moteur électrique. À l'inverse, un thermostat bloqué ouvert empêche le moteur d'atteindre sa température de fonctionnement et fait tourner le ventilateur de climatisation davantage. Vérifier la courbe de montée en température avant de conclure à une défaillance isolée du ventilateur.</li>
  <li><b><a href="/pieces/liquide-de-refroidissement">Liquide de refroidissement</a></b> — Un circuit de refroidissement contenant peu de liquide ou un liquide dégradé (bulles d'air, point d'ébullition abaissé) provoque des surchauffes ponctuelles qui sollicitent excessivement le ventilateur. Vérifier le niveau et la concentration en antigel lors de toute intervention sur le circuit. Un liquide corrodé attaque également les durites et les joints du thermostat.</li>
  <li><b><a href="/pieces/durite-de-refroidissement">Durites de refroidissement</a></b> — Les durites sont visibles lors de l'accès au ventilateur, qui est souvent situé à proximité du radiateur. Palper les durites principales (supérieure et inférieure) pour détecter une dureté excessive, un gonflement ou une fissure. Une durite fragilisée qui cède après remplacement du ventilateur annule le bénéfice de l'intervention et relance la surchauffe.</li>
</ul>$ob_txt$),
    ('798', '566', 'S7', 'e4aeff29c86bf4707f2fb1983e4d4294', 'd7c28b87e32c5b79a3e0d269d5536f91',
     'Pièces à contrôler et à remplacer avec les arbre à came :',
     $ob_txt$<p>Le remplacement d'un arbre à cames est l'une des interventions les plus lourdes sur un moteur : il impose la dépose de la culasse ou au minimum du cache culbuteurs, de la distribution et de l'ensemble des soupapes et poussoirs. Cette ouverture étendue du moteur est l'occasion d'inspecter — et souvent de remplacer — les pièces directement exposées lors du démontage.</p>
<ul>
  <li><b><a href="/pieces/poussoir-hydraulique">Poussoirs hydrauliques (hydraulic lifters)</a></b> — Les poussoirs hydrauliques assurent la transmission du mouvement entre l'arbre à cames et les soupapes, en compensant le jeu thermique. Un arbre à cames usé provoque généralement des poussoirs usés en parallèle, car ils forment un couple tribologique soumis aux mêmes cycles de lubrification. Remplacer les poussoirs en même temps que l'arbre à cames est une nécessité technique : un arbre neuf montré sur poussoirs usés se détériore prématurément.</li>
  <li><b><a href="/pieces/joint-cache-culbuteurs">Joint de cache culbuteurs (joint de couvre-culasse)</a></b> — Le joint de cache culbuteurs est systématiquement déposé lors de l'accès à l'arbre à cames. Ce joint vieillit sous l'effet de la chaleur et de l'huile moteur et ne doit jamais être réutilisé après dépose. Un joint piqué ou durci provoque une fuite d'huile sur le dessus du moteur et une remontée d'huile dans le circuit de ventilation.</li>
  <li><b><a href="/pieces/courroie-de-distribution">Courroie ou chaîne de distribution</a></b> — L'arbre à cames est entraîné par la courroie ou la chaîne de distribution. Lors de la dépose de l'arbre à cames, le calage de la distribution doit être défait et refait. C'est le moment de remplacer la courroie (si son kilométrage approche de l'intervalle constructeur) ou d'inspecter l'état de la chaîne et de son tendeur hydraulique pour éviter une seconde intervention rapprochée.</li>
  <li><b><a href="/pieces/joint-spi-arbre-a-cames">Bague d'étanchéité d'arbre à cames (joint spi AAC)</a></b> — La bague d'étanchéité côté distribution de l'arbre à cames est accessible dès que la poulie d'arbre à cames est déposée. Elle assure l'étanchéité à l'huile moteur dans la zone distribution. Son remplacement préventif lors de la dépose de l'arbre est indispensable : une bague neuve coûte quelques euros, une fuite post-montage dans la zone distribution contamine la courroie et impose une seconde dépose complète.</li>
  <li><b><a href="/pieces/filtre-a-huile">Filtre à huile et huile moteur</a></b> — La lubrification est le facteur n°1 de longévité de l'arbre à cames. Toute opération sur la distribution ou le haut moteur doit s'accompagner d'une vidange et d'un remplacement de filtre à huile. L'huile moteur usée contient des particules abrasives qui accéléreraient la dégradation de l'arbre à cames neuf et des poussoirs.</li>
  <li><b><a href="/pieces/soupape">Soupapes et guides de soupapes</a></b> — L'arbre à cames commande directement l'ouverture et la fermeture des soupapes. Si la défaillance de l'arbre à cames est due à une lubrification insuffisante, les soupapes et leurs guides ont subi le même régime de manque d'huile. Lors de la dépose de l'arbre à cames, inspecter l'état des soupapes (jeu latéral, état de la portée) pour décider d'une rectification ou d'un remplacement.</li>
</ul>$ob_txt$),
    ('421', '592', 'S7', '042fe0787ba4b6e48445dc17d2a675b5', '398c4730f2908d5c7d6b90a4c2bf22c8',
     'Pièces à contrôler et à remplacer avec le carter d''huile :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un carter d'huile ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le carter d'huile compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon carter d'huile est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un carter d'huile défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/filtre-a-huile-7.html">Filtre à huile #LinkGamme_7#</a></b>.<br>- <b><a href="/pieces/radiateur-d-huile-469.html">Radiateur d'huile #LinkGamme_469#</a></b>.<br>- <b><a href="/pieces/pompe-a-huile-596.html">Pompe à huile #LinkGamme_596#</a></b>.
<p class="text-sm mt-3">📖 <a href="/reference-auto/carter-d-huile">Fiche technique Carter d'huile</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('conseil-689-S7-1771439200332', '689', 'S7', 'cf4d9a683c5087b0ea5f9205df58afd3', '7b667a23c8f9c3023bcb2bffc66ec13a',
     'Pièces à contrôler et à remplacer avec les bobine d''allumage :',
     $ob_txt$<p>La bobine d'allumage fait partie d'un circuit allumage dont les composants fonctionnent en synergie étroite. Une bobine défaillante sollicite en retour les bougies et le câblage haute tension, et vice versa. Lors du remplacement d'une bobine, les pièces suivantes méritent une inspection méthodique pour éviter la récidive des ratés moteur sur le même cylindre ou sur les cylindres voisins.</p>
<ul>
  <li><b><a href="/pieces/bougie-d-allumage">Bougies d'allumage</a></b> — La bougie est le partenaire direct de la bobine : c'est sur son espace inter-électrodes que la haute tension générée par la bobine produit l'étincelle. Une bougie usée (électrode érodée, entrefer hors tolérance) impose à la bobine des tensions de claquage plus élevées, accélérant sa dégradation interne. Remplacer les bougies en même temps que la bobine — et de préférence sur tous les cylindres pour maintenir l'homogénéité du système.</li>
  <li><b><a href="/pieces/faisceau-allumage">Faisceau allumage (fils haute tension)</a></b> — Sur les moteurs à distribution classique (bobine centrale + fils HT), les fils haute tension véhiculent la tension générée par la bobine jusqu'aux bougies. Un fil fissuré, un capuchon oxydé ou une résistance de fil hors tolérance provoque un arc parasite qui contourne la bougie et surcharge la bobine. Mesurer la résistance de chaque fil à l'ohmmètre lors du remplacement de la bobine.</li>
  <li><b><a href="/pieces/module-allumage">Module ou calculateur d'allumage</a></b> — Sur les architectures à bobine unique et distributeur, le module d'allumage pilote la commande primaire de la bobine (dwell, avance à l'allumage). Un module défaillant provoque des ratés aléatoires sur plusieurs cylindres ou une absence totale d'étincelle. Si le remplacement d'une bobine ne résout pas les ratés, vérifier le signal de commande du module avant de remplacer d'autres bobines.</li>
  <li><b><a href="/pieces/capteur-position-vilebrequin">Capteur de position vilebrequin (PMH)</a></b> — Le calculateur d'allumage utilise le signal du capteur vilebrequin pour synchroniser le déclenchement de la bobine au degré de calage correct. Un capteur vilebrequin intermittent provoque des ratés aléatoires et peut générer le même code défaut P030x qu'une bobine défaillante. Tester le signal du capteur à l'oscilloscope si les ratés persistent après remplacement de la bobine et des bougies.</li>
  <li><b><a href="/pieces/connecteur-bobine">Connecteur et faisceau de commande bobine</a></b> — La bobine reçoit l'alimentation 12V et le signal de commande via un connecteur qui vieillit dans un environnement chaud et vibrant. Une broche oxydée ou un connecteur desserré provoque un rate intermittent souvent diagnostiqué à tort comme une bobine défaillante. Nettoyer les broches à la graisse diélectrique et vérifier la tension d'alimentation avant de conclure à un remplacement de bobine.</li>
  <li><b><a href="/pieces/injecteur">Injecteur du cylindre concerné</a></b> — Un rate moteur localisé sur un cylindre précis peut avoir pour origine une bobine défaillante ou un injecteur qui ne pulvérise plus correctement. Pour discriminer les deux causes, il est possible de permuter la bobine avec un cylindre sain et de vérifier si le rate suit la bobine ou reste sur le même cylindre. Si le rate reste, inspecter l'injecteur du cylindre concerné.</li>
</ul>$ob_txt$),
    ('494', '830', 'S7', '07561c95d8fc83f2974e3136268a278c', '96f59a1930c241f86beeb55907eafb8b',
     'Pièces à contrôler et à remplacer avec la sonde de refroidissement :',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un sonde de refroidissement ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le sonde de refroidissement compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon sonde de refroidissement est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un sonde de refroidissement défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <a href="/pieces/thermostat #LinkGamme_316#-316.html"><b>Thermostat</b></a>.<br>- <b><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau #LinkGamme_1260#</a></b>.
<p class="text-sm mt-3">📖 <a href="/reference-auto/sonde-de-refroidissement">Fiche technique Sonde de refroidissement</a> — intervalles et spécifications d’entretien.</p>$ob_txt$),
    ('conseil-1145-S7-1771439231719', '1145', 'S7', '3869a26a1ad111c5662d0e9f994018fe', '712b388356adf8fc14dc3ae62771ec38',
     'Pièces à contrôler et à remplacer avec les vanne egr :',
     $ob_txt$<p>La vanne EGR ne fonctionne pas de manière isolée : elle fait partie d'un circuit de gestion des gaz d'échappement qui comprend plusieurs composants interdépendants. Une vanne EGR encrassée ou défaillante est souvent le symptôme d'un circuit plus globalement dégradé. Inspecter ces pièces lors du remplacement permet d'éviter une récidive rapide.</p>
<ul>
  <li><b><a href="/pieces/refroidisseur-egr">Refroidisseur EGR</a></b> — Le refroidisseur EGR abaisse la température des gaz recyclés avant leur réintroduction dans l'admission. Un refroidisseur percé introduit du liquide de refroidissement dans l'admission, provoquant des fumées blanches et une combustion irrégulière. À inspecter systématiquement lors du remplacement de la vanne : les deux pièces partagent les mêmes conduites et subissent le même encrassement.</li>
  <li><b><a href="/pieces/collecteur-d-admission">Collecteur d'admission</a></b> — Les gaz EGR riches en suies encrassent progressivement le collecteur d'admission, réduisant la section de passage de l'air et dégradant le remplissage des cylindres. Un collecteur obstrué limite les bénéfices de la vanne EGR neuve. Un nettoyage au décapant admission ou une dépose pour inspection est recommandé à chaque remplacement de vanne.</li>
  <li><b><a href="/pieces/vanne-admission-variable">Vanne d'admission variable (swirl flap)</a></b> — Positionnée en amont dans le collecteur, la vanne d'admission variable pilote la turbulence de l'air à bas régime, en synergie avec l'EGR. Elle s'encrasse avec les mêmes dépôts carbonés que la vanne EGR. Son actionneur (pneumatique ou électrique) est à vérifier en même temps pour valider le bon fonctionnement du système d'admission.</li>
  <li><b><a href="/pieces/filtre-a-particules">Filtre à particules (FAP/DPF)</a></b> — Une vanne EGR bloquée ouverte enrichit les gaz en imbrûlés qui saturent prématurément le FAP. À l'inverse, une vanne bloquée fermée modifie le bilan thermique qui pilote les régénérations. Vérifier le taux d'encrassement du FAP (lecture OBD) lors de toute intervention sur l'EGR pour anticiper une régénération forcée.</li>
  <li><b><a href="/pieces/sonde-lambda">Sonde lambda (amont FAP)</a></b> — La sonde lambda informe le calculateur sur la richesse des gaz en sortie du moteur. Un dysfonctionnement EGR peut fausser ses mesures et déclencher des corrections d'injection contre-productives. Lire les valeurs en temps réel après remplacement de la vanne pour confirmer que le calculateur revient en régulation normale.</li>
  <li><b><a href="/pieces/conduite-egr">Conduites et joints EGR</a></b> — Les conduites reliant la vanne EGR au collecteur et à l'échappement subissent des températures élevées et des dépôts carbonés. Un joint piqué ou une conduite fissurée provoque une fuite de gaz chauds, des odeurs et un voyant P0401. Remplacer les joints lors de toute dépose de vanne EGR pour garantir l'étanchéité du nouveau montage.</li>
</ul>$ob_txt$),
    ('554', '1211', 'S7', '30d7d69b14b3f1ee42495a5c0e908357', '048a88151a9467226d7f55f97b28d7c2',
     'Pièces à contrôler et à remplacer avec les colonne de direction :',
     $ob_txt$- <b><a href="/pieces/cremailliere-de-direction">crémaillère de direction</a></b><br>- <b><a href="/pieces/pompe-de-direction-assistee">pompe de direction assistée</a></b><br>- <b><a href="/pieces/rotule-de-direction">rotule de direction</a></b>
<p>Un cardan intermédiaire usé provoque les mêmes symptômes qu'une colonne défaillante — vérifiez-le systématiquement.</p>
<p>Si la crémaillère présente du jeu, remplacer la colonne seule ne résoudra pas le problème de direction floue.</p>$ob_txt$),
    ('conseil-1260-S7-1771438092834', '1260', 'S7', 'b24c977c72ce42fae9858af9a57c1751', 'f191d343f2c69bd3c9d474d6c1af234d',
     'Pièces associées à contrôler ou remplacer avec la pompe à eau',
     $ob_txt$<p>La pompe à eau est rarement défaillante seule. Lors de son remplacement — qui implique presque toujours la dépose de la distribution — plusieurs composants du circuit de refroidissement et de la distribution doivent être contrôlés et souvent remplacés simultanément pour éviter une deuxième intervention à court terme.</p>

<ul>
  <li><strong><a href="/pieces/courroie-de-distribution">Courroie de distribution</a></strong> — Remplacement simultané obligatoire si la pompe est entraînée par cette courroie. La dépose de la distribution est déjà effectuée : ne pas remonter une vieille courroie sur une pompe neuve. Une courroie usée peut casser et provoquer une casse moteur.</li>
  <li><strong><a href="/pieces/kit-de-distribution">Kit de distribution complet</a></strong> — Les kits Gates, SKF, INA et Continental intègrent courroie, galets tendeurs et pompe à eau d'un même fournisseur. Opter pour un kit complet garantit la cohérence des cotes et simplifie la garantie.</li>
  <li><strong><a href="/pieces/galet-tendeur-de-courroie-de-distribution">Galet tendeur de courroie de distribution</a></strong> — Vérifier l'état du roulement et du galet tendeur lors de chaque remplacement de pompe. Un galet usé génère un bruit semblable à celui d'une pompe défaillante et peut endommager la courroie neuve.</li>
  <li><strong><a href="/pieces/thermostat">Thermostat (calorstat)</a></strong> — Accessible lors de la dépose du circuit de refroidissement. Un thermostat bloqué en position fermée provoque une surchauffe identique à une pompe défaillante. Le tester lors du remplacement et le remplacer si le jeu de l'obturateur est insuffisant.</li>
  <li><strong>Liquide de refroidissement</strong> — Une vidange complète du circuit est obligatoire lors du remplacement de la pompe. Remplir avec le liquide conforme aux spécifications constructeur (type G11, G12, G13 selon le véhicule) et purger correctement le circuit pour éliminer toutes les poches d'air.</li>
  <li><strong>Durites de refroidissement (durites haute et basse)</strong> — Accessibles lors du démontage. Vérifier leur souplesse, l'absence de fissures ou de durcissement. Des durites en fin de vie peuvent éclater après le remplacement de la pompe, exposant à une nouvelle surchauffe.</li>
</ul>$ob_txt$),
    ('conseil-2234-S7-1771439230942', '2234', 'S7', 'f796e6a55174e3babc22b082f1a58155', 'ab9f77cfc2f44a72f3a97c51131cb831',
     'Pièces à contrôler et à remplacer avec les turbo :',
     $ob_txt$<ul class="pieces-associees">
  <li>
    <b><a href="/pieces/durite-intercooler">Durite intercooler</a></b> —
    Relie le turbo à l'intercooler et l'intercooler au collecteur d'admission. Une durite fissurée ou déboîtée provoque une fuite de pression de suralimentation (code P0299) et une perte de puissance immédiate. À inspecter systématiquement lors du remplacement du turbo : une durite dégradée peut endommager un turbo neuf en quelques semaines.
  </li>
  <li>
    <b><a href="/pieces/wastegate-actuateur-turbo">Wastegate / Actuateur de wastegate</a></b> —
    Valve de régulation qui limite la pression de suralimentation en dérivant une partie des gaz d'échappement. Un actuateur bloqué fermé génère une surpression (code P0234) ; bloqué ouvert, il entraîne un sous-boost permanent. La wastegate fait partie du diagnostic de première intention avant tout remplacement du turbo.
  </li>
  <li>
    <b><a href="/pieces/crepine-huile-turbo">Crépine d'huile turbo</a></b> —
    Filtre intégré à l'entrée de la conduite d'alimentation en huile du turbo. Son encrassement prive les paliers de lubrification, cause principale de destruction prématurée du turbo. À remplacer impérativement lors de tout remplacement de turbo, indépendamment de son état apparent.
  </li>
  <li>
    <b><a href="/pieces/conduite-huile-turbo">Conduite d'huile alimentation et retour turbo</a></b> —
    Achemine l'huile moteur vers les paliers du turbo (alimentation) puis la reconduit vers le carter (retour). Une conduite de retour partiellement obstruée crée une contre-pression qui force l'huile à s'échapper par les joints d'étanchéité du turbo. Vérifier l'état et la propreté des deux conduites avant toute remise en service.
  </li>
  <li>
    <b><a href="/pieces/joint-collecteur-echappement">Joint de collecteur d'échappement</a></b> —
    Assure l'étanchéité entre le collecteur d'échappement et la bride du turbo. Un joint percé génère une fuite de gaz chauds qui altère les performances du turbo et produit une odeur de brûlé caractéristique. À contrôler et remplacer si nécessaire lors de la dépose du turbo, l'accès étant identique.
  </li>
  <li>
    <b><a href="/pieces/capteur-pression-suralimentation">Capteur de pression de suralimentation (MAP / Boost sensor)</a></b> —
    Mesure la pression en aval du compresseur et transmet l'information à l'ECU pour le pilotage de la wastegate ou de la géométrie variable. Un capteur défaillant génère des codes P0234 ou P0299 sans que le turbo soit en cause. Tester le capteur avant de conclure à une défaillance mécanique du turbo.
  </li>
  <li>
    <b><a href="/pieces/filtre-a-huile">Filtre à huile</a></b> —
    Le remplacement du filtre à huile est impératif lors de tout remplacement de turbo. Les débris métalliques issus d'un turbo détruit circulent dans le circuit d'huile et peuvent contaminer le turbo de remplacement. Un rinçage du circuit suivi d'une vidange et d'un filtre neuf est la procédure minimale recommandée.
  </li>
</ul>$ob_txt$),
    ('conseil-3874-S7-1771439199386', '3874', 'S7', '95fe8f72662167ee7cfe0d17f3152185', '58623a492848478ac3b83a4ddbafe712',
     'Pièces à contrôler et à remplacer avec les bagues d''étanchéité moteur :',
     $ob_txt$<p>Le remplacement d'une bague d'étanchéité moteur est une opération qui implique toujours la dépose d'un sous-ensemble majeur — distribution ou embrayage. Cette ouverture partielle du moteur est l'occasion idéale pour inspecter et remplacer préventivement les pièces adjacentes qui ont subi le même vieillissement thermique et mécanique.</p>
<ul>
  <li><b><a href="/pieces/joint-spi-vilebrequin">Joint spi vilebrequin (avant et arrière)</a></b> — Le vilebrequin est équipé de deux bagues : une à l'avant (côté distribution) et une à l'arrière (côté volant moteur/embrayage). Lorsqu'une bague fuit, l'autre a le même âge et les mêmes conditions d'usure. Remplacer les deux lors d'une même intervention limite la main-d'œuvre : la dépose de la distribution ou de l'embrayage est déjà effectuée.</li>
  <li><b><a href="/pieces/courroie-de-distribution">Courroie de distribution</a></b> — La bague avant vilebrequin est directement en contact avec la zone distribution. Une bague qui fuit imprègne la courroie de distribution d'huile moteur, provoquant un glissement et un risque de saut de calage. Toute intervention sur la bague avant impose la vérification — et le plus souvent le remplacement — de la courroie de distribution.</li>
  <li><b><a href="/pieces/kit-de-distribution">Kit de distribution complet (galets + tendeur + pompe à eau)</a></b> — Si la bague avant fuit et que le moteur est ouvert côté distribution, c'est le moment de remplacer l'ensemble du kit distribution : galets enrouleurs, tendeur hydraulique et pompe à eau (si entraînée par la courroie). Le coût marginal est faible comparé à une seconde dépose dans quelques mois.</li>
  <li><b><a href="/pieces/joint-spi-arbre-a-cames">Bague d'étanchéité arbre à cames</a></b> — L'arbre à cames possède également une bague d'étanchéité côté distribution. Elle est exposée aux mêmes suintements d'huile que la bague vilebrequin. Lors de la dépose de la distribution, vérifier son état et la remplacer préventivement : son coût unitaire est faible (quelques euros) et son accès est direct une fois la courroie retirée.</li>
  <li><b><a href="/pieces/joint-de-carter-huile">Joint de carter d'huile</a></b> — Situé en bas du moteur, le joint de carter partage le même circuit d'huile que les bagues d'arbre. Si la pression dans le carter est anormale (circuit de ventilation bouché), il est souvent dégradé en même temps que les bagues. Vérifier l'absence de suintement sur le pourtour du carter lors de l'inspection des bagues.</li>
  <li><b><a href="/pieces/kit-embrayage">Kit embrayage (disque + mécanisme + butée)</a></b> — La bague arrière vilebrequin se remplace lors de la dépose de la boîte de vitesses ou de l'embrayage. Si l'embrayage présente des signes d'usure (patinage, point de patinage haut) ou si le disque est contaminé par l'huile de la bague, c'est le moment de remplacer l'ensemble : la main-d'œuvre de dépose de la boîte représente la majorité du coût d'intervention.</li>
</ul>$ob_txt$),
    ('699', '3902', 'S7', '84fa7d5e8c2573e0bb1d2c6305b2c1ed', '22214b42d75525a3ba6ccf34d5dd4d79',
     'Pièces à contrôler et à remplacer avec les injecteur :',
     $ob_txt$<p>Le remplacement d'un injecteur s'inscrit dans un contexte d'entretien du circuit d'injection haute pression qui mérite une inspection globale. Les injecteurs diesel common rail travaillent à des pressions extrêmes et leur défaillance est rarement isolée : les pièces amont et aval sont exposées aux mêmes contraintes de contamination et de pression.</p>
<ul>
  <li><b><a href="/pieces/joint-cuivre-injecteur">Joints cuivre d'injecteur</a></b> — Chaque injecteur est étanchéifié dans la chambre de combustion par un ou plusieurs joints cuivre. Ces joints sont à usage unique : ils se déforment plastiquement lors du serrage et ne peuvent pas être réutilisés. Tout démontage d'injecteur impose le remplacement des joints cuivre sous peine de fuite aux gaz et de projection d'imbrûlés sur l'injecteur, accélérant sa re-défaillance.</li>
  <li><b><a href="/pieces/rampe-injection">Rampe d'injection (rail haute pression)</a></b> — La rampe accumule le carburant sous haute pression pour l'alimenter aux injecteurs de manière régulière. Un injecteur qui fuite vers l'extérieur ou qui renvoie trop de carburant en retour dégrade la pression du rail, affectant tous les autres injecteurs. Vérifier l'absence de corrosion ou de micro-fissure sur la rampe lors de la dépose.</li>
  <li><b><a href="/pieces/filtre-a-carburant">Filtre à carburant</a></b> — La première cause de dégradation prématurée des injecteurs est un carburant mal filtré. Des particules abrasives usent les pointeaux et les sièges d'injecteur. Remplacer le filtre à carburant lors de tout remplacement d'injecteur est une obligation technique : un filtre colmaté prive de surcroît la pompe haute pression de débit suffisant.</li>
  <li><b><a href="/pieces/pompe-haute-pression">Pompe haute pression (HP)</a></b> — La pompe HP alimente la rampe à des pressions élevées selon les spécifications constructeur. Une pompe en début de défaillance génère des particules métalliques qui contaminent l'ensemble du circuit, y compris les injecteurs neufs. Si plusieurs injecteurs sont usés simultanément, tester la pression de la pompe HP avant de conclure à une défaillance injecteur isolée.</li>
  <li><b><a href="/pieces/regulateur-pression-carburant">Régulateur de pression carburant</a></b> — Le régulateur maintient la pression dans la rampe dans la plage de fonctionnement correcte. Un régulateur défaillant provoque une pression trop haute (injecteurs qui restent ouverts, fumées noires) ou trop basse (ratés, démarrage difficile). Ses symptômes peuvent être confondus avec une défaillance d'injecteur : le tester avant de remplacer les injecteurs.</li>
  <li><b><a href="/pieces/retour-injecteur">Conduites de retour injecteurs (clip et durites)</a></b> — Les injecteurs diesel renvoient une partie du carburant par un circuit de retour. Les clips de connexion et les micro-durites de retour vieillissent et peuvent fuire, créant des chutes de pression et des dépôts. Ils sont à remplacer systématiquement lors du démontage : leur coût est marginal et leur réutilisation est déconseillée.</li>
</ul>$ob_txt$),
    ('790', '3922', 'S7', 'c29fd2672931997e67d539601f211d20', '59ff134efc847c6085d277f538ff3c3b',
     'Pièces à inspecter lors du remplacement',
     $ob_txt$<p>Le remplacement d'une sonde lambda est souvent l'occasion de vérifier les pièces qui travaillent en interaction directe avec elle. Une sonde neuve sur un circuit dégradé peut recoder un défaut en quelques semaines.</p>
<ul>
  <li><a href="/pieces/catalyseur"><strong>Catalyseur</strong></a> — Une sonde défaillante qui a laissé circuler un mélange trop riche pendant plusieurs milliers de kilomètres peut avoir saturé et endommagé le catalyseur. Un contrôle via la sonde aval (lecture OBD) s'impose après remplacement.</li>
  <li><a href="/pieces/faisceau-electrique"><strong>Faisceau électrique et gaine de protection</strong></a> — Le câble sonde est exposé à la chaleur et aux projections. Une gaine craquelée ou un conducteur oxydé génère des codes défaut intermittents difficiles à tracer. Inspecter sur toute la longueur lors de la dépose.</li>
  <li><a href="/pieces/connecteur-electrique"><strong>Kit de réparation connecteur</strong></a> — Si le connecteur existant est fondu, corrodé ou cassé lors de la dépose, un kit de réparation à souder est indispensable. Un connecteur mal raccordé fausse la mesure dès le premier cycle.</li>
  <li><a href="/pieces/collier-echappement"><strong>Collier d'échappement</strong></a> — La dépose de la sonde implique parfois de déposer une section de ligne. Les colliers en acier corrodés se cassent facilement — prévoir un remplacement si l'accès à la sonde les impose.</li>
  <li><a href="/pieces/joint-collecteur"><strong>Joint de collecteur d'échappement</strong></a> — Si la sonde est vissée dans le collecteur et que celui-ci montre des traces de fuite (points noirs, suie autour du joint), profiter de l'intervention pour contrôler l'étanchéité et remplacer le joint si nécessaire.</li>
  <li><a href="/pieces/bougie-d-allumage"><strong>Bougies d'allumage</strong></a> — Une richesse mal régulée pendant la durée de défaillance de la sonde peut encarboner les bougies. Si le kilométrage approche de l'intervalle de remplacement, l'opération simultanée est logique.</li>
</ul>$ob_txt$),
    ('conseil-3927-S7-1771439209320', '3927', 'S7', '76f6520f98b8dc34ff2953367deaee43', '106c3bc6350eb1fec33afa92bdbfdbd0',
     'Pièces à contrôler et à remplacer avec les débitmètre d''air :',
     $ob_txt$<p>Le débitmètre d'air est un capteur sensible positionné sur le trajet de l'air entre le filtre et le moteur. Sa défaillance perturbe le calcul du mélange air-carburant et peut fausser le diagnostic d'autres pièces du circuit d'admission. Lors de son remplacement, les composants suivants méritent une inspection approfondie pour s'assurer que la panne ne récidivera pas.</p>
<ul>
  <li><b><a href="/pieces/filtre-a-air">Filtre à air</a></b> — Un filtre à air colmaté est la première cause d'encrassement du débitmètre : les particules qui traversent un filtre saturé se déposent sur le fil chaud ou le film thermique du capteur et altèrent ses mesures. Le remplacement du filtre est systématique lors de tout changement de débitmètre. Un filtre neuf protège également le nouveau capteur contre une dégradation prématurée.</li>
  <li><b><a href="/pieces/durite-admission">Durites d'admission (flexible entre filtre et boîtier papillon)</a></b> — Une durite fissurée ou mal serrée introduit de l'air non mesuré par le débitmètre, entre le capteur et les cylindres. Le calculateur calcule alors une richesse erronée sur la base du débit mesuré, générant des symptômes identiques à un débitmètre défaillant. Inspecter toutes les durites et leurs colliers sous pression (test fumée ou eau savonneuse).</li>
  <li><b><a href="/pieces/boitier-papillon">Boîtier papillon (corps papillon)</a></b> — Situé en aval du débitmètre, le boîtier papillon régule la quantité d'air admise. Un papillon encrassé ou un capteur de position défaillant perturbe la relation débit/position et masque les erreurs de mesure du débitmètre. Nettoyer ou remplacer le boîtier papillon si les symptômes de perte de puissance persistent après remplacement du débitmètre.</li>
  <li><b><a href="/pieces/capteur-map">Capteur de pression absolue (MAP)</a></b> — Le capteur MAP mesure la dépression dans la tubulure d'admission et complète l'information du débitmètre sur certaines cartographies. Un capteur MAP dérivant peut compenser les erreurs du débitmètre et retarder le diagnostic. Lire sa valeur en temps réel (elle doit correspondre à la pression atmosphérique à l'arrêt du moteur) pour valider la cohérence des deux mesures après remplacement.</li>
  <li><b><a href="/pieces/capteur-temperature-d-air-admission">Capteur de température d'air admission</a></b> — Sur de nombreux débitmètres modernes, le capteur de température d'air admission est intégré au débitmètre. Sur les montages séparés, il est positionné à proximité immédiate. Vérifier son bon fonctionnement après le remplacement du débitmètre : une valeur de température figée ou incohérente maintient des corrections d'injection erronées malgré le débitmètre neuf.</li>
  <li><b><a href="/pieces/sonde-lambda">Sonde lambda amont</a></b> — La sonde lambda corrige en boucle fermée les erreurs de dosage du mélange. Un débitmètre défaillant depuis longtemps peut avoir conduit le calculateur à adapter ses corrections au point de masquer les vraies valeurs. Après remplacement du débitmètre, effacer les valeurs adaptatives (reset calculateur ou outil OBD) et vérifier que la sonde lambda revient en régulation normale.</li>
</ul>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_pieces_groupe_c_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_pieces_groupe_c_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB pieces_groupe_c_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_c_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_pieces_groupe_c_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_pieces_groupe_c_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_c_retour)) THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c_retour : une autre colonne a changé';
  END IF;
END
$ob_pieces_groupe_c_retour$;
