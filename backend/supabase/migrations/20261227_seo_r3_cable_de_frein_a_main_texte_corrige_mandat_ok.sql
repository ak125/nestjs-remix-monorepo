-- =============================================================================
-- Migration : câble de frein à main, texte servi de la page conseils R3 corrigé (mandat OK)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 124, 11 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : nombres de crans qui se contredisent, essai du frein à main en roulant, cales absentes,
--    couples et kilométrages sans deux sources, réponses qui renvoient à une autre partie,
--    pièces citées sans raison, titre et description Google sans accents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Kia »).
-- ORDRE : seule, avant ou après la R1 et le grand titre. La ligne S2_DIAG, vide, n'est pas touchée.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_cable_de_frein_a_main_texte_corrige_mandat_ok.down.sql, à la main.

DO $ok_r3_cable_de_frein_a_main$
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
  CREATE TEMP TABLE ok_r3_cable_de_frein_a_main (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ok_r3_cable_de_frein_a_main (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('125', '124', 'S1', 'e4ce8bdebf8ac1591cd668605862c091', '13653a84f0803c10f548e0714bf663bc',
     'Rôle et fonctionnement du câble de frein à main :',
     $ok_txt$<p>Le câble de frein à main est un câble en acier, glissé dans une gaine, qui relie le levier aux freins arrière. Il sert à tenir la voiture à l'arrêt : quand vous tirez le levier, il serre ces freins. Quand vous le baissez, il les relâche.</p>
<p><b>Où se trouve-t-il ?</b> Il part du levier, dans l'habitacle, passe sous le plancher et rejoint les roues arrière. Le schéma du frein à main tient en trois parties : le levier, le câble, puis les freins arrière. Selon la voiture, il y a un seul câble, un câble pour chaque roue, ou un câble principal qui tire ceux des roues.</p>
<p>Avec des freins à tambour, le câble écarte les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a> contre le <a href="/pieces/tambour-de-frein-123.html">tambour</a>. Avec des freins à disque, il tire le plus souvent un levier placé sur l'<a href="/pieces/etrier-de-frein-78.html">étrier</a> arrière. Certaines voitures à disques ont plutôt de petites mâchoires réservées au frein de stationnement.</p>
<p>Avec un frein de stationnement électrique, un moteur serre les freins. Il n'y a en général pas de câble à changer : vérifiez la notice de la voiture.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/cable-de-frein-a-main">définition du câble de frein à main</a>.</p>$ok_txt$),
    ('127', '124', 'S2', '65fc19f49d8c9d794dd8358c6645ecc0', '86998c405e2e0e3f1de6153051c6426e',
     'Quand changer le câble de frein à main :',
     $ok_txt$<p>Un câble de frein à main se change dès qu'il est rouillé, effiloché, bloqué ou cassé. Si vous attendez, le frein peut lâcher à l'arrêt ou rester serré en roulant : il chauffe alors et s'abîme.</p>
<p>Un frein à main défectueux ne vient pas toujours du câble. Des freins arrière usés ou mal réglés donnent les mêmes signes : faites tout contrôler avant d'acheter.</p>
<table>
<thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Frein à main qui ne tient plus en côte, ou levier qui monte plus haut</td><td>Câble détendu ou abîmé, ou freins arrière usés</td><td>Faire contrôler les freins arrière, puis le câble et son réglage. Si le réglage ne suffit plus, changer le câble</td></tr>
<tr><td>Voiture qui bouge alors que le frein à main est serré</td><td>Câble cassé, décroché ou bloqué, ou frein arrière en panne</td><td>Engager une vitesse ou la position P, puis caler les roues. Faire contrôler les câbles des deux côtés</td></tr>
<tr><td>Levier mou, sans résistance</td><td>Câble cassé ou décroché</td><td>Ne pas rouler avant la réparation. En attendant, garer la voiture sur un sol plat, engager une vitesse ou la position P, et caler les roues</td></tr>
<tr><td>Levier dur, ou frein à main bloqué</td><td>Câble grippé dans sa gaine par la rouille, la saleté ou le gel</td><td>Ne pas rouler si une roue reste freinée. Faire contrôler le câble et sa gaine</td></tr>
<tr><td>Câble effiloché ou rouillé, gaine abîmée</td><td>L'eau et la saleté entrent dans la gaine : le câble rouille et coulisse mal</td><td>Changer le câble sans attendre qu'il casse</td></tr>
<tr><td>Bruit de frottement ou roue arrière qui chauffe, frein à main desserré</td><td>Câble bloqué ou frein arrière qui reste serré</td><td>S'arrêter et faire contrôler le frein. Selon Toyota, ne pas toucher la roue ni les freins juste après avoir roulé</td></tr>
</tbody>
</table>$ok_txt$),
    ('c3e080aa-cb99-4e41-97a2-cae9ba59ef89', '124', 'S3', 'b4ff2bc1934fa69367de2bd156395e94', '96ed1191c4bcd36f42f286d1c10c3a3d',
     'Comment choisir votre câble de frein à main :',
     $ok_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : le câble doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Place du câble</b> : gauche, droit ou principal. Repérez le câble abîmé avant de commander.</li>
<li><b>Frein arrière</b> : à tambour ou à disque. L'attache du câble n'est pas la même.</li>
<li><b>Longueur</b> : elle doit être la même que celle du câble d'origine.</li>
<li><b>Embouts</b> : comparez les deux bouts et les attaches de la gaine avec ceux de l'ancien câble.</li>
<li><b>Frein électrique</b> : vérifiez dans la notice que votre voiture a bien un câble.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main</a>.</p>$ok_txt$),
    ('128', '124', 'S4_DEPOSE', '6293f9bc2c403a7eb86d45a8fb906222', '79630083ad46a5c81f309d50f50834f2',
     'Démontage du câble de frein à main :',
     $ok_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, une clé dynamométrique, les clés adaptées à l'écrou de réglage et aux fixations, une pince, des attaches neuves si besoin, la graisse et le nettoyant demandés par le fabricant.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein et ne tirez pas le frein à main tant qu'un frein est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas. Selon Kia, l'échappement brûle aussi juste après l'arrêt du moteur.</li>
  <li>Garez la voiture sur un sol plat et stable, puis calez les roues avant. Le frein à main sera relâché : il ne retiendra plus la voiture.</li>
  <li>Desserrez un peu les vis des roues arrière.</li>
  <li>Vérifiez que les cales tiennent bien, puis relâchez complètement le frein à main.</li>
  <li>Démontez le cache du levier, puis desserrez l'écrou de réglage pour détendre le câble avant de le décrocher. Sur certaines voitures, cet écrou est sous le plancher : attendez alors que la voiture soit sur les chandelles.</li>
  <li>Levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez les roues arrière.</li>
  <li>Démontez les protections placées sous la voiture, et l'échappement si le constructeur le demande.</li>
  <li>Prenez une photo, puis notez le passage du câble, son côté et la place de chaque attache.</li>
  <li>Avec des freins à disque, décrochez le câble du levier de l'étrier. Il n'est pas toujours nécessaire de démonter l'étrier. Nos <a href="/blog-pieces-auto/conseils/etrier-de-frein">conseils sur l'étrier de frein</a> aident à le contrôler.</li>
  <li>Avec des freins à tambour, démontez un seul côté à la fois. Retirez le tambour sans forcer, puis décrochez le câble des mâchoires. Nos <a href="/blog-pieces-auto/conseils/machoires-de-frein">conseils sur les mâchoires de frein</a> détaillent ce travail.</li>
  <li>Décrochez le câble du levier ou du câble principal.</li>
  <li>Retirez les attaches sous la voiture, puis sortez le câble sans le tirer de force.</li>
  <li>Contrôlez les mâchoires. Remplacez-les si elles sont usées ou abîmées. Selon ZF, sous 2 mm de garniture, il faut les remplacer sans délai.</li>
  <li>Contrôlez le tambour ou l'étrier. Un tambour abîmé ou trop usé, ou un étrier bloqué, se change avant de monter le câble neuf.</li>
</ol>$ok_txt$),
    ('129', '124', 'S4_REPOSE', 'a89109ca15b0f6837d1d7073dd57d27a', 'b2dea44b42fffd23a9c34af146ea37ec',
     'Remontage du câble de frein à main : procédure complète',
     $ok_txt$<p>Réparez d'abord les freins arrière si une pièce est usée ou bloquée. Un câble neuf ne se règle bien que si tout le reste fonctionne.</p>
<ol>
  <li>Comparez le câble neuf avec l'ancien : longueur, embouts, gaine et attaches. S'il est différent, ne le montez pas.</li>
  <li>Vérifiez le système de rattrapage des mâchoires ou des étriers arrière. Il doit bouger librement et être remis en position de départ avec la méthode du constructeur.</li>
  <li>Graissez seulement les points d'articulation prévus, avec la graisse demandée par le constructeur. Ne mettez jamais de graisse sur les garnitures, le tambour ou le disque.</li>
  <li>Passez le câble au même endroit que l'ancien, sans le plier ni le tordre. Ne le forcez pas dans ses guides.</li>
  <li>Gardez le câble loin de l'échappement et des pièces qui bougent : roue, transmission et suspension.</li>
  <li>Remettez toutes les attaches et remplacez celles qui sont cassées.</li>
  <li>Accrochez le câble côté roue, au levier de l'étrier ou aux mâchoires. L'embout doit être bien en place.</li>
  <li>Avec des freins à tambour, remettez les mâchoires dans leur sens d'origine, puis les ressorts dans l'ordre donné par le fabricant.</li>
  <li>Remontez le tambour sans forcer. S'il ne rentre pas, réduisez d'abord le réglage des mâchoires.</li>
  <li>Accrochez le câble côté levier et serrez l'écrou à la main, sans tendre le câble.</li>
  <li>Une fois tous les freins remontés, appuyez plusieurs fois sur la pédale. Elle doit être ferme.</li>
  <li>Réglez dans l'ordre demandé par le constructeur : les freins arrière d'abord, le câble ensuite.</li>
  <li>Tirez et relâchez plusieurs fois le levier, puis contrôlez de nouveau le réglage. Le nombre de crans prévu est dans la notice.</li>
  <li>Relâchez le frein à main : chaque roue arrière doit tourner librement. Si elle frotte, le câble est trop tendu ou un frein reste serré.</li>
  <li>Bloquez l'écrou de réglage comme le demande le constructeur, puis remontez les protections et le cache du levier.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
</ol>$ok_txt$),
    ('9eb3ac73-c205-4ea5-8bd6-74bdb5e9c2ca', '124', 'S5', 'e8d8d352e096b9abe52bbb647dbfed72', 'b83d31fe78887f2b5544fe448b63f918',
     'Erreurs à éviter avec le câble de frein à main :',
     $ok_txt$<ol>
  <li><strong>Confondre le câble gauche et le câble droit</strong> — la longueur ou les attaches peuvent ne pas convenir → repérer le côté avant le démontage et comparer les deux câbles</li>
  <li><strong>Décrocher le câble sans le détendre</strong> — il est encore tendu quand vous le retirez → desserrer d'abord l'écrou de réglage</li>
  <li><strong>Forcer ou plier le câble dans ses guides</strong> — il coulisse mal et s'abîme → suivre le passage d'origine, sans pli ni torsion</li>
  <li><strong>Laisser le câble frotter ou toucher l'échappement</strong> — la gaine s'use, l'eau entre et le câble rouille → remettre toutes les attaches et remplacer celles qui sont cassées</li>
  <li><strong>Régler le câble avant les freins arrière</strong> — le réglage est faux et le frein à main tient mal → contrôler et régler les freins, puis le câble</li>
  <li><strong>Trop tendre le câble</strong> — les freins arrière restent serrés, chauffent et s'abîment → vérifier que les roues tournent librement, frein à main relâché</li>
  <li><strong>Laisser le câble trop lâche</strong> — le levier monte haut et la voiture peut bouger à l'arrêt → reprendre le réglage avec la méthode du constructeur</li>
  <li><strong>Oublier le système de rattrapage</strong> — s'il est bloqué, le câble neuf ne règle pas le problème → vérifier qu'il bouge librement avant le remontage</li>
  <li><strong>Oublier l'autre câble</strong> — il peut être rouillé ou effiloché lui aussi → contrôler les deux côtés et changer tout câble abîmé</li>
  <li><strong>Mal serrer l'écrou de réglage</strong> — le réglage peut se perdre → suivre le serrage donné par le constructeur</li>
  <li><strong>Essayer le frein à main en roulant</strong> — selon Kia, vous pouvez perdre d'un coup le contrôle de la voiture → faire l'essai à l'arrêt, d'abord sur un sol plat, puis en pente</li>
</ol>$ok_txt$),
    ('conseil-124-S_GARAGE-1775229926415', '124', 'S_GARAGE', '38d5f6368aa810a455f71dc3c58b7616', 'f68fbc3d61049a1bf1b33949d0973588',
     'Quand confier le remplacement du câble de frein à main à un professionnel :',
     $ok_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas de quoi lever et caler la voiture en sécurité<br>- vous n'avez jamais ouvert un frein à tambour ou un frein à disque<br>- le frein de stationnement est électrique<br>- l'échappement doit être démonté<br>- le tambour ou une fixation reste bloqué<br>- un étrier arrière est grippé<br>- vous n'avez pas la méthode de réglage du constructeur<br>- le frein à main tient mal ou une roue frotte après le réglage</div>$ok_txt$),
    ('a4c520af-c131-43c7-b0ad-49a9b6aeff48', '124', 'S6', '75465043c543a4bb40db6845e13fbaa5', 'b621386c740bef3bfc173dc2c7794c4a',
     'Vérifications après remplacement du câble de frein à main',
     $ok_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale de frein</b> : elle doit être ferme et le rester.</li>
<li><b>Levier</b> : le frein doit serrer au nombre de crans prévu par la notice. Ce nombre change d'une voiture à l'autre.</li>
<li><b>Embouts</b> : ils doivent être bien en place des deux côtés, au levier et aux freins.</li>
<li><b>Passage du câble</b> : il ne doit toucher ni l'échappement, ni la transmission, ni la suspension.</li>
<li><b>Roues arrière</b> : frein à main relâché, elles doivent tourner librement.</li>
<li><b>Témoin de frein</b> : il s'allume quand le frein à main est serré et s'éteint quand il est relâché.</li>
<li><b>Essai en pente</b> : commencez sur un sol plat, puis sur une pente légère et dégagée. Gardez le pied prêt à freiner. La voiture doit rester immobile.</li>
<li><b>Premier trajet</b> : roulez à basse vitesse et freinez doucement. La voiture doit freiner droit.</li>
<li><b>Les jours suivants</b> : si le levier monte plus haut, faites reprendre le réglage.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous et faites contrôler les freins si une roue chauffe, si vous entendez un frottement métallique, si le levier devient mou ou si le frein à main ne tient pas.</li>
</ul>$ok_txt$),
    ('130', '124', 'S7', '422f5fdede2954b21377da79e4024ee4', '20d1591088105c73f13668b1968beedb',
     'Pièces à contrôler et à remplacer avec le câble de frein à main',
     $ok_txt$<p>Le câble agit sur les freins arrière : contrôlez ces pièces avant de le régler.</p>
<ul>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Avec des freins à tambour, c'est le câble qui les écarte. Remplacez-les sur les deux roues si elles sont usées ou abîmées.</li>
<li><strong><a href="/pieces/tambour-de-frein-123.html">Tambour de frein</a></strong> : Les mâchoires appuient dessus. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus.</li>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong> : Avec des freins à disque, le câble tire souvent son levier. S'il est bloqué, le frein à main tient mal ou reste serré.</li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong> : Si les mâchoires sont aussi à changer, il peut réunir plusieurs pièces du frein à tambour. Vérifiez la liste avant l'achat.</li>
</ul>$ok_txt$),
    ('5e0e2050-589c-4e4e-ada5-df2ad3acfbb1', '124', 'S8', 'dd877151907961131ace6a50b456ca63', '74fbb001a54b37bfa570c98e6f235bbe',
     'Questions fréquentes sur le câble de frein à main :',
     $ok_txt$<details><summary><b>Comment savoir si le câble de frein à main est usé ?</b></summary><p>Il est à changer s'il est rouillé, effiloché, cassé ou s'il coulisse mal dans sa gaine. Un levier qui monte plus haut, une voiture mal tenue en pente ou une roue arrière qui chauffe doivent vous alerter.</p></details>

<details><summary><b>Frein à main qui ne serre plus : est-ce le câble ou les freins ?</b></summary><p>Les deux sont possibles. Il faut contrôler les freins arrière, puis le câble. Un câble de frein à main détendu se règle, un câble abîmé se change.</p></details>

<details><summary><b>Que faire si le frein à main lâche sur un parking ?</b></summary><p>Engagez une vitesse ou la position P, puis calez les roues. Ne comptez plus sur le frein à main : faites contrôler le câble et les freins arrière avant de reprendre la route.</p></details>

<details><summary><b>Peut-on rouler avec un câble de frein à main cassé ?</b></summary><p>Non, faites-le réparer avant de rouler. La loi demande deux commandes de frein séparées et des freins capables de tenir la voiture à l'arrêt. Un câble bloqué peut aussi garder un frein serré et le faire chauffer.</p></details>

<details><summary><b>Le frein à main bloque quelles roues ?</b></summary><p>Les roues arrière sur la plupart des voitures. Le câble part du levier et serre les mâchoires ou les étriers arrière.</p></details>

<details><summary><b>Faut-il changer les deux câbles de frein à main ?</b></summary><p>Contrôlez toujours les deux, et changez chaque câble rouillé, effiloché ou bloqué. Il faut ensuite reprendre le réglage du frein à main.</p></details>

<details><summary><b>Faut-il changer autre chose en même temps que le câble ?</b></summary><p>Oui, si les mâchoires, le tambour ou un étrier arrière sont usés ou abîmés. Un câble neuf ne suffit pas quand le frein lui-même fonctionne mal.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé le câble ?</b></summary><p>Non, si seul le câble est changé : le circuit de liquide de frein reste fermé. La purge devient obligatoire si vous avez débranché une conduite ou un flexible.</p></details>

<details><summary><b>Combien de crans pour un frein à main bien réglé ?</b></summary><p>Le bon nombre est dans la notice de votre voiture : il change d'un modèle à l'autre. Si le levier monte plus haut qu'avant, faites contrôler les freins et le réglage.</p></details>

<details><summary><b>Quel bruit du frein à main doit alerter ?</b></summary><p>Un grincement fort ou un frottement métallique : un câble ou un frein arrière peut être bloqué. Le léger cliquetis du levier, cran après cran, est normal.</p></details>

<details><summary><b>Un câble de frein à main abîmé est-il refusé au contrôle technique ?</b></summary><p>Oui, il peut l'être. Un câble effiloché ou très rouillé est classé comme défaillance majeure, et un câble cassé peut être classé comme défaillance critique. Il faut alors réparer et passer une contre-visite.</p></details>

<details><summary><b>Peut-on changer un câble de frein à main soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, bien équipée pour lever la voiture et régler les freins. Au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Quel est le prix d'un câble de frein à main ?</b></summary><p>Il dépend du véhicule, du type de câble et de la marque. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre et le réglage s'ajoutent.</p></details>$ok_txt$),
    ('2c7231df-8ccc-4af0-9922-8cda8c18a302', '124', 'META', '8f56778da11dbd7602e37aa2b03c44e3', '27c59fcb06870361b1297f5d507206fb',
     'Consulter aussi nos conseils sur le frein arrière :',
     $ok_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/machoires-de-frein">Changer les mâchoires de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/tambour-de-frein">Changer le tambour de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.$ok_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 203 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ok_r3_cable_de_frein_a_main t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203 AND p.skp_pg_id = 124;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '4aa0ef736cfdd1a15fd63e167626984a' THEN
    RAISE NOTICE 'mandat OK r3_cable_de_frein_a_main : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '21aaee4117f1114839ef54d2b9a5065c' THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '21aaee4117f1114839ef54d2b9a5065c' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ok_r3_cable_de_frein_a_main t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ok_r3_cable_de_frein_a_main t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main)) THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Câble de frein à main : symptômes, changement et réglage'::text,
           'meta_description', 'Frein à main qui ne serre plus, levier trop haut, roue qui chauffe : reconnaître un câble abîmé, le changer et régler le frein à main.'::text)
   WHERE p.skp_id = 203 AND p.skp_pg_id = 124
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '21aaee4117f1114839ef54d2b9a5065c';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203)
     OR '4aa0ef736cfdd1a15fd63e167626984a' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203) THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$ok_r3_cable_de_frein_a_main$;
