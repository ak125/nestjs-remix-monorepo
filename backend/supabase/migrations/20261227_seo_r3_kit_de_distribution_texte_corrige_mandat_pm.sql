-- =============================================================================
-- Migration : kit de distribution (gamme 307), texte servi de la page conseils R3 corrigé (mandat PM)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 307, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne vide S2_DIAG et la ligne META ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : kilométrages, durées, couples, températures et tensions chiffrés sans deux sources, codes de panne,
--    liens internes affichés en clair, phrase interne (« 3 identifiées »), tests risqués moteur tournant,
--    questions coupées, titres mal accordés.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_kit_de_distribution_texte_corrige_mandat_pm.down.sql, à la main.

DO $oo_kit_distribution_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_kit_distribution_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_kit_distribution_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('239', '307', 'S1', '54693013ccf84701563516faef3adec4', 'c5659cd055e4330d8713cdeee24bd3f8',
     'Rôle et contenu du kit de distribution :',
     $pm_txt$<p>Le <b>kit de distribution</b> réunit la courroie de distribution et les galets qui la tendent et la guident. Il sert à changer ces pièces ensemble, car elles s'usent en même temps.</p>
<p>La courroie de distribution est dentée. Elle relie le vilebrequin à l'arbre à cames : les soupapes s'ouvrent et se ferment ainsi au bon moment par rapport aux pistons. Sur certains moteurs diesel, elle entraîne aussi la pompe à injection.</p>
<p><b>Que contient un kit de distribution ?</b> Son contenu change selon le moteur et le fabricant :</p>
<ul>
<li><b><a href="/blog-pieces-auto/conseils/courroie-de-distribution">La courroie de distribution</a></b> : elle fait tourner l'arbre à cames au rythme du vilebrequin.</li>
<li><b>Le galet tendeur</b> : il garde la courroie à la bonne tension. Il est automatique ou se règle à la main.</li>
<li><b>Le ou les galets enrouleurs</b> : ils guident la courroie sur son trajet.</li>
<li><b><a href="/blog-pieces-auto/conseils/pompe-a-eau">La pompe à eau</a></b> : elle est dans certains kits seulement. Elle fait circuler le liquide de refroidissement. Sur beaucoup de moteurs, la courroie de distribution la fait tourner.</li>
<li><b>Les vis, écrous et joints</b> : ils sont fournis avec certains kits.</li>
</ul>
<p><b>Où se trouve la distribution sur une voiture ?</b> Elle se trouve sur un côté du moteur, derrière des carters de protection et derrière la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>. Il faut démonter plusieurs pièces pour la voir.</p>
<p><b>Que se passe-t-il si la courroie casse ou saute des dents ?</b> Le moteur s'arrête ou tourne mal. Sur beaucoup de moteurs, les pistons peuvent alors toucher les soupapes et les abîmer.</p>
<p>Certains moteurs ont une chaîne de distribution à la place de la courroie : ce kit ne leur convient pas.</p>$pm_txt$),
    ('241', '307', 'S2', 'c01a53c12da301df50ad27ce6d3293fe', '22c3637803e66961b31c297e2e9dd887',
     'Quand changer le kit de distribution :',
     $pm_txt$<p>Changez le kit de distribution au plus tard au kilométrage ou à la durée indiqués dans le carnet d'entretien, au premier des deux atteint. La courroie vieillit même si la voiture roule peu, et son usure ne se voit pas toujours.</p>
<p>Faites contrôler la distribution plus tôt si vous remarquez l'un de ces signes :</p>
<ul>
<li><b>Bruit du côté de la distribution</b> : un sifflement, un grincement ou un claquement peut venir d'un galet, de la pompe à eau ou d'une courroie mal tendue.</li>
<li><b>Trace d'huile ou de liquide de refroidissement</b> : ces liquides abîment une courroie sèche. Il faut réparer la fuite et changer la courroie touchée.</li>
<li><b>Courroie fissurée, effilochée ou dents abîmées</b> : elle peut casser à tout moment.</li>
<li><b>Démarrage difficile, ralenti instable, perte de puissance ou voyant moteur allumé</b> : la distribution peut être décalée. D'autres pannes donnent les mêmes signes : faites contrôler la voiture avant de changer des pièces.</li>
<li><b>Voiture d'occasion sans preuve du dernier changement</b> : demandez la facture ou le carnet. Sans preuve, faites contrôler la distribution par un professionnel.</li>
</ul>
<p><b>Si la courroie a cassé ou sauté des dents</b>, allumez les feux de détresse et garez-vous à l'abri. La pédale de frein peut devenir dure : appuyez plus fort. Une fois la voiture arrêtée, coupez le contact. Ne redémarrez pas, même pour un essai : vous pourriez aggraver les dégâts. Faites remorquer la voiture.</p>$pm_txt$),
    ('conseil-307-S3-1771439258261', '307', 'S3', 'b7a50db008aacb938c4cf222f24c4526', '60d08aff1cff0e4b937a6e4ab59229ab',
     'Comment choisir votre kit de distribution :',
     $pm_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et motorisation exacte</b> : choisissez la marque, le modèle, l'année et le moteur. Un même modèle peut avoir plusieurs moteurs, donc plusieurs kits. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Code moteur</b> : il désigne votre moteur précis. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><b>Courroie ou chaîne</b> : vérifiez que votre moteur a bien une courroie de distribution.</li>
<li><b>Avec ou sans pompe à eau</b> : si la courroie de distribution entraîne la pompe, un kit avec pompe évite de tout redémonter plus tard pour elle seule.</li>
<li><b>Contenu du kit</b> : lisez dans la fiche du produit le nombre de galets et la présence des vis, des écrous et des joints.</li>
<li><b>Anciennes pièces</b> : avant le montage, comparez la courroie, les galets et la pompe neufs avec les anciens. Si une pièce diffère, ne la montez pas.</li>
</ul>
<p><b>Comment vérifier qu'un kit de distribution correspond bien à sa motorisation exacte ?</b> Partez du véhicule et du code moteur, puis comparez les pièces reçues avec les anciennes. Le nom du modèle seul ne suffit pas.</p>
<p><b>Kit complet ou courroie seule ?</b> Prenez de préférence le kit complet : un ancien galet qui se bloque peut faire casser une courroie neuve.</p>$pm_txt$),
    ('242', '307', 'S4_DEPOSE', '67cec674d759e32f67d9adc56f55776a', '90457348396613c357f55ba6ec343a9c',
     'Démontage du kit de distribution :',
     $pm_txt$<p>Pour changer un kit de distribution, on cale le moteur avec ses outils de blocage, on retire l'ancienne courroie et les galets, puis on monte les pièces neuves et on contrôle le calage. La notice de votre moteur passe avant les étapes ci-dessous. Sans cette notice ni les outils de calage, ne commencez pas.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et retirez la clé. Le moteur ou son ventilateur ne doit pas pouvoir démarrer.</li>
<li>Laissez refroidir le moteur complètement. Débranchez la batterie comme le demande la notice, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Calez les roues, desserrez un peu les vis de la roue à retirer, puis levez la voiture aux points prévus par la notice. Posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Photographiez le trajet de la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>, puis retirez-la.</li>
<li>S'il faut démonter un <a href="/blog-pieces-auto/conseils/support-moteur">support moteur</a>, soutenez d'abord le moteur, par exemple avec un cric et une cale de bois. Il ne doit pas pouvoir bouger.</li>
<li>Desserrez la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a> avec l'outil de maintien prévu. Ne bloquez jamais le moteur avec les piges de calage pour cette vis : elles peuvent casser.</li>
<li>Retirez les carters de distribution. Cherchez une trace d'huile ou de liquide et trouvez d'où elle vient.</li>
<li>Tournez le moteur à la main, dans son sens de rotation, par la vis du vilebrequin. Amenez-le au point de calage de la notice, puis vérifiez que tous les repères sont alignés.</li>
<li>Mettez en place les outils de blocage prévus pour ce moteur. Des traits de peinture ne les remplacent pas.</li>
<li>Si la pompe à eau est à changer, videz le circuit de refroidissement moteur froid. Récupérez le liquide dans un bac. Il est toxique : gardez-le loin des enfants et des animaux.</li>
<li>Relâchez le galet tendeur lentement, avec l'outil prévu : s'il est à ressort, il peut revenir d'un coup et blesser la main. Puis retirez la courroie, les galets et, au besoin, la pompe à eau.</li>
</ol>
<p>Une fois la courroie retirée, ne tournez plus ni le vilebrequin ni l'arbre à cames : les soupapes pourraient toucher les pistons.</p>$pm_txt$),
    ('243', '307', 'S4_REPOSE', '29a8033307673aa610a166abfa0458ff', '22f51b0db8625744967dc2915da326bc',
     'Remontage du kit de distribution :',
     $pm_txt$<p>Remontez le kit de distribution dans l'ordre de la notice, avec des galets neufs et chaque vis serrée au couple indiqué pour votre moteur.</p>
<ol>
<li>Comparez les pièces neuves avec les anciennes : largeur et dents de la courroie, forme des galets et de la pompe. Gardez la courroie dans son emballage jusqu'au montage.</li>
<li>Réparez toute fuite d'huile ou de liquide. Contrôlez les <a href="/blog-pieces-auto/conseils/bagues-d-etancheite-moteur">joints du vilebrequin et de l'arbre à cames</a> : une fuite abîmerait la courroie neuve.</li>
<li>Nettoyez les surfaces d'appui des galets et de la pompe. Ne mettez pas de produit nettoyant sur la courroie ni sur les galets.</li>
<li>Si vous changez la pompe à eau, montez la neuve avec son joint. Elle doit tourner sans point dur.</li>
<li>Montez les galets neufs avec les vis et écrous neufs demandés par la notice. Ne réutilisez pas les anciens galets.</li>
<li>Vérifiez que les outils de blocage sont en place et que les repères sont alignés.</li>
<li>Placez la courroie dans l'ordre indiqué par la notice. Si elle porte des flèches, mettez-les dans le sens de rotation du moteur. Ne la pliez pas, ne la tordez pas et ne la poussez pas en place avec un tournevis.</li>
<li>Réglez la tension avec la méthode de la notice, puis serrez le galet tendeur au couple indiqué. Un tendeur automatique se règle souvent avec un repère.</li>
<li>Retirez tous les outils de blocage.</li>
<li>Tournez le moteur à la main de deux tours complets, dans son sens de rotation, par la vis du vilebrequin. Si vous sentez une résistance anormale, arrêtez et cherchez la cause.</li>
<li>Contrôlez de nouveau le calage et la tension. Les outils de blocage doivent se remettre sans forcer. Sinon, reprenez le montage de la courroie.</li>
<li>Retirez encore une fois les outils de blocage, puis remontez les carters et la poulie de vilebrequin. Changez sa vis si la notice le demande.</li>
<li>Remontez le support moteur, la courroie d'accessoire et les protections. Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue au couple indiqué.</li>
<li>Si le circuit a été vidé, remplissez-le avec le liquide prévu par le constructeur, puis purgez l'air comme l'indique la notice.</li>
<li>Rebranchez la batterie, borne positive d'abord.</li>
</ol>$pm_txt$),
    ('conseil-307-S5-1771439220654', '307', 'S5', '0cf0471e29a5dec9dd91cd626f2fef16', '237b83344409d1bab58630095a4225d8',
     'Erreurs à éviter avec le kit de distribution :',
     $pm_txt$<p>Ces erreurs peuvent abîmer le moteur ou vous blesser :</p>
<ol>
<li><b>Travailler sans les outils de calage</b> : un décalage peut faire toucher les pistons et les soupapes → utilisez les outils de blocage prévus pour votre moteur.</li>
<li><b>Bloquer le moteur avec les piges pour desserrer une vis</b> : elles peuvent casser → prenez l'outil de maintien prévu pour la poulie.</li>
<li><b>Démarrer sans contrôler le calage</b> : le moteur peut être abîmé dès le démarrage → faites d'abord deux tours complets à la main, dans son sens de rotation, puis vérifiez les repères.</li>
<li><b>Oublier un outil de blocage</b> : il casse au démarrage et peut abîmer le moteur → comptez vos outils avant de remettre la batterie.</li>
<li><b>Garder les anciens galets</b> : un galet usé peut se bloquer et faire casser la courroie neuve → montez les galets du kit.</li>
<li><b>Mal régler la tension</b> : trop lâche, la courroie peut sauter des dents ; trop tendue, elle s'use plus vite → suivez la méthode de la notice.</li>
<li><b>Laisser une fuite</b> : l'huile et le liquide de refroidissement abîment une courroie sèche → réparez la fuite avant le montage.</li>
<li><b>Plier ou tordre la courroie neuve</b> : ses fibres se cassent sans que cela se voie → gardez-la dans son emballage et ne la forcez pas.</li>
<li><b>Démarrer sans les carters</b> : un objet peut tomber dans la courroie, et vos mains, vos cheveux ou vos vêtements peuvent être happés → remontez tous les carters avant de démarrer.</li>
<li><b>Ouvrir le circuit de refroidissement moteur chaud</b> : le liquide brûlant peut jaillir → attendez que le moteur soit froid.</li>
</ol>$pm_txt$),
    ('conseil-307-S6', '307', 'S6', '1e58e79b0b694c70440dbeefc20f3e9b', '543426c77918dca2f67c9b8e978fe8e0',
     'Vérifications après le changement du kit de distribution',
     $pm_txt$<p>Faites ces contrôles avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : le calage a été contrôlé après deux tours à la main, les carters sont remontés et aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Démarrage</b> : dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Bruit</b> : le moteur tourne rond, sans claquement ni sifflement. Sinon, coupez-le tout de suite et reprenez le contrôle du calage et de la tension.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage. S'il reste allumé, coupez le moteur et faites chercher la cause.</li>
<li><b>Fuites</b> : regardez autour de la pompe à eau et sous la voiture, sans approcher les mains des pièces qui tournent. Si du liquide coule, coupez le moteur.</li>
<li><b>Température</b> : elle doit rester normale. Si l'aiguille monte dans le rouge, arrêtez le moteur et laissez-le refroidir.</li>
<li><b>Niveau de liquide</b> : contrôlez-le une fois le moteur froid et complétez avec le liquide prévu. N'ouvrez jamais le bouchon à chaud.</li>
<li><b>Roue</b> : vérifiez que ses vis sont serrées au couple indiqué.</li>
<li><b>Carnet d'entretien</b> : notez la date, le kilométrage et les pièces changées. Collez l'étiquette du kit dans le compartiment moteur si elle est fournie.</li>
</ol>
<p>Terminez par un court essai sur route. Au moindre bruit anormal, arrêtez-vous dans un endroit sûr et coupez le moteur.</p>$pm_txt$),
    ('conseil-307-S7-1771439220701', '307', 'S7', 'f2210dc28f2fdc822ee952c963276ced', 'ece46464be55eafac6ac3c2bb4888951',
     'Pièces à contrôler et à remplacer avec le kit de distribution',
     $pm_txt$<p>Contrôlez ces pièces pendant que la distribution est ouverte, moteur arrêté et clé retirée.</p>
<ul>
<li><b><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></b> : si la courroie de distribution l'entraîne, changez-la en même temps. Une pompe qui fuit ou se bloque peut abîmer la courroie neuve.</li>
<li><b><a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">Galet tendeur de courroie de distribution</a></b> : il s'use avec la courroie. Montez celui du kit, jamais l'ancien.</li>
<li><b><a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">Galet enrouleur de courroie de distribution</a></b> : il guide la courroie. Un ancien galet peut se bloquer et la faire casser : montez celui du kit.</li>
<li><b><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bagues d'étanchéité du moteur</a></b> : celles du vilebrequin et de l'arbre à cames sont près de la courroie. Si elles fuient, l'huile l'abîme.</li>
<li><b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></b> : il faut la retirer pour atteindre la distribution. Changez-la si elle est fissurée ou effilochée.</li>
<li><b><a href="/pieces/poulie-vilebrequin-3213.html">Poulie de vilebrequin</a></b> : elle est démontée pour retirer les carters. Changez-la si elle est abîmée ou déformée.</li>
<li><b>Liquide de refroidissement</b> : il en faut du neuf si le circuit est vidé pour changer la pompe. Prenez celui que prévoit le constructeur.</li>
</ul>$pm_txt$),
    ('conseil-307-S8-1771439258376', '307', 'S8', '60f92352b3215d0aad4e787e25e7f281', 'b5db86a805e8e13b096ae0d17965d01f',
     'Questions fréquentes sur le kit de distribution :',
     $pm_txt$<details><summary><b>C'est quoi, le kit de distribution ?</b></summary><p>C'est un ensemble qui réunit la courroie de distribution, son galet tendeur et ses galets enrouleurs. Certains kits contiennent aussi la pompe à eau, des vis et des joints.</p></details>
<details><summary><b>Quels sont les symptômes d'une distribution décalée, sur un diesel ou une essence ?</b></summary><p>Le moteur démarre mal, tourne de façon instable au ralenti, perd de la puissance ou claque. Le voyant moteur peut s'allumer. Coupez le moteur et faites contrôler le calage : rouler ainsi peut l'abîmer.</p></details>
<details><summary><b>Peut-on rouler avec une courroie de distribution usée ou cassée ?</b></summary><p>Non. Usée, elle peut casser à tout moment : faites-la changer sans attendre. Cassée, elle arrête le moteur : coupez le contact, ne redémarrez pas et faites remorquer la voiture.</p></details>
<details><summary><b>Faut-il changer les galets et la pompe à eau en même temps ?</b></summary><p>Oui pour les galets : ils s'usent avec la courroie. Pour la pompe à eau, c'est conseillé quand la courroie de distribution l'entraîne, car il faut refaire le même démontage pour y accéder.</p></details>
<details><summary><b>Combien de temps dure un kit de distribution ?</b></summary><p>Sa durée dépend du moteur : elle est écrite dans le carnet d'entretien, en kilomètres et en années. C'est la première limite atteinte qui compte.</p></details>
<details><summary><b>Peut-on changer le kit de distribution soi-même ?</b></summary><p>Seulement avec de l'expérience, la notice du moteur, ses outils de calage et une clé dynamométrique. Sinon, confiez-le à un professionnel : un mauvais calage peut abîmer le moteur dès le démarrage.</p></details>
<details><summary><b>Sur un 1.6 HDi, quelles étapes demandent un outillage spécifique ?</b></summary><p>Surtout le calage : une pige bloque le volant moteur et une autre l'arbre à cames. Il faut aussi un outil pour tenir la poulie de vilebrequin et une clé dynamométrique. Suivez la notice de votre moteur exact.</p></details>
<details><summary><b>Comment faire le calage de la distribution d'un 1.4 HDi ?</b></summary><p>Le calage se fait avec les piges prévues pour ce moteur, aux points donnés par la notice. Faites ensuite deux tours à la main et vérifiez que les piges se remettent sans forcer. Prenez un coffret prévu pour votre code moteur.</p></details>$pm_txt$),
    ('conseil-307-S_GARAGE-1775519653930', '307', 'S_GARAGE', '47c88dd5d7831b7b3219f66f4909e352', '8bd428d76c1874f648afefaebd4a14ef',
     'Quand confier le remplacement du kit de distribution à un professionnel :',
     $pm_txt$<div class="garage-callout"><p>Confiez cette intervention à un professionnel si vous n'avez pas l'habitude de la mécanique : une erreur de calage peut abîmer le moteur.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas la notice de votre moteur ou ses outils de calage<br>- vous n'avez pas de clé dynamométrique<br>- vous n'avez pas de quoi lever la voiture et soutenir le moteur en sécurité<br>- la courroie a cassé ou sauté des dents : il faut chercher les dégâts avant de remonter un kit<br>- la courroie tourne dans l'huile ou entraîne la pompe à injection<br>- les repères ne sont plus alignés après deux tours à la main<br>- un bruit ou un voyant moteur persiste après le changement</div>$pm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_kit_distribution_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_kit_distribution_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PM kit_distribution_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_distribution_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_kit_distribution_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_kit_distribution_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_distribution_r3)) THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3 : une autre colonne a changé';
  END IF;
END
$oo_kit_distribution_r3$;
