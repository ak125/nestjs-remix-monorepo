-- =============================================================================
-- Retour de 20261227_seo_r3_tambour_de_frein_texte_corrige_mandat_ol.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ol_tambour_r3_retour$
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
  CREATE TEMP TABLE ol_tambour_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ol_tambour_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('118', '123', 'S1', 'e42b676e223d04537f31cc8673cef003', '11a0dee612286064ad972c832b5aaeb1',
     'À quoi sert le tambour de frein ?',
     $ol_txt$<p>Le tambour de frein est le composant rotatif du système de freinage arrière à expansion, utilisé sur la majorité des véhicules de tourisme aux essieux arrière. Il est solidaire du moyeu de roue et tourne avec elle. Son rôle est de <strong>recevoir la friction créée par les mâchoires de frein</strong> qui s'écartent hydrauliquement sous l'action de la pression de liquide de frein, ralentissant ainsi la rotation de la roue.</p>
<p>Lors d'un freinage, le liquide de frein sous pression actionne le <strong>cylindre de roue</strong> situé à l'intérieur du tambour, qui écarte les mâchoires contre la paroi interne du tambour. La friction générée transforme l'énergie cinétique en chaleur. Le tambour doit donc résister aux montées en température répétées sans se déformer ni se fissurer.</p>
<p>Il existe deux types principaux de tambours :</p>
<ul>
<li><strong>Tambour avec moyeu intégré</strong> — le roulement de roue arrière est monté à l'intérieur du tambour. Le remplacement du tambour entraîne celui du roulement.</li>
<li><strong>Tambour sans moyeu</strong> — le roulement est monté séparément sur la fusée arrière. Le tambour se monte sur les goujons de roue uniquement.</li>
</ul>
<p>Les pièces fonctionnellement liées sont les <strong>mâchoires de frein</strong>, le <strong>cylindre de roue</strong>, le <strong>câble de frein à main</strong>, le <strong>kit de ressorts de mâchoires</strong> et le <strong>capteur ABS arrière</strong> si le tambour intègre une bague magnétique. Le tambour ne doit jamais être confondu avec le disque de frein : ces deux types de freinage ne sont pas interchangeables et correspondent à des architectures mécaniques distinctes.</p>$ol_txt$),
    ('120', '123', 'S2', '8c8653d1e2a8eb5206cf96210f842130', 'b859a56f0046398b239e3a30a86357d2',
     'Quand remplacer le tambour de frein ?',
     $ol_txt$<p>Les tambours de frein arrière s'usent lentement par rapport aux freins avant, car le freinage arrière est moins sollicité. L'intervalle de vérification recommandé est à chaque changement de mâchoires ou tous les 15 000 km. Le remplacement est conditionné par des critères dimensionnels précis, pas uniquement par des symptômes.</p>
<table>
<thead><tr><th>Symptôme observé</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Rainures profondes visibles à l'intérieur du tambour</td><td>Mâchoires usées jusqu'au métal, friction métal/métal</td><td>Remplacement tambour + mâchoires + ressorts impératif</td></tr>
<tr><td>Diamètre intérieur au-delà du maximum gravé sur le tambour</td><td>Usure normale — paroi trop mince, risque de fissure à chaud</td><td>Remplacement immédiat par paire d'essieu</td></tr>
<tr><td>Bruit de frottement ou crissement à l'arrière au freinage</td><td>Mâchoires usées ou tambour rayé</td><td>Contrôle visuel + mesure diamètre</td></tr>
<tr><td>Tambour ovalisant — vibrations au freinage arrière</td><td>Surchauffe répétée, déformation du métal</td><td>Remplacement par paire sans rectification</td></tr>
<tr><td>Traces de surchauffe — bleuissement du métal</td><td>Freinage d'urgence répété, frein à main serré en roulant</td><td>Contrôle état + mesure diamètre + remplacement si nécessaire</td></tr>
<tr><td>Frein à main inefficace malgré mâchoires neuves</td><td>Tambour ovalisant ou diamètre trop usé — jeu excessif</td><td>Mesurer diamètre intérieur + remplacer si hors cote</td></tr>
</tbody>
</table>
<p>La donnée technique déterminante est le <strong>diamètre maximum gravé sur le tambour</strong> (par exemple "Ø max 181 mm" pour un tambour d'origine à 180 mm). Un tambour dont le diamètre intérieur dépasse cette valeur doit être remplacé, qu'il y ait ou non des symptômes audibles.</p>$ol_txt$),
    ('conseil-123-S2_DIAG-1774724197307', '123', 'S2_DIAG', 'b230450a9ac214830e36a257f4ac615f', '4192010b68d32e274805c01dad625edb',
     'Diagnostic rapide des tambour de frein :',
     $ol_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody>
<tr><td>Rainures profondes visibles à l'intérieur du tambour</td><td>Mâchoires usées jusqu'au métal — garniture à 0 mm, métal a rayé la surface</td><td>Déposer le tambour et mesurer la profondeur des stries. Si supérieures à 1,5 mm → remplacement tambour + mâchoires obligatoire</td></tr>
<tr><td>Diamètre intérieur au-delà du maximum gravé</td><td>Usure normale excessive — paroi interne trop amincie pour supporter la friction en sécurité</td><td>Mesurer le diamètre intérieur au pied à coulisse. Si supérieur à la cote max gravée → remplacement immédiat, ne pas rectifier</td></tr>
<tr><td>Bruit de frottement ou crissement à l'arrière au freinage</td><td>Tambour strié ou mâchoires en fin de vie — friction métallique anormale</td><td>Déposer tambour et inspecter surface interne. Stries > 0,5 mm de profondeur ou tambour ovalé → remplacement</td></tr>
<tr><td>Vibrations ou pulsations au freinage arrière</td><td>Tambour ovalé ou voilé — déformation thermique par surchauffe ou choc</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>
<tr><td>Frein à main inefficace malgré mâchoires neuves</td><td>Tambour usé hors cote ou ovalé — mâchoires neuves ne portent pas correctement sur la surface</td><td>Vérifier la cote d'alésage après montage des mâchoires neuves. Si le tambour est trop large, les mâchoires ne serrent pas</td></tr>
</tbody></table>$ol_txt$),
    ('2de5af0e-7e82-4307-8003-1cf32edf28ff', '123', 'S3', '552e2fa89f223ede80e4b9b1ad878972', 'e4c5fb15f117a15b3300d0567a8aceee',
     'Vérifier la compatibilité de votre tambour de frein',
     $ol_txt$<div class="conseil-section">
<p>Avant de commander, vérifiez ces caractéristiques sur votre ancien tambour ou dans votre carnet d'entretien :</p>
<ul>
<li><strong>Diamètre intérieur :</strong> varie selon le modèle (ex : 180 mm, 200 mm ou 228 mm sur la même gamme de véhicules)</li>
<li><strong>Nombre de trous de fixation</strong> et entraxe des goujons de roue</li>
<li><strong>Roulement intégré :</strong> certains tambours intègrent le roulement de roue arrière (véhicules sans moyeu séparé)</li>
<li><strong>Bague ABS :</strong> si votre véhicule a l'ABS arrière, le tambour doit inclure la bague magnétique pour le capteur</li>
<li><strong>Type de fixation :</strong> tambour à vis de centrage ou à simple emboîtement sur les goujons</li>
</ul>
<p><strong>Méthode :</strong> mesurer le diamètre intérieur de l'ancien tambour au pied à coulisse, ou utiliser le sélecteur véhicule pour trouver la référence exacte.</p>
<p>➡️ <a href="/pieces/tambour-de-frein-123.html"><strong>Trouver les tambours compatibles avec votre véhicule</strong></a></p>
</div>$ol_txt$),
    ('121', '123', 'S4_DEPOSE', '78af019d688bd3f5c330f1e3d94ca10b', '48e367c24f64531570a76a42356dcee8',
     'Dépose du tambour de frein',
     $ol_txt$<ol>
<li>Relâcher complètement le frein à main avant toute intervention — un frein à main serré bloque les mâchoires contre le tambour et empêche sa dépose.</li>
<li>Lever le véhicule et le caler sur chandelles. Démonter la roue arrière côté concerné.</li>
<li>Déposer le cache de protection central (si présent) pour accéder à l'écrou central de fixation du tambour.</li>
<li>Desserrer l'écrou de fixation central du tambour. Sur certains modèles, il n'y a pas d'écrou — le tambour est maintenu uniquement par les goujons de roue.</li>
<li>Tenter de déposer le tambour à la main. S'il est grippé par la rouille, utiliser les <strong>trous de chasse filetés M8</strong> présents sur la face du tambour : visser des boulons progressivement pour pousser le tambour hors du moyeu. Ne jamais frapper directement sur la face du tambour.</li>
<li>Inspecter l'intérieur du tambour déposé : mesurer le diamètre intérieur au pied à coulisse et comparer avec le diamètre maximum gravé sur le tambour. Un tambour hors cote doit être remplacé.</li>
<li>Vérifier l'état du cylindre de roue (absence de fuite de liquide de frein derrière le plateau). Contrôler l'état des ressorts et tendeurs de mâchoires.</li>
</ol>$ol_txt$),
    ('122', '123', 'S4_REPOSE', '06d6e39e9739734a644ad8cb3a94bbab', '33d6300c521bda56c712fc4ce8dcc53f',
     'Repose et remontage : tambour de frein',
     $ol_txt$<p>Le remontage du tambour de frein exige une vérification dimensionnelle préalable et un réglage du jeu entre mâchoires et tambour. Un jeu trop faible provoque une friction permanente qui surchauffe le tambour et détruit les mâchoires en quelques centaines de kilomètres ; un jeu trop important rend le frein à main inefficace.</p>
<ol>
  <li>Vérifiez que le <b>tambour de frein</b> neuf est identique à celui démonté : diamètre intérieur exact (gravé sur le tambour et à vérifier au pied à coulisse), nombre de trous de fixation, présence éventuelle de cannelures ABS.</li>
  <li>Contrôlez l'état du <b>kit de freins arrière</b> complet (mâchoires, ressorts, tendeurs) et remplacez l'ensemble si les mâchoires montrent moins de 2 mm de garniture ou si les ressorts sont déformés.</li>
  <li>Contrôlez l'état du <b>câble de frein à main</b> : un câble étiré ou gainé fissuré ne permettra pas au frein à main d'être efficace même avec un tambour neuf.</li>
  <li>Contrôlez l'état du <b>cylindre de roue</b> : une fuite de liquide de frein à l'arrière du plateau de frein indique un cylindre à remplacer impérativement avant repose du tambour.</li>
  <li>Graissez à la graisse cuivre les points d'appui des mâchoires sur le plateau de frein — uniquement sur les portées métalliques, jamais sur la garniture ni sur la surface de friction interne du tambour.</li>
  <li>Réglez le diamètre des mâchoires via le <b>tendeur de réglage automatique</b> ou le réglage manuel pour que le tambour glisse avec une légère résistance sur les mâchoires : tournez d'un cran à la fois jusqu'à ce que le tambour frôle sans coincer.</li>
  <li>Montez le <b>tambour de frein</b> neuf et fixez les vis de centrage si présentes. Assurez-vous que le tambour est parfaitement centré sur le moyeu avant de monter la roue.</li>
  <li>Effectuez 5 à 8 actionnements lents de la pédale de frein pour que les mâchoires s'auto-positionnent dans le tambour neuf et que le réglage automatique se mette à jour.</li>
  <li>Actionnez le <b>frein à main</b> pour vérifier qu'il bloque correctement les roues arrière en 3 à 5 crans de garde — réajustez la tension du câble si nécessaire.</li>
  <li>Remontez la roue au couple de serrage prescrit, reposez le véhicule et effectuez un test de freinage progressif à 30 km/h pour vérifier l'absence de crissement et l'absence de déséquilibre latéral.</li>
</ol>$ol_txt$),
    ('30553f5a-b579-41e1-a369-c0486c95ff4f', '123', 'S5', '230b7e7eb622df13a4fd5274de852ff8', '4ab34db4cae6b5f5eae048764320558b',
     '8 erreurs à éviter lors du remplacement du tambour de frein',
     $ol_txt$<div class="conseil-section">
<ol>
<li><strong>Mauvais diamètre de tambour</strong> (180 vs 200 vs 228 mm) — Le tambour ne se monte pas ou les mâchoires frottent en permanence. → Vérifier la référence exacte via le sélecteur véhicule.</li>
<li><strong>Réutiliser des ressorts de rappel fatigués</strong> — Les mâchoires ne reculent plus correctement, freinage résiduel et surchauffe. → Remplacer systématiquement les ressorts et le kit de fixation.</li>
<li><strong>Ne pas régler le mécanisme de rattrapage</strong> — Course de pédale excessive ou frein à main inefficace. → Régler la came de rattrapage pour obtenir un jeu de 0,3-0,5 mm entre mâchoires et tambour.</li>
<li><strong>Oublier de nettoyer l'intérieur du tambour neuf</strong> — Poussière de fonderie et huile de protection réduisent l'adhérence. → Nettoyer au nettoyant frein avant montage.</li>
<li><strong>Forcer le démontage du tambour grippé</strong> — Risque de casser les goujons ou d'endommager le roulement. → Utiliser les trous de chasse filetés (M8) prévus sur le tambour, ou un extracteur.</li>
<li><strong>Confondre mâchoire primaire et secondaire</strong> — Freinage déséquilibré, la mâchoire primaire (garniture courte) doit être côté avant du sens de rotation. → Repérer le sens avant démontage.</li>
<li><strong>Ne pas contrôler le cylindre de roue</strong> — Un cylindre qui fuit souille les garnitures neuves et réduit le freinage. → Vérifier l'absence de fuite et la souplesse des pistons.</li>
<li><strong>Oublier de régler le frein à main</strong> — Le frein de stationnement ne bloque plus suffisamment. → Ajuster le câble de frein à main après montage du tambour neuf.</li>
</ol>
</div>
<p class="text-sm mt-3">📖 <a href="/reference-auto/tambour-de-frein">Fiche technique Tambour de frein</a> — spécifications à vérifier avant montage.</p>$ol_txt$),
    ('conseil-123-S_GARAGE-1774724197307', '123', 'S_GARAGE', '63e3a0e843c463462e578ad1f58d31aa', '72d5238b12148169a1afa7b2e554c360',
     'Quand confier le remplacement des tambour de frein à un professionnel :',
     $ol_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ol_txt$),
    ('dab85d45-959c-4d7f-8257-b805ac8701d2', '123', 'S6', '1362e650f91b3550e6c7a8178ff88bcf', '98e4d2ec457f8f2fd2c7b5cb858e7730',
     'Vérification finale et essai routier',
     $ol_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier que le tambour tourne librement à la main (léger frottement acceptable, pas de blocage)</li>
<li>Contrôler le réglage du rattrapage : la roue doit se bloquer légèrement quand on resserre la came, puis être relâchée d'un cran</li>
<li>Vérifier l'absence de fuite au cylindre de roue</li>
<li>Tester le frein à main : il doit bloquer les roues arrière en 3 à 5 clics de levier</li>
<li>Pomper la pédale de frein : elle doit devenir ferme après 4 à 6 appuis (rattrapage du jeu des mâchoires)</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Démarrer sur un parking plat : freinage doux à 10 km/h, vérifier que le véhicule freine droit</li>
<li>Tester le frein à main sur une pente douce : le véhicule doit rester immobile</li>
<li>Augmenter progressivement : 30, 50 km/h avec des freinages normaux</li>
<li>Un léger frottement les premiers kilomètres est normal pendant le rodage des garnitures</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle, bruits de raclement métallique, frein à main inopérant, odeur de brûlé sur une roue arrière, surchauffe anormale d'un tambour.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-tambour-de-frein">Bruit Tambour de frein : causes et diagnostic</a></p>$ol_txt$),
    ('123', '123', 'S7', '2011b019281f6ab4ae2749920ad85727', 'af661fab4513be79e5343c77decac23f',
     'Pièces à contrôler avec le tambour de frein',
     $ol_txt$<p>Les pièces du frein arrière s'usent ensemble. Contrôlez-les quand vous remplacez les tambours.</p>
<ul>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Remplacez-les si la garniture est sous la limite indiquée par la notice du constructeur, ou si elle a reçu de l'huile ou du liquide de frein. Ne montez pas de tambours neufs sur des mâchoires usées.</li>
<li><strong><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></strong> : Il comprend les ressorts de rappel et les pièces de réglage. Des ressorts fatigués laissent les mâchoires frotter, et le tambour chauffe.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Cherchez une fuite de liquide de frein derrière le plateau. S'il fuit, remplacez-le avant de remonter le tambour : le liquide abîme les mâchoires neuves. Le circuit doit ensuite être purgé.</li>
<li><strong><a href="/pieces/cable-de-frein-a-main-124.html">Câble de frein à main</a></strong> : Vérifiez qu'il coulisse bien. S'il est étiré ou si sa gaine est fissurée, remplacez-le : le frein à main tiendrait mal.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Si votre véhicule en a un près du tambour, vérifiez qu'il est propre et qu'il n'est pas abîmé.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de frein</span></strong> : Vérifiez la date de la dernière vidange. Il absorbe l'humidité avec le temps, et le freinage peut alors baisser à chaud.</li>
</ul>$ol_txt$),
    ('1dc69a4f-12f9-4bda-a5be-ce013e2852eb', '123', 'S8', 'ef124de45c7cb24f2efa1363145fb7f9', '0e28dec95b544b11d590c3a5315b9cf0',
     'FAQ — Tambour de frein',
     $ol_txt$<details><summary>Faut-il remplacer les tambours par paire ?</summary><p>Oui, les tambours se remplacent toujours <strong>par paire pour l'essieu complet</strong> (les deux tambours arrière simultanément). Un tambour neuf et un tambour usé ont des diamètres intérieurs différents : lors d'un freinage, les deux côtés exercent des efforts différents, ce qui provoque un déséquilibre latéral du freinage — le véhicule tire d'un côté.</p></details>
<details><summary>Mon tambour est grippé et ne se démonte pas — que faire ?</summary><p>Ne jamais frapper directement sur le tambour avec un marteau : risque de casser les goujons ou d'endommager le roulement intégré. Procéder ainsi : desserrer complètement le câble de frein à main ; utiliser les <strong>trous de chasse filetés</strong> (M8 sur la majorité des tambours) en vissant des boulons qui poussent progressivement le tambour hors du moyeu ; si le tambour est rouillé sur le moyeu, appliquer du dégrippant et laisser agir 15 à 30 minutes avant de réessayer.</p></details>
<details><summary>Peut-on rectifier un tambour au lieu de le remplacer ?</summary><p>La rectification est techniquement possible si le diamètre intérieur après usinage reste <strong>inférieur au diamètre maximal gravé sur le tambour</strong>. Au-delà de cette cote, la paroi est trop mince et risque de se fissurer sous l'échauffement lors d'un freinage d'urgence. En pratique, le coût de rectification est souvent proche du prix d'un tambour neuf — et un tambour rectifié a une durée de vie réduite comparé à un tambour neuf.</p></details>
<details><summary>Faut-il changer les mâchoires en même temps que les tambours ?</summary><p>Si les garnitures des mâchoires présentent encore plus de 2 mm d'épaisseur et aucune trace de contamination (huile, liquide de frein), elles peuvent être conservées. Dans tous les autres cas, les remplacer simultanément avec le kit de ressorts. Monter des mâchoires usées sur des tambours neufs accélère l'usure des tambours et dégrade les performances de freinage.</p></details>
<details><summary>Pourquoi le frein à main ne tient plus après le changement ?</summary><p>Le mécanisme de rattrapage automatique doit être repositionné pour compenser le diamètre du tambour neuf (plus petit que l'ancien usé). Régler la came de rattrapage pour obtenir un jeu correct entre mâchoires et tambour, puis ajuster la tension du câble de frein à main pour obtenir un blocage efficace en 3 à 5 clics de levier. Un câble de frein à main étiré ou gainé fissuré doit également être remplacé si ce réglage ne suffit pas.</p></details>
<details><summary>Quel diamètre de tambour de frein choisir ?</summary><p>Le diamètre intérieur du tambour est gravé sur la pièce d'origine (exemple : "Ø 180" ou "Ø 200"). Cette valeur est spécifique au véhicule et ne peut pas être substituée par un autre diamètre. Sur certains modèles, le même véhicule peut avoir reçu différents diamètres de tambours selon l'année ou la version — vérifier la référence exacte via le sélecteur véhicule en indiquant la marque, le modèle, l'année et le type moteur.</p></details>$ol_txt$),
    ('124', '123', 'META', '272c4de960e96535cb6e680ac37b77dd', 'b778f3605896044f5084f06f24395d6d',
     'Consulter nos articles sur les tambours de frein :',
     '- <b><a href="/blog/articles/role-des-tambours-de-frein-et-les-types-de-pannes-sur-la-clio-ii-1-2-129.html">Rôle des tambours de frein et les types de pannes sur la Clio II 1.2</a></b>.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ol_tambour_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 198 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ol_tambour_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198 AND p.skp_pg_id = 123;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '20522af3a95772048fd865d010a13f2f' THEN
    RAISE NOTICE 'mandat OL tambour_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'bcafef88f1af036a9864fa20fcac53ca' THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'bcafef88f1af036a9864fa20fcac53ca' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ol_tambour_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ol_tambour_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ol_tambour_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ol_tambour_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Tambour de frein : symptomes'::text,
           'meta_description', 'Crissement, vibrations ou frein a main inefficace ? Detectez l usure du tambour de frein, choisissez la bonne reference et evitez les erreurs de montage.'::text)
   WHERE p.skp_id = 198 AND p.skp_pg_id = 123
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'bcafef88f1af036a9864fa20fcac53ca';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198)
     OR '20522af3a95772048fd865d010a13f2f' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 198) THEN
    RAISE EXCEPTION 'mandat OL tambour_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$ol_tambour_r3_retour$;
