-- =============================================================================
-- Migration : pages conseils R3, partie « Pièces à contrôler » complétée de 29 gammes (mandat OB)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), 29 lignes : section S7,
--    gammes 10, 70, 123, 124, 234, 298, 312, 316, 412, 416, 447, 458, 467, 470, 475, 478, 508,
--    566, 592, 689, 830, 1145, 1211, 1260, 2234, 3874, 3902, 3922, 3927. Aucun DDL, aucun
--    DELETE.
-- =============================================================================
-- POURQUOI : le correctif d'affichage OA montre l'explication de chaque pièce, jusque-là
--    absente de la page. Prix, chiffres sans source, mots anglais, gestes risqués et cinq
--    liens morts, mal écrits ou redirigés.
-- TEXTE : ce qui était faux, risqué ou illisible est corrigé. Les blocs de questions, que la
--    page n'affiche pas, restent à l'identique dans 8 lignes.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son titre et de
--    son texte. Les 29 lignes à l'état d'origine : corrigées. Toutes déjà corrigées : rien à
--    faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : indépendante des deux autres migrations du mandat OB. Aucune ligne n'est ajoutée ni
--    supprimée.
-- RETOUR : 20261226_seo_r3_pieces_a_controler_groupe_c_mandat_ob.down.sql, à la main.

