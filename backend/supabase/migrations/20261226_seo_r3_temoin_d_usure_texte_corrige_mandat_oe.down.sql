-- =============================================================================
-- Retour de 20261226_seo_r3_temoin_d_usure_texte_corrige_mandat_oe.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- La ligne S3 revient telle que le mandat OC la laisse, sans le lien vers le guide d'achat.

DO $oe_temoin_d_usure_r3_retour$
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
  CREATE TEMP TABLE oe_temoin_d_usure_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oe_temoin_d_usure_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('299', '407', 'S1', '49df6cd02d4ff3798e1ccdb1c07ac286', '6e0516f525f79d405ffda370313206d4',
     'Rôle d''un témoin d''usure :',
     $oe_txt$Le <b>témoin d'usure</b> est un capteur incorporé dans la <b><a href="/pieces/plaquette-de-frein-402.html">plaquette de frein #LinkGamme_402# du voiture</a></b>. Son rôle est d'envoyer un signal sonore ou lumineux sur le tableau de bord pour avertir le conducteur lorsqu'il détecte <b><a href="/pieces/plaquette-de-frein-402.html">la limite d'usure des plaquettes de frein</a></b>. Lorsque <b><a href="/pieces/plaquette-de-frein-402.html">les plaquettes de frein sont usées</a></b> le contact ferme un circuit électrique ce qui va allumer le <b>témoin d'usure</b> sur le tableau de bord. Dés que le <b>témoin d'usure</b> s'allume nous vous conseillons de contrôlez l'état des <b>plaquettes de frein</b> et de les remplacées si nécessaire pour éviter tous risques d'usure d'autres composants dans le système de freinage (<b><a href="/pieces/disque-de-frein-82.html">disques de frein</a></b>, <b><a href="/pieces/etrier-de-frein-78.html">étriers de frein</a></b>).&nbsp;&nbsp;<br><br><a href="/reference-auto/temoin-d-usure">En savoir plus : témoin d'usure — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-temoin-d-usure">Bruit Témoin d'usure : causes et diagnostic</a></p>$oe_txt$),
    ('300', '407', 'S2', '75b7c632d33eacfe7c424b3b35a9fec5', '06c7af8289e348a394bb91ec64d53d93',
     'Quand changer les témoin d''usure :',
     $oe_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Voyant usure frein allume au tableau de bord<br>- Sifflement métallique freinage témoin acoustique<br>- Voyant allume en permanence même plaquettes neuves<br>- Connecteur du témoin débranché ou coupé<br>- Fil du témoin fondu par frottement sur disque<br>- Freinage dégradé malgré absence de voyant<br>- Odeur de brûlé si frottement du fil<br>- Plus de 30 000 km avec témoin non vérifié<br>- Comment fonctionne le témoin d'usure des plaquettes - Fonctionnement d'une auto - Contrôle technique - Savoir trouver une panne - Voiture électrique - 1) Témoin sonore (ancien procédé) - 2) Capteur d'usure électrique<br>- ## 1) Témoin sonore (ancien procédé) Les témoins d'usure qui existaient avant les versions électroniques sont de petites strates intégrées dans les plaquettes de frein, situées tout en amont de la...<br>- ## 2) Capteur d'usure électrique Un petit capteur électrique est intégré à la plaquette de frein #LinkGamme_402#. Il est composé de deux fils électriques conducteurs qui sont séparés par une couche isolante. Lorsque...$oe_txt$),
    ('conseil-407-S3-1771439265841', '407', 'S3', 'a24e3d305754d27c326f668204a595a5', '5daac8bc94d92bf69fadf722edae6222',
     'Comment choisir vos témoin d''usure :',
     $oe_txt$Pour choisir les bons témoin d'usure pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>- Vérifier : voyant usure frein allume au tableau de bord<br>- Vérifier : sifflement métallique freinage témoin acoustique<br>- Vérifier : voyant allume en permanence même plaquettes neuves<br>- Vérifier : connecteur du témoin débranché ou coupé<br>- Vérifier : fil du témoin fondu par frottement sur disque<br>- Vérifier : freinage dégradé malgré absence de voyant<br>- Vérifier : odeur de brûlé si frottement du fil<br>- Vérifier : plus de 30 000 km avec témoin non vérifié<br>- Vérifier : Voyant usure frein allume au tableau de bord<br>- Vérifier : Sifflement métallique freinage témoin acoustique<br>- Vérifier : Freinage dégradé malgré absence de voyant$oe_txt$),
    ('301', '407', 'S4_DEPOSE', '89fb05716a150d794d4c5e7ded4713fa', '1ec6711f55230e3d3814451fa6009ad5',
     'Diagnostic des témoin d''usure :',
     $oe_txt$<b>1.</b> Lever le véhicule et déposer la roue.<br><b>2.</b> Localiser le connecteur du témoin d'usure sur l'étrier de frein ou derrière le moyeu.<br><b>3.</b> Débrancher le connecteur électrique du témoin (clip ou languette).<br><b>4.</b> Retirer le témoin de son logement dans la plaquette de frein — il est enfiche ou clipse dans la garniture.<br><b>5.</b> Vérifier que le nouveau témoin correspond (longueur du fil, type de connecteur, essieu avant ou arrière).<br><b>6.</b> Enficher le témoin neuf dans le logement de la plaquette neuve AVANT de monter la plaquette sur l'étrier.<br><b>7.</b> Rebrancher le connecteur et vérifier que le voyant s'éteint au tableau de bord contact mis.$oe_txt$),
    ('302', '407', 'S4_REPOSE', '6a987cea64494f9fd1373c0b8eb6ef52', '0d410e606396e2ffcc55f965380ac77d',
     'Repose et remontage : témoin d''usure',
     $oe_txt$<p>La repose du témoin d'usure est une opération rapide mais dont deux erreurs classiques génèrent des appels de garantie : oublier de brancher le connecteur après remontage des plaquettes, et laisser le câble frotter contre le disque de frein #LinkGamme_82#. Ces deux erreurs produisent un voyant d'usure allumé ou une odeur de brûlé alors que les plaquettes sont neuves.</p>
<ol>
  <li>Vérifiez que le <b>témoin d'usure</b> neuf est identique à celui démonté : type électrique (connecteur) ou acoustique (languette intégrée à la plaquette), nombre de broches, référence.</li>
  <li>Changez systématiquement les <b>plaquettes de frein</b> lors du remplacement du témoin électrique — le témoin est à usage unique et ne doit pas être réutilisé avec les anciennes plaquettes même si elles semblent encore valables.</li>
  <li>Contrôlez l'état du <b>disque de frein</b> associé : un disque en dessous de l'épaisseur minimale (gravée sur la tranche) doit être remplacé simultanément pour garantir l'efficacité du nouveau jeu de plaquettes.</li>
  <li>Contrôlez le fonctionnement de l'<b>étrier de frein</b> : un piston coincé ou un coulisse au grippé empêche le recul correct de la plaquette et use le témoin neuf en quelques semaines.</li>
  <li>Passez le câble du <b>témoin d'usure</b> dans son cheminement d'origine en maintenant une distance d'au moins 10 mm entre le câble et la surface du disque en rotation — vérifiez le cheminement avec l'étrier en position finale avant de remonter la roue.</li>
  <li>Enfichez le connecteur électrique du témoin sur son support jusqu'au déclic de verrouillage. Tirez légèrement sur le câble pour confirmer la solidité du branchement.</li>
  <li>Remontez les <b>plaquettes de frein</b> neuves avec leur ressort de rappel et les clips anti-bruit correctement positionnés — un ressort oublié génère des crissements après quelques frenages.</li>
  <li>Refoulez le piston de l'étrier à l'aide d'un repousse-piston en ouvrant légèrement le purgeur pour éviter de refouler du vieux liquide vers le maître-cylindre. Vérifiez le niveau de liquide dans le réservoir.</li>
  <li>Remontez la roue et effectuez 10 à 15 freinages progressifs depuis 50 km/h pour roder les plaquettes neuves et vérifier l'extinction du voyant d'usure au tableau de bord.</li>
  <li>Vérifiez à nouveau le cheminement du câble du témoin après le premier roulage pour confirmer l'absence de frottement contre le disque ou la roue.</li>
</ol>$oe_txt$),
    ('conseil-407-S5-1771439230480', '407', 'S5', '56ab6129537546b0b1c8e008d3d2c6ed', '40115b3245955a1b723ecd07fcf48bfb',
     'Erreurs fréquentes avec le témoin d''usure de plaquettes',
     $oe_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Réutiliser l'ancien témoin d'usure électrique après remplacement des plaquettes</td>
  <td>Le témoin est à usage unique : une fois déclenché, il ne détecte plus l'usure. Le voyant reste éteint même lorsque les nouvelles plaquettes s'usent.</td>
  <td>Remplacer systématiquement le témoin électrique avec chaque jeu de plaquettes. Le témoin acoustique (languette intégrée à la plaquette) change automatiquement avec la plaquette.</td>
</tr>
<tr>
  <td>Confondre témoin <strong>électrique</strong> (fil avec connecteur) et témoin <strong>acoustique</strong> (languette métallique)</td>
  <td>Les deux systèmes ne sont pas interchangeables. Monter le mauvais type ne déclenche aucun signal d'alerte lors de l'usure.</td>
  <td>Identifier le système d'origine : électrique = connecteur sur l'étrier ; acoustique = languette métallique intégrée dans la garniture de la plaquette.</td>
</tr>
<tr>
  <td>Oublier de rebrancher le connecteur du témoin après le remplacement des plaquettes</td>
  <td>Voyant d'usure allumé en permanence au tableau de bord, sans raison technique réelle — génère une inquiétude inutile et peut masquer une vraie alerte</td>
  <td>Après remontage, mettre le contact et vérifier que le voyant s'éteint après l'autotest initial. Si le voyant reste allumé, contrôler le branchement du connecteur.</td>
</tr>
<tr>
  <td>Couper le fil du témoin pour éteindre le voyant d'usure</td>
  <td>Suppression complète de la détection d'usure des plaquettes. L'usure se poursuit sans alerte jusqu'à la destruction du disque.</td>
  <td>Ne jamais couper ou court-circuiter le fil du témoin. Identifier la cause réelle du voyant allumé : plaquettes usées, connecteur décliqueté ou témoin grillé.</td>
</tr>
<tr>
  <td>Laisser le câble du témoin frotter contre le disque de frein ou la jante lors du remontage</td>
  <td>Le fil fond au contact du disque chaud, déclenchant un faux voyant d'usure et une odeur de plastique brûlé</td>
  <td>Passer le câble dans son clip de maintien d'origine. Vérifier une distance minimale de 10 mm entre le câble et la surface du disque en rotation avant de remonter la roue.</td>
</tr>
<tr>
  <td>Confondre le voyant de témoin d'usure avec le voyant de <strong>niveau de liquide de frein</strong></td>
  <td>Sur certains véhicules, les deux signaux partagent le même voyant. Un niveau bas peut simuler une usure et vice versa.</td>
  <td>Vérifier d'abord le niveau du liquide de frein dans le réservoir. Si le niveau est correct et que les plaquettes sont neuves, contrôler le connecteur du témoin avec un multimètre.</td>
</tr>
<tr>
  <td>Ne pas contrôler l'épaisseur des plaquettes lors du remplacement du témoin seul</td>
  <td>Repose d'un témoin neuf sur des plaquettes à moins de 3 mm, qui s'useront avant le prochain entretien sans alerte</td>
  <td>Mesurer l'épaisseur résiduelle des plaquettes au pied à coulisse lors de chaque intervention sur le témoin. Sous 3 mm, remplacer les plaquettes simultanément.</td>
</tr>
</tbody>
</table>$oe_txt$),
    ('conseil-407-S6', '407', 'S6', '48bb09c9e762c38bcbfa586b30aa697e', '2567154130afdfd8cd110776df302423',
     'Vérifications après remplacement — Témoin d''usure',
     $oe_txt$<p>Après le remplacement d'un témoin d'usure de frein, plusieurs contrôles s'imposent avant de reprendre une utilisation normale du véhicule. Le témoin est un composant de sécurité : sa mise en service doit être validée rigoureusement.</p>
<ul>
<li><strong>Extinction du voyant tableau de bord</strong> : mettre le contact et vérifier que le voyant d'usure frein s'éteint normalement après l'autotest initial (3 à 5 secondes). S'il reste allumé en permanence, le connecteur du témoin est peut-être mal enfiché ou le fil de contact touche encore le disque.</li>
<li><strong>Contrôle de la position du fil témoin</strong> : vérifier visuellement que le fil du témoin neuf est correctement logé dans son clip de maintien sur la plaquette et ne frotte pas sur la jante ou sur le disque de frein #LinkGamme_82# à froid — un frottement prématuré activerait le voyant à tort.</li>
<li><strong>Vérification du connecteur électrique</strong> : tirer légèrement sur le connecteur pour s'assurer qu'il est verrouillé et non simplement posé. Un connecteur lâche provoque un voyant intermittent qui peut disparaître et réapparaître selon les vibrations.</li>
<li><strong>Test de non-déclenchement à froid</strong> : effectuer 3 à 4 freinages progressifs depuis 30 km/h jusqu'à l'arrêt complet — le voyant ne doit pas s'allumer pendant ces phases de freinage à froid.</li>
<li><strong>Test après 5 à 10 km de conduite normale</strong> : rouler en conditions normales et vérifier à l'arrêt que le voyant reste éteint. La chaleur générée par le freinage ne doit pas provoquer une fausse alerte par dilatation des composants.</li>
<li><strong>Contrôle de l'épaisseur résiduelle des plaquettes</strong> : profiter du remplacement du témoin pour mesurer visuellement l'épaisseur des plaquettes de frein associées — si elles affichent moins de 3 mm de matière, le remplacement simultané est incontournable pour ne pas reposer un témoin sur des plaquettes en fin de vie.</li>
<li><strong>Vérification de l'absence d'odeur de brûlé</strong> : après les premiers freinages, aucune odeur de plastique ou de caoutchouc chaud ne doit être perceptible au niveau des roues, signe que le fil du témoin ne frotte pas sur une surface chaude.</li>
</ul>$oe_txt$),
    ('conseil-407-S_GARAGE-1772763623064', '407', 'S_GARAGE', 'd24b1c7d4e247ff8a7a0b6010de89447', 'f5a8b1dc47e8c7c7e915808d67c4b55a',
     'Quand confier le remplacement des témoin d''usure à un professionnel :',
     $oe_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$oe_txt$),
    ('303', '407', 'S7', '64985cdf7a4f45e59af4508e95776cf0', '89fdcca96ef468395108016621ffc731',
     'Pièces à contrôler et à remplacer avec les témoin d''usure :',
     $oe_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un témoin d'usure ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le témoin d'usure compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon témoin d'usure est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un témoin d'usure défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/cable-de-frein-a-main">câble de frein à main</a></b><br>- <b><a href="/pieces/capteur-abs">capteur abs #LinkGamme_412#</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein #LinkGamme_82#</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/interrupteur-des-feux-de-freins">interrupteur des feux de freins</a></b><br>- <b><a href="/pieces/plaquette-de-frein">plaquette de frein #LinkGamme_402#</a></b><br>- <b><a href="/pieces/servo-frein">servo frein</a></b>$oe_txt$),
    ('conseil-407-S8-1771439265888', '407', 'S8', 'ca80148378f81df31c545f7c0d9014d2', 'c19018ec2e7475eb9ae2786a8fead0bc',
     'Questions fréquentes sur les témoin d''usure :',
     $oe_txt$<details><summary><b>Témoin d'usure électrique ou acoustique ?</b></summary><p>Électrique : voyant au tableau de bord. Acoustique : languette métallique qui siffle. Les deux indiquent qu'il faut changer les plaquettes.</p></details>
<details><summary><b>Comment savoir si mon témoin d'usure est HS ?</b></summary><p>Voyant frein allumé en permanence même avec plaquettes neuves, ou au contraire pas de voyant alors que les plaquettes sont usées.</p></details>
<details><summary><b>Faut-il changer le témoin à chaque changement de plaquettes ?</b></summary><p>Oui pour les témoins électriques (usage unique). Le témoin acoustique est intégré à la plaquette et change avec elle.</p></details>
<details><summary><b>Peut-on rouler avec le voyant d'usure allumé ?</b></summary><p>Sur quelques centaines de km maximum. Le voyant s'allume quand il reste environ 2-3mm de garniture. Ne pas tarder à changer.</p></details>
<details><summary><b>Quelle erreur éviter avec les témoins d'usure ?</b></summary><p>Ne pas oublier de brancher le connecteur après changement de plaquettes. Vérifier que le câble ne frotte pas sur le disque.</p></details>$oe_txt$),
    ('conseil-407-META-1771601000004', '407', 'META', 'dcb0953283bc6a4df7d0925055c00571', '11bc3695b35bcd5491d3f053f2a5ca7c',
     'Meta SEO',
     $oe_txt${"meta_title":"Témoin d'usure frein : voyant allumé, que faire ? | AutoMecanik","meta_description":"Voyant usure frein allumé ou sifflement métallique au freinage ? Le témoin d'usure doit être contrôlé sans tarder. Guide pour diagnostiquer et remplacer la pièce adaptée.","og_title":"Témoin d'usure freins : diagnostic et remplacement","og_description":"Voyant usure frein allumé ou sifflement métallique au freinage ? Le témoin d'usure doit être contrôlé sans tarder. Guide pour diagnostiquer et remplacer la pièce adaptée.","schema_type":"Article","primary_intent":"diagnostic","gate_report":"PASS","char_count_title":55,"char_count_desc":186}$oe_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 144 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oe_temoin_d_usure_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144 AND p.skp_pg_id = 407;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'e9a5f093fc4af219603e5461ae538f0b' THEN
    RAISE NOTICE 'mandat OE temoin_d_usure_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'c4e0ab4de6f5fe3dc54a9e70864b393e' THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'c4e0ab4de6f5fe3dc54a9e70864b393e' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oe_temoin_d_usure_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oe_temoin_d_usure_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Témoin d''usure frein : voyant allumé, sifflement'::text,
           'meta_description', 'Voyant usure frein allumé ou sifflement métallique au freinage ? Diagnostic, erreurs à éviter et remplacement du témoin d''usure par véhicule.'::text)
   WHERE p.skp_id = 144 AND p.skp_pg_id = 407
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'c4e0ab4de6f5fe3dc54a9e70864b393e';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144)
     OR 'e9a5f093fc4af219603e5461ae538f0b' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oe_temoin_d_usure_r3_retour$;
