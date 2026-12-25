-- =============================================================================
-- Migration : plaquette de frein, texte servi de la page conseils R3 corrigé (mandat NX)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 402, 12 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : gestes de sécurité absents ou dans le désordre, couples de serrage chiffrés, trois
--    épaisseurs minimales différentes, kilométrages et prix à la main, « 2 plaquettes par essieu »,
--    section garage vide, mots anglais, lien vers un article qui n'existe plus (404).
-- TEXTE : l'ancien texte corrigé. Un fait tient par deux éditeurs indépendants (captures RAW de la
--    fiche WIKI) ; une précaution à une seule source est attribuée (« Selon … »).
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. Les 12
--    lignes à l'état d'origine et aucun texte Google : corrigés. Tous déjà corrigés : rien à faire.
--    Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_plaquette_de_frein_texte_corrige_mandat_nx.down.sql, à la main.

DO $nx_plaquette_de_frein_r3$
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
  CREATE TEMP TABLE nx_plaquette_de_frein_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nx_plaquette_de_frein_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('292', '402', 'S1', 'f53ee324e72d620328e014de0ac882f6', 'd38d2066f27231485318a062430b8d3a',
     'Fonction des plaquettes de frein :',
     $nx_txt$<p>La plaquette de frein frotte contre le disque pour ralentir la voiture. C'est l'étrier qui la serre quand vous appuyez sur la pédale.</p>
<p>Elle a deux parties : un support en métal et une garniture, la matière qui s'use à chaque freinage. Certaines plaquettes préviennent quand leur garniture est usée : une languette frotte sur le disque et fait du bruit, ou un capteur allume un voyant au tableau de bord. Toutes les plaquettes n'ont pas ce témoin.</p>$nx_txt$),
    ('294', '402', 'S2', 'acb58e547951990ccda565b8e27290f4', '1ce937365875b21a64ac1c9b0745e45b',
     'Quand changer les plaquettes de frein :',
     $nx_txt$<p>Changez les plaquettes quand il reste moins de 3 mm de garniture. Si le constructeur donne une autre limite, elle passe avant.</p>
<p>Il n'y a pas de kilométrage fixe. Faites contrôler les plaquettes à chaque entretien, et plus souvent en conduite sportive ou en montagne.</p>
<p>Entre deux contrôles, dès le premier signe du tableau ci-dessous, faites vérifier les freins.</p>$nx_txt$),
    ('conseil-402-S2_DIAG-1772763764725', '402', 'S2_DIAG', 'f22f78a067c6923950c28707e9e07c41', 'd4fc7de1b1a4a06a0c394fb4c9d82845',
     'Diagnostic rapide des plaquettes de frein :',
     $nx_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Voyant d'usure allumé au tableau de bord</td><td>Garniture usée jusqu'au capteur</td><td>Remplacer les plaquettes des deux roues de l'essieu</td></tr><tr><td>Grincement ou crissement métallique au freinage</td><td>Garniture usée, ou disque usé ou déformé</td><td>Faire contrôler les plaquettes et les disques sans attendre</td></tr><tr><td>Freinage plus long</td><td>Garniture usée</td><td>Faire contrôler les freins sans attendre</td></tr><tr><td>Pédale molle ou qui s'enfonce plus loin</td><td>Garniture usée, fuite de liquide ou air dans le circuit</td><td>Ne pas rouler et faire contrôler les freins</td></tr><tr><td>Voiture qui tire d'un côté au freinage</td><td>Étrier bloqué ou usure différente entre les deux roues</td><td>Faire contrôler l'étrier avant de monter des plaquettes neuves</td></tr></tbody></table>$nx_txt$),
    ('291', '402', 'S3', 'd0bf08837d77fbf3bfedc181bf9adb79', '92225287687511122dc523a030bb2f2e',
     'Comment choisir vos plaquettes de frein :',
     $nx_txt$<p>Les plaquettes doivent être prévues pour la marque et le modèle de votre voiture.</p>

<h4>Critères de choix</h4>
<ul>
  <li><strong>Essieu</strong> — avant ou arrière, avec un jeu complet pour ses deux roues</li>
  <li><strong>Référence</strong> — celle du constructeur ou son équivalence chez le fabricant des plaquettes</li>
  <li><strong>Homologation</strong> — ECE R90, obligatoire en Europe</li>
  <li><strong>Témoin d'usure</strong> — regardez si votre voiture demande des plaquettes avec un capteur</li>
  <li><strong>Accessoires</strong> — préférez un jeu livré avec ses ressorts et ses clips</li>
  <li><strong>Prix</strong> — il dépend du véhicule, de l'essieu, de la garniture et de la marque ; il s'affiche sur la page des <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> une fois le véhicule choisi</li>
</ul>

<h4>Types de garniture</h4>
<ul>
  <li><strong>Organique</strong> — douce et silencieuse, pour les trajets de tous les jours</li>
  <li><strong>Semi-métallique</strong> — elle supporte mieux la forte chaleur, avec une charge lourde ou une conduite soutenue</li>
  <li><strong>Céramique</strong> — un freinage silencieux et peu de poussière</li>
</ul>

<p><a href="/blog-pieces-auto/guide-achat/plaquette-de-frein">Consulter le guide d'achat des plaquettes de frein</a></p>$nx_txt$),
    ('295', '402', 'S4_DEPOSE', '502389ff2040b569ff673191ed4d9333', 'e42ab4b89636acb0618db20789d39304',
     'Démontage des plaquettes de frein :',
     $nx_txt$<p>Une erreur peut rendre les freins totalement inefficaces. Au moindre doute, confiez le travail à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, un crochet pour l'étrier, un repousse-piston, une clé dynamométrique et les couples de serrage du constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez jamais sur la pédale de frein et ne serrez pas le frein de stationnement. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Si le frein de stationnement est électrique, mettez d'abord les étriers arrière en position de montage avec l'outil de diagnostic. Selon ATE, l'étrier peut être abîmé sans cela. Sans cet outil, ne touchez pas à l'étrier arrière.</li>
  <li>Garez la voiture sur un sol plat et calez les roues qui restent au sol.</li>
  <li>Desserrez un peu les écrous de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez la roue. Selon Brembo, certaines pièces ont des bords coupants.</li>
  <li>Travaillez un côté à la fois : l'autre côté sert de modèle.</li>
  <li>Débranchez le témoin d'usure, s'il y en a un, avant de sortir l'étrier.</li>
  <li>Notez la place et le sens des plaquettes, des ressorts et des clips. Retirez les ressorts doucement : ils sont sous tension et peuvent blesser.</li>
  <li>Démontez les vis de l'étrier sans débrancher le flexible. Un circuit ouvert doit être purgé pour en chasser l'air.</li>
  <li>Suspendez aussitôt l'étrier avec un crochet. Ne le laissez jamais pendre au flexible, qui peut s'abîmer.</li>
  <li>Retirez les anciennes plaquettes et comparez leur usure. Une usure inégale peut venir de l'étrier ou de ses guides : faites-les contrôler avant de monter des plaquettes neuves.</li>
</ol>$nx_txt$),
    ('296', '402', 'S4_REPOSE', 'ba906bbea1398c44caa5bf794b144756', 'efe41537e2642cf85c24fe345c9af354',
     'Remontage des plaquettes de frein : procédure complète',
     $nx_txt$<p>Vérifiez d'abord que les plaquettes neuves sont bien celles de votre voiture et du bon essieu.</p>
<ol>
  <li>Contrôlez les disques. Remplacez les deux disques de l'essieu si l'un d'eux est fissuré, profondément rayé ou plus mince que le minimum gravé dessus. Selon Brembo, des taches sombres ou bleues demandent aussi un remplacement.</li>
  <li>Regardez le soufflet du piston et le flexible, et vérifiez que l'étrier glisse librement sur ses guides. Remplacez toute pièce déchirée, craquelée ou gonflée.</li>
  <li>Nettoyez l'étrier et les portées des plaquettes comme le demande la notice de la pièce.</li>
  <li>Ouvrez le réservoir de liquide de frein et surveillez le niveau : il monte quand le piston recule. Retirez un peu de liquide avant qu'il déborde.</li>
  <li>Évitez tout contact de ce liquide avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez tout de suite à grande eau et voyez un médecin. Si du liquide tombe sur la peinture, lavez aussitôt à l'eau : il abîme la peinture.</li>
  <li>Repoussez le piston lentement avec un repousse-piston. Selon ATE, cet outil évite d'abîmer le piston ou son joint : n'utilisez pas de pince. À l'arrière, certains pistons se poussent et d'autres se vissent. Selon Brembo, sur un étrier à plusieurs pistons, reculer un piston peut faire sortir les autres : surveillez-les tous.</li>
  <li>Montez les ressorts et les clips neufs à la même place que les anciens.</li>
  <li>Montez les plaquettes, garniture contre le disque. Respectez la flèche ou le sens noté au démontage. Elles doivent bouger librement dans leur logement.</li>
  <li>Ne mettez jamais de graisse sur la garniture ni sur le disque : la voiture peut mal freiner. Remplacez les plaquettes tachées. Ailleurs, graissez seulement les points indiqués par le fabricant.</li>
  <li>Remontez l'étrier sans tordre ni tendre le flexible. Remplacez les vis autobloquantes par des vis neuves, puis serrez au couple donné par le constructeur, avec une clé dynamométrique.</li>
  <li>Rebranchez le témoin d'usure, s'il y en a un. Remplacez-le s'il est usé ou abîmé.</li>
  <li>Vérifiez que les vis de l'étrier sont en place et serrées, puis refaites tout le travail sur l'autre roue de l'essieu.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les écrous au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses écrous sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Avant de démarrer le moteur, appuyez plusieurs fois sur la pédale jusqu'à ce qu'elle devienne ferme. Selon ATE, sans cela, le premier freinage ne marche pas.</li>
</ol>$nx_txt$),
    ('083ca3bd-1ba3-454b-988e-c6d25a5c429f', '402', 'S5', 'f01b0c38ec2669c8a96218cdfe8fbc00', '4fdde606ee9df85c44db44694185f8ed',
     'Erreurs à éviter avec les plaquettes de frein :',
     $nx_txt$<ol>
  <li><strong>Ne changer qu'un côté</strong> — selon ATE, le freinage n'est plus équilibré → remplacer les plaquettes des deux roues de l'essieu</li>
  <li><strong>Mélanger deux sortes de plaquettes sur un essieu</strong> — la voiture peut tirer d'un côté au freinage → monter la même marque et le même type des deux côtés, comme le demande ATE</li>
  <li><strong>Commander pour le mauvais essieu</strong> — les plaquettes ne conviennent pas à l'étrier → choisir l'avant ou l'arrière avant de commander</li>
  <li><strong>Monter une plaquette dans le mauvais sens</strong> — bruit, usure plus rapide et freinage moins bon → suivre la flèche ou la position notée au démontage</li>
  <li><strong>Oublier les disques</strong> — des plaquettes neuves sur un disque trop mince ne suffisent pas pour bien freiner → contrôler l'état et l'épaisseur des disques à chaque changement</li>
  <li><strong>Choisir seulement sur le prix</strong> — un jeu moins cher peut ne pas convenir à la voiture → vérifier d'abord le véhicule, l'essieu et l'homologation</li>
  <li><strong>Serrer au hasard</strong> — un mauvais couple peut abîmer les freins → suivre le couple du constructeur</li>
</ol>$nx_txt$),
    ('b0f760c7-7d42-45f4-8148-3b87fdccec48', '402', 'S6', 'ebd946f79e00339af71326a37c69ccee', 'e53757c0b58db9b414228f24c1efab15',
     'Vérifications après remplacement des plaquettes de frein',
     $nx_txt$<p>Faites les premiers contrôles à l'arrêt, avant de reprendre la route.</p><ul><li><b>Pédale</b> : elle doit rester ferme. Si elle est molle ou change sous le pied, ne roulez pas et faites contrôler les freins : il peut y avoir une fuite ou de l'air dans le circuit.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. Complétez seulement avec du liquide neuf prévu pour la voiture. Selon Brembo, un mauvais niveau peut faire fuir le liquide et affaiblir le freinage. Ce liquide absorbe l'humidité avec le temps et peut perdre en efficacité : faites-le contrôler aussi.</li><li><b>Fuites</b> : regardez l'étrier, les flexibles et les raccords. S'il y a une trace humide, ne roulez pas.</li><li><b>Feux stop</b> : selon Brembo, vérifiez qu'ils s'allument quand vous appuyez sur la pédale. S'ils restent éteints, ne roulez pas.</li><li><b>Frein de stationnement électrique</b> : terminez avec l'outil de diagnostic, par l'opération de serrage des freins.</li><li><b>Premier essai</b> : roulez à basse vitesse sur une route dégagée et freinez doucement. Il ne doit y avoir ni bruit métallique ni vibration.</li><li><b>Voiture qui tire d'un côté</b> : ne continuez pas à rouler et faites contrôler l'étrier et les plaquettes.</li><li><b>Premières centaines de kilomètres</b> : les plaquettes neuves freinent un peu moins bien au début. Gardez plus de distance et évitez les freinages brusques.</li><li><b>Écrous de roue</b> : contrôlez à nouveau leur serrage après les premiers kilomètres, au couple du constructeur.</li></ul>$nx_txt$),
    ('conseil-402-S_GARAGE-1772763764726', '402', 'S_GARAGE', '9a6df1958dccf0858a64caffcf26f34b', '91064a9c8a81f205cd5545e8c929ec63',
     'Quand confier le remplacement des plaquettes de frein à un professionnel :',
     $nx_txt$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- le frein de stationnement est électrique et vous n'avez pas l'outil de diagnostic<br>- le piston reste bloqué ou porte de la rouille<br>- l'étrier fuit ou un soufflet est déchiré<br>- la pédale reste molle après le remontage<br>- la voiture tire d'un côté ou les freins font encore du bruit après le remontage<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$nx_txt$),
    ('297', '402', 'S7', '251f3de0135f0449047d27244c67c5da', '99d46565fafde8e6bf12a2433aee3e50',
     'Pièces à contrôler et à remplacer avec les plaquettes de frein :',
     $nx_txt$<h3><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></h3>
<p>Contrôlez-le à chaque changement de plaquettes. Son épaisseur minimale est gravée dessus. S'il faut le remplacer, changez les deux disques de l'essieu.</p>

<h3><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></h3>
<p>Son piston doit reculer et l'étrier doit glisser sur ses guides. S'il reste bloqué, il use les plaquettes neuves plus vite d'un côté.</p>

<h3><a href="/pieces/temoin-d-usure-407.html">Témoin d'usure</a></h3>
<p>Regardez s'il est livré avec le jeu de plaquettes ou s'il faut le commander à part.</p>

<h3><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></h3>
<p>Remplacez-le s'il est craquelé, gonflé ou humide. Le circuit doit ensuite être purgé.</p>

<h3>Liquide de frein</h3>
<p>Il absorbe l'humidité avec le temps. Profitez du remplacement des plaquettes pour le faire contrôler.</p>$nx_txt$),
    ('4213a26a-8aa2-4440-9228-c9b68ea84759', '402', 'S8', 'c6ff7ec7e56365142610444f9bd1e2bb', '93fe8560721a1c0763f24aec81b57209',
     'Questions fréquentes sur les plaquettes de frein :',
     $nx_txt$<details><summary><b>Faut-il changer les 4 plaquettes en même temps ?</b></summary><p>Oui, sur un même essieu : le jeu complet sert aux deux roues, gauche et droite. L'avant et l'arrière peuvent se changer à des moments différents, selon leur usure.</p></details>

<details><summary><b>Combien de temps durent les plaquettes ?</b></summary><p>Leur durée de vie n'est pas fixe. Elle dépend de la conduite, des trajets et de la matière de la garniture. La montagne et les freinages répétés la raccourcissent.</p></details>

<details><summary><b>Quel bruit font des plaquettes usées ?</b></summary><p>Un grincement ou un crissement métallique au freinage. Sur certaines plaquettes, c'est une languette qui frotte sur le disque pour prévenir de l'usure. Faites contrôler les freins sans attendre.</p></details>

<details><summary><b>Est-il dangereux de rouler avec des plaquettes usées ?</b></summary><p>Oui. La voiture met plus de temps à s'arrêter et un accident grave est possible. Les plaquettes usées peuvent aussi rayer ou déformer les disques.</p></details>

<details><summary><b>Quels signes surveiller sans démonter la roue ?</b></summary><p>Un voyant allumé, un bruit métallique, un freinage plus long. Le niveau du liquide de frein baisse aussi un peu quand les plaquettes s'usent ; s'il est très bas, une fuite est possible : faites contrôler les freins tout de suite. Ces signes ne donnent pas l'épaisseur de la garniture.</p></details>

<details><summary><b>Faut-il changer les disques avec les plaquettes ?</b></summary><p>Pas toujours. Un disque assez épais et sans défaut peut rester en place. Sous son épaisseur minimale, il se remplace avec les plaquettes.</p></details>

<details><summary><b>Pourquoi des plaquettes neuves grincent-elles ?</b></summary><p>Des plaquettes ou des accessoires mal montés font du bruit. Un disque usé ou déformé peut aussi grincer. Faites contrôler le montage et les disques.</p></details>

<details><summary><b>Peut-on changer ses plaquettes soi-même ?</b></summary><p>Les fabricants réservent ce travail à une personne qualifiée, car une erreur touche directement le freinage. Sans l'outillage ou au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Qu'est-ce que la norme ECE R90 pour les plaquettes de frein ?</b></summary><p>C'est l'homologation des plaquettes de remplacement. Elle est obligatoire en Europe : choisissez un jeu qui la porte.</p></details>$nx_txt$),
    ('298', '402', 'META', 'c0da5cdfeb940372a45829d92efeec5a', '2d86d22fa7f2df5206138727ba97bf13',
     'Consulter aussi nos conseils sur les freins :',
     $nx_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/disque-de-frein">Changer le disque de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/temoin-d-usure">Changer le témoin d'usure</a></b>.$nx_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 3 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nx_plaquette_de_frein_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3 AND p.skp_pg_id = 402;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '5d0725f4e28020cca8312da3c8e6fe3f' THEN
    RAISE NOTICE 'mandat NX plaquette_de_frein_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nx_plaquette_de_frein_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nx_plaquette_de_frein_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3)) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, absentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Plaquettes de frein : quand et comment les changer'::text,
           'meta_description', 'Voyant allumé, bruit métallique, freinage plus long : quand changer les plaquettes de frein ? Choix, démontage, remontage, contrôles et erreurs à éviter.'::text)
   WHERE p.skp_id = 3 AND p.skp_pg_id = 402
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '55a54008ad1ba589aa210d2629c1df41';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3)
     OR '5d0725f4e28020cca8312da3c8e6fe3f' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$nx_plaquette_de_frein_r3$;
