-- =============================================================================
-- Retour de 20261226_seo_r3_cylindre_de_roue_texte_corrige_mandat_og.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- La ligne S3 revient telle que le mandat OC la laisse, sans le lien vers le guide d'achat.
-- La ligne S2_DIAG revient avec les accents que le déclencheur de la table ajoute à chaque écriture :
-- l'ancien texte ne peut pas être remis à l'octet près.

DO $og_cylindre_r3_retour$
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
  CREATE TEMP TABLE og_cylindre_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO og_cylindre_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('205', '277', 'S1', 'cc7703520236b9bcd1918f6ac2701ed0', 'fb4bc189ce0cf30bb81ad5c5cb3932c3',
     'Rôle d''un cylindre de roue :',
     $og_txt$Le <b>cylindre de roue</b> est constitué d'un cylindre qui comporte deux pistons, un de chaque côté. Chaque piston a un joint d'étanchéité en caoutchouc et un tuyau qui relie le piston à la <b><a href="/pieces/machoires-de-frein-70.html">mâchoire de frein de la voiture</a></b>. Le&nbsp;<b>cylindre de roue</b>&nbsp;écarte le <b><a href="/pieces/machoires-de-frein-70.html">jeu de&nbsp;mâchoires de frein #LinkGamme_70#</a></b>&nbsp;qui frottent alors sur le tambour solidaire à la roue, ce qui provoque le ralentissement de la voiture. Les <b>cylindres de roue </b>sont reliés directement au circuit hydraulique de freinage par les <b><a href="/pieces/flexible-de-frein-83.html">flexibles de frein&nbsp;de la voiture</a></b>. Certains <b>cylindres de roue </b>ont un système de rattrapage automatique incorporé appelé aussi « à compensateur intégré ».&nbsp;<br><br><a href="/reference-auto/cylindre-de-roue">En savoir plus : cylindre de roue — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-cylindre-de-roue">Bruit Cylindre de roue : causes et diagnostic</a></p>$og_txt$),
    ('207', '277', 'S2', '42baffb4cab7534c0e7f9dbf07ee2c5b', '096cb83ea7f15c24049c2196de291c06',
     'Quand changer les cylindre de roue :',
     $og_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Traces de liquide sur le dos des mâchoires<br>- Intérieur du tambour mouillé ou gras<br>- Niveau de liquide de frein qui baisse<br>- Freinage arrière déséquilibré<br>- Mâchoires usées de façon asymétrique<br>- Fuite visible au niveau du cylindre<br>- Bruit de frottement à l'arrière<br>- Odeur de liquide de frein près des roues arrière<br>- Plus de 100 000 km sans contrôle des cylindres
<p>Une tache de liquide de frein sur le dos des mâchoires est le signe le plus fiable d un cylindre qui fuit</p>
<p>Un freinage qui déporte le véhicule vers un côté indique souvent un cylindre grippés ou fuyant côté oppose</p>
<p>Contrôler systématiquement les cylindres à chaque changement de mâchoires</p>$og_txt$),
    ('conseil-277-S2_DIAG-1775149363664', '277', 'S2_DIAG', '79da306a40c72a2271aab663ce8315c5', 'c3a7b3d634f3e5a472dae6019d6652be',
     'Diagnostic rapide des cylindre de roue :',
     $og_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Traces de liquide sur le dos des machoires</td><td>localiser source et vérifier usure mecanique</td><td>Observer : traces de liquide sur le dos des machoires ?</td></tr><tr><td>Interieur du tambour mouille ou gras</td><td>identifier origine fuite et vérifier joints</td><td>Observer : interieur du tambour mouille ou gras ?</td></tr><tr><td>Niveau de liquide de frein qui baisse</td><td>remplacement preventif recommandé</td><td>Observer : niveau de liquide de frein qui baisse ?</td></tr><tr><td>Freinage arrière desequilibre</td><td>localiser source et vérifier usure mecanique</td><td>Observer : freinage arrière desequilibre ?</td></tr><tr><td>Machoires usees de facon asymetrique</td><td>localiser source et vérifier usure mecanique</td><td>Observer : traces de liquide sur le dos des machoires ?</td></tr><tr><td>Fuite visible au niveau du cylindre</td><td>localiser source et vérifier usure mecanique</td><td>Observer : traces de liquide sur le dos des machoires ?</td></tr></tbody></table>$og_txt$),
    ('926ba038-bcfe-47ba-95a2-8fbaa59bd1f4', '277', 'S3', '40dc392114161d1e3fb758c9069dab55', '0c6382fd9df52dca892667d3b073474c',
     'Comment choisir vos cylindre de roue :',
     $og_txt$<p>Le cylindre de roue transmet la pression hydraulique aux mâchoires de frein arrière (freinage tambour). C'est une pièce de sécurité : un cylindre fuyant réduit l'efficacité de freinage sur le train arrière et contamine les garnitures de frein, ce qui nécessite le remplacement de l'ensemble du kit freinage arrière.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — le diamètre du piston et la course varient selon le constructeur et le modèle de tambour</li>
  <li><strong>Diamètre du piston</strong> — critère dimensionnel impératif, un piston trop large ou trop étroit compromet l'étanchéité</li>
  <li><strong>Année de mise en circulation</strong> — des évolutions de freinage peuvent modifier les cylindres en cours de production</li>
  <li><strong>Remplacer par paire (gauche + droite)</strong> — évite un freinage déséquilibré si l'un des deux fuit à nouveau rapidement</li>
  <li><strong>Purger le circuit de frein</strong> — obligatoire après le remplacement, contrôler le niveau de liquide de frein</li>
  <li><strong>Pièce de sécurité</strong> — privilégier OE ou spécialiste freinage, éviter les pièces sans test d'étanchéité documenté</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Brembo, ATE, TRW — spécialistes du freinage, normes de résistance documentées</li>
  <li><strong>Standard :</strong> Bosch, Ferodo, Textar — équivalents OES fiables pour la grande majorité des véhicules</li>
  <li><strong>Budget :</strong> Ridex, Valeo — adaptables, vérifier le diamètre du piston avant commande</li>
</ul>

$og_txt$),
    ('208', '277', 'S4_DEPOSE', 'baf406f553bab77fc142e887620bc7d2', 'efaf5a5bdf3980b640895f234ad75a26',
     'Remplacement du cylindre de roue : étapes de dépose',
     $og_txt$<p>Le cylindre de roue est un composant hydraulique du système de freinage à tambour. Toute intervention impose une purge complète du circuit de frein arrière après montage. Travailler sur véhicule levé sur chandelles rigides, roue démontée.</p>
<ol>
<li><strong>Lever le véhicule et le placer sur chandelles</strong> aux points de levage constructeur. Déposer la roue arrière concernée.</li>
<li><strong>Déposer le tambour de frein</strong> : si le tambour est grippé sur le flasque, frapper légèrement au maillet en plastique sur les côtés. Ne jamais frapper sur le centre. Si des vis de maintien sont présentes, les dévisser en premier.</li>
<li><strong>Repérer et photographier la position des mâchoires, ressorts et câble de frein à main</strong> avant tout démontage. Les ressorts sont spécifiques et leur remontage incorrect supprime le freinage résiduel ou empêche le rattrapage de jeu.</li>
<li><strong>Déposer les mâchoires et les ressorts de rappel</strong> pour accéder au cylindre. Utiliser des pinces à ressort de frein adaptées — les ressorts sont sous tension.</li>
<li><strong>Déconnecter la canalisation hydraulique du cylindre</strong> : dévisser le raccord à vis (généralement une vis banjo ou un raccord 10 mm). Placer un chiffon absorbant sous le raccord — le liquide de frein qui s'écoule est agressif pour la peinture et les parties caoutchouc.</li>
<li><strong>Dévisser les vis de fixation du cylindre</strong> sur le flasque (généralement 2 vis M8). Extraire le cylindre usé.</li>
<li><strong>Nettoyer le flasque de frein</strong> avec un produit nettoyant frein. Tout résidu de rouille ou de liquide sur le plan de joint du cylindre neuf compromet l'étanchéité.</li>
<li><strong>Inspecter les mâchoires</strong> : si l'épaisseur de garniture est inférieure à 2 mm, les remplacer simultanément. Des mâchoires usées endommagent un cylindre neuf par friction anormale.</li>
</ol>$og_txt$),
    ('209', '277', 'S4_REPOSE', '96917b13f3209698610f4f7ed211a293', '7da28bc7aaab3f80b6498f66a6252f6a',
     'Remontage d''un cylindre de roue :',
     $og_txt$- Vérifier que le&nbsp;<b>cylindre de roue</b>&nbsp;neuf est identique à celui démonté.<br>- Contrôlez si le&nbsp;<b><a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main #LinkGamme_124#&nbsp;est grippé</a></b>&nbsp;et le remplacé si nécessaire.<br>- Contrôlez l'état d'usure du&nbsp;<b><a href="/pieces/tambour-de-frein-123.html">tambour de frein #LinkGamme_123# gauche ou droit</a></b>&nbsp;et le remplacé si nécessaire.<br>- Nettoyer le flasque de frein à l'aide d'un nettoyant de frein.<br>- Graissez tous le <b>cylindre de roue</b>.<br>- Mettre en place le&nbsp;<b>cylindre de roue</b>.<br>- Remontez la fixation du&nbsp;<b>cylindre de roue</b>.<br>- Appuyez à plusieurs reprise sur la <b>pédale de frein</b> jusqu'à elle devient dure.<br>- Accouplez la canalisation du&nbsp;<b>cylindre de roue</b>.<br>- Remontez les&nbsp;<b><a href="/pieces/machoires-de-frein-70.html">mâchoires de frein #LinkGamme_70# du véhicule</a></b>.<br>- Remontez la roue.<br><br>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/cylindre-de-roue">fiche technique Cylindre de roue</a>.</p>$og_txt$),
    ('26f5082f-8b92-4e6b-a114-2afabf1f9ab9', '277', 'S5', '1fdac7870d57213b6d94fa406b82ac87', 'c6060645fa2e39db717b2222b52a0a80',
     'Erreurs à éviter avec les cylindre de roue :',
     $og_txt$<p>Lors du remplacement d'un cylindre de roue, voici les erreurs les plus fréquentes sur ce composant de sécurité :</p>
<ol>
<li><strong>Ne pas purger le circuit de frein après montage</strong> — Toute ouverture du circuit hydraulique introduit de l'air qui rend la pédale de frein molle et inefficace → Purger systématiquement le circuit de frein (méthode classique ou par gravité) après tout remplacement de cylindre de roue.</li>
<li><strong>Remonter sans changer les mâchoires ou les ressorts usés</strong> — La dépose du tambour et du cylindre est l'occasion idéale d'inspecter mâchoires, ressorts et régleurs automatiques. Des mâchoires usées ou des ressorts fatigués réduisent l'efficacité du freinage → Remplacer systématiquement les ressorts de maintien et vérifier l'épaisseur des mâchoires.</li>
<li><strong>Sous-dimensionner le cylindre (diamètre de piston incorrect)</strong> — Le diamètre du piston détermine la force de freinage. Un cylindre de diamètre différent modifie le dosage du freinage et peut provoquer un déséquilibre → Vérifier le diamètre exact du cylindre d'origine (marquage sur le corps ou référence constructeur).</li>
<li><strong>Ne pas nettoyer le tambour avant remontage</strong> — Un tambour souillé d'huile (fuite de cylindre) contaminera les nouvelles mâchoires et annulera leur efficacité → Nettoyer le tambour avec un produit adapté avant tout remontage.</li>
<li><strong>Serrer le raccord de canalisation sans avoir vérifié le filetage</strong> — Un filetage endommagé provoque une fuite sous pression. Un sous-serrage également → Inspecter le filetage de la canalisation et serrer progressivement au couple adapté.</li>
</ol>$og_txt$),
    ('conseil-277-S_GARAGE-1772764815521', '277', 'S_GARAGE', '60c3032d83924fa9b87359c2d1ecdfc1', 'bd2ec9b30310c6197ddb699c5b089d7d',
     'Quand confier le remplacement des cylindre de roue à un professionnel :',
     $og_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$og_txt$),
    ('c2c292d5-f611-42f3-9193-390e4196a096', '277', 'S6', 'ef8891163e1914bbf235500acef2a1e1', '8c03eb8ea147af6decb1569f3767a83e',
     'Vérification finale et essai routier',
     $og_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier l'absence de fuite au raccord hydraulique et autour des soufflets de piston</li>
<li>Contrôler le niveau de liquide de frein dans le bocal (compléter après purge)</li>
<li>Vérifier que le tambour tourne librement (pas de freinage résiduel)</li>
<li>Tester le frein à main : blocage en 3 à 5 clics</li>
<li>Pomper la pédale : elle doit devenir ferme après 4 à 6 appuis</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Freinage doux à 10 km/h sur parking, vérifier que le véhicule freine droit</li>
<li>Augmenter à 30 puis 50 km/h avec des freinages normaux</li>
<li>Après 5 km, s'arrêter et vérifier l'absence de fuite au niveau du cylindre neuf</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle ou qui s'enfonce, fuite de liquide visible, tirage d'un côté, frein à main inopérant.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-cylindre-de-roue">Bruit Cylindre de roue : causes et diagnostic</a></p>$og_txt$),
    ('210', '277', 'S7', 'f3c7a55ed0ae21729eb46a74bd85ec0c', 'ce4a930544fd8e567619baf9078f954f',
     'Pièces à contrôler et à remplacer avec les cylindre de roue :',
     $og_txt$- <b><a href="/pieces/cable-de-frein-a-main">câble de frein à main</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/flexible-de-frein">flexible de frein</a></b><br>- <b><a href="/pieces/kit-de-freins-arriere">kit de freins arrière</a></b><br>- <b><a href="/pieces/machoires-de-frein">mâchoires de frein</a></b><br>- <b><a href="/pieces/plaquette-de-frein">plaquette de frein</a></b><br>- <b><a href="/pieces/tambour-de-frein">tambour de frein</a></b>$og_txt$),
    ('e2533563-3f34-4723-a89c-ec5c31723559', '277', 'S8', '86aa6b3640a3ad7b994c6ad2b9a183ea', 'da4a593914c934113ba8010d475b20e7',
     'Questions fréquentes sur les cylindre de roue :',
     $og_txt$<details><summary><b>Cylindre de roue neuf ou kit réparation ?</b></summary><p>Le cylindre neuf est plus fiable. Le kit réparation (pistons + joints) convient si le corps du cylindre n'est pas rayé ou corrodé.</p></details>
<details><summary><b>Comment savoir si mon cylindre de roue fuit ?</b></summary><p>Traces de liquide sur le dos des mâchoires, intérieur du tambour mouillé, niveau de liquide qui baisse, mâchoire d'un côté plus usée.</p></details>
<details><summary><b>Tous les combien changer les cylindres de roue ?</b></summary><p>Pas de périodicité fixe. À remplacer dès qu'une fuite apparaît. Contrôle visuel à chaque changement de mâchoires.</p></details>
<details><summary><b>Peut-on changer un cylindre de roue soi-même ?</b></summary><p>Oui. Dépose du tambour et des mâchoires nécessaire. Purge obligatoire après. Comptez 1h par côté.</p></details>
<details><summary><b>Quelle erreur éviter avec les cylindres de roue ?</b></summary><p>Ne pas rouler avec un cylindre qui fuit (liquide sur garnitures = perte de freinage). Changer par paire recommandé. Purger correctement.</p></details>$og_txt$),
    ('ec865ef0-1f2c-4a70-b20c-eab404f6c67b', '277', 'META', '4c4a8cc6ff0e188713be2e07507d391d', '262ca311728c6afcc4390f5ea8e959f0',
     'Conseils de remplacement du cylindre de roue',
     'Guide complet pour remplacer votre cylindre de roue : compatibilité, purge du circuit, erreurs à éviter et FAQ pour un freinage arrière fiable.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM og_cylindre_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 14 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM og_cylindre_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14 AND p.skp_pg_id = 277;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'd931cdd67ace73eac8d765e9b8aeb497' THEN
    RAISE NOTICE 'mandat OG cylindre_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '2a06d4e11c96c07a3646f0ec99b22cf9' THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '2a06d4e11c96c07a3646f0ec99b22cf9' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM og_cylindre_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM og_cylindre_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM og_cylindre_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM og_cylindre_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Cylindre de roue : symptômes de fuite, changement et purge'::text,
           'meta_description', 'Guide cylindre de roue : identifier une fuite, étapes de dépose et purge du circuit de freinage tambour. Conseils pour freinage arrière optimal.'::text)
   WHERE p.skp_id = 14 AND p.skp_pg_id = 277
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '2a06d4e11c96c07a3646f0ec99b22cf9';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14)
     OR 'd931cdd67ace73eac8d765e9b8aeb497' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 14) THEN
    RAISE EXCEPTION 'mandat OG cylindre_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$og_cylindre_r3_retour$;
