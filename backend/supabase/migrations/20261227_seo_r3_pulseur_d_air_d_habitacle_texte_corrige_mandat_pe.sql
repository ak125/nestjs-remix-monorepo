-- =============================================================================
-- Migration : pulseur d'air d'habitacle (gamme 2669), texte servi de la page conseils R3 corrigé (mandat PE)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 2669, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : prix en euros, durées et puissances sans deux sources, réponses coupées,
--    listes de liens internes affichées en clair, renvoi à une section absente, S7 sans raisons,
--    fautes d'accord, démontage sans consigne pour l'airbag ni les coupures.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_pulseur_d_air_d_habitacle_texte_corrige_mandat_pe.down.sql, à la main.

DO $pe_pulseur_air_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pe_pulseur_air_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pe_pulseur_air_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-2669-S1', '2669', 'S1', '7853f4a1c297e947d13a0f661b7bd0c7', '3d7c7c54c56c4232823724a3b9884925',
     'Rôle et emplacement du pulseur d''air d''habitacle :',
     $pe_txt$<p>Le <b>pulseur d'air d'habitacle</b> est un ventilateur électrique : il souffle l'air dans la voiture pour la chauffer, la rafraîchir et retirer la buée du pare-brise.</p>
<p>On dit aussi pulseur de chauffage, ventilateur d'habitacle, moteur pulseur d'air ou simplement « ventilo ». Un moteur électrique fait tourner une turbine. L'air vient de l'extérieur ou de l'habitacle, traverse le <a href="/blog-pieces-auto/conseils/filtre-d-habitacle">filtre d'habitacle</a>, puis passe par le <a href="/blog-pieces-auto/conseils/radiateur-de-chauffage">radiateur de chauffage</a> ou l'évaporateur de climatisation avant de sortir par les aérateurs.</p>
<p><b>Où se trouve le pulseur d'air ?</b> Le plus souvent derrière la boîte à gants ou sous le tableau de bord, côté passager. Sur certaines voitures, il est ailleurs : la notice donne l'emplacement exact.</p>
<p><b>À quoi sert la résistance du pulseur d'air ?</b> Elle règle la vitesse de l'air. Sur certaines voitures, un module électronique fait ce travail. Cette pièce est séparée du pulseur ou intégrée à l'ensemble.</p>
<p>Ne confondez pas cette pièce avec le <a href="/blog-pieces-auto/conseils/ventilateur-de-refroidissement">ventilateur de refroidissement</a> : lui refroidit le moteur, à travers le radiateur placé à l'avant.</p>$pe_txt$),
    ('conseil-2669-S2', '2669', 'S2', '67c4e1a912f57875be03feaca8c55e82', '958365444d0ac0963fca82ac477c2ba4',
     'Quand changer le pulseur d''air d''habitacle :',
     $pe_txt$<p>Changez le pulseur d'air s'il ne souffle plus ou souffle de façon irrégulière, une fois le fusible, le relais, la prise, la résistance et le filtre d'habitacle contrôlés.</p>
<ul>
<li><b>Aucun air, à toutes les vitesses</b> : fusible grillé, relais en panne, prise débranchée ou moteur hors service.</li>
<li><b>L'air ne souffle qu'à la vitesse la plus forte</b> : la résistance est la première pièce à contrôler, pas le pulseur.</li>
<li><b>Air faible</b> : filtre d'habitacle bouché, ou moteur fatigué.</li>
<li><b>Air qui s'arrête et repart</b> : moteur en fin de vie, ou mauvais contact électrique.</li>
<li><b>Grincement, sifflement ou claquement</b> : feuille ou débris dans la turbine, turbine abîmée ou moteur fatigué.</li>
<li><b>Odeur de brûlé, ou fusible qui grille encore</b> : surchauffe ou défaut électrique. Faites contrôler la voiture sans tarder.</li>
</ul>
<p><b>Buée</b> : sans ventilation, le pare-brise peut rester embué. Ne roulez pas si vous voyez mal la route.</p>
<p><b>Fumée</b> : arrêtez-vous à l'écart de la circulation, coupez le contact, faites sortir tout le monde, éloignez-vous et appelez le 18 ou le 112.</p>
<p><b>Comment tester un pulseur d'air ?</b> Essayez d'abord toutes les vitesses. Contact coupé, contrôlez ensuite le fusible, le relais et la prise. Remplacez un fusible grillé par un fusible du même ampérage, jamais plus fort : il y a un risque de feu. Un garage peut enfin alimenter le pulseur directement : s'il ne tourne pas, il est hors service.</p>$pe_txt$),
    ('conseil-2669-S3', '2669', 'S3', 'ffacb9275748f3c59b1575a7652a9652', '7e32d858b1fdd894471659890b11dd20',
     'Comment choisir votre pulseur d''air d''habitacle :',
     $pe_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : choisissez la marque, le modèle, la motorisation et l'année. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Climatisation</b> : la pièce peut changer selon que la voiture a une climatisation ou non, et selon qu'elle est manuelle ou automatique.</li>
<li><b>Turbine</b> : comparez le diamètre, la hauteur, la forme et le côté par où l'air entre. Ils changent d'une voiture à l'autre.</li>
<li><b>Prise, tension et puissance</b> : elles doivent être celles de la pièce d'origine.</li>
<li><b>Contenu</b> : lisez sur la fiche si la turbine et la résistance sont fournies.</li>
<li><b>Marque</b> : la compatibilité passe avant la marque. En vente selon votre véhicule, par ordre alphabétique : AVA Quality Cooling, Blue Print, Bosch, Febi, Nissens, NRF, Seim, VDO.</li>
<li><b>Prix</b> : il dépend du véhicule, du type de climatisation, de la marque et de ce qui est fourni. Contrôlez la résistance avant d'acheter un pulseur complet.</li>
</ul>
<p>Sélectionnez votre véhicule sur la page <a href="/pieces/pulseur-d-air-d-habitacle-2669.html">pulseur d'air d'habitacle</a> pour voir les pièces et leurs prix.</p>$pe_txt$),
    ('conseil-2669-S4_DEPOSE', '2669', 'S4_DEPOSE', 'b723f78a8d49ebf5028879cc61be69d9', '961145542e8be41f89c057df5a8ec3e1',
     'Démontage du pulseur d''air d''habitacle :',
     $pe_txt$<p>Pour accéder au ventilateur d'habitacle, on démonte en général la boîte à gants ou un cache sous le tableau de bord, puis on débranche et on sort le pulseur. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<p>L'accès change beaucoup d'une voiture à l'autre. S'il faut démonter le tableau de bord ou l'airbag, confiez le travail à un professionnel.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le contact.</li>
<li>Laissez refroidir la résistance et le moteur du pulseur : ils peuvent être très chauds après usage.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Attendez ensuite le temps donné par la notice : l'airbag garde de l'électricité un moment et pourrait se déclencher.</li>
<li>Mettez des gants et des lunettes de protection, pour éviter les coupures et les éclats.</li>
<li>Démontez la boîte à gants ou le cache, souvent côté passager : retirez les vis et les clips sans forcer. Ne touchez ni aux fils ni aux prises de l'airbag passager.</li>
<li>Repérez le pulseur et sa position. Débranchez sa prise en tirant sur la prise, pas sur les fils.</li>
<li>Retirez les vis, ou tournez le pulseur pour le libérer si la notice le prévoit.</li>
<li>Sortez le pulseur en cherchant le bon angle, sans forcer : les pales de la turbine sont fragiles.</li>
<li>Retirez les feuilles et les débris du logement. S'il est humide, cherchez d'où vient l'eau : elle abîme le moteur et la résistance.</li>
</ol>$pe_txt$),
    ('664', '2669', 'S4_REPOSE', 'b87011a6b37f14cd0b9541619a9df651', '26e1b3cf49dbe4eedf8ae533515816fb',
     'Remontage du pulseur d''air d''habitacle :',
     $pe_txt$<p>Le remontage se fait contact coupé et batterie débranchée, avec des gants et des lunettes de protection. Ne touchez pas aux fils de l'airbag passager.</p>
<ol>
<li>Comparez les deux pulseurs : diamètre et hauteur de la turbine, prise, fixations, côté par où l'air entre. Ne montez pas une pièce différente.</li>
<li>Montez un filtre d'habitacle neuf si l'ancien est sale : bouché, il ferait forcer le moteur neuf.</li>
<li>Vérifiez que le logement est propre et sec, et que le joint du pulseur, s'il y en a un, n'est pas déchiré et reste bien en place.</li>
<li>Placez le pulseur dans la même position que l'ancien, sans appuyer sur la turbine.</li>
<li>Tournez la turbine à la main : elle doit tourner librement, sans frotter.</li>
<li>Serrez les vis au couple donné par la notice, sans excès : les pattes en plastique cassent.</li>
<li>Rebranchez la prise jusqu'au déclic. Aucun fil ne doit toucher la turbine.</li>
<li>Remontez la boîte à gants ou le cache sans pincer de fil. Remplacez les clips cassés.</li>
<li>Rebranchez la batterie : la borne positive d'abord, puis la borne négative.</li>
</ol>
<p>Dès que la batterie est branchée, gardez les doigts et les objets loin de la turbine : elle peut se mettre à tourner.</p>$pe_txt$),
    ('conseil-2669-S5', '2669', 'S5', '9a8bbe9edd3aa08d71f86d5339f3099c', 'e110b50abbd894b45ec4afd504db1f54',
     'Erreurs à éviter avec le pulseur d''air d''habitacle :',
     $pe_txt$<ol>
<li><strong>Changer le pulseur alors que la résistance est en panne</strong> — la panne reste la même → si l'air ne souffle qu'à la vitesse la plus forte, contrôlez d'abord la résistance.</li>
<li><strong>Tout démonter sans contrôler le fusible et le relais</strong> — un simple fusible grillé coupe la ventilation → commencez par eux.</li>
<li><strong>Mettre un fusible plus fort</strong> — les fils peuvent chauffer et prendre feu → gardez le même ampérage et faites chercher la panne si le fusible grille encore.</li>
<li><strong>Garder un filtre d'habitacle bouché</strong> — le moteur neuf force et chauffe → changez le filtre en même temps.</li>
<li><strong>Forcer pour sortir ou placer le pulseur</strong> — les pales cassent ou se déforment, puis la turbine fait du bruit → cherchez le bon angle.</li>
<li><strong>Laisser des feuilles dans le logement</strong> — elles bloquent la turbine et le moteur surchauffe → nettoyez avant le montage.</li>
<li><strong>Toucher aux fils de l'airbag passager</strong> — il peut se déclencher et blesser → débranchez la batterie, attendez le temps donné par la notice et laissez ces fils en place.</li>
<li><strong>Confondre avec le ventilateur du radiateur</strong> — ce sont deux pièces différentes → le pulseur souffle l'air dans l'habitacle, l'autre refroidit le moteur.</li>
</ol>$pe_txt$),
    ('conseil-2669-S6', '2669', 'S6', 'b99bec9208a034758dee11f0adfd8e16', '8be1d06b7c2489122f7e9dd515c0028b',
     'Vérifications après le changement du pulseur d''air d''habitacle',
     $pe_txt$<p>Contrôlez la ventilation à l'arrêt avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Voyant d'airbag</b> : mettez le contact. Le voyant s'allume quelques secondes, puis s'éteint. S'il reste allumé, faites contrôler la voiture par un professionnel.</li>
<li><b>Vitesses</b> : essayez-les toutes, de la plus faible à la plus forte. Si seule la plus forte marche, contrôlez la résistance.</li>
<li><b>Air</b> : il doit sortir de façon régulière par les aérateurs. Essayez aussi le chauffage et la climatisation, moteur en marche, dans un endroit aéré : les gaz d'échappement sont toxiques.</li>
<li><b>Pare-brise</b> : dirigez l'air vers la vitre et vérifiez que la buée part.</li>
<li><b>Bruit</b> : un frottement ou une vibration indique une turbine mal placée ou abîmée, ou des vis mal serrées. Coupez le contact, débranchez la batterie et reprenez le montage.</li>
<li><b>Odeur</b> : si vous sentez le brûlé, coupez le contact et faites contrôler la voiture.</li>
</ol>$pe_txt$),
    ('conseil-2669-S7-1771439225627', '2669', 'S7', '124bdb08fc6aac4b6e6672d68d2524a0', '4260e4218dbe17b869eb5461cbfe8403',
     'Pièces à contrôler et à remplacer avec le pulseur d''air d''habitacle',
     $pe_txt$<p>Faut-il changer autre chose en même temps ? Oui, le filtre d'habitacle s'il est sale. Contrôlez aussi les pièces qui commandent le pulseur :</p>
<ul>
<li><strong><a href="/pieces/filtre-d-habitacle-424.html">Filtre d'habitacle</a></strong> : bouché, il réduit l'air et fait forcer le moteur neuf.</li>
<li><strong><a href="/pieces/commande-de-ventilation-1385.html">Commande de ventilation</a></strong> : si elle est en panne, le pulseur ne reçoit plus le bon ordre et l'air ne souffle pas.</li>
<li><strong>Résistance de pulseur</strong> : elle règle la vitesse. En panne, elle ne laisse souvent que la vitesse la plus forte.</li>
<li><strong>Fusible, relais et prise</strong> : grillés, débranchés ou fondus, ils coupent le courant du pulseur.</li>
</ul>$pe_txt$),
    ('conseil-2669-S8-1771509165775', '2669', 'S8', 'f97e0aed55b86430d1a32141e0a40576', '35c64cd13fc731c0e77b698f346b7944',
     'Questions fréquentes sur le pulseur d''air d''habitacle :',
     $pe_txt$<details><summary><b>Comment savoir si le pulseur d'air est à changer ?</b></summary><p>Il est à changer si aucun air ne sort alors que le pulseur reçoit du courant, ou si le moteur grince ou s'arrête tout seul. Contrôlez avant cela le fusible, le relais, la résistance et le filtre d'habitacle.</p></details>
<details><summary><b>Peut-on rouler avec un pulseur d'air en panne ?</b></summary><p>Non si le pare-brise est embué ou givré : vous ne verriez plus bien la route. Par temps sec, la voiture roule, mais faites réparer sans tarder. En cas d'odeur de brûlé, faites contrôler la voiture avant de rouler.</p></details>
<details><summary><b>Que risque-t-on si on attend ?</b></summary><p>Le premier risque est de perdre le désembuage du pare-brise, donc la visibilité. Un moteur qui force peut aussi surchauffer et faire griller son fusible.</p></details>
<details><summary><b>Combien de temps dure un pulseur d'air d'habitacle ?</b></summary><p>Il n'y a pas de durée fiable : les professionnels donnent des chiffres très différents. Un filtre d'habitacle bouché raccourcit la vie du moteur.</p></details>
<details><summary><b>Peut-on changer le pulseur d'air soi-même ?</b></summary><p>Oui si l'accès est simple, par exemple derrière la boîte à gants, en débranchant la batterie et en suivant la notice. S'il faut démonter le tableau de bord ou l'airbag, confiez le travail à un professionnel.</p></details>
<details><summary><b>Pulseur d'air ou résistance : comment savoir laquelle est en panne ?</b></summary><p>Si l'air ne souffle qu'à la vitesse la plus forte, la résistance est la première en cause. Si rien ne souffle à aucune vitesse, contrôlez le fusible, le relais et la prise, puis le pulseur.</p></details>
<details><summary><b>Quel est le prix d'un pulseur d'air d'habitacle ?</b></summary><p>Le prix dépend du véhicule, du type de climatisation, de la marque et de ce qui est fourni. Sélectionnez votre véhicule sur la page <a href="/pieces/pulseur-d-air-d-habitacle-2669.html">pulseur d'air d'habitacle</a> pour voir les prix.</p></details>$pe_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pe_pulseur_air_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pe_pulseur_air_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PE pulseur_air_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pe_pulseur_air_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pe_pulseur_air_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pe_pulseur_air_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pe_pulseur_air_r3)) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3 : une autre colonne a changé';
  END IF;
END
$pe_pulseur_air_r3$;
