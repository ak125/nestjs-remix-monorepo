-- =============================================================================
-- Migration : bougie de préchauffage (gamme 243), texte servi de la page conseils R3 corrigé (mandat QM)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 243, 10 lignes (S7 comprise) : titre et texte.
--               La ligne META et les textes Google ont leur migration à part. S2_DIAG, vide, le reste.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : conseil de démontage à chaud, tensions, couples et kilométrages sans deux sources,
--    titres fautifs (« les bougie », « du bougie »), phrase interne (« 4 identifiées »), marques, réponses coupées.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon HELLA »).
-- ORDRE : APRÈS le petit lot de sécurité, qui change la partie S5 ; sinon elle s'arrête.
--    Avant ou après la R1, les textes Google et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, NULL et texte vide distingués.
--    Déjà corrigés : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_bougie_de_prechauffage_texte_corrige_mandat_qm.down.sql, à la main.
--    Il remet S5 comme le lot de sécurité l'a laissée, et les neuf autres parties d'avant ce mandat.

DO $qm_r3_bougie_prechauffage$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2).
  CREATE TEMP TABLE qm_r3_bougie_prechauffage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qm_r3_bougie_prechauffage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('170', '243', 'S1', '1ef14afec05f2ff99725f3cf54ca763d', '4bb69b8817911086842f9f946e4b3423',
     'À quoi sert une bougie de préchauffage ?',
     $qm_txt$<p>La bougie de préchauffage est une petite résistance électrique qui aide un moteur diesel à démarrer à froid. Un diesel n'a pas d'étincelle : c'est l'air très comprimé, donc très chaud, qui enflamme le gazole. Un moteur froid absorbe une partie de cette chaleur. La bougie apporte ce qui manque : son bout peut atteindre 1 000 °C.</p>
<p><strong>Où se trouve-t-elle ?</strong> Elle est vissée dans la culasse, en haut du moteur. Il y en a le plus souvent une par cylindre, et son bout entre dans la chambre de combustion.</p>
<p><strong>Comment se passe le préchauffage ?</strong> Quand vous mettez le contact, le <a href="/blog-pieces-auto/conseils/boitier-de-prechauffage">boîtier de préchauffage</a> alimente les bougies. Un voyant orange en forme de ressort peut s'allumer : attendez alors qu'il s'éteigne avant de démarrer. Son comportement dépend du modèle et de la température, la notice le décrit. L'attente dure en général quelques secondes, et davantage par grand froid.</p>
<p>Sur beaucoup de moteurs, les bougies chauffent encore après le démarrage. Ce post-chauffage réduit les fumées tant que le moteur est froid.</p>
<p>Ne confondez pas bougie diesel et <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougie d'allumage</a> : la seconde produit une étincelle, dans un moteur à essence.</p>$qm_txt$),
    ('172', '243', 'S2', 'b6f5ad7404b545debe38f88a7c614f36', '2b7a8d948594187a4ca606ba7966628a',
     'Quand changer les bougies de préchauffage ?',
     $qm_txt$<p>Faites contrôler les bougies de préchauffage dès que le démarrage à froid devient difficile.</p>
<p><strong>Les signes d'une bougie de préchauffage HS :</strong></p>
<ul>
<li><b>Démarrage</b> : long ou impossible par temps froid, alors que tout va bien moteur chaud.</li>
<li><b>Voyant de préchauffage</b> : il reste allumé ou clignote, moteur chaud ou en roulant. La notice dit ce que cela signifie sur votre voiture.</li>
<li><b>Fumée</b> : blanche ou noire, juste après le démarrage.</li>
<li><b>Ralenti</b> : irrégulier, avec des ratés, pendant les premières minutes.</li>
<li><b>Consommation</b> : elle augmente sans autre raison.</li>
</ul>
<p>En cas de perte de puissance, de fumée anormale qui persiste ou de moteur qui tourne mal, arrêtez-vous en sécurité et faites appel à un professionnel.</p>
<p>Aucun de ces signes ne prouve à lui seul que la bougie est morte. Un démarrage difficile peut aussi venir d'une batterie faible ou du circuit de préchauffage. Si une fumée blanche persiste, faites rechercher son origine, notamment du côté de l'injection. Faites chercher la cause avant d'acheter.</p>
<p><strong>Quelle est la durée de vie d'une bougie de préchauffage ?</strong> Elle dépend du moteur et de l'usage de la voiture. Suivez le carnet d'entretien, et faites contrôler les bougies si le moteur démarre mal.</p>$qm_txt$),
    ('conseil-243-S3-1771439236450', '243', 'S3', 'ab7a76c752b06811d9bc93b065b1f68c', '9b09699ac046924d9f9c2791597c66b7',
     'Comment choisir vos bougies de préchauffage ?',
     $qm_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Moteur</b> : partez de la marque, du modèle, de l'année et de la motorisation exacte. Vérifiez aussi la référence du moteur : les bougies changent d'un diesel à l'autre.</li>
<li><b>Type</b> : métallique ou céramique, avec ou sans post-chauffage. Gardez celui prévu pour votre moteur.</li>
<li><b>Tension</b> : une bougie faite pour une autre tension peut griller.</li>
<li><b>Longueur et filetage</b> : ils doivent être ceux de la bougie d'origine.</li>
<li><b>Nombre</b> : comptez généralement une bougie par cylindre, et prévoyez le jeu complet.</li>
</ul>
<p>Sélectionnez votre véhicule sur la page <a href="/pieces/bougie-de-prechauffage-243.html">bougies de préchauffage</a>, puis vérifiez la référence, le type, la tension et les dimensions sur la fiche du produit.</p>$qm_txt$),
    ('173', '243', 'S4_DEPOSE', '65d65bf0f4ad98852b36c473e05e4e37', '0b8e6e5190bde3c8a0d51e885d3e2852',
     'Démontage des bougies de préchauffage',
     $qm_txt$<p>Le risque principal est de casser une bougie bloquée dans la culasse. La réparation devient alors longue et coûteuse. Sans la notice du moteur, sans clé dynamométrique ou au moindre doute, confiez ce travail à un atelier.</p>
<ol>
<li><strong>Lire la notice</strong> : cherchez la méthode prévue pour votre moteur, la température du moteur au démontage et le couple de serrage. Si elle demande un moteur tiède ou chaud, confiez le démontage à un atelier : le moteur et l'échappement brûlent, et le dégrippant peut prendre feu.</li>
<li><strong>Préparer la voiture</strong> : coupez le contact, retirez la clé et laissez le moteur refroidir complètement.</li>
<li><strong>Débrancher la batterie</strong> : suivez la notice, en commençant par la borne négative. Vous évitez ainsi un court-circuit sur les fils des bougies.</li>
<li><strong>Repérer les bougies</strong> : elles sont vissées dans la culasse, avec un connecteur ou un fil sur chacune. Si des conduites de gazole gênent le passage, n'y touchez pas et confiez la voiture à un atelier. Selon HELLA, une fuite de carburant peut blesser.</li>
<li><strong>Débrancher les connecteurs</strong> : tirez sur le connecteur, jamais sur le fil. Notez la place de chacun.</li>
<li><strong>Nettoyer autour des bougies</strong> : aucune saleté ne doit tomber dans le moteur quand la bougie sort.</li>
<li><strong>Mettre du dégrippant si besoin</strong> : le dégrippant est très inflammable : ne l'utilisez jamais sur une pièce chaude, ni près d'une flamme ou d'une étincelle. Ne chauffez jamais la culasse à la flamme pour débloquer une bougie. Moteur arrêté et froid, mettez du produit à la base de chaque bougie, sans le laisser couler dans les puits. Laissez agir le temps indiqué sur le produit.</li>
<li><strong>Dévisser sans forcer</strong> : si la bougie résiste, arrêtez-vous et confiez le démontage à un atelier. Utilisez une clé à bougie de préchauffage de la bonne taille, sans à-coup. Si la notice donne un couple maximal au dévissage, ne le dépassez jamais.</li>
<li><strong>Vérifier que la bougie sort entière</strong> : si elle casse ou si un morceau manque, ne démarrez pas le moteur et faites appel à un atelier. L'extraction demande un outillage spécial.</li>
<li><strong>Ne pas essayer la bougie démontée</strong> : ne branchez jamais une bougie démontée directement sur une batterie pour l'essayer. Elle peut vous brûler et enflammer les matériaux proches. Laissez-la refroidir avant de la toucher.</li>
<li><strong>Regarder l'ancienne bougie</strong> : un bout gonflé ou fondu peut signaler un autre défaut, comme un injecteur qui goutte ou un boîtier en panne. Faites-le contrôler avant de monter la bougie neuve.</li>
</ol>$qm_txt$),
    ('174', '243', 'S4_REPOSE', '904928e3ecac8eb187d70cf02d209910', '9a48850082978ce9ed86041b89d5e2d6',
     'Remontage des bougies de préchauffage',
     $qm_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p>Travaillez moteur froid, contact coupé, clé retirée et batterie débranchée selon la notice. Le filetage de la culasse est fragile : une bougie de travers ou trop serrée peut l'abîmer.</p>
<ol>
<li><strong>Comparer les bougies</strong> : la neuve doit avoir le même type, la même longueur, le même filetage et la même tension que la bougie prévue pour le moteur.</li>
<li><strong>Contrôler l'alimentation</strong> : regardez l'état des fils et faites contrôler le circuit de préchauffage en atelier. Un boîtier défaillant peut griller les bougies neuves.</li>
<li><strong>Vérifier le logement</strong> : il doit être propre. S'il contient de la calamine, un dépôt noir et dur, ou si son filetage est abîmé, ne montez pas la bougie et faites-le remettre en état par un atelier.</li>
<li><strong>Ne pas graisser d'office</strong> : des fabricants l'interdisent sur leurs bougies. Suivez la notice fournie avec les vôtres.</li>
<li><strong>Visser à la main</strong> : allez ainsi jusqu'à la butée. Si vous sentez une résistance avant, arrêtez sans forcer et faites chercher la cause.</li>
<li><strong>Serrer au couple de la notice</strong> : utilisez une clé dynamométrique. Trop serrée, la bougie ou la culasse s'abîme. Pas assez serrée, elle laisse fuir la compression du moteur.</li>
<li><strong>Rebrancher les connecteurs</strong> : chacun doit être bien enfoncé, sans fil tendu.</li>
<li><strong>Rebrancher la batterie</strong> : suivez la notice, en commençant par la borne positive et en finissant par la négative.</li>
<li><strong>Mettre le contact sans démarrer</strong> : comparez le comportement du voyant de préchauffage avec la notice.</li>
<li><strong>Démarrer dehors</strong> : si le moteur tourne mal ou si une fumée anormale persiste, coupez-le et faites appel à un professionnel. Si le démarrage est difficile, faites contrôler la batterie et le circuit de préchauffage. Si le voyant signale un défaut, faites relever les codes.</li>
</ol>$qm_txt$),
    ('conseil-243-S5-1771439201267', '243', 'S5', '7e0bc32014f03f9c7a560e3525934e27', '27b1f4cd2ce4d1b1803d1a3571da36d3',
     'Erreurs à éviter avec les bougies de préchauffage',
     $qm_txt$<p>Voici les erreurs à éviter pendant le changement :</p>
<ol>
<li><strong>Forcer une bougie bloquée</strong> : elle peut casser dans la culasse. Arrêtez-vous dès qu'elle résiste et confiez le démontage à un atelier. Si elle casse ou si un morceau manque, ne démarrez pas le moteur.</li>
<li><strong>Travailler sur un moteur chaud</strong> : vous risquez de vous brûler, et le dégrippant peut prendre feu. Coupez le contact et laissez refroidir complètement.</li>
<li><strong>Essayer une bougie démontée sur une batterie</strong> : ne la branchez jamais ainsi, son bout peut atteindre 1 000 °C. Elle peut vous brûler et enflammer les matériaux proches. Laissez-la refroidir avant de la toucher.</li>
<li><strong>Acheter sans chercher la cause</strong> : une batterie faible ou un boîtier en panne peut donner les mêmes signes. Faites d'abord contrôler la batterie et les bougies.</li>
<li><strong>Monter une bougie d'une autre tension</strong> : elle peut griller vite. Comparez-la avec la référence prévue.</li>
<li><strong>Oublier le boîtier de préchauffage</strong> : s'il alimente mal les bougies, les neuves peuvent griller. Faites contrôler le circuit de préchauffage en atelier.</li>
<li><strong>Serrer sans mesurer</strong> : prenez une clé dynamométrique et le couple de la notice.</li>
</ol>$qm_txt$),
    ('conseil-243-S6-20260301', '243', 'S6', '6aadff6f5599603020992fad2a51f1a3', '9d2dae51fc2f0b982178621b9a62a73b',
     'Vérifications après le changement des bougies de préchauffage',
     $qm_txt$<p>Faites ces contrôles dehors, loin des portes et des fenêtres, avant de reprendre la route :</p>
<ul>
<li><b>Avant de démarrer</b> : moteur froid et contact coupé, vérifiez que chaque bougie est serrée au couple de la notice et que son connecteur est bien enfoncé. Une bougie mal serrée laisse fuir la compression du moteur.</li>
<li><b>Voyant</b> : vérifiez son comportement dans la notice. S'il signale un défaut, faites contrôler le boîtier et les connecteurs.</li>
<li><b>Démarrage à froid</b> : s'il reste difficile, faites aussi contrôler la batterie et le circuit de préchauffage.</li>
<li><b>Ralenti et fumée</b> : si le moteur tourne mal ou si la fumée persiste, coupez le moteur et ne prenez pas la route. Faites rechercher l'origine, notamment du côté de l'injection.</li>
<li><b>Trajets suivants</b> : si le voyant revient, faites relever les codes défaut. En cas de perte de puissance, de fumée anormale qui persiste ou de moteur qui tourne mal, arrêtez-vous en sécurité et faites appel à un professionnel.</li>
</ul>
<p>Pour le vocabulaire et le rôle de chaque élément, lisez la <a href="/reference-auto/bougie-de-prechauffage">fiche de référence de la bougie de préchauffage</a>.</p>$qm_txt$),
    ('conseil-243-S_GARAGE-1775230044266', '243', 'S_GARAGE', '3f1ab3a132b35ffda44e158b3d407981', '53a4ee3938bd41dac88b48e1170221a2',
     'Quand confier les bougies de préchauffage à un professionnel ?',
     $qm_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- une bougie résiste<br>- une bougie a cassé ou un morceau manque : ne démarrez pas le moteur<br>- le moteur perd de la puissance, fume de façon anormale ou tourne mal : arrêtez-vous en sécurité<br>- la notice demande un moteur tiède ou chaud<br>- des conduites de gazole ou d'autres pièces empêchent d'atteindre les bougies<br>- vous n'avez pas la notice ou la clé dynamométrique<br>- le voyant reste allumé ou clignote avec des bougies neuves</div>$qm_txt$),
    ('conseil-243-S7-1771439201318', '243', 'S7', 'b63f58876f964c9b5776b17e701d2765', '8d404880823aa457b5380ca6257b24f1',
     'Pièces à contrôler avec les bougies de préchauffage',
     $qm_txt$<p>Un démarrage difficile à froid ne vient pas toujours des bougies. Faites aussi contrôler ces pièces :</p>
<ul>
<li><strong><a href="/pieces/boitier-de-prechauffage-1750.html">Boîtier de préchauffage</a></strong> : il alimente les bougies. En panne, il peut les priver de courant ou les griller.</li>
<li><strong><a href="/pieces/batterie-1.html">Batterie</a></strong> : le froid l'affaiblit. Trop faible, elle fait tourner le démarreur trop lentement.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : un injecteur qui goutte peut abîmer le bout des bougies et gêner le démarrage.</li>
<li><strong><a href="/pieces/filtre-a-carburant-9.html">Filtre à carburant</a></strong> : par grand froid, le gazole peut se figer et boucher le filtre. Regardez la date de son dernier changement dans le carnet d'entretien. S'il a une purge, faites vider l'eau selon la notice du constructeur.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : il recharge la batterie. S'il fait mal son travail, elle se vide et le démarreur tourne lentement.</li>
<li><strong><a href="/pieces/sonde-de-refroidissement-830.html">Sonde de refroidissement</a></strong> : elle mesure la température du moteur. Une mesure fausse peut gêner le démarrage à froid.</li>
</ul>$qm_txt$),
    ('conseil-243-S8-1771439236514', '243', 'S8', 'fcadeb1b1a9de9e47b69417cee79580f', 'ef8bb3ba9fc46838a118b40cfd930a25',
     'Questions fréquentes sur les bougies de préchauffage',
     $qm_txt$<details><summary><b>Comment savoir si les bougies de préchauffage sont HS ?</b></summary><p>Le signe le plus courant est un diesel qui démarre mal à froid, puis tourne bien une fois chaud. Une batterie faible, le boîtier de préchauffage ou l'injection peuvent donner le même signe. Les codes défaut orientent la recherche, sans prouver la panne. Faites contrôler les bougies selon la notice avant d'acheter.</p></details>
<details><summary><b>Démarrage difficile à froid : bougies de préchauffage ou autre chose ?</b></summary><p>Ce peut être autre chose. Si le démarreur tourne lentement, faites d'abord contrôler la batterie. S'il tourne normalement, faites contrôler les bougies et leur boîtier, puis le <a href="/blog-pieces-auto/conseils/filtre-a-carburant">filtre à carburant</a> et les <a href="/blog-pieces-auto/conseils/injecteur">injecteurs</a>. Si une fumée persiste, faites rechercher son origine, notamment du côté de l'injection.</p></details>
<details><summary><b>Voyant de préchauffage allumé ou clignotant : que faire ?</b></summary><p>Faites relever les codes défaut par un atelier. Un voyant qui clignote ou reste allumé en roulant peut signaler un défaut de bougie, de boîtier, de câblage ou d'un capteur du moteur : vérifiez son sens dans la notice. En cas de perte de puissance, de fumée anormale qui persiste ou de moteur qui tourne mal, arrêtez-vous en sécurité et faites appel à un professionnel.</p></details>
<details><summary><b>Pourquoi le voyant de préchauffage ne s'allume pas ?</b></summary><p>C'est souvent normal quand le moteur est encore chaud. Le comportement du voyant dépend du modèle et de la température : vérifiez-le dans la notice. S'il devrait s'allumer et reste éteint, l'ampoule ou le relais de préchauffage peut être en panne. Si le démarrage est difficile, faites contrôler la batterie et le circuit de préchauffage.</p></details>
<details><summary><b>Combien de temps dure le préchauffage d'un diesel ?</b></summary><p>Quelques secondes en général. La durée dépend du moteur, de sa température et de celle de l'air : elle s'allonge par grand froid. Si le voyant s'allume, attendez qu'il s'éteigne, comme l'indique la notice.</p></details>
<details><summary><b>Peut-on rouler avec une bougie de préchauffage HS ?</b></summary><p>Le fait que le moteur démarre ne suffit pas pour décider de rouler. Suivez la notice du véhicule. En cas de perte de puissance, de fumée anormale qui persiste ou de moteur qui tourne mal, arrêtez-vous en sécurité et faites appel à un professionnel. Faites changer la bougie sans tarder : une bougie HS peut empêcher le nettoyage automatique du <a href="/blog-pieces-auto/conseils/fap">filtre à particules</a>, qui finit par se boucher. Par grand froid, le moteur peut aussi ne plus démarrer.</p></details>
<details><summary><b>Faut-il changer toutes les bougies de préchauffage en même temps ?</b></summary><p>Oui, c'est préférable. Elles ont le plus souvent le même âge : quand l'une lâche, les autres peuvent suivre. Faites aussi contrôler le circuit de préchauffage en atelier : un boîtier en panne peut griller les bougies neuves.</p></details>
<details><summary><b>Peut-on changer les bougies de préchauffage soi-même ?</b></summary><p>Oui, si vous avez la notice, une clé dynamométrique et si les bougies sont faciles à atteindre. Coupez le contact, retirez la clé, laissez refroidir le moteur et débranchez la batterie selon la notice. Si une bougie résiste, arrêtez-vous sans forcer et confiez le travail à un atelier. Si elle casse ou si un morceau manque, ne démarrez pas le moteur.</p></details>
<details><summary><b>Comment tester une bougie de préchauffage à l'ohmmètre ?</b></summary><p>Laissez la bougie dans le moteur. Ne branchez jamais une bougie démontée directement sur une batterie pour l'essayer. Elle peut vous brûler et enflammer les matériaux proches. Laissez-la refroidir avant de la toucher. Avant la mesure, coupez le contact, retirez la clé, laissez refroidir le moteur et débranchez le connecteur de la bougie. Sur une bougie classique, contrôlez d'abord les cordons et les contacts selon la notice, puis mesurez entre sa borne et la masse du moteur. Un circuit ouvert confirmé indique une coupure. Une faible résistance ne garantit pas que la bougie chauffe correctement. Comparez avec la valeur de la notice.</p></details>$qm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qm_r3_bougie_prechauffage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QM r3_bougie_prechauffage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qm_r3_bougie_prechauffage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qm_r3_bougie_prechauffage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage)) THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage : une autre colonne a changé';
  END IF;
END
$qm_r3_bougie_prechauffage$;
