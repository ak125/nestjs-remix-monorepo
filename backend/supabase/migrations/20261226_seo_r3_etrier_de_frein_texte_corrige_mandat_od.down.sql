-- =============================================================================
-- Retour de 20261226_seo_r3_etrier_de_frein_texte_corrige_mandat_od.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $od_etrier_de_frein_r3_retour$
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
  CREATE TEMP TABLE od_etrier_de_frein_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO od_etrier_de_frein_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('100', '78', 'S1', 'a1902d921b1a357c7a193eb74ad5c2d0', 'd57188f1019117dc6e4af3554e11de56',
     'Avant de commencer',
     $od_txt$Les <b>étriers de frein</b> jouent le rôle de support et de guide dans le circuit de freinage également composé <b><a href="/pieces/plaquette-de-frein-402.html">des&nbsp;plaquettes de frein&nbsp;avant ou arrière</a></b>&nbsp;et des pistons de l'étrier. Les <b>étriers de frein</b> transforment l'huile du circuit hydraulique en énergie mécanique, qui permet ensuite aux pistons de pousser <b><a href="/pieces/plaquette-de-frein-402.html">les plaquettes de frein gauche ou droite</a></b> sur <b><a href="/pieces/disque-de-frein-82.html">le&nbsp;disque de frein #LinkGamme_82#&nbsp;gauche ou droit</a></b> pour ralentir ou de freiner le véhicule.<br>Il existe deux types d'<b>étrier de frein</b>&nbsp;:<br>- <b>L'étrier de frein flottant</b> (coulissant)&nbsp;: Seule la plaquette intérieure est poussée contre <b><a href="/pieces/disque-de-frein-82.html">le disque de frein de la voiture</a></b> par un ou plusieurs pistons. La plaquette extérieure subit la pression grâce à un système coulissant reliant les deux plaquettes. L'étrier flottant est le système de freinage le plus connu.<br>- <b>L'étrier de frein</b> fixe&nbsp;: Le pincement <b><a href="/pieces/plaquette-de-frein-402.html">des plaquettes de frein&nbsp;de la voiture</a></b> sur le <b>disque de frein</b> se fait à l'aide d'un ou plusieurs pistons qui sont situés de part et d'autre du disque. Généralement l'étrier fixe est utilisé sur les voitures performantes.<br><br><a href="/reference-auto/etrier-de-frein">En savoir plus : étrier de frein — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-etrier-de-frein">Bruit Étrier de frein : causes et diagnostic</a></p>$od_txt$),
    ('101', '78', 'S2', '5b3c2bc027c039e2b3816cdeb7283ecc', 'bba5901716c72456013cd796b903dbee',
     'Quand changer les étrier de frein :',
     $od_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Usure asymétrique plaquettes plus usée<br>- Véhicule qui tire d un côté au freinage<br>- Roue anormalement chaude après roulage<br>- Fuite de liquide de frein au niveau de l'étrier<br>- Pédale de frein dure ou spongieuse<br>- Bruit de frottement permanent piston grippé$od_txt$),
    ('conseil-78-S2_DIAG-1774724209543', '78', 'S2_DIAG', '35ecbd5798c542c486ca55c3ac7fe8e2', '6f8d9eeec962134b7e4d171effcc0a16',
     'Diagnostic rapide des étrier de frein :',
     $od_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Usure asymétrique plaquettes plus usée</td><td>localiser source et vérifier usure mécanique</td><td>Observer : usure asymétrique plaquettes plus usée ?</td></tr><tr><td>Véhicule qui tire d un côté au freinage</td><td>identifier origine fuite et vérifier joints</td><td>Observer : véhicule qui tire d un côté au freinage ?</td></tr><tr><td>Roue anormalement chaude après roulage</td><td>remplacement préventif recommandé</td><td>Observer : roue anormalement chaude après roulage ?</td></tr><tr><td>Fuite de liquide de frein au niveau de l'étrier</td><td>localiser source et vérifier usure mécanique</td><td>Fuite de liquide de frein au niveau de l'étrier ?</td></tr><tr><td>Pédale de frein dure ou spongieuse</td><td>localiser source et vérifier usure mécanique</td><td>Observer : usure asymétrique plaquettes plus usée ?</td></tr><tr><td>Bruit de frottement permanent piston grippé</td><td>localiser source et vérifier usure mécanique</td><td>Observer : usure asymétrique plaquettes plus usée ?</td></tr></tbody></table>$od_txt$),
    ('99', '78', 'S3', '42cadaabce91482ce6f2db8fb5cb022d', '2c09aa5026c81ba4bfede81cd879c687',
     'Comment choisir vos étrier de frein :',
     $od_txt$Pour choisir les bons étrier de frein pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>- Vérifier : usure asymétrique plaquettes plus usée<br>- Vérifier : véhicule qui tire d un côté au freinage<br>- Vérifier : roue anormalement chaude après roulage<br>- Vérifier : fuite de liquide de frein au niveau de l'étrier<br>- Vérifier : pédale de frein dure ou spongieuse<br>- Vérifier : bruit de frottement permanent piston grippé<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/etrier-de-frein">guide d'achat étrier de frein</a> — comparatif marques, critères de choix et prix.</p>$od_txt$),
    ('102', '78', 'S4_DEPOSE', '387c0c98918ded77edbeaba6634b18d3', 'a209fec7b9406fa593ffafc40a5477a1',
     'Procédure de remplacement des étrier de frein :',
     $od_txt$<b>1.</b> Desserrez les boulons de roue, levez et calez le véhicule sur chandelles.<br><b>2.</b> Démontez la roue.<br><b>3.</b> Débranchez le connecteur du capteur d'usure de plaquettes (si équipé).<br><b>4.</b> Débranchez le flexible de frein de l'étrier (préparez un bouchon ou pincez le flexible pour limiter la perte de liquide).<br><b>5.</b> Dévissez les deux vis de fixation de l'étrier (colonnettes ou vis de support).<br><b>6.</b> Retirez l'étrier et les plaquettes.<br><b>7.</b> Nettoyez le support d'étrier et les glissières au nettoyant frein.$od_txt$),
    ('103', '78', 'S4_REPOSE', '26bdc88615ff2cca5d6b701e924ec3eb', '007cd53556a6a44793982c68752befab',
     'Repose et remontage : étrier de frein',
     $od_txt$<p>Le remontage de l'étrier de frein est une opération de sécurité : une purge incomplète, un piston mal repoussé ou un flexible tordu peuvent provoquer un freinage asymétrique ou une perte de pression hydraulique au premier freinage d'urgence. Respectez l'ordre des étapes ci-dessous sans improvisation.</p>
<ol>
  <li>Vérifiez que l'<b>étrier neuf</b> (ou reconditionné) est identique à celui déposé : position du flexible, sens de montage, diamètre du piston. Ne montez jamais l'étrier gauche à droite.</li>
  <li>Contrôlez l'état d'usure des <b><a href="/pieces/disque-de-frein-82.html">disques de frein</a></b> et des <b><a href="/pieces/plaquette-de-frein-402.html">plaquettes</a></b> : si l'épaisseur résiduelle est inférieure aux cotes constructeur, remplacez-les simultanément pour conserver l'équilibre de freinage.</li>
  <li>Nettoyez le <b>porte-étrier</b> et les glissières avec un nettoyant frein. Appliquez de la graisse haute température spécifique étrier sur les glissières et les portées de plaquettes — sans jamais en mettre sur les surfaces de friction.</li>
  <li>Repoussez le <b>piston de l'étrier</b> complètement dans son logement avec un repousse-piston ou un outil à cames (étriers arrière à vis). Gardez le bouchon du maître-cylindre entrebâillé pour éviter la surpression dans le circuit.</li>
  <li>Installez les <b>plaquettes de frein neuves</b> dans le porte-étrier en vérifiant le bon engagement des ressorts anti-bruit et des cales de plaquettes.</li>
  <li>Posez l'<b>étrier</b> sur le porte-étrier et serrez les colonnettes de guidage au couple préconisé (typiquement 25 à 35 N·m pour les colonnettes, 100 à 120 N·m pour les vis de fixation de l'étrier selon le modèle).</li>
  <li>Reconnectez le <b><a href="/pieces/flexible-de-frein-83.html">flexible de frein #LinkGamme_83#</a></b> sur l'étrier sans le vriller. Serrez le raccord au couple (15 à 17 N·m). Si le flexible est craquelé ou tordu, remplacez-le maintenant.</li>
  <li>Resserrez le <b>câble de frein à main #LinkGamme_124#</b> sur l'étrier arrière si déposé, et ajustez la tension selon les préconisations.</li>
  <li>Purgez le <b>circuit de freinage</b> par la vis de purge de l'étrier : appuyez lentement sur la pédale, ouvrez la vis, fermez avant de relâcher. Répétez jusqu'à un jet de liquide sans bulle. Maintenez le niveau dans le bocal tout au long de la purge.</li>
  <li>Remontez la <b>roue</b>, descendez le véhicule et serrez les écrous de roue en croix au couple (110 à 130 N·m selon véhicule). Effectuez 5 à 6 freinages progressifs depuis 50 km/h avant tout freinage d'urgence pour permettre le rodage des plaquettes.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/etrier-de-frein">fiche technique Étrier de frein</a>.</p>$od_txt$),
    ('995e3dc4-5d70-47a3-9bf8-a6644561dc7c', '78', 'S5', '6c3b661fcc5b89b8a19e758ae2eaca77', '2ac56ee74b09c40469384591660cf9b5',
     'Erreurs à éviter avec les étrier de frein :',
     $od_txt$<p>Lors du remplacement d'un étrier de frein, certaines erreurs reviennent fréquemment et compromettent la sécurité du freinage.</p>
<ol>
  <li><strong>Montage d'un étrier de mauvaise position (avant/arrière, gauche/droite)</strong> — les étriers ne sont pas interchangeables entre essieux ni entre côtés → vérifier la référence exacte pour chaque position de montage avant la commande</li>
  <li><strong>Oubli de purger le circuit hydraulique après remplacement</strong> — l'air dans le circuit hydraulique rend la pédale molle et inefficace → toujours purger le circuit de frein complètement après tout remplacement d'étrier</li>
  <li><strong>Réutilisation des vieilles plaquettes avec un étrier neuf</strong> — les plaquettes usées ne s'adaptent pas correctement à un nouveau piston d'étrier → remplacer plaquettes et étrier ensemble pour garantir la géométrie de contact</li>
  <li><strong>Mauvais couple de serrage des vis de fixation</strong> — un étrier mal serré peut se desserrer en frenage → se référer aux valeurs constructeur, la valeur varie selon le modèle de véhicule</li>
  <li><strong>Oubli de lubrifier les glissières d'étrier</strong> — des glissières sèches provoquent un blocage de l'étrier, une usure asymétrique des plaquettes et une surchauffe → graisser les glissières avec une graisse haute température spécifique frein</li>
</ol>$od_txt$),
    ('conseil-78-S_GARAGE-1772759598522', '78', 'S_GARAGE', 'fdc61c7a34b71418c8d67bc552eae5fa', '0f06b789ebfdc879fa6f20f8c268d18d',
     'Quand confier le remplacement des étrier de frein à un professionnel :',
     $od_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$od_txt$),
    ('1ba190f8-f197-424f-bbc1-cb9197c17a4f', '78', 'S6', 'b4c04e9796dd89b6fd2f8bf475d76c1c', 'd5ede1da7d7b46a45747401daae088a0',
     'Vérification finale et essai routier',
     $od_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier le serrage de toutes les vis de fixation (colonnettes et support) au couple constructeur</li>
<li>Contrôler l'absence de fuite au raccord du flexible de frein #LinkGamme_83# et autour du piston</li>
<li>Vérifier le niveau de liquide de frein dans le bocal (compléter si nécessaire après purge)</li>
<li>Vérifier que le flexible n'est ni tordu, ni en contact avec un élément mobile (disque, roue)</li>
<li>Pomper la pédale de frein : elle doit devenir ferme après 3 à 5 appuis</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Démarrer sur un parking : freinage doux à 10 km/h, vérifier que le véhicule freine droit</li>
<li>Augmenter progressivement : 30, 50, puis 70 km/h avec des freinages normaux</li>
<li>Vérifier l'absence de tirage latéral (le véhicule ne doit pas dévier au freinage)</li>
<li>Après 2-3 km, s'arrêter et toucher les jantes : les deux côtés doivent être à température similaire</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle ou qui s'enfonce, tirage net d'un côté, fuite de liquide visible, odeur de brûlé localisée sur une roue, surchauffe d'une jante.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-etrier-de-frein">Bruit Étrier de frein : causes et diagnostic</a></p>$od_txt$),
    ('727c2108-f3dd-4996-8dc8-db954c52d31f', '78', 'S8', 'c3233c69e2d05d88a86a531050be4be5', '071c996ec0abd4f223a1e45e57f517f6',
     'Questions fréquentes sur les étrier de frein :',
     $od_txt$<details><summary><b>Étrier neuf ou échange standard ?</b></summary><p>L'échange standard est 30 à 50% moins cher et de qualité équivalente. Vérifiez la consigne (noyau à retourner) et l'état du noyau : tout choc ou corrosion profonde peut invalider la reprise. Pour un étrier de frein à main électrique (EPB), privilégiez le neuf — la réparation est plus délicate.</p></details>

<details><summary><b>Comment savoir si mon étrier est grippé ?</b></summary><p>Trois signes principaux : usure asymétrique des plaquettes (une seule usée), véhicule qui tire d'un côté au freinage, roue anormalement chaude après roulage (tester prudemment avec la main à 20 cm). Un test complémentaire : desserrez le flexible d'étrier après freinage — si la roue tourne librement, l'étrier était en cause.</p></details>

<details><summary><b>Faut-il purger après changement d'étrier ?</b></summary><p>Oui, obligatoirement. Le circuit a été ouvert lors de la dépose — de l'air est entré. Purgez par gravité, avec un purgeur automatique ou par la méthode à deux personnes. Commencez par la roue la plus éloignée du maître-cylindre. Sans purge, la pédale sera spongieuse et le freinage dangereux.</p></details>

<details><summary><b>Peut-on réparer un étrier grippé ?</b></summary><p>Parfois, en remplaçant le kit de réparation (piston + joints en EPDM ou HNBR + soufflet). Rentable si le corps de l'étrier est intact et non corrodé. Mais souvent plus économique et plus fiable de remplacer l'étrier complet — surtout si la corrosion est avancée ou si le piston est rayé.</p></details>

<details><summary><b>Quelle erreur éviter avec les étriers ?</b></summary><p>Ne jamais appuyer sur la pédale de frein avec un étrier déposé — le piston s'éjecte et endommagé les joints. Ne pas tordre le flexible lors de la dépose. Toujours graisser les coulisseaux (graisse haute température). Ne pas mélanger du liquide de frein DOT 3 et DOT 4 sans purge complète.</p></details>

<details><summary><b>Quelle différence entre les joints d'étrier EPDM et HNBR ?</b></summary><p>Les joints EPDM (Éthylène Propylène Diène Monomère) sont les plus courants : excellente résistance aux liquides de frein glycol (DOT 3, DOT 4, DOT 5.1), bonne résistance thermique jusqu'à 150°C. Les joints HNBR (Nitrile Butadiène Hydrogéné) sont plus résistants à l'abrasion et aux huiles, utilisés sur certains étriers sport haute performance. Vérifiez la compatibilité du kit de réparation avec votre type d'étrier.$od_txt$),
    ('48eebcdd-afe0-4d78-9f19-33221f7fad40', '78', 'META', 'eab3e372aea5e12a3a09013f1d5e6484', '7c72c46959d99cf59b49c8f7c9165ffd',
     'Conseils de remplacement des étriers de frein',
     'Guide complet pour remplacer vos étriers de frein : erreurs à éviter, vérification après montage, purge du circuit et FAQ pour un freinage sûr.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM od_etrier_de_frein_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 76 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM od_etrier_de_frein_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76 AND p.skp_pg_id = 78;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'e5580707848b224bbcc52d19c5d2b594' THEN
    RAISE NOTICE 'mandat OD etrier_de_frein_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '132eeafe16a8af3151819ec39171925b' THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '132eeafe16a8af3151819ec39171925b' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM od_etrier_de_frein_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM od_etrier_de_frein_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM od_etrier_de_frein_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM od_etrier_de_frein_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Etrier de frein grippe : symptomes, reparation, prix'::text,
           'meta_description', 'Voiture qui tire au freinage, plaquettes usees d un cote, roue chaude ? Guide complet etrier de frein : degrippage, remplacement et pieces a verifier.'::text)
   WHERE p.skp_id = 76 AND p.skp_pg_id = 78
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '132eeafe16a8af3151819ec39171925b';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76)
     OR 'e5580707848b224bbcc52d19c5d2b594' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$od_etrier_de_frein_r3_retour$;
