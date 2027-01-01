-- =============================================================================
-- Retour de 20270102_seo_r3_bougie_d_allumage_texte_corrige_mandat_qn.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qn_bougie_allumage_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; chr(2) tient lieu de NULL.
  CREATE TEMP TABLE qn_bougie_allumage_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qn_bougie_allumage_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('457', '686', 'S1', 'd268b6fb8f3c007fc02b503ad698e7fb', '77d4c5711b89ddbcf75b787af6e9d50f',
     'Avant de commencer',
     $qn_txt$La <b>bougie d'allumage</b> est implantée au cœur de chaque cylindre et délivre&nbsp;l'étincelle&nbsp;qui déclenche la combustion du mélange air/essence. Dans les moteurs essence,l'air et le carburant sont aspirés dans le cylindre à travers l'<b><a href="/pieces/injecteur #LinkGamme_3902#-3902.html">injecteur</a></b> ou le carburateur.<br>Le mélange forme un combustible qui va s'enflammer grâce à l'étincelle crée par la <b>bougie d'allumage</b>.<br>La <b>bougie d'allumage</b> comprend deux parties :<br>- La partie supérieure est connectée par un <b><a href="/pieces/faisceau-d-allumage-685.html">faisceau d'allumage</a></b> haute-tension à la <b><a href="/pieces/bobine-d-allumage-689.html">bobine d'allumage</a></b>.<br>- La partie inférieure est vissée dans la&nbsp;culasse, elle comporte l'électrode&nbsp;quiva générer l'étincelle.<br>La qualité de l'étincelle fournie par la <b>bougie d'allumage</b> détermine la force de la combustion et donc la puissance et la souplesse de votre moteur.<br>Généralement, il y a une <b>bougie d'allumage</b> par cylindre mais afin d'optimiser la combustion, certains moteurs sont pourvus de deux bougies par cylindre<br><br><a href="/reference-auto/bougie-d-allumage">En savoir plus : bougie d'allumage — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-bougie-d-allumage">Bruit Bougie d'allumage : causes et diagnostic</a></p>$qn_txt$),
    ('459', '686', 'S2', '668e8f66435988c928d0a4ea2c1c778d', 'ed9006da7d2565a2ad69f689697a8ad8',
     'Quand changer les bougie d''allumage :',
     $qn_txt$<p>La bougie d'allumage se consomme progressivement : l'écartement de l'électrode augmente avec l'usage, ce qui dégrade l'étincelle et la combustion. L'intervalle de remplacement varie entre 30 000 et 100 000 km selon le type (nickel/cuivre ou iridium/platine) et les préconisations constructeur.</p>
<ul>
  <li><strong>Démarrage difficile ou moteur qui cale au démarrage à froid</strong> — bougie en fin de vie ou électrode encrassée → vérifier l'écartement et l'état visuel de l'électrode centrale</li>
  <li><strong>Ratés d'allumage ressentis sous forme de à-coups</strong> — bougie défectueuse sur un cylindre → lire les codes OBD (P030x) pour identifier le cylindre concerné</li>
  <li><strong>Consommation d'essence anormalement élevée</strong> — combustion incomplète liée à une mauvaise étincelle → remplacer le jeu complet de bougies en même temps</li>
  <li><strong>Voyant moteur clignotant en roulant</strong> — raté d'allumage détecté par le calculateur, risque de dommages au catalyseur → arrêtez-vous en sécurité, coupez le moteur et faites contrôler la voiture</li>
  <li><strong>Odeur d'essence non brûlée à l'échappement</strong> → Arrêtez-vous en sécurité et coupez le moteur. Si l'odeur persiste ou si vous suspectez une fuite, ne redémarrez pas. Faites sortir les occupants en sécurité, éloignez-vous du véhicule et de la circulation, puis appelez l'assistance depuis un lieu sûr. Faites contrôler la voiture avant de repartir.</li>
</ul>$qn_txt$),
    ('conseil-686-S3-1771439200870', '686', 'S3', 'ea1c0a1f084c6db60a78b37f38847255', '99e295fded85e3d20d92264bf51751cb',
     'Comment bien choisir — Bougie d''allumage',
     $qn_txt$<p>La bougie d'allumage déclenche l'étincelle qui enflamme le mélange air-essence dans chaque cylindre, en continu et à chaque cycle moteur. La durée de vie et la fréquence de remplacement varient du simple au quadruple selon le type de bougie : 40 000 km pour une bougie standard nickel, jusqu'à 160 000 km pour une bougie iridium. Un mauvais choix de résistance thermique ou de diamètre crée des ratés immédiats ou un pré-allumage qui détruit les pistons.</p>
<ul>
<li><strong>Indice thermique (chaleur) — critique pour éviter le pré-allumage</strong> — L'indice thermique (noté de 2 à 12 selon les fabricants : NGK, Bosch, Denso) définit la capacité de la bougie à évacuer la chaleur vers la culasse. Une bougie trop froide s'encrasse ; une bougie trop chaude provoque un pré-allumage (combustion avant l'étincelle) qui percute les pistons. Utiliser strictement l'indice prescrit par le constructeur.</li>
<li><strong>Diamètre et pas de filetage : M10, M12 ou M14 x 1,25</strong> — Le filetage doit correspondre au logement dans la culasse. Un mauvais diamètre abîme le filetage de culasse lors du montage. Les moteurs modernes 4 soupapes utilisent majoritairement du M12x1,25 ; les anciens moteurs 2 soupapes du M14x1,25.</li>
<li><strong>Longueur de filetage (reach) : courte (12 mm), longue (19 mm) ou extra-longue (26,5 mm)</strong> — Une bougie trop longue pénètre dans la chambre de combustion et risque de heurter les soupapes ou le piston. Une bougie trop courte crée une zone morte non allumée qui génère des ratés et des dépôts de calamine sur les électrodes.</li>
<li><strong>Matériau de l'électrode centrale : nickel, platine ou iridium</strong> — Nickel : durée de vie 30 000 à 40 000 km, économique, convient aux véhicules anciens ou à forte consommation d'huile. Platine : 60 000 à 80 000 km, bonne tenue en température. Iridium : 100 000 à 160 000 km, électrode ultra-fine (0,4 mm) qui réduit la tension d'amorçage et améliore la régularité de la combustion.</li>
<li><strong>Écartement inter-électrodes (gap) : mesure obligatoire avant montage</strong> — Le gap (espacement entre électrode centrale et masse) est généralement entre 0,7 et 1,3 mm selon le moteur. Les bougies iridium et platine ne se règlent pas (électrode fragile). Les bougies nickel doivent être vérifiées avec un calibre et ajustées si nécessaire au gap constructeur.</li>
<li><strong>Résistance intégrée (R) : obligatoire sur les véhicules modernes</strong> — Les bougies avec résistance intégrée (suffixe R chez NGK, ex : BKR6E au lieu de BK6E) limitent les interférences électromagnétiques avec les calculateurs. Sur les véhicules post-2000, utiliser uniquement des bougies avec résistance.</li>
<li><strong>Intervalle de remplacement préventif : respecter le carnet d'entretien</strong> — Au-delà de 40 000 km sans remplacement sur bougie standard, l'électrode s'érode, le gap augmente, et la tension nécessaire à l'étincelle dépasse la capacité de la bobine, ce qui la fatigue prématurément. Remplacer toutes les bougies simultanément pour maintenir une combustion équilibrée entre cylindres.</li>
</ul>$qn_txt$),
    ('460', '686', 'S4_DEPOSE', 'e0ce900847beca4861b8ac064425a5e9', 'e17c95fc99d6e01c30da9930e5a6b6a7',
     'Démontage d''une bougie d''allumage',
     $qn_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/bougie-d-allumage">fiche technique Bougie d'allumage</a> pour connaître les spécifications.</p>
- Arrêtez le moteur et le laissez refroidir.<br>- Débranchez la <b>batterie</b>.<br>- Localisez l'emplacement des <b>bougies d'allumage</b>.<br>- Libérez l'accès aux bougies d'allumage suivant l'équipement de votre véhicule : cache moteur, collecteur d'admission, boîtier de <b><a href="/pieces/filtre-a-air-8.html">filtre à air</a></b>...<br>- Si vos <b>bougies d'allumage</b> sont avec <b><a href="/pieces/faisceau-d-allumage-685.html">faisceau d'allumage</a></b> dans ce cas débranchez les <b>faisceaux</b> des <b>bougies d'allumage</b>, il ne faut surtout pas tirer sur les faisceaux. Marquez les <b>faisceaux des bougies d'allumage</b> avant de les débranchés pour savoir sur quel cylindre il était branché.<br>- Si vos <b>bougies d'allumage</b> sont avec rampe&nbsp;dans ce cas débrancher le connecteur de la rampe, desserrez les fixations de la rampe et retirez la rampe.<br>- Si vos <b>bougies d'allumage</b> sont avec bobine par bougie dans ce cas débranchez les connecteurs des <b>bobines d'allumage</b> et retirer les <b>bobines d'allumage</b> une par une.<br>- Après avoir libérer l'accès aux <b>bougies d'allumage</b> utilisez une clé à bougie et une rallonge pour les retirer.<br>- Desserrez les <b>bougies d'allumage</b> une par une$qn_txt$),
    ('461', '686', 'S4_REPOSE', '3ba42a2482e2a1da68ff4ded00482fbb', '5e263cec3f6bfc46aac968cd1dd6e1b6',
     'Repose et remontage : bougie d''allumage',
     $qn_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage des bougies d'allumage est une opération délicate car le filetage dans la culasse est fragile. Un serrage trop fort casse la porcelaine ou écrase le filetage ; un serrage trop faible provoque des fuites de compression. Vérifiez systématiquement l'écartement de l'électrode avant montage — un écartement hors tolérance génère des ratés d'allumage même sur une bougie neuve.</p>
<ol>
<li>Vérifiez que les <b>bougies d'allumage neuves</b> sont identiques à celles déposées (référence, type d'électrode standard, iridium ou platine, longueur du filetage). Contrôlez l'<b>écartement de l'électrode</b> au calibre à lame — valeur typique entre 0,7 et 1,1 mm selon constructeur.</li>
<li>Contrôlez l'état des <b>bobines d'allumage</b> ou des <b>faisceaux d'allumage</b> : craquelures, humidité, connecteur oxydé. Remplacez tout élément douteux avant de remonter les bougies.</li>
<li>Nettoyez le puits de bougie avec un chiffon propre pour éliminer toute trace de crasse ou d'huile pouvant tomber dans la chambre de combustion.</li>
<li>Vissez chaque <b>bougie d'allumage</b> à la main jusqu'à la butée du joint conique ou plat. Ne jamais forcer avec une clé dès le début — le risque de foirer le filetage est maximal à cette étape.</li>
<li>Serrez au couple prescrit à l'aide de la <b>clé à bougie</b> et d'un compte-tours : pour les bougies avec joint plat, serrez d'un quart de tour (90°) après contact ; pour les bougies avec joint conique, serrez de 1/16 de tour (environ 15 à 20 Nm). Consultez la valeur exacte dans la fiche technique de votre moteur.</li>
<li>Reconnectez les <b>faisceaux d'allumage</b> ou les <b>bobines d'allumage</b> sur chaque bougie dans l'ordre des cylindres (respectez les repères effectués au démontage). Vérifiez le clic de verrouillage de chaque connecteur.</li>
<li>Remontez les éléments déposés pour l'accès (rampe de bobines, cache moteur, boîtier de filtre à air) dans l'ordre inverse du démontage.</li>
<li>Rebranchez la <b>batterie</b>.</li>
<li>Démarrez le moteur à froid et maintenez le ralenti 2 minutes. Vérifiez l'absence de raté d'allumage et de voyant moteur allumé.</li>
<li>Effacez les codes défaut OBD éventuellement mémorisés (notamment les codes de raté d'allumage P030x) si le voyant était allumé avant l'intervention.</li>
</ol>$qn_txt$),
    ('conseil-686-S5-1771439200925', '686', 'S5', 'adce4237b22502584f459b76e5621892', 'bf0cfca27bf587319fab0c77d71813ea',
     'Erreurs fréquentes avec les bougies d''allumage',
     $qn_txt$<p>Le remplacement des bougies d'allumage semble simple mais concentre plusieurs pièges techniques. Ces erreurs figurent parmi les plus courantes en atelier amateur.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Ne pas respecter l'écartement des électrodes avant montage</td>
      <td>Écartement incorrect : ratés au démarrage, surconsommation, voyant moteur allumé (P0300-P0306)</td>
      <td>Vérifier l'écartement avec une jauge (valeur selon la préconisation constructeur, typiquement 0,7 à 1,1 mm) et l'ajuster si nécessaire avant vissage</td>
    </tr>
    <tr>
      <td>Trop serrer la bougie au montage sur culasse aluminium</td>
      <td>Déformation du filetage aluminium de la culasse — réparation par insert Helicoil coûteuse et délicate</td>
      <td>Respecter le couple de serrage constructeur (généralement 20 à 30 Nm selon référence). Utiliser une clé dynamométrique, pas une clé à chocs</td>
    </tr>
    <tr>
      <td>Visser la bougie en biais (filetage croisé) dans le puits de culasse</td>
      <td>Destruction du filetage aluminium dès le premier serrage — intervention coûteuse pour pose d'insert fileté</td>
      <td>Toujours démarrer le vissage à la main jusqu'à engagement complet, sans forcer, avant de finaliser au couple avec la clé à bougie</td>
    </tr>
    <tr>
      <td>Ne pas remplacer les bougies par jeu complet</td>
      <td>Bougies d'âge différent : combustion déséquilibrée entre cylindres, vibrations, usure prématurée du catalyseur</td>
      <td>Remplacer systématiquement toutes les bougies en même temps — le coût marginal d'une bougie supplémentaire est bien inférieur à celui d'un remplacement partiel</td>
    </tr>
    <tr>
      <td>Confondre bougies standard (nickel/cuivre) et bougies longue durée (iridium/platine)</td>
      <td>Remplacement prématuré de bougies iridium encore valides, ou remplacement tardif de bougies standard dépassées</td>
      <td>Consulter la préconisation constructeur : les bougies iridium/platine ont une périodicité plus longue — vérifier le type monté avant de décider du remplacement</td>
    </tr>
    <tr>
      <td>Appliquer de la graisse ou du produit anti-grippage sur le filetage d'une bougie non prévue pour cela</td>
      <td>Surépaisseur sur le filetage : couple de serrage réel inférieur à celui lu sur la clé — bougie desserrée, fuite de compression</td>
      <td>N'appliquer un produit anti-grippage que si le constructeur le prescrit explicitement. La plupart des bougies modernes se vissent à sec</td>
    </tr>
  </tbody>
</table>$qn_txt$),
    ('conseil-686-S6-20260301', '686', 'S6', '9ccd189f7fb30030331420a67f06f2f7', '1a357886084cf072ba27be026203cc3d',
     NULL,
     $qn_txt$<p>Après le remplacement de vos bougies d'allumage, effectuez ces vérifications dans l'ordre.</p>
<ul>
  <li>Vérifier le couple de serrage de chaque bougie selon les préconisations constructeur (généralement 20 à 30 N·m) pour éviter fuite de compression ou casse au filetage</li>
  <li>Faites relever les codes avant tout effacement. Ne prenez pas la route pour reproduire un raté. En cas de ratés, de voyant moteur clignotant ou d'odeur d'essence, arrêtez-vous en sécurité, coupez le moteur et interrompez les vérifications. Ne redémarrez pas et faites dépanner la voiture.</li>
  <li>Ne vous penchez pas sur la sortie d'échappement pour sentir les gaz. Ne faites jamais tourner le moteur dans un garage, même porte ouverte.</li>
  <li>Contrôler le démarrage à froid : le moteur doit démarrer en moins de 2 secondes sans rates les premières secondes</li>
  <li>Surveiller la consommation sur les 500 premiers km : une normalisation vers la consommation constructeur est attendue après remplacement des bougies usées (seuil 40 000 km)</li>
  <li>Contrôler simultanément les bobines d'allumage et le faisceau haute tension si le remplacement est effectué à plus de 60 000 km</li>
</ul>
<p>Retrouvez les spécifications techniques sur <a href="/reference-auto/bougie-d-allumage">la fiche référence bougie d'allumage</a>.</p>$qn_txt$),
    ('462', '686', 'S7', 'acbfdeacd4710e15732ca609800f05d8', '52d94b4210e5f67eafc2d906f1e1c22d',
     'Pièces à contrôler et à remplacer avec les bougie d''allumage :',
     $qn_txt$- <b><a href="/pieces/alternateur">alternateur</a></b><br>- <b><a href="/pieces/bobine-d-allumage">bobine d'allumage</a></b><br>- <b><a href="/pieces/faisceau-d-allumage">faisceau d'allumage</a></b><br>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/sonde-lambda">sonde lambda</a></b>$qn_txt$),
    ('conseil-686-S8-1771439200998', '686', 'S8', '3b6b64ad0287bb8f00328d651a72fd29', '71f49cd4444106270394dcac23e7f753',
     'Questions fréquentes sur les bougie d''allumage :',
     $qn_txt$<details><summary><b>Bougie d'allumage standard ou iridium ?</b></summary><p>L'iridium dure 2x plus longtemps et offre une meilleure étincelle. Plus chère mais rentable sur la durée. Respectez</p></details>
<details><summary><b>Comment savoir si mes bougies d'allumage sont usées ?</b></summary><p>Démarrage difficile, ratés moteur, surconsommation, électrode usée ou encrassée visible au démontage, écartement</p></details>
<details><summary><b>Tous les combien changer les bougies d'allumage ?</b></summary><p>Standard : 30 000 à 45 000 km. Iridium/Platine : 60 000 à 100 000 km. Vérifier l'écartement tous les 20 000</p></details>
<details><summary><b>Peut-on changer les bougies d'allumage soi-même ?</b></summary><p>Oui, avec une clé à bougie adaptée. Visser à la main d'abord pour éviter de foirer le filetage. Serrage au couple</p></details>
<details><summary><b>Quelle erreur éviter avec les bougies d'allumage ?</b></summary><p>Ne pas serrer trop fort (casse la porcelaine). Vérifier l'écartement avant montage. Ne pas mettre de graisse sur</p></details>$qn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qn_bougie_allumage_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qn_bougie_allumage_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QN bougie_allumage_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_bougie_allumage_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qn_bougie_allumage_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qn_bougie_allumage_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_bougie_allumage_r3_retour)) THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3_retour : une autre colonne a changé';
  END IF;
END
$qn_bougie_allumage_r3_retour$;
