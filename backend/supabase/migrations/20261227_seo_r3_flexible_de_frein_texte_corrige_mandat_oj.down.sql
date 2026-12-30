-- =============================================================================
-- Retour de 20261227_seo_r3_flexible_de_frein_texte_corrige_mandat_oj.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oj_flexible_r3_retour$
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
  CREATE TEMP TABLE oj_flexible_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oj_flexible_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('112', '83', 'S1', 'd7ab70d44140f556ba6493c57e207ee9', '49a3cc46dc6296fbb50081dd04972736',
     'Avant de commencer',
     $oj_txt$Un <b>flexible de frein</b> est un tuyau en caoutchouc souples renforcé par des fibres synthétique et une couche plastique pour s'adapter au mouvement du véhicule, il assure la circulation du liquide de frein du <b><a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre&nbsp;de frein</a></b> jusqu'aux <b><a href="/pieces/etrier-de-frein-78.html">étriers de frein avant ou arrière</a></b> pour pousser les <b><a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a></b> contre les <b><a href="/pieces/disque-de-frein-82.html">disques de frein</a></b> ou vers les <a href="/pieces/cylindre-de-roue-277.html"><b>cylindres de roues de la voiture</b></a> pour écarter les <b><a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a></b> contre les <b><a href="/pieces/tambour-de-frein-123.html">tambours de frein</a></b> afin de ralentir ou arrêter le véhicule.<br>Sur chaque véhicule on peut compter de 4 à 8 <b>flexible de frein</b> selon le niveau d'équipement de chaque voiture.<br><br><a href="/reference-auto/flexible-de-frein">En savoir plus : flexible de frein — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-flexible-de-frein">Bruit Flexible de frein : causes et diagnostic</a></p>$oj_txt$),
    ('114', '83', 'S2', 'e73778ba98c66e9f5e8776d2713ffb11', '1152693ad8e818937501965086406cd8',
     'Quand changer les flexible de frein :',
     $oj_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Craquelures ou fissures visibles sur le flexible<br>- Gonflement flexible lors appui pédale<br>- Fuite de liquide de frein au niveau du flexible<br>- Pédale de frein spongieuse ou molle<br>- Freinage qui tire d un côté flexible bouche<br>- Sifflement bruit niveau flexible sous<br>- Odeur de liquide de frein fuite<br>- Plus depuis dernier changement flexibles<br>- # Flexibles de frein - Accueil Pièces Freinage Freinage Flexibles de frein Flexibles de frein Assurant la transmission de la pression hydraulique vers les étriers de frein ou les cylindres de roue,...$oj_txt$),
    ('abd5435d-1123-4015-962e-1cfb2519fd5e', '83', 'S3', 'a2bec8446caa42b7f8dc8c0f9bd91c28', '69faf0ac20724b2ded7759558f0d5706',
     'Comment choisir vos flexible de frein :',
     $oj_txt$Pour choisir les bons flexible de frein pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>- Vérifier : craquelures ou fissures visibles sur le flexible<br>- Vérifier : gonflement flexible lors appui pédale<br>- Vérifier : fuite de liquide de frein au niveau du flexible<br>- Vérifier : pédale de frein spongieuse ou molle<br>- Vérifier : freinage qui tire d un côté flexible bouche<br>- Vérifier : odeur de liquide de frein fuite$oj_txt$),
    ('115', '83', 'S4_DEPOSE', '87964495a09caa6cdd6e7400497133f1', '924cd3368da587f7a198adab7d5a680f',
     'Diagnostic des flexible de frein :',
     $oj_txt$<b>1.</b> Lever le véhicule, déposer la roue, sécuriser sur chandelles.<br><b>2.</b> Placer un bac de récupération sous le flexible — le liquide de frein coule à la déconnexion.<br><b>3.</b> Dévisser le raccord du flexible côté canalisation rigide (clé à tuyauter pour ne pas arrondir l'écrou) — obturer la canalisation immédiatement.<br><b>4.</b> Dévisser le raccord côté étrier de frein (clé plate ou clé à tuyauter selon véhicule).<br><b>5.</b> Retirer le clip de maintien du flexible sur son support de carrosserie ou de suspension.<br><b>6.</b> Déposer le flexible complet.<br><b>7.</b> Comparer le flexible neuf avec l'ancien : longueur, type de raccords, position du clip de fixation.$oj_txt$),
    ('116', '83', 'S4_REPOSE', 'e7bc6daabd3d06d11bfdcf1752fffa8a', '122037d60952195ef3e2bee0fac8bde7',
     'Repose et remontage : flexible de frein',
     $oj_txt$<p>La repose d'un flexible de frein est une opération critique qui touche au circuit hydraulique de freinage. Chaque étape doit être réalisée sans forcer sur les raccords filetés et la purge du circuit est obligatoire avant tout test au roulage. Travaillez toujours sur véhicule calé, roue déposée.</p>
<ol>
<li>Comparez le <b>flexible de frein neuf</b> avec celui déposé : longueur, diamètre des raccords (10 mm ou 12 mm), type de fixation côté caisse (agrafe ou écrou de bridage). Toute différence de longueur interdit le montage.</li>
<li>Contrôlez l'état de l'<b>étrier de frein</b> et du <b>cylindre de roue #LinkGamme_277#</b> : traces de fuite, corrosion sur les raccords. Remplacez-les si des suintements sont visibles, pour ne pas refaire la purge dans quelques semaines.</li>
<li>Enduisez légèrement les filetages des raccords de <b>flexible de frein</b> avec un produit anti-grippage adapté aux circuits hydrauliques (jamais de graisse polyvalente qui dégrade le caoutchouc).</li>
<li>Vissez à la main le raccord côté <b>étrier ou cylindre de roue</b> pour amorcer le filet sans forcer. Serrez ensuite à la clé à tuyauter au couple prescrit par le constructeur (généralement 14 à 17 N·m). Ne serrez jamais avec une pince étau.</li>
<li>Fixez le <b>flexible de frein</b> côté caisse en engageant l'agrafe de maintien ou en serrant l'écrou de bridage. Vérifiez que le flexible n'est pas vrillé sur son axe longitudinal (un trait de repère tracé lors de la dépose aide à retrouver l'orientation).</li>
<li>Contrôlez le <b>positionnement du flexible</b> en braquant la direction en butée gauche puis droite et en comprimant la suspension : le flexible ne doit jamais frotter sur la roue, le ressort hélicoïdal ou la carrosserie dans aucune position.</li>
<li>Remplissez le réservoir de <b>liquide de frein</b> jusqu'au repère MAX avec le liquide préconisé par le constructeur (DOT 4 ou DOT 5.1 selon spécification). Ne mélangez jamais deux indices DOT différents.</li>
<li>Purgez le circuit de freinage au niveau du <b>flexible remplacé</b> en ouvrant la vis de purge de l'étrier et en poussant du liquide neuf depuis le réservoir jusqu'à ce que la sortie soit exempte de bulles d'air.</li>
<li>Remontez la <b>roue</b> et serrez les écrous ou boulons de jante au couple constructeur (généralement 100 à 120 N·m selon le véhicule).</li>
<li>Avant de démarrer, appuyez plusieurs fois sur la <b>pédale de frein</b> depuis l'habitacle jusqu'à ce qu'elle devienne ferme et résistante. Une pédale molle après plusieurs appuis indique une purge incomplète — recommencez la purge avant tout déplacement.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/flexible-de-frein">fiche technique Flexible de frein</a>.</p>$oj_txt$),
    ('25697626-2c04-4fa1-8594-f7e300b2a9dd', '83', 'S5', '8b44b197e0a705870128ec0d5a1351f6', '589f72e5fa14c8c34169d1e331b1714d',
     'Erreurs à éviter avec les flexibles de frein',
     $oj_txt$<table>
<thead><tr><th>Erreur fréquente</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr><td>Remplacer un seul flexible sur un essieu (avant ou arrière)</td><td>Déséquilibre de freinage : le véhicule tire d'un côté à chaque freinage. La roue avec le flexible usé freine moins fort</td><td>Toujours remplacer les deux flexibles d'un même essieu en même temps pour garantir un freinage symétrique</td></tr>
<tr><td>Vriller le flexible lors du montage en serrant sans immobiliser le flexible</td><td>Le flexible vrillé sous pression peut provoquer une coupure interne du tuyau. Pédale molle ou blocage d'étrier</td><td>Utiliser deux clés à tuyauter : une pour tenir le flexible, une pour serrer le raccord. Ne jamais forcer en rotation sur le flexible</td></tr>
<tr><td>Oublier de purger le circuit de frein après remplacement</td><td>Bulles d'air dans le circuit : pédale longue, spongieuse, efficacité de freinage réduite, risque de perte de freins</td><td>Purger systématiquement le circuit après tout remplacement de flexible. Utiliser un purgeur sous pression ou effectuer une purge à deux personnes</td></tr>
<tr><td>Ignorer des craquelures visibles sur le caoutchouc externe du flexible</td><td>Le flexible peut claquer sous pression sans signe avant-coureur. Perte totale de liquide = perte de freins sur cet essieu</td><td>Tout flexible présentant des craquelures ou fissures visibles doit être remplacé immédiatement, même si aucune fuite n'est visible</td></tr>
<tr><td>Choisir un flexible de longueur incorrecte ou sans l'angle adapté</td><td>Le flexible peut frotter contre la roue en braquage à fond, se pincer ou se déchirer. Risque de fuite en virage</td><td>Vérifier que le flexible de remplacement a la même longueur et les mêmes angles de raccords que le flexible déposé. Tester le braquage complet avant serrage définitif</td></tr>
<tr><td>Utiliser une pince étau pour pincer le flexible avant de démonter</td><td>Déformation permanente du tuyau interne. Le flexible pincé peut rester obstrué et bloquer l'étrier (freinage qui tire d'un côté)</td><td>Ne jamais pincer un flexible de frein. Utiliser un obturateur de flexible ou un clampeur dédié si nécessaire</td></tr>
<tr><td>Ne pas vérifier le niveau de liquide de frein après remplacement</td><td>Niveau trop bas suite à la vidange lors du démontage : pédale molle, risque d'aération du maître-cylindre</td><td>Contrôler et compléter le niveau avec du liquide DOT 4 neuf avant de refermer le capot. Ne jamais mélanger deux types de liquide de frein</td></tr>
</tbody>
</table>$oj_txt$),
    ('conseil-83-S_GARAGE-1772761122266', '83', 'S_GARAGE', 'cb448e6f556dc2021b5245b06b2bf8dd', '0660508783c8421bf04dd74a2f05016c',
     'Quand confier le remplacement des flexible de frein à un professionnel :',
     $oj_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$oj_txt$),
    ('8ea364d5-9950-4b85-a16b-0ff9ea3bb241', '83', 'S6', 'c3396e6813b41308c7d775fad2a30df9', '9fc706695cee2dcbd027812ab066d52a',
     'Vérification finale et essai routier',
     $oj_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier l'absence de fuite aux deux raccords du flexible (côté canalisation et côté étrier/cylindre)</li>
<li>Contrôler que le flexible ne touche pas la roue ou le disque en braquage complet gauche et droite</li>
<li>Vérifier le niveau de liquide de frein dans le bocal</li>
<li>Pomper la pédale : elle doit devenir dure après 3 à 5 appuis</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Freinage doux à 10 km/h, vérifier que le véhicule freine droit</li>
<li>Augmenter à 30, 50 puis 70 km/h avec des freinages normaux</li>
<li>Effectuer des braquages complets à basse vitesse pour vérifier l'absence de frottement</li>
<li>Après 5 km, s'arrêter et inspecter visuellement les raccords (aucune goutte)</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle, fuite visible, tirage au freinage, gonflement du flexible (poche sous pression), bruit de frottement en braquant.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-flexible-de-frein">Bruit Flexible de frein : causes et diagnostic</a></p>$oj_txt$),
    ('117', '83', 'S7', '1f6c3083715e555f99e3b343b6a945e0', '23b260fe91188b13bf7ecad5652a97d6',
     'Pièces à contrôler et à remplacer avec les flexible de frein :',
     $oj_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un flexible de frein ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le flexible de frein compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon flexible de frein est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un flexible de frein défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/capteur-abs">capteur abs #LinkGamme_412#</a></b><br>- <b><a href="/pieces/cylindre-de-roue">cylindre de roue #LinkGamme_277#</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein #LinkGamme_82#</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/interrupteur-des-feux-de-freins">interrupteur des feux de freins</a></b><br>- <b><a href="/pieces/kit-de-freins-arriere">kit de freins arrière</a></b><br>- <b><a href="/pieces/machoires-de-frein">mâchoires de frein</a></b><br>- <b><a href="/pieces/maitre-cylindre-de-frein">maître cylindre de frein</a></b>$oj_txt$),
    ('647997d4-370d-4297-b504-a05d592746bb', '83', 'S8', '2058ca9c230e6bb8edd45cc46893c5e4', '6ebaca477b237dbcf18c8dc8b4ef1725',
     'Questions fréquentes sur les flexible de frein :',
     $oj_txt$<details><summary><b>Flexible OE ou renforcé : que choisir ?</b></summary><p>Les flexibles OE suffisent pour un usage normal. Les flexibles renforcés (aviation/tressés) offrent une meilleure sensation de pédale pour une conduite sportive.</p></details>
<details><summary><b>Comment savoir si mon flexible de frein est HS ?</b></summary><p>Craquelures visibles sur le caoutchouc, gonflement du flexible au freinage, fuite de liquide, pédale de frein spongieuse.</p></details>
<details><summary><b>Tous les combien changer les flexibles de frein ?</b></summary><p>Tous les 10 ans ou 150 000 km recommandé. Le caoutchouc vieillit même sans rouler. Contrôle visuel à chaque révision.</p></details>
<details><summary><b>Peut-on changer un flexible de frein soi-même ?</b></summary><p>Oui, mais nécessite de purger le circuit après. Attention à ne pas vriller le flexible au montage. Utilisez une clé à tuyauter.</p></details>
<details><summary><b>Quelle erreur éviter avec les flexibles ?</b></summary><p>Ne jamais plier ou tordre un flexible. Ne pas utiliser de pince étau pour le pincer. Vérifier que le flexible ne frotte pas sur la roue en braquant.</p></details>$oj_txt$),
    ('53d7eb61-b43d-40d6-b5b9-20cec7600b82', '83', 'META', 'b4720a2b9391cba7f6b92aaa3d6c0e07', '61d68b5b2962c91c946be885b94c7877',
     'Conseils de remplacement du flexible de frein',
     'Guide complet pour remplacer vos flexibles de frein : compatibilité des raccords, purge du circuit, erreurs à éviter et FAQ pour un freinage sûr.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oj_flexible_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 65 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oj_flexible_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65 AND p.skp_pg_id = 83;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '360bfb9e41a44e7795fd99818be95d7f' THEN
    RAISE NOTICE 'mandat OJ flexible_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'e97d713b2f7061d1d3c5e684e3052a0a' THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'e97d713b2f7061d1d3c5e684e3052a0a' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oj_flexible_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oj_flexible_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oj_flexible_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oj_flexible_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Flexible de frein : symptomes, remplacement et prix'::text,
           'meta_description', 'Fuite de liquide, pedale spongieuse, freinage qui tire ? Decouvrez quand remplacer vos flexibles de frein, les pieces a verifier et les erreurs a eviter.'::text)
   WHERE p.skp_id = 65 AND p.skp_pg_id = 83
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'e97d713b2f7061d1d3c5e684e3052a0a';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65)
     OR '360bfb9e41a44e7795fd99818be95d7f' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65) THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oj_flexible_r3_retour$;
