-- =============================================================================
-- Retour de 20261225_seo_r3_filtre_a_air_texte_corrige_mandat_np.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_g8_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g8_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g8_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('23', '8', 'S1', 'd812c4dde086011acf6b3a1c72076c1e', 'ea690c67a3d82b5bb5a3893dbfa3c1fe',
     'Fonction du filtre à air :',
     $np_txt$Le filtre à air purifie l'air aspiré par le moteur avant son admission dans les cylindres. Il retient les poussières, le sable, les insectes et les particules en suspension qui endommagent les segments, les soupapes et les parois des cylindres.<br><br><b>Types de filtres :</b><br><ul><li><b>Filtre à air sec (papier plisse) :</b> le plus répandu, à remplacer selon les préconisations constructeur (15 000 à 30 000 km ou 1 fois par an)</li><li><b>Filtre à air sport (lavable) :</b> réutilisable après nettoyage, meilleur débit mais filtration légèrement moins fine</li></ul><b>Emplacement :</b> dans le boîtier de filtre à air situé dans le compartiment moteur, accessible sans outils sur la plupart des véhicules.<br><br>Pièces liées : <b>boîtier de filtre à air</b>, <b>débitmètre d'air</b>, <b>durite d'admission</b>, <b>boîtier papillon</b>.$np_txt$),
    ('25', '8', 'S2', '68d5080db8c1e1cc4bdd99dea205da1f', 'd53a50ca1997b6be7eab8e3357661fc6',
     'Quand changer les filtre à air :',
     $np_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Perte de puissance à l'accélération<br>- Surconsommation de carburant anormale<br>- Fumée noire à l'échappement<br>- Sifflement anormal à l'admission<br>- Odeur de carburant non brûlé<br>- Plus de 30 000 km depuis le dernier changement$np_txt$),
    ('conseil-8-S2_DIAG-1774724237788', '8', 'S2_DIAG', 'f08f1aec485e2b60d180b87f4e74a610', '33134dfc10f8a97d116e054c2105cea1',
     'Diagnostic rapide du filtre à air :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Perte de puissance à l'accélération</td><td>localiser source et vérifier usure mécanique</td><td>Observer : perte de puissance à l'accélération ?</td></tr><tr><td>Surconsommation de carburant anormale</td><td>remplacement préventif recommandé</td><td>Comparer la consommation : surconsommation de carburant anormale ?</td></tr><tr><td>Fumée noire à l'échappement</td><td>bruit anormal détecté : localiser source et vérifier usure mécanique</td><td>Observer : fumée noire à l'échappement ?</td></tr><tr><td>Sifflement anormal à l'admission</td><td>kilométrage élevé ou usure visible : remplacement préventif recommandé</td><td>Observer : sifflement anormal à l'admission ?</td></tr><tr><td>Odeur de carburant non brûlé</td><td>localiser source et vérifier usure mécanique</td><td>Observer : perte de puissance à l'accélération ?</td></tr><tr><td>Plus de 30 000 km depuis le dernier changement</td><td>localiser source et vérifier usure mécanique</td><td>Observer : perte de puissance à l'accélération ?</td></tr></tbody></table>$np_txt$),
    ('conseil-8-S3-1771439251319', '8', 'S3', '79c6d311b21eb10ad3fd37119fd42d88', 'a6259566d5ab366b5ced1371e604f393',
     'Comment choisir vos filtre à air :',
     $np_txt$Pour choisir les bons filtre à air pour votre véhicule :<br>- Respecter les dimensions exactes du filtre (longueur, largeur, hauteur)<br>- Utiliser la référence OE ou l'équivalence constructeur<br>- Type : papier (usage standard, 20-30k km), coton lavable (performance, réutilisable), mousse (usage tout-terrain)<br>- Forme : panneau plat (boîte à air rectangulaire) ou cylindrique (admission directe)<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-air">guide d'achat filtre à air</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('26', '8', 'S4_DEPOSE', 'e9baa553a5067820b3c9677d8028c49b', '284e00fb4945ac2fadfba81374b6e88c',
     'Procédure de remplacement du filtre à air :',
     $np_txt$<b>1.</b> Ouvrez le capot et localisez la boîte à air (généralement côté passager, raccordée au conduit d'admission).<br><b>2.</b> Déclipsez ou dévissez les fixations du couvercle de la boîte à air.<br><b>3.</b> Soulevez le couvercle et retirez l'ancien filtre à air.<br><b>4.</b> Nettoyez l'intérieur de la boîte à air avec un chiffon propre (retirer poussière et débris).<br><b>5.</b> Installez le filtre neuf dans le bon sens (flèche de flux d'air vers le moteur).<br><b>6.</b> Refermez le couvercle et reclipsez ou revissez les fixations.$np_txt$),
    ('27', '8', 'S4_REPOSE', '051107abcad58f318d8030a89a1034e6', 'f53a2e0e9001c4cca312cc21bb55733a',
     'Remontage du filtre à air — étapes',
     $np_txt$<ol>
<li>Vérifiez que le filtre à air neuf est compatible avec votre véhicule (marque, modèle, année, cylindrée). Un filtre dont les dimensions ne correspondent pas exactement laissera de l'air non filtré contourner le media et atteindre le moteur.</li>
<li>Repérez le sens de montage avant d'insérer le filtre. La plupart des filtres à air panneau portent une flèche indiquant le sens du flux d'air. Un montage à l'envers réduit l'efficacité de filtration.</li>
<li>Nettoyez le boîtier à air intérieurement avec un chiffon sec avant d'insérer le filtre neuf. Les débris résiduels contamineraient immédiatement le filtre neuf.</li>
<li>Insérez le filtre neuf dans son logement en vous assurant que tous les bords du cadre reposent uniformément dans leur gorge. Un filtre mal calé crée des micro-fuites d'air non filtré qui atteignent le débitmètre d'air (MAF/MAP).</li>
<li>Refermez le boîtier à air en agrafant l'ensemble des clips (commencez par les coins opposés pour éviter un gauchissement du couvercle). Si le boîtier est à vis, serrez de façon homogène.</li>
<li>Vérifiez l'étanchéité du boîtier fermé : aucun jeu ne doit être perceptible entre le couvercle et le corps inférieur. Un boîtier mal fermé génère un sifflement à l'accélération et peut fausser les mesures du débitmètre.</li>
<li>Reconnectez le tube d'admission et les durites d'air si elles avaient été débranchées. Vérifiez que les colliers de serrage sont bien positionnés et serrés.</li>
<li>Démarrez le moteur et écoutez : aucun sifflement ne doit être audible côté boîte à air. Un sifflement indique une fuite à l'assemblage. Coupez le moteur, vérifiez et recommencez si nécessaire.</li>
</ol>$np_txt$),
    ('conseil-8-S6-20260301', '8', 'S6', '42d540ffa87492608560b46e09c1f8c4', '2d5f37bd5c5632f5ac1ac2264dcfb069',
     'Vérifications après remplacement — Filtre à air',
     $np_txt$<p>Après l'installation du nouveau filtre à air, vérifiez que le boîtier est correctement fermé et que le moteur retrouve ses performances d'admission normales. Un boîtier mal verrouillé annule immédiatement le bénéfice du remplacement.</p><ul><li><b>Fermeture complète du boîtier de filtre</b> — Vérifiez que toutes les agrafes ou vis du boîtier de filtre sont correctement refermées. Un boîtier entrouvert laisse passer de l'air non filtré directement vers le moteur, ce qui peut provoquer une usure prématurée des cylindres.</li><li><b>Raccordement du débitmètre d'air #LinkGamme_3927# (MAF)</b> — Si le conduit d'admission a été débranché pour accéder au filtre, reconnectez le connecteur du débitmètre d'air. Un MAF débranché déclenche le voyant moteur (code P0101 ou P0102) et provoque une cartographie air/carburant erronée.</li><li><b>Disparition du sifflement à l'admission</b> — Au démarrage, aucun sifflement anormal ne doit être audible au niveau du boîtier de filtre. Un sifflement persistant indique un interstice entre le filtre et son logement, souvent dû à un filtre de référence incorrecte ou mal inséré.</li><li><b>Retour à une accélération franche</b> — Sur les 2 ou 3 premiers kilomètres, la perte de puissance à l'accélération — symptôme typique d'un filtre colmaté — doit avoir disparu. Si la perte de puissance persiste, contrôlez l'état du débitmètre d'air et du papillon des gaz qui peuvent être encrassés indépendamment du filtre.</li><li><b>Absence de fumée noire à l'échappement</b> — Accélérez franchement sur les premiers kilomètres. Les fumées noires liées à un excès de richesse par manque d'air doivent avoir disparu. Si elles persistent, vérifiez que le capteur de position du papillon (TPS) n'est pas défaillant.</li><li><b>Absence d'odeur de carburant non brûlé</b> — À l'arrêt moteur chaud, aucune odeur d'essence crue ne doit être perceptible à l'avant du compartiment moteur. Une odeur persistante indique un problème de richesse non lié au filtre à air et nécessite un diagnostic injecteurs.</li><li><b>Consommation aux 100 km — retour à la normale sous 500 km</b> — La surconsommation liée au filtre colmaté disparaît progressivement. Si après 500 km la consommation reste anormalement élevée (plus de 10 % au-dessus des valeurs constructeur), contrôlez l'état des bougies et du capteur de pression d'admission.</li></ul>$np_txt$),
    ('conseil-8-S_GARAGE-1772747620032', '8', 'S_GARAGE', '6fa61ecfd1ff38112b3e08ac360c3826', '7263c8d6bbb236f4ed217639d888285f',
     'Quand confier le remplacement du filtre à air à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$np_txt$),
    ('conseil-8-S7-1771439214820', '8', 'S7', '77f8523e700f9c365d6d27ee74bcf289', '5551da844eb74f736a5bd638bdf29199',
     'Pièces à contrôler et à remplacer avec les filtre à air :',
     $np_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un filtre à air ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le filtre à air compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon filtre à air est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un filtre à air défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/capteur-position-papillon">capteur position papillon</a></b><br>- <b><a href="/pieces/capteur-pression-du-tuyau-d-admission">capteur pression du tuyau d'admission</a></b><br>- <b><a href="/pieces/capteur-temperature-d-air-admission">capteur température d'air admission</a></b><br>- <b><a href="/pieces/debitmetre-d-air">débitmètre d'air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/valve-de-reglage-du-ralenti">valve de réglage du ralenti</a></b>$np_txt$),
    ('conseil-8-S8-1771439251387', '8', 'S8', '673164f1889c797389c47603a9372998', 'b9a3c49f408ca721afed8c0d7225739a',
     'Questions fréquentes sur les filtre à air :',
     $np_txt$<details><summary><b>Filtre à air OE ou sport : que choisir ?</b></summary><p>Le filtre OE suffit pour un usage normal. Les filtres sport (K&N, BMC) améliorent légèrement le débit mais nécessitent un entretien régulier.</p></details>
<details><summary><b>Comment savoir si mon filtre à air est encrassé ?</b></summary><p>Perte de puissance, surconsommation de carburant, fumée noire à l'échappement, difficulté au démarrage.</p></details>
<details><summary><b>Tous les combien changer le filtre à air ?</b></summary><p>Entre 20 000 et 40 000 km selon l'environnement. Plus souvent en zone poussiéreuse ou urbaine. Contrôle visuel tous les 10 000 km.</p></details>
<details><summary><b>Peut-on changer le filtre à air soi-même ?</b></summary><p>Oui, très facile. Ouvrir le boîtier (clips ou vis), retirer l'ancien, placer le nouveau dans le bon sens. 5 minutes maximum.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à air ?</b></summary><p>Ne pas souffler un filtre encrassé à l'air comprimé (endommagé les fibres). Ne pas rouler sans filtre. Vérifier l'étanchéité du boîtier.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g8_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 69 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g8_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69 AND p.skp_pg_id = 8;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'c17e6a8e949cf5815625228a06c8032a' THEN
    RAISE NOTICE 'mandat NP g8_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '03630ce5d7899376e52bb1e59ba09c60' THEN
    RAISE EXCEPTION 'mandat NP g8_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '03630ce5d7899376e52bb1e59ba09c60' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g8_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g8_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g8_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g8_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g8_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g8_retour)) THEN
    RAISE EXCEPTION 'mandat NP g8_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre a Air : Guide Entretien Choix et Changement'::text,
           'meta_description', 'Filtre a air encrasse ? Decouvrez les 6 symptomes, papier vs sport lavable, quand le changer et les erreurs courantes a eviter pour proteger votre moteur.'::text)
   WHERE p.skp_id = 69 AND p.skp_pg_id = 8
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '03630ce5d7899376e52bb1e59ba09c60';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69) THEN
    RAISE EXCEPTION 'mandat NP g8_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g8_retour$;
