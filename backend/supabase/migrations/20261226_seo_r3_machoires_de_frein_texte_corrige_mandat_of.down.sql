-- =============================================================================
-- Retour de 20261226_seo_r3_machoires_de_frein_texte_corrige_mandat_of.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- La ligne S3 revient telle que le mandat OC la laisse, sans le lien vers le guide d'achat.

DO $of_machoires_r3_retour$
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
  CREATE TEMP TABLE of_machoires_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO of_machoires_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('82', '70', 'S1', 'a7f1de8ed23d181f2f3276e22551da23', 'be48c1469bc0e8876d571196654edd06',
     'Rôle et fonctionnement des mâchoires de frein :',
     $of_txt$<p>Les <strong>mâchoires de frein</strong> sont les éléments de friction du freinage à tambour, utilisé principalement sur l'essieu arrière des véhicules. Lors du freinage, la pression du liquide de frein actionne le <a href="/pieces/cylindre-de-roue-277.html"><strong>cylindre de roue</strong></a> qui écarte les mâchoires contre la paroi intérieure du <a href="/pieces/tambour-de-frein-123.html"><strong>tambour de frein</strong></a>, créant la friction qui ralentit le véhicule.</p>
<p>Les mâchoires sont maintenues en position repos par un système de ressorts de rappel et de rattrapage automatique d'usure. Elles sont également reliées au <a href="/pieces/cable-de-frein-a-main-124.html"><strong>câble de frein de stationnement</strong></a> pour assurer l'immobilisation du véhicule.</p>
<p>Contrairement aux plaquettes (freinage à disque), les mâchoires s'usent plus lentement car l'essieu arrière est moins sollicité. Mais leur usure est souvent découverte tard — le tambour étant fermé, aucun contrôle visuel direct n'est possible sans démontage.</p>
<a href="/reference-auto/machoires-de-frein">En savoir plus : mâchoires de frein — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-machoires-de-frein">Bruit Mâchoires de frein : causes et diagnostic</a></p>$of_txt$),
    ('84', '70', 'S2', '5e65628c6932ae9a3014e5fbf9e72872', 'd471d315f46ca0bcf25065eb20853d79',
     'Quand changer les mâchoires de frein :',
     $of_txt$<p><strong>Ne pas attendre la panne complète pour intervenir.</strong> Le freinage à tambour est moins visible que le disque — l'usure se détecte surtout aux symptômes.</p>
<p><strong>Symptômes d'usure à surveiller :</strong></p>
<ul>
<li>Frein à main inefficace ou qui ne tient plus — mâchoires usées ou ressorts défaillants</li>
<li>Bruit de frottement métallique à l'arrière au freinage — garniture à 0 mm, métal contre métal</li>
<li>Tambour rayé ou strié à l'intérieur visible au démontage</li>
<li>Épaisseur de garniture inférieure à 2 mm (mesurer au démontage)</li>
<li>Freinage arrière déséquilibré, véhicule qui tire d'un côté</li>
<li>Poussière de frein noire excessive sur les jantes arrière</li>
</ul>
<p><strong>Périodicité :</strong> contrôle visuel tous les 15 000 km ou à chaque révision. Remplacement généralement entre 80 000 et 120 000 km — les mâchoires arrière s'usent 2 à 3 fois moins vite que les plaquettes avant.</p>$of_txt$),
    ('conseil-70-S2_DIAG-1774724193565', '70', 'S2_DIAG', '22d2c2513939b3ee91067d5f6c6b860a', '9739b21c5053752346605cae07aa1a2b',
     'Diagnostic rapide des mâchoires de frein :',
     $of_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody>
<tr><td>Frein à main inefficace ou qui ne tient plus</td><td>Mâchoires usées sous le seuil minimal — course de rattrapage épuisée, ou câble de frein à main détendu</td><td>Tirer le frein à main : si le véhicule recule sur une pente, déposer le tambour et mesurer l'épaisseur des garnitures (seuil : 2 mm)</td></tr>
<tr><td>Bruit de frottement métallique à l'arrière au freinage</td><td>Garniture entièrement usée — métal des mâchoires en contact direct avec le tambour</td><td>Intervention urgente : continuer à rouler raye le tambour (remplacement tambour + mâchoires). Ne pas différer.</td></tr>
<tr><td>Tambour rayé ou strié visible à l'intérieur</td><td>Mâchoires usées trop longtemps — sillons creusés dans le tambour par le métal nu</td><td>Mesurer le diamètre intérieur du tambour : si supérieur à la cote d'alésage max (gravée sur le tambour), remplacer tambour + mâchoires</td></tr>
<tr><td>Épaisseur de garniture inférieure à 2 mm</td><td>Usure normale atteinte — seuil de remplacement préventif</td><td>Remplacer les mâchoires par paire (essieu complet). Vérifier l'état des cylindres de roue et des ressorts</td></tr>
<tr><td>Freinage arrière déséquilibré, véhicule qui tire d'un côté</td><td>Mâchoire grippée ou cylindre de roue bloqué d'un côté — asymétrie de friction</td><td>Test freinage modéré sur route droite : déviation = côté plus freinant. Inspecter cylindre de roue (grippage ou fuite) et mâchoires des deux côtés</td></tr>
<tr><td>Poussière de frein noire excessive sur les jantes arrière</td><td>Usure rapide des garnitures ou tambour hors cote — friction anormale</td><td>Comparer les deux jantes arrière : asymétrie = problème côté plus chargé. Déposer tambour et contrôler état des garnitures et du tambour</td></tr>
</tbody></table>$of_txt$),
    ('719ddd88-e7e4-414c-8afe-fab7083d89c0', '70', 'S3', '2b0c3e6d00d57a0bfacd236f0928dddf', '1f08bd05f4df25298bd0af945f98ebdb',
     'Vérifier la compatibilité des mâchoires de frein',
     $of_txt$<div class="conseil-section">
<p>Avant de commander, vérifiez ces caractéristiques :</p>
<ul>
<li><strong>Diamètre du tambour :</strong> les mâchoires doivent correspondre au diamètre intérieur du tambour (180, 200, 228 mm, etc.)</li>
<li><strong>Largeur de la garniture :</strong> varie selon le modèle (30 à 42 mm), elle détermine la surface de friction</li>
<li><strong>Type de fixation :</strong> mâchoire à levier de frein à main intégré (côté secondaire) ou sans levier</li>
<li><strong>Kit complet ou mâchoires seules :</strong> certains kits incluent les ressorts de rappel et le kit de fixation</li>
</ul>
<p><strong>Méthode :</strong> mesurer le diamètre intérieur du tambour et la largeur de garniture de l'ancienne mâchoire, ou utiliser le sélecteur véhicule.</p>
<p>➡️ <a href="/pieces/machoires-de-frein-70.html"><strong>Trouver les mâchoires compatibles avec votre véhicule</strong></a></p>
</div>$of_txt$),
    ('85', '70', 'S4_DEPOSE', '37921a62f1f16f77a5e8d8c18c761110', '99ed0506ffebc57422806f497042df95',
     'Démontage des mâchoires de frein :',
     $of_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/machoires-de-frein">fiche technique Mâchoires de frein</a> pour connaître les spécifications.</p>
- Relâchez le&nbsp;frein à main.<br>- Levez et calez le véhicule.<br>- Démontez la roue.<br>- Démontez le cache de protection qu'est fixé au centre du&nbsp;<b><a href="/pieces/tambour-de-frein-123.html">tambour&nbsp;de frein gauche ou droite</a></b>.<br>- Desserrez l'écrou de fixation du&nbsp;<b><a href="/pieces/tambour-de-frein-123.html">tambour de frein du véhicule</a>.</b><br>- <b><a href="/pieces/tambour-de-frein-123.html">Démontez le&nbsp;tambour de frein</a></b>.<br>- Démontez les brides de maintien des&nbsp;<b>mâchoires de frein</b>&nbsp;sur le flasque.<br>- A l'aide d'un tournevis écarter les&nbsp;<b>mâchoires de frein</b>&nbsp;puis les retirez.<br>Attention&nbsp;: les&nbsp;<b>mâchoires de frein</b>&nbsp;reste solidaires aux ressorts et au&nbsp;<b><a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main de la voiture</a></b>.<br>- A l'aide d'une pince <b><a href="/pieces/cable-de-frein-a-main-124.html">tendre le&nbsp;câble de frein à main</a></b>.<br>- Démontez les&nbsp;<b>mâchoires de frein</b>.$of_txt$),
    ('86', '70', 'S4_REPOSE', '0ae07110d0a214240738c0e5a2a7929e', '2d7364ab40fb627d0028271341e7ca0a',
     'Repose et remontage : mâchoires de frein',
     $of_txt$<h3>Remontage des mâchoires de frein à tambour — procédure détaillée</h3>
<p>Changer les mâchoires de frein seules est une opération plus délicate qu'un changement de plaquettes : les ressorts sont sous tension, le mécanisme de rattrapage doit être réglé et l'orientation des mâchoires est asymétrique. Une photo du montage d'origine avant dépose est fortement conseillée.</p>
<ol>
<li><b>Préparation des mâchoires neuves</b> — Vérifier que les mâchoires neuves ont exactement la même longueur de garniture, le même rayon de courbure et les mêmes trous de fixation que les anciennes. Sur certains véhicules, la mâchoire avant (primaire) est légèrement plus courte que la mâchoire arrière (secondaire) — les inverser crée un freinage résiduel ou une efficacité réduite.</li>
<li><b>Nettoyage du flasque et lubrification sélective</b> — Nettoyer le flasque au nettoyant frein. Appliquer une fine couche de graisse cuivre <b>uniquement</b> sur les ergots de glissement des mâchoires sur le flasque (4 à 6 points d'appui). Ne jamais mettre de graisse sur les garnitures ni sur la surface intérieure du tambour.</li>
<li><b>Mise en place de la mâchoire primaire</b> — Positionner la mâchoire primaire (garniture plus courte) en appui sur les ergots du flasque, les extrémités engagées dans les pistons du cylindre de roue (ou les encoches du flasque côté bas). Fixer le ressort de maintien central à l'aide de la tige de fixation et d'une pince spéciale (rotation à 90°).</li>
<li><b>Mise en place de la mâchoire secondaire</b> — Procéder de la même manière pour la mâchoire secondaire. Avant de l'engager définitivement, connecter l'extrémité du câble de frein à main dans la came du levier de frein à main situé sur la mâchoire secondaire.</li>
<li><b>Montage des ressorts de rappel</b> — Accrocher le ressort de rappel supérieur entre les deux têtes de mâchoires, en utilisant un tournevis à ressort ou une pince plate. Le ressort de rappel inférieur (si présent) relie les deux extrémités basses des mâchoires. La tension de montage est élevée — utiliser les outils dédiés pour éviter de blesser les garnitures ou de déformer les ressorts.</li>
<li><b>Réglage du mécanisme de rattrapage</b> — Tourner la roue étoilée de réglage (accessible par l'orifice de réglage au dos du flasque ou en faisant tourner la roue phonique) jusqu'à ce que les mâchoires touchent légèrement le tambour. Reculer ensuite de 5 à 8 clics pour obtenir un léger jeu. Ce réglage détermine l'efficacité de freinage et du frein à main.</li>
<li><b>Remontage du tambour</b> — Glisser le tambour sur le moyeu. S'il ne rentre pas facilement, réduire encore le réglage des mâchoires de 2 à 3 clics. Serrer la vis de retenue. Tourner le tambour à la main sur 2 tours complets : la résistance doit être uniforme.</li>
<li><b>Ajustement final du câble de frein à main</b> — Régler la tension du câble pour obtenir un blocage de roue entre 3 et 5 clics. Plus de 5 clics = câble trop détendu ou mâchoires trop éloignées. Moins de 3 clics = risque de freinage résiduel permanent.</li>
<li><b>Test de rodage</b> — Effectuer 5 freinages modérés depuis 50 km/h (sans bloquer les roues) pour roder les garnitures. Observer les 200 premiers km : aucun échauffement anormal (odeur de brûlé) ne doit apparaître, ce qui signalerait un réglage trop serré.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/machoires-de-frein">fiche technique Mâchoires de frein</a>.</p>$of_txt$),
    ('d503bb8d-9681-4349-b34a-3fc1e8de6f68', '70', 'S5', '1f56d182cff4839c7a1981fea916065b', 'c9192c5129d7eb8f78854053990b977e',
     '8 erreurs à éviter lors du remplacement des mâchoires de frein',
     $of_txt$<div class="conseil-section">
<ol>
<li><strong>Mauvais diamètre de mâchoire</strong> — Les mâchoires ne s'ajustent pas dans le tambour ou frottent en permanence. → Vérifier le diamètre du tambour avant commande.</li>
<li><strong>Confondre mâchoire primaire et secondaire</strong> — La mâchoire primaire (garniture courte) va côté avant du sens de rotation, la secondaire (garniture longue) côté arrière. → Repérer la position avant démontage.</li>
<li><strong>Réutiliser les vieux ressorts de rappel</strong> — Des ressorts fatigués empêchent le recul correct des mâchoires, provoquant surchauffe et usure prématurée. → Remplacer systématiquement avec le kit de ressorts.</li>
<li><strong>Oublier le mécanisme de rattrapage automatique</strong> — Les mâchoires neuves sont plus épaisses que les anciennes usées, le réglage du rattrapage doit être repositionné. → Régler la came ou la vis de rattrapage.</li>
<li><strong>Ne pas nettoyer le plateau de frein</strong> — La poussière de garniture (potentiellement nocive) et la rouille empêchent le bon positionnement. → Nettoyer au nettoyant frein, jamais à l'air comprimé.</li>
<li><strong>Monter des garnitures contaminées</strong> — Toucher la surface de friction avec des mains grasses ou la laisser tremper dans du liquide de frein réduit l'adhérence. → Manipuler avec des gants propres.</li>
<li><strong>Forcer le remontage du tambour</strong> — Si le tambour ne se remet pas, les mâchoires sont trop écartées. → Réduire le réglage du rattrapage avant de remettre le tambour.</li>
<li><strong>Ne pas régler le frein à main</strong> — La tension du câble doit être ajustée après chaque remplacement de mâchoires. → Régler pour un blocage en 3 à 5 clics de levier.</li>
</ol>
</div>
<p class="text-sm mt-3">📖 <a href="/reference-auto/machoires-de-frein">Fiche technique Mâchoires de frein</a> — spécifications à vérifier avant montage.</p>$of_txt$),
    ('conseil-70-S_GARAGE-1774724193565', '70', 'S_GARAGE', '3a78e7b905e04d43ae67c69668980c2c', '84482cd6ed88352b0c261a6489944753',
     'Quand confier le remplacement des mâchoires de frein à un professionnel :',
     $of_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$of_txt$),
    ('90f3e95c-2823-4dac-95df-f4f1ee91714f', '70', 'S6', '261a9c9507768bc9c4c62676be5c8d2f', 'a712ce5a9ea3d3f8a8bfb0744e000e59',
     'Vérification finale et essai routier',
     $of_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier que le tambour tourne librement avec un léger frottement (pas de blocage)</li>
<li>Contrôler le mécanisme de rattrapage : la roue doit se bloquer quand on resserre, puis tourner librement en desserrant d'un cran</li>
<li>Vérifier le frein à main : blocage des roues en 3 à 5 clics</li>
<li>Pomper la pédale de frein : elle doit devenir ferme après 4 à 6 appuis</li>
<li>Vérifier l'absence de fuite au cylindre de roue</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Freinage doux à 10 km/h sur parking, vérifier que le véhicule freine droit</li>
<li>Tester le frein à main sur pente montante et descendante</li>
<li>Augmenter à 30, 50 km/h — un léger frottement les 100 premiers km est normal (rodage)</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle, tirage d'un côté, bruits de raclement métallique, frein à main inopérant, odeur de brûlé sur une roue arrière.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-machoires-de-frein">Bruit Mâchoires de frein : causes et diagnostic</a></p>$of_txt$),
    ('4764e816-5c82-4354-9634-cc2473956d42', '70', 'S8', 'eca04d4020c835e2ec228c4850287940', '011a96501660aa1fc2be0d593afd5f87',
     'Questions fréquentes sur les mâchoires de frein',
     $of_txt$<div class="conseil-section">
<details><summary><strong>Mâchoires de frein et plaquettes de frein : quelle différence concrète ?</strong></summary>
<p>Les plaquettes de frein frottent contre les deux faces d'un disque métallique (freins à disque, généralement à l'avant et sur les véhicules récents à l'arrière aussi). Les mâchoires de frein s'écartent vers l'extérieur et frottent contre la surface intérieure cylindrique d'un tambour. Le principe de friction est le même, mais les contraintes mécaniques diffèrent : les mâchoires travaillent à l'expansion (force centrifuge), tandis que les plaquettes travaillent à la compression. Les mâchoires ne peuvent jamais remplacer des plaquettes ni l'inverse.</p></details>

<details><summary><strong>Combien de kilomètres durent des mâchoires de frein ?</strong></summary>
<p>En moyenne 60 000 à 120 000 km, soit nettement plus que les plaquettes avant, car l'essieu arrière ne supporte que 30 à 40 % de l'effort de freinage total. La durée est raccourcie par l'utilisation fréquente du frein à main (qui sollicite le mécanisme de frein à tambour indépendamment du circuit hydraulique), les descentes longues sans frein moteur, et les véhicules portant régulièrement leur charge maximale.</p></details>

<details><summary><strong>Faut-il remplacer le tambour en même temps que les mâchoires ?</strong></summary>
<p>Seulement si le diamètre intérieur du tambour dépasse la valeur maximale gravée dessus (par exemple « Ø max. 181 mm » pour un tambour neuf de 180 mm), ou si la surface présente des rainures profondes de plus de 0,5 mm. Un tambour légèrement rayé peut être repris au tour (rectification) si le diamètre après reprise reste dans les tolérances. Un tambour trop large accueille mal les mâchoires neuves et réduit la surface de contact.</p></details>

<details><summary><strong>Pourquoi le tambour ne rentre plus après avoir monté les mâchoires neuves ?</strong></summary>
<p>Les garnitures neuves sont plus épaisses que les garnitures usées. Il faut réduire le réglage du mécanisme de rattrapage (tourner la roue étoilée dans le sens de réduction) pour rapprocher les mâchoires, puis refaire le réglage une fois le tambour en place. Sur les véhicules avec rattrapage automatique, le réglage se fait progressivement lors des premiers freinages en marche arrière.</p></details>

<details><summary><strong>Un bruit de claquement apparaît après le montage — que vérifier en premier ?</strong></summary>
<p>Un claquement à chaque rotation de roue indique généralement un ressort de rappel mal positionné ou une mâchoire dont l'extrémité n'est pas correctement engagée dans son ergot. Déposer le tambour et vérifier les points d'appui des deux mâchoires, la position de chaque ressort et le verrouillage des brides de maintien. Un ressort de rappel détaché est parfois visible sans déposer le tambour en regardant par l'orifice de réglage.</p></details>

<details><summary><strong>La poussière de garniture noire sur les jantes est-elle un signe d'usure critique ?</strong></summary>
<p>Une légère poussière noire sur les jantes arrière est normale. Une quantité excessive signale soit un réglage trop serré (mâchoires frottant en permanence), soit un cylindre de roue qui fuit (huile contaminerait la garniture et provoquerait à la fois une poussière abondante et un freinage asymétrique). Inspecter le cylindre de roue par l'intérieur du tambour : toute trace de liquide hydraulique impose le remplacement immédiat du cylindre.</p></details>
</div>
<p class="text-sm mt-3">📖 Pour plus de détails techniques : <a href="/reference-auto/machoires-de-frein">fiche Mâchoires de frein</a></p>$of_txt$),
    ('3e9fa1e8-8373-4551-8750-bb804ff89e1b', '70', 'META', '30a38587e96a432b5ad15b576c56c238', '8f1fa2b776257c3e1237970218da42ec',
     'Conseils de remplacement des mâchoires de frein',
     'Guide complet pour remplacer vos mâchoires de frein : compatibilité tambour, erreurs de montage, réglage du rattrapage et FAQ frein arrière.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM of_machoires_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 87 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM of_machoires_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87 AND p.skp_pg_id = 70;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '26b1db44d39bf585f735ecc731d8cb46' THEN
    RAISE NOTICE 'mandat OF machoires_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '9dbb68e097405e429fbe627053b366eb' THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '9dbb68e097405e429fbe627053b366eb' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM of_machoires_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM of_machoires_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM of_machoires_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM of_machoires_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Machoires de frein : symptomes, remplacement et prix'::text,
           'meta_description', 'Frein a main qui lache, bruit metallique arriere, garniture fine ? Guide machoires de frein : quand changer, etapes et erreurs a eviter.'::text)
   WHERE p.skp_id = 87 AND p.skp_pg_id = 70
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '9dbb68e097405e429fbe627053b366eb';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87)
     OR '26b1db44d39bf585f735ecc731d8cb46' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 87) THEN
    RAISE EXCEPTION 'mandat OF machoires_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$of_machoires_r3_retour$;
