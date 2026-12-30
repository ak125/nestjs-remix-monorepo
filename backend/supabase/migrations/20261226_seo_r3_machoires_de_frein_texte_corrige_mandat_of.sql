-- =============================================================================
-- Migration : mâchoires de frein, texte servi de la page conseils R3 corrigé (mandat OF)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil, gamme 70, 11 lignes : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               La ligne S7 (id 87) n'est ni lue ni écrite : elle appartient au mandat OB.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : cales, chandelles et consigne de pédale absentes du démontage, kilométrages, crans et
--    cotes sans deux sources, phrases internes, texte Google sans accents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Brembo »).
-- ORDRE : la ligne S3 est acceptée telle qu'elle est avant ou après la migration
--    20261226 du mandat OC (guide d'achat sans lien). Aucun autre état.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_machoires_de_frein_texte_corrige_mandat_of.down.sql, à la main.

DO $of_machoires_r3$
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
  CREATE TEMP TABLE of_machoires_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO of_machoires_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('82', '70', 'S1', 'be48c1469bc0e8876d571196654edd06', NULL, 'a7f1de8ed23d181f2f3276e22551da23',
     'Rôle et fonctionnement des mâchoires de frein :',
     $of_txt$<p>Les mâchoires de frein sont les pièces qui freinent dans un frein à tambour, le plus souvent à l'arrière de la voiture. Quand vous appuyez sur la pédale, le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> les écarte. Leur garniture, la matière qui frotte, appuie contre l'intérieur du <a href="/pieces/tambour-de-frein-123.html">tambour</a>, et la roue ralentit.</p>
<p>Quand vous relâchez la pédale, des ressorts ramènent les mâchoires. Un système de rattrapage les rapproche du tambour quand la garniture s'use. Le <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main</a> peut aussi les écarter pour tenir la voiture à l'arrêt.</p>
<p>Certaines voitures ont des freins à disque à l'arrière et de petites mâchoires réservées au frein de stationnement. D'autres ont un frein de stationnement électrique. Ce sont d'autres montages : suivez la notice du constructeur, pas les étapes de cette page.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/machoires-de-frein">définition des mâchoires de frein</a>.</p>$of_txt$),
    ('84', '70', 'S2', 'd471d315f46ca0bcf25065eb20853d79', NULL, '5e65628c6932ae9a3014e5fbf9e72872',
     'Quand changer les mâchoires de frein :',
     $of_txt$<p>Les mâchoires sont cachées dans le tambour : leur usure ne se voit pas de l'extérieur. Faites-les contrôler au rythme donné par le constructeur, sans attendre une panne.</p>
<p>Elles se changent quand la garniture arrive à la limite donnée par le constructeur. Selon ZF, sous 2 mm de garniture, il faut les remplacer sans délai.</p>
<p>Changez-les aussi quand la garniture est abîmée ou salie par du liquide de frein ou de la graisse. Il faut alors trouver et réparer la fuite avant de monter les neuves.</p>
<p>Un bruit au freinage, une pédale qui descend plus bas, une voiture qui tire d'un côté ou un frein à main moins ferme doivent vous alerter. Selon ATE, des mâchoires usées allongent la distance d'arrêt : faites contrôler les freins sans attendre.</p>$of_txt$),
    ('conseil-70-S2_DIAG-1774724193565', '70', 'S2_DIAG', '9739b21c5053752346605cae07aa1a2b', NULL, '22d2c2513939b3ee91067d5f6c6b860a',
     'Diagnostic rapide des mâchoires de frein :',
     $of_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Frein à main qui ne tient plus, ou levier qui monte plus haut</td><td>Mâchoires usées, câble abîmé ou mauvais réglage</td><td>Faire contrôler les mâchoires, le câble et le réglage</td></tr><tr><td>Bruit métallique à l'arrière au freinage</td><td>Garniture usée ou ressort fatigué</td><td>Faire contrôler les freins sans attendre. Selon ATE, une garniture finie laisse le métal frotter et abîmer le tambour</td></tr><tr><td>Pédale qui descend plus bas</td><td>Écart trop grand entre la garniture et le tambour, ou fuite de liquide</td><td>Faire contrôler les freins. Si la pédale est molle ou s'enfonce, ne pas rouler</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Mâchoire bloquée ou salie, ou usure différente entre les deux roues</td><td>Faire contrôler les deux roues de l'essieu avant de reprendre la route</td></tr><tr><td>Trace de liquide près d'une roue arrière</td><td>Fuite au cylindre de roue, au flexible ou à un raccord</td><td>Ne pas rouler et faire chercher la fuite</td></tr><tr><td>Roue arrière qui se bloque</td><td>Pièce cassée ou bloquée dans le tambour</td><td>Selon ZF, la voiture peut déraper : ne plus rouler et faire contrôler le frein</td></tr><tr><td>Roue arrière qui chauffe, odeur de brûlé</td><td>Mâchoires qui frottent sans arrêt, ou frein à main mal desserré</td><td>Ne pas rouler et faire contrôler le frein. Selon Toyota, ne pas toucher la roue ni les freins juste après avoir roulé</td></tr><tr><td>Tambour rayé, vu au démontage</td><td>Mâchoires usées trop longtemps</td><td>Changer les mâchoires. Remplacer aussi le tambour s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus</td></tr></tbody></table>$of_txt$),
    ('719ddd88-e7e4-414c-8afe-fab7083d89c0', '70', 'S3', '4fd71094a10adf56401b0d33795aa876', '1f08bd05f4df25298bd0af945f98ebdb', '2b0c3e6d00d57a0bfacd236f0928dddf',
     'Comment choisir vos mâchoires de frein :',
     $of_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : les mâchoires doivent être prévues pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Système de frein</b> : votre voiture doit avoir des freins à tambour à l'arrière.</li>
<li><b>Dimensions</b> : le diamètre du tambour et la largeur de la garniture doivent être ceux de votre voiture.</li>
<li><b>Contenu</b> : mâchoires seules, ou kit avec les cylindres de roue et les ressorts.</li>
<li><b>Quantité</b> : il faut des mâchoires pour les deux roues, gauche et droite.</li>
<li><b>Homologation</b> : choisissez des mâchoires homologuées ECE R90, le règlement européen des garnitures de frein de rechange.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>.</p>$of_txt$),
    ('85', '70', 'S4_DEPOSE', '99ed0506ffebc57422806f497042df95', NULL, '37921a62f1f16f77a5e8d8c18c761110',
     'Démontage des mâchoires de frein :',
     $of_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, une clé dynamométrique, les outils pour le tambour et les ressorts, le nettoyant et la graisse demandés par le fabricant. Si le cylindre de roue est à changer, ajoutez le matériel de purge et du liquide de frein neuf du type demandé par le constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein quand un tambour est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Garez la voiture sur un sol plat et stable, puis calez les roues avant. Le frein à main sera relâché : il ne retiendra plus la voiture.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez les roues arrière.</li>
  <li>Vérifiez que les cales tiennent bien, puis relâchez complètement le frein à main.</li>
  <li>Démontez un seul côté à la fois. Selon Brembo, l'autre côté, encore monté, sert de modèle pour le remontage.</li>
  <li>Démontez le tambour sans forcer, avec l'outil et la méthode du constructeur. Sur certaines voitures, il contient le roulement de roue.</li>
  <li>Si le tambour reste bloqué, le système de rattrapage peut retenir les mâchoires. Ramenez-le en position de départ avec la méthode du constructeur, ou appelez un professionnel.</li>
  <li>Regardez le cylindre de roue et les garnitures. S'il y a du liquide ou de la graisse, trouvez la fuite et réparez-la avant le remontage.</li>
  <li>Prenez une photo, puis notez la place des mâchoires, des ressorts et des leviers.</li>
  <li>Démontez les ressorts avec l'outil adapté : ils sont tendus.</li>
  <li>Retirez les mâchoires et décrochez le câble du frein à main, dans l'ordre donné par le fabricant. Contrôlez ce câble et remplacez-le s'il est usé.</li>
  <li>Si le cylindre de roue est à changer, suivez aussi nos <a href="/blog-pieces-auto/conseils/cylindre-de-roue">conseils sur le cylindre de roue</a>. Selon Delphi, ne mettez jamais de pince sur le flexible : écrasé, il peut se boucher ou fuir.</li>
  <li>Nettoyez le support des mâchoires et le tambour avec le produit demandé par le fabricant, sans soulever de poussière.</li>
  <li>Contrôlez le tambour. Remplacez-le s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus. Selon ZF, ne remontez pas non plus un tambour trop proche de ce maximum.</li>
</ol>$of_txt$),
    ('86', '70', 'S4_REPOSE', '2d7364ab40fb627d0028271341e7ca0a', NULL, '0ae07110d0a214240738c0e5a2a7929e',
     'Remontage des mâchoires de frein : procédure complète',
     $of_txt$<p>Ne remontez rien tant qu'une fuite n'est pas réparée. Une garniture salie par du liquide de frein ou de la graisse freine mal : elle se remplace.</p>
<ol>
  <li>Comparez les mâchoires neuves avec les anciennes : forme, largeur de la garniture et trous de fixation. Vérifiez aussi, avec la notice de la pièce, qu'elles conviennent à votre voiture.</li>
  <li>Repérez la place de chaque mâchoire. Sur certaines voitures, les deux mâchoires d'une roue sont différentes, et les inverser peut affaiblir le freinage. Selon Brembo, elles doivent retrouver leur place d'origine.</li>
  <li>Contrôlez les ressorts. Ils perdent de leur force avec le temps : mieux vaut les changer avec les mâchoires.</li>
  <li>Graissez seulement les points indiqués par le fabricant, avec la graisse qu'il demande. Ne mettez jamais de graisse sur les garnitures ni à l'intérieur du tambour. Tenez les garnitures avec des gants propres.</li>
  <li>Raccrochez le câble du frein à main, placez les mâchoires, puis remettez les ressorts dans l'ordre donné par le fabricant.</li>
  <li>Vérifiez que les extrémités des mâchoires sont bien en place. Selon Brembo, un côté se pose sur le cylindre de roue et l'autre sur la butée du support.</li>
  <li>Vérifiez la place de chaque pièce du système de rattrapage. Selon HELLA, sur certaines voitures, une agrafe d'arrêt montée à la verticale peut rendre le freinage trop faible.</li>
  <li>Réglez l'écart entre les mâchoires et le tambour avec la méthode du constructeur.</li>
  <li>Remontez le tambour sans forcer. S'il ne rentre pas, les mâchoires sont trop écartées : réduisez d'abord leur réglage.</li>
  <li>Faites les mêmes gestes sur l'autre roue du même essieu.</li>
  <li>Si le circuit de freinage a été ouvert, purgez-le avec le liquide demandé par le constructeur. Évitez tout contact de ce liquide avec la peau et les yeux.</li>
  <li>Les deux tambours remontés, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme et retrouve sa course normale.</li>
  <li>Réglez le frein à main avec la méthode du constructeur. Une fois le frein relâché, chaque roue doit tourner librement.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Avant de rouler, appuyez encore sur la pédale. Si elle est molle ou si du liquide coule, ne roulez pas et appelez un professionnel.</li>
</ol>$of_txt$),
    ('d503bb8d-9681-4349-b34a-3fc1e8de6f68', '70', 'S5', 'c9192c5129d7eb8f78854053990b977e', NULL, '1f56d182cff4839c7a1981fea916065b',
     'Erreurs à éviter avec les mâchoires de frein :',
     $of_txt$<ol>
  <li><strong>Changer un seul côté</strong> — la voiture peut tirer d'un côté au freinage → changer les mâchoires des deux roues de l'essieu</li>
  <li><strong>Commander sans vérifier les dimensions</strong> — les mâchoires ne vont pas dans le tambour ou frottent tout le temps → vérifier le véhicule, la date et le diamètre du tambour</li>
  <li><strong>Inverser les deux mâchoires d'une roue</strong> — sur certaines voitures, elles sont différentes et le freinage peut être moins bon → noter leur place avant le démontage</li>
  <li><strong>Remettre des ressorts fatigués</strong> — le frein peut faire du bruit et freiner de façon inégale → les changer avec les mâchoires</li>
  <li><strong>Souffler les freins à l'air comprimé</strong> — leur poussière est nocive → mettre un masque et prendre le nettoyant demandé par le fabricant</li>
  <li><strong>Salir les garnitures</strong> — avec de la graisse ou du liquide de frein, la voiture freine mal → garder les mains et les gants propres, et changer les garnitures salies</li>
  <li><strong>Forcer sur le tambour</strong> — des pièces peuvent s'abîmer → revoir d'abord le réglage du système de rattrapage</li>
  <li><strong>Oublier les réglages</strong> — le frein à main peut mal tenir, ou le frein peut frotter tout le temps → régler les mâchoires, puis le frein à main, avec la méthode du constructeur</li>
</ol>$of_txt$),
    ('conseil-70-S_GARAGE-1774724193565', '70', 'S_GARAGE', '84482cd6ed88352b0c261a6489944753', NULL, '3a78e7b905e04d43ae67c69668980c2c',
     'Quand confier le remplacement des mâchoires de frein à un professionnel :',
     $of_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le tambour reste bloqué<br>- une roue arrière s'est bloquée en roulant<br>- le cylindre de roue fuit, ou vous n'avez pas le matériel pour purger le circuit<br>- la pédale reste molle ou descend trop bas après le remontage<br>- le frein de stationnement est électrique, ou ses mâchoires sont dans un disque<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$of_txt$),
    ('90f3e95c-2823-4dac-95df-f4f1ee91714f', '70', 'S6', 'a712ce5a9ea3d3f8a8bfb0744e000e59', NULL, '261a9c9507768bc9c4c62676be5c8d2f',
     'Vérifications après remplacement des mâchoires de frein',
     $of_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p><ul><li><b>Pédale</b> : elle doit être ferme et garder une course normale. Si elle est molle, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li><li><b>Roues arrière</b> : frein à main relâché, elles doivent tourner librement.</li><li><b>Frein à main</b> : il doit tenir la voiture à l'arrêt. Selon Kia, il doit la tenir seul, même dans une pente assez raide. Le nombre de crans prévu est dans la notice du constructeur.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, il peut y avoir une fuite : faites contrôler les freins avant de rouler.</li><li><b>Fuites</b> : regardez autour des cylindres de roue et derrière les roues arrière. S'il y a une trace humide, ne roulez pas.</li><li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Arrêtez-vous et faites contrôler les freins si la pédale devient molle, si la voiture tire d'un côté, si vous entendez un bruit métallique, si le frein à main ne tient pas, si une roue chauffe ou si vous sentez une odeur de brûlé.</li><li><b>Mâchoires neuves</b> : évitez les freinages brusques pendant les premiers trajets et suivez les consignes du fabricant.</li></ul>$of_txt$),
    ('4764e816-5c82-4354-9634-cc2473956d42', '70', 'S8', '011a96501660aa1fc2be0d593afd5f87', NULL, 'eca04d4020c835e2ec228c4850287940',
     'Questions fréquentes sur les mâchoires de frein :',
     $of_txt$<details><summary><b>À quoi servent les mâchoires de frein ?</b></summary><p>Elles ralentissent la roue dans un frein à tambour : leur garniture frotte contre l'intérieur du tambour. Elles servent aussi à tenir la voiture à l'arrêt avec le frein à main.</p></details>

<details><summary><b>Comment savoir si les mâchoires de frein sont usées ?</b></summary><p>Un bruit au freinage, une pédale qui descend plus bas ou un frein à main moins ferme doivent vous alerter. Un même signe peut avoir plusieurs causes : seul un contrôle de la garniture confirme l'usure.</p></details>

<details><summary><b>Quelle est la durée de vie des mâchoires de frein ?</b></summary><p>Aucun nombre de kilomètres ne vaut pour toutes les voitures. C'est l'épaisseur de la garniture qui compte. Faites-la contrôler au rythme donné par le constructeur : la limite est dans la notice du véhicule.</p></details>

<details><summary><b>Quelle différence entre mâchoires et plaquettes de frein ?</b></summary><p>Les mâchoires s'écartent et frottent contre l'intérieur d'un tambour. Les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> serrent un disque. Les unes ne remplacent jamais les autres.</p></details>

<details><summary><b>Mon frein à main ne tient plus : mâchoires ou câble ?</b></summary><p>Les deux sont possibles. Des mâchoires usées peuvent faire monter le levier plus haut. Un câble abîmé peut aussi être en cause. Faites contrôler les mâchoires, le câble et le réglage, et ne comptez pas sur ce frein en attendant.</p></details>

<details><summary><b>Faut-il changer les mâchoires des deux côtés ?</b></summary><p>Oui, toujours sur les deux roues du même essieu. Sinon, la voiture peut tirer d'un côté au freinage.</p></details>

<details><summary><b>Faut-il changer le tambour en même temps que les mâchoires ?</b></summary><p>Cela dépend de son état. Il se remplace s'il est abîmé ou s'il dépasse le diamètre maximal marqué dessus. Pour les autres cas, suivez la notice du constructeur.</p></details>

<details><summary><b>Pourquoi le tambour ne rentre-t-il plus avec des mâchoires neuves ?</b></summary><p>Les garnitures neuves sont plus épaisses que les anciennes. Ne forcez pas : réduisez d'abord le réglage du système de rattrapage, puis refaites le réglage avec la méthode du constructeur.</p></details>

<details><summary><b>D'où vient un claquement après le remontage ?</b></summary><p>Un ressort fatigué ou mal placé peut faire du bruit dans le tambour. Ne roulez pas ainsi : démontez de nouveau le tambour et vérifiez la place des ressorts et des mâchoires, ou faites contrôler le frein.</p></details>

<details><summary><b>Quel est le prix des mâchoires de frein ?</b></summary><p>Il dépend du véhicule, de la marque et du contenu de la boîte : mâchoires seules ou kit. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné.</p></details>$of_txt$),
    ('3e9fa1e8-8373-4551-8750-bb804ff89e1b', '70', 'META', '8f1fa2b776257c3e1237970218da42ec', NULL, '30a38587e96a432b5ad15b576c56c238',
     'Consulter aussi nos conseils sur le frein arrière :',
     $of_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/tambour-de-frein">Changer le tambour de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cable-de-frein-a-main">Changer le câble de frein à main</a></b>.$of_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM of_machoires_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 87 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM of_machoires_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87 AND p.skp_pg_id = 70;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '9dbb68e097405e429fbe627053b366eb' THEN
    RAISE NOTICE 'mandat OF machoires_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '26b1db44d39bf585f735ecc731d8cb46' THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '26b1db44d39bf585f735ecc731d8cb46' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM of_machoires_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM of_machoires_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM of_machoires_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM of_machoires_r3)) THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Mâchoires de frein usées : signes, remplacement, réglage'::text,
           'meta_description', 'Bruit au freinage, frein à main qui tient mal : reconnaître des mâchoires de frein usées, les changer des deux côtés et régler le frein à main.'::text)
   WHERE p.skp_id = 87 AND p.skp_pg_id = 70
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '26b1db44d39bf585f735ecc731d8cb46';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87)
     OR '9dbb68e097405e429fbe627053b366eb' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87) THEN
    RAISE EXCEPTION 'mandat OF machoires_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$of_machoires_r3$;