DO $ob_pieces_groupe_c$
DECLARE
  v_total  constant integer := 29;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_pieces_groupe_c (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_pieces_groupe_c (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-10-S7-1771439208049', '10', 'S7', '13b7fa661ebf948f7cfabb639bed66e3', '63f94a9893c610a75369006eedc7bd5f',
     'Pièces à contrôler et à remplacer avec la courroie d''accessoire',
     $ob_txt$<p>La courroie d'accessoire entraîne l'alternateur, la pompe de direction assistée et parfois la pompe à eau. Contrôlez ces pièces pendant qu'elle est démontée.</p>
<ul>
<li><strong><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></strong> : Il garde la courroie tendue. S'il a du jeu, s'il est bruyant ou s'il tourne mal, remplacez-le en même temps que la courroie.</li>
<li><strong><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">Galet enrouleur de courroie d'accessoire</a></strong> : Il guide la courroie. Faites-le tourner à la main : s'il a du jeu ou un point dur, remplacez-le.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : Sur une direction hydraulique, vérifiez qu'elle ne fuit pas. Après le remontage, écoutez si elle fait du bruit quand vous tournez le volant.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : Faites tourner sa poulie à la main avant de refermer. Cherchez un point dur ou un claquement.</li>
<li><strong><a href="/pieces/poulie-d-alternateur-1108.html">Poulie d'alternateur</a></strong> : Certaines amortissent les à-coups du moteur et protègent la courroie. Contrôlez-la à chaque changement de courroie.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Sur certains moteurs, cette courroie l'entraîne. Vérifiez alors qu'elle ne fuit pas et qu'elle tourne librement.</li>
</ul>$ob_txt$),
    ('87', '70', 'S7', 'c770bbc64640672c1098c2969d2fd40a', 'df4026adf9cb52ca315b3b4773eaad0d',
     'Pièces à contrôler et à remplacer avec les mâchoires de frein',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un mâchoires de frein ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le mâchoires de frein compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon mâchoires de frein est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un mâchoires de frein défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></b>.<br>- <b><a href="/pieces/boulon-de-roue-657.html">Boulon de roue</a></b>.<br>- <b><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></b>.<br>- <b><span data-gamme-link="unresolved">Accessoires de mâchoire</span></b>.
<p class="text-sm mt-3"><a href="/reference-auto/machoires-de-frein">Fiche technique : mâchoires de frein</a></p>$ob_txt$),
    ('123', '123', 'S7', '13e4137d07cc23a553477a44781914e7', 'af661fab4513be79e5343c77decac23f',
     'Pièces à contrôler avec le tambour de frein',
     $ob_txt$<p>Les pièces du frein arrière s'usent ensemble. Contrôlez-les quand vous remplacez les tambours.</p>
<ul>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Remplacez-les si la garniture est sous la limite indiquée par la notice du constructeur, ou si elle a reçu de l'huile ou du liquide de frein. Ne montez pas de tambours neufs sur des mâchoires usées.</li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong> : Il comprend les ressorts de rappel et les pièces de réglage. Des ressorts fatigués laissent les mâchoires frotter, et le tambour chauffe.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Cherchez une fuite de liquide de frein derrière le plateau. S'il fuit, remplacez-le avant de remonter le tambour : le liquide abîme les mâchoires neuves. Le circuit doit ensuite être purgé.</li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong> : Vérifiez qu'il coulisse bien. S'il est étiré ou si sa gaine est fissurée, remplacez-le : le frein à main tiendrait mal.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Si votre véhicule en a un près du tambour, vérifiez qu'il est propre et qu'il n'est pas abîmé.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de frein</span></strong> : Vérifiez la date de la dernière vidange. Il absorbe l'humidité avec le temps, et le freinage peut alors baisser à chaud.</li>
</ul>$ob_txt$),
    ('130', '124', 'S7', 'bd09d2ac8d8abf3c23519a9e3f27f4ce', '422f5fdede2954b21377da79e4024ee4',
     'Pièces à contrôler et à remplacer avec le câble de frein à main',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un câble de frein à main ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le câble de frein à main compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon câble de frein à main est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un câble de frein à main défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></b>.<br>- <b><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/cable-de-frein-a-main">Fiche technique : câble de frein à main</a></p>$ob_txt$),
    ('783', '234', 'S7', '9ca16d8de4d3d1cf2cb9abeaaee074ee', 'd5ae3fd3d04ea42a1eab9c09313f8bfb',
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
<p>Avec l'émetteur d'embrayage, contrôlez ou prévoyez aussi ces pièces :</p>
<ul>
<li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d'embrayage</a></strong> : Faites contrôler l'usure du disque, du mécanisme et de la butée.</li>
<li><strong><span data-gamme-link="unresolved">Conduite hydraulique</span></strong> : Remplacez-la si elle est rigide, fissurée ou si elle gonfle sous la pression.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de frein</span></strong> : La purge du circuit est obligatoire après le remplacement. Utilisez le liquide indiqué par la notice du constructeur.</li>
<li><strong><span data-gamme-link="unresolved">Fourchette d'embrayage</span></strong> : Vérifiez l'usure du point de contact avec le récepteur.</li>
<li><strong><span data-gamme-link="unresolved">Joint de passe-cloison</span></strong> : Contrôlez-le : il peut s'abîmer quand on retire l'émetteur.</li>
</ul>
<p>Ne roulez pas avec un émetteur qui fuit : vous risquez de ne plus pouvoir débrayer. Sur certains véhicules, le freinage utilise le même réservoir de liquide.</p>
<p class="text-sm mt-3"><a href="/reference-auto/emetteur-d-embrayage">Fiche technique : émetteur d'embrayage</a></p>$ob_txt$),
    ('conseil-298-S7-1771439200048', '298', 'S7', '50f19b9fc92444529e0cbe346e4dd96f', '1da02dd6dffaad43f4cabfcf96492ab2',
     'Pièces à contrôler et à remplacer avec les balais d''essuie-glace',
     $ob_txt$<ul>
<li><strong><span data-gamme-link="unresolved">Bras d'essuie-glace</span></strong> : Vérifiez qu'il n'est pas déformé : un bras déformé fait sautiller le balai, même neuf.</li>
<li><strong><span data-gamme-link="unresolved">Liquide lave-glace</span></strong> : Utilisez un liquide spécial, pas de l'eau seule.</li>
<li><strong><span data-gamme-link="unresolved">Commande d'essuie-glace</span></strong> : Contrôlez-la si les essuie-glaces ne fonctionnent plus du tout.</li>
</ul>$ob_txt$),
    ('259', '312', 'S7', '047a3229ca87499b7527608d49c04951', '965d5aacfbea87ae2ededdeec8a122f2',
     'Pièces à contrôler et à remplacer avec le galet enrouleur de courroie d''accessoire',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un galet enrouleur de courroie d'accessoire ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le galet enrouleur de courroie d'accessoire compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon galet enrouleur de courroie d'accessoire est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un galet enrouleur de courroie d'accessoire défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire #LinkGamme_10#</a></b>.<br>- <b><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">Fiche technique : galet enrouleur de courroie d'accessoire</a></p>$ob_txt$),
    ('conseil-316-S7-1771438093479', '316', 'S7', 'dbec6b6fe7b293f134cb3373efbe4684', '4692db25b40c680b53ec742573b2f1e2',
     'Pièces à contrôler avec le thermostat',
     $ob_txt$<p>Un thermostat neuf ne suffit pas si le reste du circuit est abîmé. Contrôlez aussi ces pièces.</p>
<ul>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Si son axe a du jeu ou si elle fuit, remplacez-la en même temps que le thermostat.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement-470.html">Radiateur de refroidissement</a></strong> : Bouché ou fissuré, il refroidit mal, même avec un thermostat neuf.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Remplacez une durite dure ou craquelée : elle peut fuir après le remontage.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion</a></strong> : Vérifiez qu'il n'est pas fissuré et que son bouchon est bien celui prévu par le constructeur.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement-508.html">Ventilateur de refroidissement</a></strong> : Il refroidit le radiateur à l'arrêt et dans les embouteillages. S'il ne démarre pas quand le moteur chauffe, la surchauffe revient.</li>
</ul>
<p><strong>À prévoir aussi :</strong></p>
<ul>
<li>Joint de boîtier de thermostat neuf : ne réutilisez jamais l'ancien</li>
<li>Liquide de refroidissement neuf, du type indiqué par la notice du constructeur</li>
<li>Eau déminéralisée pour le mélange antigel</li>
</ul>$ob_txt$),
    ('309', '412', 'S7', '2059bb18d99aed376447e604e117a502', '8b1586643da8b15b97504f45db2623b8',
     'Pièces à contrôler et à remplacer avec le capteur ABS',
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
<p>Avec un capteur ABS en panne, vous pouvez encore freiner, mais l'ABS ne marche plus : les roues peuvent se bloquer en freinage d'urgence sur route mouillée. Faites réparer sans attendre.</p>$ob_txt$),
    ('conseil-416-S7', '416', 'S7', '6886de3b03877e1180949dd286e69b76', '4b7411ab457f5cc8492fd383269068d3',
     'Pièces associées : filtre de boîte automatique',
     $ob_txt$<p>Ces pièces se contrôlent ou se remplacent en même temps que le filtre de boîte automatique :</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Boîte automatique</span></strong> — si le fond du carter contient des morceaux de métal, changer le filtre ne suffit pas : faites contrôler la boîte par un spécialiste.</li>
<li><strong><span data-gamme-link="unresolved">Huile de boîte automatique (ATF)</span></strong> — elle se remplace avec le filtre. Utilisez uniquement l'huile demandée par le constructeur, sans mélange.</li>
<li><strong>Joint de carter de boîte automatique</strong> — il se remplace à chaque démontage du carter. Prévoyez-le dans la commande.</li>
<li><strong>Radiateur d'huile de boîte automatique</strong> — il refroidit l'huile de la boîte. Faites contrôler le circuit de refroidissement lors de la vidange.</li>
</ul>$ob_txt$),
    ('conseil-447-S7-1771439205802', '447', 'S7', '81f5666e7ab982fe2d01ca4ef9b430e0', '0ec624a0325fd19ea765c826cd1ab8e7',
     'Pièces à contrôler et à remplacer avec le compresseur de climatisation',
     $ob_txt$<p>Un compresseur qui casse peut envoyer des particules de métal dans tout le circuit. Contrôlez ces pièces avant de monter le compresseur neuf.</p>
<ul>
<li><strong><a href="/pieces/bouteille-deshydratante-851.html">Bouteille déshydratante</a></strong> : Aussi appelée filtre déshydrateur, elle retient l'humidité et les particules. Remplacez-la à chaque ouverture du circuit, donc avec le compresseur.</li>
<li><strong><a href="/pieces/detendeur-de-climatisation-183.html">Détendeur de climatisation</a></strong> : Il règle l'arrivée du fluide dans l'évaporateur. Des particules peuvent le boucher : contrôlez-le ou remplacez-le avec le compresseur.</li>
<li><strong><a href="/pieces/condenseur-de-climatisation-448.html">Condenseur de climatisation</a></strong> : Il reçoit en premier le fluide qui sort du compresseur. S'il contient des particules de métal, remplacez-le aussi.</li>
<li><strong><span data-gamme-link="unresolved">Huile du compresseur</span></strong> : Respectez le type et la quantité indiqués par la notice du constructeur. Trop peu d'huile peut bloquer le compresseur neuf.</li>
<li><strong><span data-gamme-link="unresolved">Joints des raccords</span></strong> : Montez des joints neufs sur chaque raccord démonté : les anciens peuvent fuir.</li>
<li><strong><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></strong> : Un compresseur bloqué abîme la courroie. Contrôlez-la avec ses galets, et remplacez-la si elle est marquée ou effilochée.</li>
</ul>$ob_txt$),
    ('conseil-458-S7-1771439222334', '458', 'S7', '058b1caf4551a314715f55e1207eca0c', 'd44c4345cf15998b38e7a2cce4984762',
     'Pièces à contrôler avec la pompe à carburant',
     $ob_txt$<p>Pour atteindre la pompe, il faut souvent démonter la banquette arrière. Contrôlez ces pièces en même temps pour ne pas recommencer.</p>
<p>Le carburant est inflammable : pas de flamme, d'étincelle ni de cigarette à proximité, et un endroit bien aéré.</p>
<ul>
<li><strong><a href="/pieces/filtre-a-carburant-9.html">Filtre à carburant</a></strong> : Remplacez-le s'il n'a pas été changé récemment : un filtre bouché fait forcer la pompe neuve. Il est parfois intégré à la pompe, dans le réservoir.</li>
<li><strong><a href="/pieces/capteur-pression-de-carburant-817.html">Capteur de pression de carburant</a></strong> : Il mesure la pression envoyée par la pompe. En panne, il peut faire croire à une pompe défectueuse.</li>
<li><strong><span data-gamme-link="unresolved">Régulateur de pression de carburant</span></strong> : Il garde la bonne pression dans le circuit. Sa panne ressemble à celle d'une pompe trop faible.</li>
<li><strong><span data-gamme-link="unresolved">Durites de carburant</span></strong> : Contrôlez les durites et leurs raccords. Une durite durcie, fissurée ou mal raccordée peut laisser fuir du carburant sous pression : remplacez-la.</li>
<li><strong><span data-gamme-link="unresolved">Relais de pompe à carburant</span></strong> : Faites-le contrôler en premier. En panne, il empêche le moteur de démarrer, comme une pompe hors d'usage.</li>
<li><strong><span data-gamme-link="unresolved">Joint de la pompe sur le réservoir</span></strong> : Montez toujours un joint neuf et placez-le bien. Sinon, des vapeurs de carburant peuvent entrer dans l'habitacle : c'est dangereux.</li>
</ul>$ob_txt$),
    ('355', '467', 'S7', '9f5589a73aaa178c485316e14bed7064', 'dacdd82facc2ed9f0f02461bf89cc499',
     'Pièces à contrôler avec le radiateur de chauffage',
     $ob_txt$<p>Changer le radiateur de chauffage oblige souvent à démonter le tableau de bord. Profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de chauffage</a></strong> : Vérifiez qu'elles sont souples et sans fissure. Contrôlez aussi leurs colliers.</li>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Bloqué ouvert, il empêche le moteur de chauffer assez. Contrôlez-le si le chauffage reste faible avec un radiateur neuf.</li>
<li><strong><a href="/pieces/pulseur-d-air-d-habitacle-2669.html">Pulseur d'air d'habitacle</a></strong> : C'est le ventilateur du chauffage. Vérifiez qu'il souffle assez et qu'il ne frotte pas.</li>
<li><strong><a href="/pieces/filtre-d-habitacle-424.html">Filtre d'habitacle</a></strong> : Encrassé, il laisse passer moins d'air chaud. Remplacez-le s'il est sale ou si l'intervalle indiqué par la notice du constructeur est dépassé.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion</a></strong> : Contrôlez le vase et son bouchon pendant la vidange du circuit.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : Remplacez-le selon la notice du constructeur. Trop vieux, il ronge le radiateur de chauffage.</li>
</ul>$ob_txt$),
    ('conseil-470-S7-1771439227803', '470', 'S7', 'df741b6539c20e08926b19b146a06a91', '4497a937721dcaa65e2510f6cc8ae663',
     'Pièces à contrôler avec le radiateur de refroidissement',
     $ob_txt$<p>Contrôlez aussi ces pièces du circuit pour éviter une nouvelle surchauffe.</p>
<ul>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Bloqué fermé, il fait surchauffer le moteur, comme un radiateur en panne. Contrôlez-le à chaque remplacement du radiateur.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Elle fait circuler le liquide. Vérifiez que son axe n'a pas de jeu et qu'elle ne fuit pas.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Remplacez une durite dure ou craquelée : elle peut fuir après le remontage, même avec un radiateur neuf.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion et bouchon</a></strong> : Le bouchon garde le circuit sous pression. Vérifiez que c'est bien celui prévu par le constructeur.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement-508.html">Ventilateur de refroidissement</a></strong> : Il refroidit le radiateur à l'arrêt et dans les embouteillages. S'il ne démarre pas quand le moteur chauffe, la surchauffe revient.</li>
</ul>
<p><strong>À prévoir aussi :</strong></p>
<ul>
<li>Liquide de refroidissement neuf, du type indiqué par la notice du constructeur. Ne mélangez pas les types.</li>
<li>Eau déminéralisée pour le mélange antigel</li>
<li>Colliers de durites neufs si les anciens sont rouillés ou déformés</li>
</ul>$ob_txt$),
    ('384', '475', 'S7', 'e2b47f52e5661b387f1845c135e49e31', '3a73d6182a125620d91a2f695ae6db1a',
     'Pièces à contrôler et à remplacer avec la durite de refroidissement',
     $ob_txt$<p>Une durite abîmée est rarement la seule pièce usée du circuit. Moteur froid, contrôlez aussi ces pièces.</p>
<ul>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Bloqué ouvert, il empêche le moteur de chauffer assez ; bloqué fermé, il provoque la surchauffe. Si vous ouvrez son boîtier, remplacez toujours le joint.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement-470.html">Radiateur de refroidissement</a></strong> : Cherchez des fuites et de la corrosion sur les raccords. Un liquide couleur rouille montre que le circuit s'abîme de l'intérieur.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion</a></strong> : Son bouchon règle la pression du circuit. Faites-le contrôler. Si le niveau de liquide continue de baisser, faites aussi contrôler le vase.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Vérifiez qu'elle ne fuit pas. Si une durite gonfle, faites aussi contrôler la pompe.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : Rincez le circuit et remplissez-le avec le liquide indiqué par la notice du constructeur. Trop vieux, il abîme les durites.</li>
<li><strong><span data-gamme-link="unresolved">Colliers de serrage</span></strong> : Remplacez tous les colliers en même temps que la durite. Un collier desserré ou déformé laisse fuir le liquide.</li>
</ul>$ob_txt$),
    ('conseil-478-S7-1771439202173', '478', 'S7', '80ba8c72868c9d399adbc133f1b76c65', '536271a1117f02afb03352a59249864f',
     'Pièces à contrôler et à remplacer avec le câble d''embrayage',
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
<p>Contrôlez aussi ces pièces lors du remplacement du câble d'embrayage :</p>
<ul>
<li><strong><a href="/pieces/butee-d-embrayage-48.html">Butée d'embrayage</a></strong> : Si le câble était dur, elle a pu trop forcer. Vérifiez son état et son jeu.</li>
<li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d'embrayage</a></strong> : Si le câble a cassé en roulant, faites contrôler l'usure du disque et du mécanisme.</li>
<li><strong><a href="/pieces/volant-moteur-577.html">Volant moteur</a></strong> : Sur un volant bimasse, en deux parties, un à-coup d'embrayage peut révéler une usure. Faites-le contrôler.</li>
<li><strong><span data-gamme-link="unresolved">Fourchette d'embrayage</span></strong> : Vérifiez l'usure de son point d'appui et l'absence de fissure.</li>
<li><strong><span data-gamme-link="unresolved">Pédalier et axe</span></strong> : Vérifiez que l'axe de la pédale n'est pas grippé : la pédale devient dure, comme avec un câble usé.</li>
</ul>
<p>Un câble effiloché peut lâcher sans prévenir : remplacez-le sans attendre.</p>$ob_txt$),
    ('401', '508', 'S7', '1492fb50f9182a4a4ebc18fcc1c34273', '526a65826f88747fe587471defb7b8c0',
     'Pièces à contrôler et à remplacer avec le ventilateur de refroidissement',
     $ob_txt$<p>Quand le ventilateur est en panne, le moteur chauffe surtout à l'arrêt et en ville. Contrôlez aussi ces pièces du circuit.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Résistance ou module de commande</span></strong> : Cette pièce règle la vitesse du ventilateur. S'il ne tourne pas à la bonne vitesse, faites-la tester avant de changer le ventilateur.</li>
<li><strong><span data-gamme-link="unresolved">Sonde de commande du ventilateur</span></strong> : Elle met le ventilateur en route quand le liquide chauffe. En panne, elle le déclenche trop tard ou pas du tout : faites-la contrôler.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement-470.html">Radiateur de refroidissement</a></strong> : S'il est encombré d'insectes ou de saletés, nettoyez-le : l'air doit passer librement.</li>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Bloqué fermé, il fait chauffer le moteur et tourner le ventilateur sans arrêt. Contrôlez-le avant d'accuser le ventilateur.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : Moteur froid, vérifiez son niveau et sa protection contre le gel. S'il en manque, le moteur peut surchauffer.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Moteur froid, palpez les deux grosses durites. Remplacez-les si elles sont dures, gonflées ou fissurées.</li>
</ul>$ob_txt$),
    ('798', '566', 'S7', 'd7c28b87e32c5b79a3e0d269d5536f91', 'e4aeff29c86bf4707f2fb1983e4d4294',
     'Pièces à contrôler et à remplacer avec l''arbre à cames',
     $ob_txt$<p>Remplacer un arbre à cames est une intervention lourde : il faut démonter la distribution et le haut du moteur. Profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/poussoir-de-soupape-1216.html">Poussoirs de soupape</a></strong> : Ils transmettent le mouvement de l'arbre à cames aux soupapes. Remplacez-les en même temps : un arbre neuf monté sur des poussoirs usés s'abîme plus vite.</li>
<li><strong><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache-culbuteurs</a></strong> : Il est retiré pour accéder à l'arbre à cames. Ne réutilisez jamais l'ancien : durci, il laisse fuir l'huile.</li>
<li><strong><a href="/pieces/courroie-de-distribution-306.html">Courroie ou chaîne de distribution</a></strong> : Elle entraîne l'arbre à cames, et son calage doit être refait. C'est le moment de remplacer la courroie si son intervalle approche, ou de contrôler la chaîne et son tendeur.</li>
<li><strong><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bague d'étanchéité d'arbre à cames</a></strong> : Remplacez-la pendant le démontage. Une fuite d'huile après le remontage salit la courroie et oblige à tout redémonter.</li>
<li><strong><a href="/pieces/filtre-a-huile-7.html">Filtre à huile et huile moteur</a></strong> : Faites la vidange et changez le filtre. L'huile usée contient des particules qui abîment les pièces neuves.</li>
<li><strong><span data-gamme-link="unresolved">Soupapes et guides de soupapes</span></strong> : Si l'arbre à cames a manqué d'huile, les soupapes et leurs guides aussi. Faites-les contrôler pendant le démontage.</li>
</ul>$ob_txt$),
    ('421', '592', 'S7', '398c4730f2908d5c7d6b90a4c2bf22c8', '042fe0787ba4b6e48445dc17d2a675b5',
     'Pièces à contrôler et à remplacer avec le carter d''huile',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un carter d'huile ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le carter d'huile compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon carter d'huile est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un carter d'huile défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/filtre-a-huile-7.html">Filtre à huile #LinkGamme_7#</a></b>.<br>- <b><a href="/pieces/radiateur-d-huile-469.html">Radiateur d'huile #LinkGamme_469#</a></b>.<br>- <b><a href="/pieces/pompe-a-huile-596.html">Pompe à huile #LinkGamme_596#</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/carter-d-huile">Fiche technique : carter d'huile</a></p>$ob_txt$),
    ('conseil-689-S7-1771439200332', '689', 'S7', '7b667a23c8f9c3023bcb2bffc66ec13a', 'cf4d9a683c5087b0ea5f9205df58afd3',
     'Pièces à contrôler et à remplacer avec la bobine d''allumage',
     $ob_txt$<p>La bobine travaille avec les bougies et leurs câbles. Contrôlez aussi ces pièces pour éviter le retour des ratés du moteur.</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : Une bougie usée fait forcer la bobine. Remplacez les bougies en même temps, de préférence sur tous les cylindres.</li>
<li><strong><a href="/pieces/faisceau-d-allumage-685.html">Faisceau d'allumage</a></strong> : Si votre moteur a des fils de bougie, regardez s'ils sont fissurés et si leurs capuchons sont oxydés. Faites mesurer la résistance de chaque fil.</li>
<li><strong><span data-gamme-link="unresolved">Module d'allumage</span></strong> : En panne, il provoque des ratés sur plusieurs cylindres ou coupe l'étincelle. Si une bobine neuve ne règle rien, faites-le contrôler avant d'en changer d'autres.</li>
<li><strong><span data-gamme-link="unresolved">Capteur de position du vilebrequin</span></strong> : Il sert à déclencher l'étincelle au bon moment. Faites-le contrôler si les ratés continuent avec une bobine et des bougies neuves.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur de la bobine</span></strong> : Contrôlez-le avant d'acheter une bobine : un contact oxydé ou un connecteur desserré provoque des ratés par moments.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Un raté sur un seul cylindre peut venir de la bobine ou de l'injecteur. Contact coupé, échangez la bobine avec celle d'un autre cylindre. Si le raté reste au même cylindre, faites contrôler l'injecteur.</li>
</ul>$ob_txt$),
    ('494', '830', 'S7', '96f59a1930c241f86beeb55907eafb8b', '07561c95d8fc83f2974e3136268a278c',
     'Pièces à contrôler et à remplacer avec la sonde de refroidissement',
     $ob_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un sonde de refroidissement ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le sonde de refroidissement compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon sonde de refroidissement est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un sonde de refroidissement défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/thermostat-316.html">Thermostat</a></b>.<br>- <b><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau #LinkGamme_1260#</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/sonde-de-refroidissement">Fiche technique : sonde de refroidissement</a></p>$ob_txt$),
    ('conseil-1145-S7-1771439231719', '1145', 'S7', '712b388356adf8fc14dc3ae62771ec38', '3869a26a1ad111c5662d0e9f994018fe',
     'Pièces à contrôler et à remplacer avec la vanne EGR',
     $ob_txt$<p>La vanne EGR renvoie une partie des gaz d'échappement dans le moteur. Quand elle s'encrasse, contrôlez aussi les pièces voisines.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Refroidisseur des gaz EGR</span></strong> : Percé, il laisse entrer du liquide de refroidissement dans le moteur, avec de la fumée blanche. Contrôlez-le toujours avec la vanne.</li>
<li><strong><span data-gamme-link="unresolved">Collecteur d'admission</span></strong> : La suie le bouche peu à peu. Faites-le contrôler, et nettoyer si besoin, avant de monter la vanne neuve.</li>
<li><strong><span data-gamme-link="unresolved">Volets d'admission</span></strong> : Ils règlent l'air qui entre dans le moteur et s'encrassent comme la vanne. Vérifiez qu'ils bougent librement.</li>
<li><strong><a href="/pieces/fap-1256.html">Filtre à particules (FAP)</a></strong> : Une vanne EGR en panne peut le boucher plus vite. Faites vérifier son encrassement avec un outil de diagnostic.</li>
<li><strong><a href="/pieces/sonde-lambda-3922.html">Sonde lambda</a></strong> : Après le remplacement de la vanne, faites vérifier ses valeurs avec un outil de diagnostic.</li>
<li><strong><span data-gamme-link="unresolved">Conduites et joints de la vanne</span></strong> : Montez des joints neufs à chaque démontage. Remplacez une conduite fissurée : elle laisse fuir des gaz chauds.</li>
</ul>$ob_txt$),
    ('554', '1211', 'S7', '048a88151a9467226d7f55f97b28d7c2', '30d7d69b14b3f1ee42495a5c0e908357',
     'Pièces à contrôler et à remplacer avec la colonne de direction',
     $ob_txt$<ul>
<li><strong><a href="/pieces/cremailliere-de-direction-286.html">Crémaillère de direction</a></strong> : Si elle a du jeu, remplacer seulement la colonne ne corrigera pas une direction imprécise.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong></li>
<li><strong><a href="/pieces/rotule-de-direction-2066.html">Rotule de direction</a></strong></li>
<li><strong><span data-gamme-link="unresolved">Cardan intermédiaire de direction</span></strong> : Vérifiez-le toujours : usé, il donne les mêmes signes qu'une colonne abîmée.</li>
</ul>
<p>En cas de doute sur une de ces pièces, faites-la contrôler par un professionnel avant de reprendre la route.</p>$ob_txt$),
    ('conseil-1260-S7-1771438092834', '1260', 'S7', 'f191d343f2c69bd3c9d474d6c1af234d', 'b24c977c72ce42fae9858af9a57c1751',
     'Pièces à contrôler avec la pompe à eau',
     $ob_txt$<p>Sur beaucoup de moteurs, changer la pompe à eau oblige à démonter la distribution. Contrôlez ces pièces en même temps pour ne pas recommencer.</p>
<ul>
<li><strong><a href="/pieces/courroie-de-distribution-306.html">Courroie de distribution</a></strong> : Si elle entraîne la pompe, remplacez-la obligatoirement en même temps. Une courroie usée peut casser et détruire le moteur.</li>
<li><strong><a href="/pieces/kit-de-distribution-307.html">Kit de distribution</a></strong> : Il réunit la courroie et ses galets, et parfois la pompe à eau. Vérifiez ce qu'il contient avant de commander.</li>
<li><strong><a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">Galet tendeur de courroie de distribution</a></strong> : Contrôlez son roulement. Usé, il fait un bruit proche de celui d'une pompe abîmée et peut endommager la courroie neuve.</li>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Bloqué fermé, il fait surchauffer le moteur, comme une pompe en panne. Contrôlez-le pendant que le circuit est ouvert.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : La vidange du circuit est obligatoire. Mettez le liquide indiqué par la notice du constructeur, puis purgez l'air.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Vérifiez qu'elles sont souples et sans fissure. Remplacez celles qui ont durci : elles peuvent éclater et faire surchauffer le moteur.</li>
</ul>$ob_txt$),
    ('conseil-2234-S7-1771439230942', '2234', 'S7', 'ab9f77cfc2f44a72f3a97c51131cb831', 'f796e6a55174e3babc22b082f1a58155',
     'Pièces à contrôler et à remplacer avec le turbo',
     $ob_txt$<p>Un turbo neuf peut casser vite si la panne vient d'une pièce voisine. Contrôlez ces pièces avant de le monter.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Durites d'air du turbo</span></strong> : Elles relient le turbo, l'échangeur d'air (intercooler) et le moteur. Fissurées ou déboîtées, elles font perdre de la puissance. Contrôlez-les toutes.</li>
<li><strong><span data-gamme-link="unresolved">Soupape de décharge du turbo</span></strong> : Elle limite la pression du turbo. Bloquée, elle donne trop de pression ou pas assez. Faites-la contrôler avant de commander un turbo.</li>
<li><strong><span data-gamme-link="unresolved">Crépine d'huile du turbo</span></strong> : C'est un petit filtre sur l'arrivée d'huile. Remplacez-la toujours avec le turbo, même si elle paraît propre.</li>
<li><strong><span data-gamme-link="unresolved">Conduites d'huile du turbo</span></strong> : Elles amènent l'huile au turbo et la ramènent au moteur. Vérifiez qu'elles sont propres et bien dégagées avant de redémarrer.</li>
<li><strong><a href="/pieces/joint-de-collecteur-40.html">Joint de collecteur</a></strong> : Contrôlez-le pendant que le turbo est démonté. S'il est percé, des gaz chauds s'échappent : remplacez-le.</li>
<li><strong><span data-gamme-link="unresolved">Capteur de pression du turbo</span></strong> : En panne, il peut faire croire à un turbo défectueux. Faites-le tester avant de commander.</li>
<li><strong><a href="/pieces/filtre-a-huile-7.html">Filtre à huile</a></strong> : Changez toujours le filtre et l'huile avec le turbo. Si l'ancien turbo a cassé, des débris peuvent rester dans le circuit d'huile : faites-le rincer.</li>
</ul>$ob_txt$),
    ('conseil-3874-S7-1771439199386', '3874', 'S7', '58623a492848478ac3b83a4ddbafe712', '95fe8f72662167ee7cfe0d17f3152185',
     'Pièces à contrôler et à remplacer avec les bagues d''étanchéité moteur',
     $ob_txt$<p>Changer une bague d'étanchéité oblige à démonter la distribution ou l'embrayage. Profitez-en pour contrôler les pièces voisines.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Bagues de vilebrequin, avant et arrière</span></strong> : La bague avant est côté distribution, la bague arrière côté embrayage. Si l'une fuit, contrôlez aussi l'autre : elles ont le même âge.</li>
<li><strong><a href="/pieces/courroie-de-distribution-306.html">Courroie de distribution</a></strong> : Si la bague avant fuit, la courroie reçoit de l'huile et peut glisser. Contrôlez-la, et remplacez-la si elle a reçu de l'huile.</li>
<li><strong><a href="/pieces/kit-de-distribution-307.html">Kit de distribution</a></strong> : Quand la distribution est ouverte, c'est le moment de remplacer aussi les galets, le tendeur, et la pompe à eau si la courroie l'entraîne.</li>
<li><strong><span data-gamme-link="unresolved">Bague d'étanchéité d'arbre à cames</span></strong> : Elle est accessible une fois la courroie retirée. Contrôlez-la et remplacez-la en même temps.</li>
<li><strong><a href="/pieces/joint-de-carter-d-huile-455.html">Joint de carter d'huile</a></strong> : Cherchez des traces d'huile sur le tour du carter, en bas du moteur.</li>
<li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d'embrayage</a></strong> : La bague arrière se change quand la boîte de vitesses ou l'embrayage est démonté. Si l'embrayage patine ou si son disque a reçu de l'huile, remplacez le kit en même temps.</li>
</ul>$ob_txt$),
    ('699', '3902', 'S7', '22214b42d75525a3ba6ccf34d5dd4d79', '84fa7d5e8c2573e0bb1d2c6305b2c1ed',
     'Pièces à contrôler et à remplacer avec les injecteurs',
     $ob_txt$<p>Un injecteur usé est rarement la seule pièce touchée. Sur un moteur diesel, le carburant est sous très haute pression : ne démontez rien moteur tournant.</p>
<ul>
<li><strong><a href="/pieces/joint-d-injecteur-3894.html">Joints d'injecteur</a></strong> : Montez toujours des joints neufs. Ils s'écrasent au serrage et ne se réutilisent pas.</li>
<li><strong><span data-gamme-link="unresolved">Rampe d'injection</span></strong> : Elle distribue le carburant sous haute pression aux injecteurs. Vérifiez qu'elle n'est ni corrodée ni fissurée.</li>
<li><strong><a href="/pieces/filtre-a-carburant-9.html">Filtre à carburant</a></strong> : Remplacez-le avec l'injecteur : un carburant mal filtré use les injecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Pompe haute pression</span></strong> : Si plusieurs injecteurs sont usés, faites-la contrôler avant de les remplacer. Une pompe abîmée peut envoyer des particules de métal dans les injecteurs neufs.</li>
<li><strong><span data-gamme-link="unresolved">Régulateur de pression de carburant</span></strong> : Sa panne ressemble à celle d'un injecteur : ratés, fumée noire ou démarrage difficile. Faites-le tester avant de commander.</li>
<li><strong><span data-gamme-link="unresolved">Durites de retour des injecteurs</span></strong> : Remplacez-les avec leurs attaches à chaque démontage : anciennes, elles peuvent laisser fuir le carburant.</li>
</ul>$ob_txt$),
    ('790', '3922', 'S7', '59ff134efc847c6085d277f538ff3c3b', 'c29fd2672931997e67d539601f211d20',
     'Pièces à contrôler avec la sonde lambda',
     $ob_txt$<p>Une sonde neuve sur un échappement abîmé peut se remettre en défaut. Contrôlez les pièces qui travaillent avec elle.</p>
<ul>
<li><strong><a href="/pieces/catalyseur-429.html">Catalyseur</a></strong> : Une sonde restée longtemps en panne peut l'avoir abîmé. Faites-le contrôler avec un outil de diagnostic après le remplacement.</li>
<li><strong><span data-gamme-link="unresolved">Câble de la sonde et sa gaine</span></strong> : Contrôlez-les sur toute la longueur. Une gaine craquelée ou un fil oxydé provoque des pannes par moments.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur de la sonde</span></strong> : S'il est fondu, rouillé ou cassé, remplacez-le avec un kit de réparation. Un mauvais contact fausse la mesure.</li>
<li><strong><span data-gamme-link="unresolved">Collier d'échappement</span></strong> : Rouillé, il casse facilement. Prévoyez-en un neuf s'il faut démonter une partie de l'échappement.</li>
<li><strong><a href="/pieces/joint-de-collecteur-40.html">Joint de collecteur</a></strong> : Si la sonde est vissée dans le collecteur, cherchez de la suie autour du joint. S'il fuit, remplacez-le.</li>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : Une sonde en panne peut les encrasser. Contrôlez-les, et remplacez-les si leur intervalle approche.</li>
</ul>$ob_txt$),
    ('conseil-3927-S7-1771439209320', '3927', 'S7', '106c3bc6350eb1fec33afa92bdbfdbd0', '76f6520f98b8dc34ff2953367deaee43',
     'Pièces à contrôler et à remplacer avec le débitmètre d''air',
     $ob_txt$<p>Le débitmètre mesure l'air qui entre dans le moteur. Contrôlez aussi ces pièces pour éviter le retour de la panne.</p>
<ul>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : Remplacez-le avec le débitmètre. Un filtre trop sale peut encrasser le capteur.</li>
<li><strong><span data-gamme-link="unresolved">Durites d'admission</span></strong> : Une durite fissurée ou mal serrée laisse entrer de l'air que le débitmètre ne mesure pas. Contrôlez toutes les durites et leurs colliers.</li>
<li><strong><a href="/pieces/corps-papillon-158.html">Corps papillon</a></strong> : Il règle la quantité d'air qui entre dans le moteur. S'il manque toujours de la puissance avec un débitmètre neuf, faites-le nettoyer ou remplacer.</li>
<li><strong><a href="/pieces/capteur-pression-du-tuyau-d-admission-3947.html">Capteur de pression d'admission</a></strong> : Il complète la mesure du débitmètre. Faites vérifier sa valeur après le remplacement.</li>
<li><strong><a href="/pieces/capteur-temperature-d-air-admission-3939.html">Capteur de température d'air</a></strong> : Il est souvent intégré au débitmètre. S'il est séparé, vérifiez que sa valeur change avec la température.</li>
<li><strong><a href="/pieces/sonde-lambda-3922.html">Sonde lambda</a></strong> : Après le remplacement, faites effacer les anciens réglages du calculateur, puis contrôler la sonde avec un outil de diagnostic.</li>
</ul>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_pieces_groupe_c) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_pieces_groupe_c t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB pieces_groupe_c : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_c);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_pieces_groupe_c t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_pieces_groupe_c t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_c)) THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_c : une autre colonne a changé';
  END IF;
END
$ob_pieces_groupe_c$;
