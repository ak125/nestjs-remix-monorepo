-- =============================================================================
-- Retour de 20270102_seo_r3_bougie_de_prechauffage_texte_corrige_mandat_qm.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qm_r3_bougie_prechauffage_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2).
  CREATE TEMP TABLE qm_r3_bougie_prechauffage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qm_r3_bougie_prechauffage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('170', '243', 'S1', '4bb69b8817911086842f9f946e4b3423', '1ef14afec05f2ff99725f3cf54ca763d',
     'À quoi sert une bougie de préchauffage sur moteur diesel ?',
     $qm_txt$<p>La bougie de préchauffage est une résistance chauffante vissée dans la culasse, un par cylindre, dont la seule fonction est de préparer la <strong>chambre de combustion au démarrage à froid</strong> sur les moteurs diesel. Contrairement aux <strong>bougies d'allumage</strong> qui produisent une étincelle sur les moteurs essence, la bougie de préchauffage ne participe pas à la combustion elle-même : elle chauffe l'air comprimé dans le préchambre ou la chambre de combustion pour atteindre la température nécessaire à l'auto-inflammation du gazole.</p>
<p>Lorsque la clé de contact est mise, le boîtier de préchauffage alimente les bougies pendant un cycle de quelques secondes à quelques minutes selon la température extérieure. Le crayon incandescent de la bougie peut dépasser 800 à 1 000 °C selon le type (bougies métal classiques vs bougies céramique à régulation rapide). Cette montée en température est indiquée au conducteur par le voyant préchauffage (symbole bobine chauffante) qui s'éteint lorsque les bougies ont atteint leur température de service.</p>
<p>Sur les moteurs diesel modernes Euro 5 et Euro 6, les bougies de préchauffage céramique à régulation rapide atteignent leur température nominale en moins de 2 secondes, rendant le temps d'attente de préchauffage quasi imperceptible. Elles remplissent également un second rôle : maintenir la température de combustion stable pendant les premières minutes de fonctionnement à froid, réduisant les émissions de particules et l'odeur de gazole non brûlé.</p>
<p>Les pièces directement liées au système de préchauffage sont le <strong>boîtier de préchauffage</strong> (centrale électronique qui pilote les bougies), le <strong>démarreur</strong> et la <strong>batterie</strong> qui fournissent l'énergie électrique nécessaire.</p>$qm_txt$),
    ('172', '243', 'S2', '2b7a8d948594187a4ca606ba7966628a', 'b6f5ad7404b545debe38f88a7c614f36',
     'Quand changer les bougie de préchauffage :',
     $qm_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Démarrage long ou difficile par temps froid<br>- Voyant préchauffage allume plus reste<br>- Fumée blanche au démarrage qui persiste<br>- Ratés moteur à froid les premières secondes<br>- Odeur de gazole non brûlé au démarrage<br>- Plus de 100 000 km sans remplacement diesel$qm_txt$),
    ('conseil-243-S3-1771439236450', '243', 'S3', '9b09699ac046924d9f9c2791597c66b7', 'ab7a76c752b06811d9bc93b065b1f68c',
     'Comment choisir vos bougie de préchauffage :',
     $qm_txt$<p>Choisir la bonne bougie de préchauffage est déterminant pour garantir un démarrage fiable des moteurs diesel par temps froid. Une bougie inadaptée — mauvaise tension nominale, longueur incorrecte — peut entraîner des démarrages longs, des ratés moteur à froid ou un endommagement du calculateur de préchauffage.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence constructeur est obligatoire, les bougies ne sont pas interchangeables entre motorisations</li>
  <li><strong>Motorisation diesel exacte</strong> — cylindrée, variante d'injection (DPF, common rail) et année conditionnent la référence</li>
  <li><strong>Tension nominale</strong> — 11V ou 4,4V selon la technologie (bougies rapides à faible tension sur les véhicules récents)</li>
  <li><strong>Longueur de tige</strong> — une bougie trop longue peut percuter le piston, une bougie trop courte ne chauffe pas correctement la chambre</li>
  <li><strong>Remplacer le jeu complet</strong> — changer une bougie seule sur un moteur 4 cylindres laisse les autres en fin de vie</li>
  <li><strong>Vérifier le boîtier de préchauffage</strong> — si plusieurs bougies tombent en panne simultanément, le boîtier peut être défaillant</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Bosch, Valeo — équipementiers d'origine sur les principales motorisations diesel européennes</li>
  <li><strong>Standard :</strong> Febi, Meyle — équivalents OES fiables pour les applications courantes</li>
  <li><strong>Budget :</strong> Ridex, Topran — adaptables, vérifier la tension nominale et la longueur avant commande</li>
</ul>

$qm_txt$),
    ('173', '243', 'S4_DEPOSE', '0b8e6e5190bde3c8a0d51e885d3e2852', '65d65bf0f4ad98852b36c473e05e4e37',
     'Comment déposer les bougies de préchauffage diesel ?',
     $qm_txt$<p>Le démontage des bougies de préchauffage est accessible sur la plupart des moteurs diesel, mais le grippage des bougies dans la culasse est le risque principal. Une bougie grippée forcée casse dans la culasse, imposant une réparation nettement plus complexe et coûteuse. Deux précautions fondamentales : suivre la température de démontage indiquée par la notice et utiliser un dégrippant en avance, moteur froid.</p>
<ol>
<li><strong>Localiser les bougies de préchauffage</strong> — Elles sont vissées dans la culasse, une par cylindre, et reconnaissables à leur connecteur électrique individuel (fil fin vs le connecteur épais des injecteurs). Sur la plupart des moteurs diesel 4 cylindres, elles sont alignées en rangée sur le côté du bloc.</li>
<li><strong>Débrancher la batterie (borne négative)</strong> — Les bougies sont alimentées en 11 V ou 5 V directement depuis le boîtier de préchauffage. Travailler sous tension expose au risque de court-circuit sur le câblage d'alimentation des bougies.</li>
<li><strong>Débrancher les connecteurs électriques</strong> — Pincer le verrou de chaque connecteur et tirer perpendiculairement. Ne pas tirer sur le câble. Photographier les connexions avant dépose si les connecteurs sont similaires.</li>
<li><strong>Appliquer un dégrippant si nécessaire</strong> — Moteur arrêté et froid, pulvériser du dégrippant à la base du filetage de chaque bougie. Le dégrippant est très inflammable : ne l'utilisez jamais sur une pièce chaude, ni près d'une flamme ou d'une étincelle. Attendre au minimum 15 minutes. Ne pas laisser le produit couler dans les puits de bougies — obturer avec un chiffon propre si nécessaire.</li>
<li><strong>Respecter la température prévue</strong> — Suivre la notice du moteur. Si elle demande un moteur tiède, confier le démontage à un atelier : le moteur et l'échappement brûlent, et le dégrippant peut prendre feu. Ne jamais chauffer la culasse à la flamme pour débloquer une bougie grippée.</li>
<li><strong>Dévisser avec une clé à bougie adaptée</strong> — Utiliser une clé à bougie de préchauffage (généralement 10 mm ou 12 mm selon le modèle), à douille hexagonale profonde avec joint universel si l'accès est difficile. Appliquer un couple progressif, jamais brusque.</li>
<li><strong>En cas de résistance excessive : stop</strong> — Si la bougie résiste après application du dégrippant, ne pas forcer. Laisser agir le dégrippant plus longtemps ou consulter un atelier équipé d'outillage d'extraction de bougies brisées.</li>
<li><strong>Extraire les bougies et inspecter le filetage de culasse</strong> — Observer l'état du filetage dans la culasse. Des traces de corrosion importantes peuvent nécessiter un nettoyage ou un refiletage avant repose des bougies neuves.</li>
</ol>$qm_txt$),
    ('174', '243', 'S4_REPOSE', '9a48850082978ce9ed86041b89d5e2d6', '904928e3ecac8eb187d70cf02d209910',
     'Repose et remontage : bougie de préchauffage',
     $qm_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage des bougies de préchauffage sur un moteur diesel exige du soin : le filetage dans la culasse, souvent fragilisé par la chaleur et la corrosion, supporte mal les erreurs de serrage. Si le moteur était chaud lors du démontage, attendez qu'il soit redescendu à température ambiante — le métal dilaté rend le serrage imprecis.</p>
<ol>
<li>Vérifiez que les <b>bougies de préchauffage neuves</b> sont identiques aux bougies déposées : type (crayon standard, céramique ou autorégulée), diamètre du filetage et longueur. Ne mélangez pas des types différents sur le même moteur.</li>
<li>Contrôlez l'état du <b>boîtier de préchauffage</b> et des fils d'alimentation électrique des bougies. Un boîtier défaillant grillera les nouvelles bougies rapidement.</li>
<li>Appliquez un léger film de graisse anti-grippage à haute température sur le filetage des bougies neuves (sans en mettre sur la tige chauffante ni sur la zone de contact électrique).</li>
<li>Vissez chaque <b>bougie de préchauffage</b> à la main jusqu'à la butée, sans forcer. Si vous sentez une résistance avant la butée, arrêtez — le filetage dans la culasse est peut-être endommagé.</li>
<li>Serrez les bougies au couple prescrit à l'aide d'une <b>clé dynamométrique</b> : en général entre 8 et 15 Nm selon le type de bougie et le constructeur (valeur exacte dans la fiche technique). Un sur-serrage fissure la céramique ou abîme le filetage culasse ; un sous-serrage provoque des fuites de compression.</li>
<li>Rebranchez les <b>connecteurs électriques</b> de chaque bougie en vous assurant du bon verrouillage. Vérifiez que les fils ne sont pas sous tension mécanique.</li>
<li>Rebranchez la <b>batterie</b>.</li>
<li>Mettez le contact sans démarrer et observez le comportement du <b>voyant de préchauffage</b> : il doit s'allumer brièvement puis s'éteindre. S'il reste allumé ou clignote, vérifiez le connecteur ou le boîtier de préchauffage.</li>
<li>Démarrez le moteur et contrôlez l'absence de raté à froid, de fumée blanche persistante et d'odeur de gazole non brûlé.</li>
<li>Effacez les codes défaut OBD mémorisés avant l'intervention à l'aide d'un outil de diagnostic.</li>
</ol>$qm_txt$),
    ('conseil-243-S5-1771439201267', '243', 'S5', '27b1f4cd2ce4d1b1803d1a3571da36d3', '7e0bc32014f03f9c7a560e3525934e27',
     'Erreurs à éviter avec les bougie de préchauffage :',
     $qm_txt$<p>Lors du remplacement des bougies de préchauffage, voici les erreurs les plus fréquentes :</p>
<ol>
<li><strong>Ne pas tester chaque bougie individuellement avant remplacement</strong> — Un démarrage difficile peut être causé par une seule bougie défaillante. Remplacer toutes les bougies sans diagnostic préalable augmente inutilement le coût → Tester chaque bougie avec un multimètre (résistance) ou un testeur de bougies de préchauffage pour identifier celles qui sont défaillantes.</li>
<li><strong>Déposer les bougies à chaud</strong> — Les bougies de préchauffage se vissent dans la culasse. À chaud, le métal est dilaté et le filetage peut s'arracher → Laisser le moteur refroidir complètement avant de déposer les bougies.</li>
<li><strong>Forcer une bougie dont le filetage est grippé</strong> — Sur les moteurs diesel âgés, les bougies peuvent être corrodées et grippées dans la culasse. Forcer risque de casser la bougie et d'obliger un extracteur → Utiliser un produit dégrippant, laisser agir, puis dévisser avec un couple progressif.</li>
<li><strong>Monter des bougies de mauvaise longueur de tige</strong> — Une bougie trop longue entre en contact avec le piston et provoque des dommages moteur graves → Vérifier la longueur de tige et la tension nominale (11 V, 4,4 V selon technologie) correspondant au moteur.</li>
<li><strong>Ne pas vérifier le boîtier de préchauffage après remplacement</strong> — Si le boîtier de préchauffage est défaillant, les bougies neuves ne recevront pas la tension correcte et les problèmes de démarrage persisteront → Faites contrôler le circuit de préchauffage en atelier.</li>
</ol>$qm_txt$),
    ('conseil-243-S6-20260301', '243', 'S6', '9d2dae51fc2f0b982178621b9a62a73b', '6aadff6f5599603020992fad2a51f1a3',
     NULL,
     $qm_txt$<p>Après le remplacement de vos bougies de préchauffage, effectuez ces vérifications dans l'ordre.</p>
<ul>
  <li>Vérifier le couple de serrage de chaque bougie selon la fiche technique constructeur : un serrage insuffisant provoque une fuite de compression, un serrage excessif casse le filetage dans la culasse</li>
  <li>Contrôler que le voyant de préchauffage s'allume au démarrage puis s'éteint en moins de 15 secondes à température ambiante</li>
  <li>Tester le démarrage à froid dès que la température descend sous 5°C : aucune fumée blanche persistant au-delà de 2 minutes n'est acceptable</li>
  <li>S'assurer de l'absence d'odeur de gazole non brûlé à l'échappement moteur en température</li>
  <li>Effectuer une lecture de codes à la valise OBD après 50 km : vérifier l'absence de tout code lié au préchauffage (P0380, P0381, P0670 à P0679)</li>
  <li>Pour un remplacement à plus de 100 000 km, contrôler simultanément le boîtier de préchauffage et les connecteurs des bougies</li>
</ul>
<p>Retrouvez les spécifications techniques sur <a href="/reference-auto/bougie-de-prechauffage">la fiche référence bougie de préchauffage</a>.</p>$qm_txt$),
    ('conseil-243-S_GARAGE-1775230044266', '243', 'S_GARAGE', '53a4ee3938bd41dac88b48e1170221a2', '3f1ab3a132b35ffda44e158b3d407981',
     'Quand confier le remplacement du bougie de préchauffage à un professionnel :',
     $qm_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$qm_txt$),
    ('conseil-243-S7-1771439201318', '243', 'S7', '8d404880823aa457b5380ca6257b24f1', 'b63f58876f964c9b5776b17e701d2765',
     'Pièces à contrôler et à remplacer avec les bougies de préchauffage',
     $qm_txt$<p>Un démarrage difficile à froid ne vient pas toujours des bougies de préchauffage. Contrôlez aussi ces pièces du moteur diesel :</p>
<ul>
<li><strong><a href="/pieces/boitier-de-prechauffage-1750.html">Boîtier de préchauffage</a></strong> : Il commande le chauffage des bougies. Si le voyant reste allumé avec des bougies neuves, faites-le contrôler.</li>
<li><strong><a href="/pieces/filtre-a-carburant-9.html">Filtre à carburant</a></strong> : Vérifiez la date de son dernier remplacement. S'il sépare l'eau du carburant, purgez-le comme l'indique la notice du constructeur.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Si le moteur démarre toujours mal avec des bougies neuves, faites tester les injecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Batterie</span></strong> : Faites-la tester avant l'hiver. Trop faible, elle chauffe mal les bougies et peut faire croire à une panne de bougie.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : Faites mesurer sa tension de charge : s'il charge mal, les signes peuvent être les mêmes.</li>
<li><strong><a href="/pieces/sonde-de-refroidissement-830.html">Sonde de refroidissement</a></strong> : Elle indique si le moteur est froid. En panne, elle peut empêcher le préchauffage et rendre le démarrage difficile.</li>
</ul>$qm_txt$),
    ('conseil-243-S8-1771439236514', '243', 'S8', 'ef8bb3ba9fc46838a118b40cfd930a25', 'fcadeb1b1a9de9e47b69417cee79580f',
     'Questions fréquentes sur les bougie de préchauffage :',
     $qm_txt$<details><summary><b>Bougie de préchauffage OE ou adaptable ?</b></summary><p>Les bougies OES (Beru, Bosch, NGK) sont de qualité équivalente à l'OE. Vérifiez le type : crayon standard, céramique ou autorégulée selon votre moteur.</p></details>
<details><summary><b>Comment savoir si mes bougies de préchauffage sont HS ?</b></summary><p>Démarrage difficile à froid, voyant préchauffage anormal, test à l'ohmmètre (résistance infinie = bougie HS), fumée blanche persistante.</p></details>
<details><summary><b>Tous les combien changer les bougies de préchauffage ?</b></summary><p>Entre 80 000 et 120 000 km selon type. Les bougies céramique durent plus longtemps. À vérifier tous les 60 000 km sur diesel.</p></details>
<details><summary><b>Peut-on changer les bougies de préchauffage soi-même ?</b></summary><p>Oui mais attention au grippage. Travailler moteur froid, sauf consigne contraire de la notice, utiliser un dégrippant loin de toute pièce chaude, ne pas forcer. Risque de casse dans la culasse si grippée.</p></details>
<details><summary><b>Quelle erreur éviter avec les bougies de préchauffage ?</b></summary><p>Ne jamais forcer une bougie grippée. Utiliser le bon couple de serrage. Changer les 4 même si une seule est HS. Laisser refroidir avant test.</p></details>$qm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qm_r3_bougie_prechauffage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QM r3_bougie_prechauffage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qm_r3_bougie_prechauffage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qm_r3_bougie_prechauffage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_bougie_prechauffage_retour)) THEN
    RAISE EXCEPTION 'mandat QM r3_bougie_prechauffage_retour : une autre colonne a changé';
  END IF;
END
$qm_r3_bougie_prechauffage_retour$;
