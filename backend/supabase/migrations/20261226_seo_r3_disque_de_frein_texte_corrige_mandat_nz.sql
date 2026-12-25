-- =============================================================================
-- Migration : disque de frein, texte servi de la page conseils R3 corrigé (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 82, 12 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : démontage dans le désordre, gestes de sécurité absents, couple de serrage chiffré,
--    kilométrages, pourcentages et prix à la main, essai à 80 km/h avec des freins suspects, lien
--    vers un article qui n'existe plus (404).
-- TEXTE : l'ancien texte corrigé. Un fait tient par deux éditeurs indépendants (captures RAW de la
--    fiche WIKI) ; une précaution à une seule source est attribuée (« Selon … »).
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. Les 12
--    lignes à l'état d'origine et aucun texte Google : corrigés. Tous déjà corrigés : rien à faire.
--    Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_disque_de_frein_texte_corrige_mandat_nz.down.sql, à la main.

DO $nz_disque_de_frein_r3$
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
  CREATE TEMP TABLE nz_disque_de_frein_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_disque_de_frein_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('106', '82', 'S1', 'a6761a8d08c9237a346b4c697e421c4d', '00c0a32ae362d09ca99a0a78ad7c2a5e',
     'Fonction du disque de frein :',
     $nz_txt$<p>Le disque de frein est fixé au moyeu et tourne avec la roue. Au freinage, les plaquettes frottent sur ses deux faces et la voiture ralentit.</p>
<p>Ce frottement produit beaucoup de chaleur, que le disque absorbe en grande partie. Il s'use donc, comme les plaquettes.</p>$nz_txt$),
    ('107', '82', 'S2', 'c2041d6fe0d6a78d02af3d0bb6e44541', '9b342e0589b46949f946ada954682a43',
     'Quand changer les disques de frein :',
     $nz_txt$<p>Changez les disques quand leur épaisseur atteint le minimum gravé dessus, noté MIN TH, ou passe en dessous. S'ils en sont proches, demandez l'avis d'un garage.</p>
<p>Un disque fissuré, déformé, très rayé ou très rouillé se change aussi, même s'il est encore épais.</p>
<p>Il n'y a pas de kilométrage fixe. Faites mesurer les disques à chaque changement de plaquettes. Entre deux contrôles, dès le premier signe du tableau ci-dessous, faites vérifier les freins.</p>$nz_txt$),
    ('conseil-82-S2_DIAG-1772588500972', '82', 'S2_DIAG', '1dabe698d2f77591f704648779aaacea', '12b99d1f0fcb639e7ebb79f484e6f25d',
     'Diagnostic rapide des disques de frein :',
     $nz_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Vibrations dans le volant ou la pédale au freinage</td><td>Disque déformé, épaisseur devenue irrégulière, moyeu sale ou roulement usé</td><td>Faire contrôler les freins dès les premières vibrations</td></tr><tr><td>Grincement, frottement ou grondement au freinage</td><td>Disque très usé ou déformé, ou plaquettes usées jusqu'au métal</td><td>Faire contrôler les disques et les plaquettes sans attendre</td></tr><tr><td>Freinage plus long</td><td>Disques trop minces ou très usés</td><td>Faire mesurer les disques sans attendre</td></tr><tr><td>Taches bleues ou sombres sur le disque</td><td>Disque qui a trop chauffé : freinages intensifs ou étrier resté serré</td><td>Faire contrôler les disques et l'étrier</td></tr><tr><td>Fissures ou rayures profondes sur le disque</td><td>Trop de chaleur, ou plaquettes usées jusqu'au métal</td><td>Remplacer les deux disques de l'essieu et les plaquettes ; ne pas rouler avec un disque fissuré</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Étrier bloqué ou usure différente entre les deux roues</td><td>Faire contrôler l'étrier avant de monter des disques neufs</td></tr></tbody></table>$nz_txt$),
    ('105', '82', 'S3', '937b1a6610679a0473f6548e8cafaea3', '052544774e46ff7c67de97eb9d0eca65',
     'Comment choisir vos disques de frein :',
     $nz_txt$<p>Les disques doivent être prévus pour la marque et le modèle de votre voiture.</p>

<h4>Critères de choix</h4>
<ul>
  <li><strong>Essieu</strong> — avant ou arrière, avec un disque neuf pour chacune de ses deux roues</li>
  <li><strong>Dimensions</strong> — le diamètre, la hauteur et l'épaisseur demandés pour la voiture</li>
  <li><strong>Type</strong> — plein, ventilé, en deux parties ou avec anneau ABS, selon ce que la voiture demande</li>
  <li><strong>Homologation</strong> — choisissez un disque homologué ECE R90</li>
  <li><strong>Plaquettes</strong> — prévoyez un jeu neuf homologué ECE R90 avec les disques neufs</li>
  <li><strong>Prix</strong> — il dépend du véhicule, de l'essieu, du type de disque et de la marque ; il s'affiche sur la page des <a href="/pieces/disque-de-frein-82.html">disques de frein</a> une fois le véhicule choisi</li>
</ul>

<h4>Types de disque</h4>
<ul>
  <li><strong>Plein</strong> — le modèle simple, sans canaux d'air</li>
  <li><strong>Ventilé</strong> — des canaux d'air dans son épaisseur le refroidissent mieux</li>
  <li><strong>Rainuré</strong> — des rainures sont creusées dans sa surface de freinage</li>
  <li><strong>Percé</strong> — de petits trous traversent sa surface de freinage</li>
  <li><strong>En deux parties</strong> — une piste en fonte sur un centre en aluminium ou en acier, pour un disque plus léger</li>
  <li><strong>Revêtu</strong> — une couche le protège de la rouille</li>
</ul>

<p><a href="/blog-pieces-auto/guide-achat/disque-de-frein">Consulter le guide d'achat des disques de frein</a></p>
<p><a href="/reference-auto/disque-de-frein">Consulter la fiche technique du disque de frein</a></p>$nz_txt$),
    ('108', '82', 'S4_DEPOSE', '4558aa233d8dd0c4032ded9b24c6a08c', '1552170140d8c057555973b9de509565',
     'Démontage des disques de frein :',
     $nz_txt$<p>Une erreur peut rendre les freins totalement inefficaces. Au moindre doute, confiez le travail à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, un crochet pour l'étrier, un repousse-piston, de quoi mesurer l'épaisseur du disque, un comparateur pour vérifier que le disque tourne droit, une clé dynamométrique et les couples de serrage du constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez jamais sur la pédale de frein et ne serrez pas le frein de stationnement. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive. Gardez les disques et les plaquettes à l'abri de l'huile et de la graisse.</p>
<ol>
  <li>Si le frein de stationnement est électrique, mettez d'abord les étriers arrière en position de montage avec l'outil de diagnostic. Selon ATE, l'étrier peut être abîmé sans cela. Sans cet outil, ne touchez pas à l'étrier arrière.</li>
  <li>Garez la voiture sur un sol plat et calez les roues qui restent au sol.</li>
  <li>Desserrez un peu les écrous de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez la roue. Selon Brembo, certaines pièces ont des bords coupants.</li>
  <li>Travaillez un côté à la fois : l'autre côté sert de modèle.</li>
  <li>Débranchez le témoin d'usure, s'il y en a un, avant de sortir l'étrier.</li>
  <li>Retirez doucement le ressort de l'étrier : il est sous tension et peut blesser.</li>
  <li>Démontez l'étrier sans débrancher le flexible. Un circuit ouvert doit être purgé pour en chasser l'air.</li>
  <li>Suspendez aussitôt l'étrier avec un crochet, sans plier ni tendre le flexible. Ne le laissez jamais pendre au flexible, qui peut s'abîmer.</li>
  <li>Sortez les plaquettes et comparez leur usure. Une usure inégale peut venir de l'étrier ou de ses guides : faites-les contrôler avant de monter des pièces neuves.</li>
  <li>Démontez le support de l'étrier s'il empêche de sortir le disque.</li>
  <li>Retirez la vis qui tient le disque, puis sortez le disque.</li>
  <li>Si la rouille colle le disque au moyeu, n'improvisez pas. Suivez la notice de la voiture ou du fabricant du disque, ou allez chez un professionnel.</li>
</ol>$nz_txt$),
    ('109', '82', 'S4_REPOSE', '706fc77d406ccd0f6a9276d1b18f42c6', 'f94caffb58866003c61f776927f1cc52',
     'Remontage des disques de frein : procédure complète',
     $nz_txt$<p>Vérifiez d'abord que les disques neufs sont bien ceux de votre voiture et du bon essieu.</p>
<ol>
  <li>Posez le disque neuf contre l'ancien : même diamètre, même hauteur, même type et même trou central. L'ancien est aminci par l'usure : comparez l'épaisseur du neuf à celle demandée pour la voiture.</li>
  <li>Si l'ancien disque contient un roulement ou porte l'anneau lu par le capteur ABS, vérifiez que le neuf l'a aussi. Protégez cet anneau des chocs. Selon Hella, contrôlez son état avant le montage.</li>
  <li>Nettoyez la face d'appui du moyeu jusqu'au métal. Un reste de rouille ou de saleté fait vibrer les freins.</li>
  <li>Vérifiez que cette face est plane et sans dommage. N'y mettez ni graisse ni autre produit, sauf si la notice le demande.</li>
  <li>Préparez le disque neuf avec le produit indiqué par son fabricant. Un disque nu porte une huile de protection à enlever. Un disque revêtu garde son revêtement.</li>
  <li>Montez le disque sur le moyeu, dans le bon sens si un sens est indiqué. Remplacez sa vis si elle est abîmée, puis serrez-la au couple du constructeur, sans clé à choc.</li>
  <li>Contrôlez avec un comparateur que le disque tourne droit, dans la tolérance du constructeur.</li>
  <li>Regardez le soufflet du piston et le flexible, et vérifiez que l'étrier glisse librement sur ses guides. Remplacez toute pièce déchirée, craquelée ou gonflée. Ne graissez les guides que si la notice le demande, avec la graisse indiquée.</li>
  <li>Remontez le support de l'étrier, s'il a été démonté, au couple du constructeur.</li>
  <li>Ouvrez le réservoir de liquide de frein et surveillez le niveau : il monte quand le piston recule. Retirez un peu de liquide avant qu'il déborde.</li>
  <li>Évitez tout contact de ce liquide avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez tout de suite à grande eau et voyez un médecin. Si du liquide tombe sur la peinture, lavez aussitôt à l'eau : il abîme la peinture.</li>
  <li>Repoussez le piston lentement avec un repousse-piston adapté. À l'arrière, certains pistons se poussent et d'autres se vissent. Selon Brembo, sur un étrier à plusieurs pistons, reculer un piston peut faire sortir les autres : surveillez-les tous.</li>
  <li>Montez des plaquettes neuves, garniture contre le disque. Selon ATE, avec les anciennes, le freinage peut perdre beaucoup d'efficacité. Remplacez aussi des plaquettes tachées d'huile ou de graisse : la voiture peut mal freiner.</li>
  <li>Remontez l'étrier sans tordre ni tendre le flexible. Remplacez les vis autobloquantes par des vis neuves, puis serrez au couple donné par le constructeur, avec une clé dynamométrique.</li>
  <li>Rebranchez le témoin d'usure, s'il y en a un. Remplacez-le s'il est usé ou abîmé.</li>
  <li>Vérifiez que les vis de l'étrier sont en place et serrées, puis refaites tout le travail sur l'autre roue de l'essieu.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les écrous au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses écrous sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Avant de démarrer le moteur, appuyez plusieurs fois sur la pédale jusqu'à ce qu'elle devienne ferme. Selon ATE, sans cela, le premier freinage ne marche pas.</li>
</ol>$nz_txt$),
    ('773', '82', 'S5', '76d1ef1d0e625cd1e3350e898f18e647', 'dde01ee22357cfff9fa3c225d835e39c',
     'Erreurs à éviter avec les disques de frein :',
     $nz_txt$<ol>
  <li><strong>Ne changer qu'un seul disque</strong> — le freinage devient inégal entre les deux roues → remplacer les deux disques de l'essieu</li>
  <li><strong>Garder les anciennes plaquettes</strong> — elles ont pris la forme du disque usé → monter un jeu neuf avec les disques neufs</li>
  <li><strong>Monter le disque sur un moyeu sale</strong> — il tourne de travers et vibre → nettoyer la face d'appui jusqu'au métal</li>
  <li><strong>Serrer les roues trop fort ou à la clé à choc</strong> — le disque peut se déformer et vibrer → finir à la clé dynamométrique, au couple du constructeur</li>
  <li><strong>Laisser pendre l'étrier</strong> — le flexible peut s'abîmer → suspendre l'étrier avec un crochet</li>
  <li><strong>Confondre plein et ventilé, ou avant et arrière</strong> — le disque ne convient pas à la voiture → vérifier l'essieu, le type et les dimensions avant de commander</li>
  <li><strong>Oublier l'anneau ABS</strong> — son capteur n'a plus rien à lire → regarder si l'ancien disque porte cet anneau avant de commander</li>
  <li><strong>Choisir seulement sur le prix</strong> — un disque moins cher peut ne pas convenir à la voiture → vérifier d'abord le véhicule, les dimensions et l'homologation</li>
</ol>$nz_txt$),
    ('774', '82', 'S6', '71af42950c460a041840da8345b0a63c', '66c5c78a091fab41a958c873280dfdd4',
     'Vérifications après remplacement des disques de frein',
     $nz_txt$<p>Faites les premiers contrôles à l'arrêt, avant de reprendre la route.</p><ul><li><b>Pédale</b> : elle peut s'enfoncer aux premiers appuis, le temps que les plaquettes touchent le disque. Elle doit ensuite rester ferme. Si elle reste molle, ne roulez pas et faites contrôler les freins : il peut y avoir une fuite ou de l'air dans le circuit.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. Complétez seulement avec du liquide neuf prévu pour la voiture. Selon Brembo, un mauvais niveau peut faire fuir le liquide et affaiblir le freinage. Si le circuit a été ouvert, faites-le purger avant de rouler. Faites aussi contrôler son état : ce liquide absorbe l'humidité avec le temps et peut perdre en efficacité.</li><li><b>Fuites</b> : regardez l'étrier, les flexibles et les raccords. S'il y a une trace humide, ne roulez pas.</li><li><b>Feux stop</b> : selon Brembo, vérifiez qu'ils s'allument quand vous appuyez sur la pédale. S'ils restent éteints, ne roulez pas.</li><li><b>Frein de stationnement électrique</b> : terminez avec l'outil de diagnostic, par l'opération de serrage des freins.</li><li><b>Premier essai</b> : roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit, sans bruit métallique ni vibration.</li><li><b>Vibrations</b> : vérifiez le serrage des roues et nettoyez de nouveau le moyeu. Si elles continuent, faites contrôler les freins.</li><li><b>Voiture qui tire d'un côté</b> : ne continuez pas à rouler et faites contrôler l'étrier et les disques.</li><li><b>Premières centaines de kilomètres</b> : les freins neufs freinent un peu moins bien au début. Roulez moins vite, gardez plus de distance et évitez les freinages brusques, longs ou répétés : un disque neuf qui chauffe trop s'abîme.</li><li><b>Taches bleues sur le disque</b> : elles montrent qu'il a trop chauffé. Faites contrôler les disques et l'étrier.</li><li><b>Écrous de roue</b> : contrôlez à nouveau leur serrage après les premiers kilomètres, au couple du constructeur.</li></ul>$nz_txt$),
    ('conseil-82-S_GARAGE-1772588500972', '82', 'S_GARAGE', 'e6332a1b9d4e2c10c5978842c3e146d5', '5468db7d8c5a54d4bd3792aac3cd8943',
     'Quand confier le remplacement des disques de frein à un professionnel :',
     $nz_txt$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- le frein de stationnement est électrique et vous n'avez pas l'outil de diagnostic<br>- le disque contient le roulement de roue<br>- le disque reste collé au moyeu<br>- le moyeu est abîmé ou n'est plus plan<br>- l'étrier est bloqué, fuit ou a un soufflet déchiré<br>- le voyant ABS est allumé<br>- la pédale reste molle après le remontage<br>- les vibrations continuent après un nouveau nettoyage du moyeu<br>- vous n'avez pas de clé dynamométrique, ou pas de quoi lever et caler la voiture en sécurité</div>$nz_txt$),
    ('110', '82', 'S7', '7e53114636ee93da63b10244645c3ff0', 'e9a271b6d67f59e9bffd639afc46bce5',
     'Pièces à contrôler et à remplacer avec les disques de frein :',
     $nz_txt$<h3><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></h3>
<p>Changez-les toujours avec les disques : les anciennes ont pris la forme du disque usé. Prenez un jeu homologué ECE R90 pour les deux roues de l'essieu.</p>

<h3><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></h3>
<p>Son piston doit reculer et l'étrier doit glisser sur ses guides. S'il reste serré, il fait chauffer le disque neuf. S'il fuit ou reste bloqué, faites-le réparer ou remplacer avant de rouler.</p>

<h3><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></h3>
<p>Remplacez-le s'il est craquelé, gonflé ou humide. Le circuit doit ensuite être purgé.</p>

<h3><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></h3>
<p>Certains disques portent l'anneau que ce capteur lit. Si le voyant ABS est allumé, faites contrôler le capteur pendant que la roue est démontée.</p>

<h3><a href="/pieces/moyeu-de-roue-653.html">Moyeu de roue</a></h3>
<p>Sa face d'appui doit être propre, plane et sans rouille. Sinon, le disque neuf vibre.</p>

<h3>Liquide de frein</h3>
<p>Il absorbe l'humidité avec le temps et peut perdre en efficacité. Profitez du remplacement des disques pour le faire contrôler. Si le circuit a été ouvert, il doit être purgé.</p>$nz_txt$),
    ('775', '82', 'S8', '124e7c5b6db0772ad81f38314da19738', '5f35126968c42b7c87e03622eeb433e7',
     'Questions fréquentes sur les disques de frein :',
     $nz_txt$<details><summary><b>Comment savoir si les disques de frein sont usés ?</b></summary><p>Il faut mesurer leur épaisseur en plusieurs points et garder la valeur la plus faible. Si elle atteint le minimum gravé sur le disque, il faut les changer. Des vibrations, un bruit au freinage, des fissures ou des rayures profondes demandent aussi un contrôle.</p></details>

<details><summary><b>Quelle est l'épaisseur minimale d'un disque de frein ?</b></summary><p>Elle est gravée en millimètres sur le disque, avec les lettres MIN TH. Elle dépend du disque : aucune valeur ne convient à toutes les voitures.</p></details>

<details><summary><b>Combien de temps durent les disques de frein ?</b></summary><p>Leur durée de vie n'est pas fixe. Elle dépend de la conduite, de la charge et des trajets. Un disque dure souvent le temps de deux jeux de plaquettes, mais son épaisseur et son état passent avant.</p></details>

<details><summary><b>Est-il dangereux de rouler avec des disques usés ?</b></summary><p>Oui. Un disque trop mince chauffe plus et la voiture met plus de temps à s'arrêter. Selon ATE, sous le minimum gravé, il peut casser : ne roulez pas avec.</p></details>

<details><summary><b>Quelle différence entre un disque et une plaquette de frein ?</b></summary><p>Le disque tourne avec la roue. Les plaquettes, tenues par l'étrier, le serrent pour ralentir la voiture. Les deux s'usent, mais les plaquettes se changent plus souvent.</p></details>

<details><summary><b>Quelle différence entre un disque usé et un disque neuf ?</b></summary><p>Le disque usé est plus mince. Il peut aussi être rayé, fissuré ou taché de bleu. L'œil ne suffit pas : c'est la mesure de l'épaisseur qui décide.</p></details>

<details><summary><b>Quel bruit font des disques de frein usés ?</b></summary><p>Un grincement, un frottement ou un grondement sourd au freinage. Des plaquettes usées jusqu'au métal grincent aussi et rayent le disque. Faites contrôler les freins sans attendre.</p></details>

<details><summary><b>Comment savoir si un disque de frein est voilé ?</b></summary><p>Le volant ou la pédale vibre au freinage. Un moyeu sale ou un roulement usé peut donner le même signe. Un garage mesure le défaut avec un comparateur.</p></details>

<details><summary><b>Pourquoi les disques de frein chauffent-ils ?</b></summary><p>Le freinage produit de la chaleur. Une longue descente, des disques trop usés ou un étrier resté serré les font trop chauffer. En descente, utilisez le frein moteur.</p></details>

<details><summary><b>Faut-il changer les disques et les plaquettes ensemble ?</b></summary><p>Avec des disques neufs, oui, toujours. L'inverse n'est pas vrai : des plaquettes neuves peuvent aller sur un disque sans défaut et assez épais.</p></details>

<details><summary><b>Faut-il changer les deux disques en même temps ?</b></summary><p>Oui, toujours les deux disques d'un même essieu. Avec un seul disque neuf, le freinage devient inégal et la voiture peut tirer d'un côté.</p></details>

<details><summary><b>Disque plein ou ventilé, lequel choisir ?</b></summary><p>Celui que votre voiture demande. Le disque ventilé a des canaux d'air qui le refroidissent mieux. Ne montez pas l'un à la place de l'autre.</p></details>

<details><summary><b>Combien coûtent des disques de frein ?</b></summary><p>Le prix dépend du véhicule, de l'essieu, du type de disque et de la marque. Il s'affiche sur la page des <a href="/pieces/disque-de-frein-82.html">disques de frein</a> une fois votre véhicule choisi.</p></details>

<details><summary><b>Peut-on changer ses disques soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, car une erreur touche directement le freinage. Sans l'outillage ou au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Qu'est-ce que la norme ECE R90 pour les disques de frein ?</b></summary><p>C'est une homologation européenne des pièces de freinage de rechange. Choisissez un disque homologué ECE R90 et prévu pour votre voiture.</p></details>$nz_txt$),
    ('111', '82', 'META', '238c6727f2624da1489d3ab53bab3cda', 'f1c2c58617cdd370cf2088246a627969',
     'Consulter aussi nos conseils sur les freins :',
     $nz_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/plaquette-de-frein">Changer les plaquettes de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_disque_de_frein_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 6 FOR UPDATE;

  SELECT count(*) FILTER (WHERE (md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant OR (t.id = '775' AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = '4cd0ac05c5f486caf01e90a47b6b697b'))),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_disque_de_frein_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6 AND p.skp_pg_id = 82;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '464080563533491f5412de81fea7aba6' THEN
    RAISE NOTICE 'mandat NZ disque_de_frein_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_disque_de_frein_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_disque_de_frein_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND (md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant OR (t.id = '775' AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = '4cd0ac05c5f486caf01e90a47b6b697b'));
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_disque_de_frein_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_disque_de_frein_r3)) THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, absentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Disques de frein : quand et comment les changer'::text,
           'meta_description', 'Vibrations, bruit, disque trop mince : quand changer les disques de frein ? Épaisseur minimale, choix, démontage, remontage, contrôles et erreurs à éviter.'::text)
   WHERE p.skp_id = 6 AND p.skp_pg_id = 82
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '55a54008ad1ba589aa210d2629c1df41';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6)
     OR '464080563533491f5412de81fea7aba6' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6) THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$nz_disque_de_frein_r3$;
