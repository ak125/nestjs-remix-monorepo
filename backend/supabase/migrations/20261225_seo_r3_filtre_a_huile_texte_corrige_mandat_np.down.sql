-- =============================================================================
-- Retour de 20261225_seo_r3_filtre_a_huile_texte_corrige_mandat_np.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_g7_retour$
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
  CREATE TEMP TABLE np_g7_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g7_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('18', '7', 'S1', '8140d1f16ac0da5cf3cb7d670ccb9d92', '8017a7d6fdf05fb97b1d94ef09ba8e0b',
     'Fonction du filtre à huile :',
     $np_txt$Filtre l'huile moteur pour retenir les impuretés métalliques et résidus de combustion, protégeant pistons, bielles et arbre à cames. ## Trouvez le type de filtre à huile adéquat Les véhicules, les conditions de conduite et les applications spécifiques nécessitent des solutions sur...<br>Pièces liées : <b>huile moteur</b>, <b>joint de vidange carter</b>, <b>filtre à air</b>, <b>filtre à carburant</b>, <b>filtre d'habitacle</b>, <b>bouchon de vidange #LinkGamme_593#</b>.
<p>Le filtre retient les particules métalliques issues de l'usure des pistons et des bielles</p>
<p>Sans filtration efficace, les impuretés abrasives circulent dans le circuit et accélèrent l'usure du moteur</p>
<p>Fonctionne en série avec la pompe à huile pour maintenir une pression constante dans les galeries</p>$np_txt$),
    ('20', '7', 'S2', '4cff341b18d2fdf9429aa1ccd325e245', '74ba8ebc5854c4d728b0630422ff6106',
     'Quand changer les filtre à huile :',
     $np_txt$Les <b>filtre à huile</b> sont à remplacer tous les 10 000 à 30 000 km environ.<br>Essence classique 10 000-15 000 km (ou 1 an). Diesel moderne 15 000-20 000 km. Longlife (VW/BMW) jusqu'à 30 000 km. Se change à chaque vidange.<br><b>Symptômes d'usure :</b><br>- Voyant huile qui s'allume ou clignote<br>- Bruit de claquement ou de cliquetis au ralenti<br>- Huile très noire avant échéance vidange<br>- Baisse du niveau d'huile plus rapide<br>- Odeur d'huile brûlée dans l'habitacle$np_txt$),
    ('conseil-7-S2_DIAG-1774724299375', '7', 'S2_DIAG', 'bc55fec4d37aef54641054c89496ff5e', '5b589045fc15d9ca7a86d9da4e1f2db1',
     'Diagnostic rapide du filtre à huile :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Voyant huile qui s'allume ou clignote</td><td>Filtre colmate par accumulation d'impuretés métalliques et résidus de combustion</td><td>Voyant huile qui s'allume ou clignote ?</td></tr><tr><td>Bruit de claquement ou de cliquetis au ralenti</td><td>Intervalle de vidange dépassé ou huile de mauvaise viscosité</td><td>Bruit de claquement ou de cliquetis au ralenti ?</td></tr><tr><td>Huile très noire avant échéance vidange</td><td>Joint torique défaillant ou ancien joint reste colle causant une fuite</td><td>Observer : huile très noire avant échéance vidange ?</td></tr><tr><td>Baisse du niveau d'huile plus rapide</td><td>Clapet by-pass bloqué en position ouverte laissant passer l'huile non filtrée</td><td>Observer : baisse du niveau d'huile plus rapide ?</td></tr><tr><td>Odeur d'huile brûlée dans l'habitacle</td><td>Filtre colmate par accumulation d'impuretés métalliques et résidus de combustion</td><td>Voyant huile qui s'allume ou clignote ?</td></tr></tbody></table>$np_txt$),
    ('conseil-7-S3-1771371936696', '7', 'S3', '69457f4f5eb440ad4675b952100d84ac', '0d0402a5e3705ea2f25c702d81ac9fae',
     'Comment choisir vos filtre à huile :',
     $np_txt$Pour choisir les bons filtre à huile pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Motorisation de votre véhicule<br>- Type de filtre monté (vissant spin-on ou cartouche élément filtrant)<br>- Référence constructeur OEM (si disponible)<br>- Diamètre du filetage et joint torique<br>- Pression différentielle supportée (bar)<br>- Présence clapet anti-retour (obligatoire moteurs modernes)<br>- Présence clapet by-pass (protection moteur si colmatage)<br>- Compatibilité huile longlife (VW 502.00, BMW LL-01)$np_txt$),
    ('21', '7', 'S4_DEPOSE', '41185ead4542fb06adc0b5ba407509ff', '1856c1d49d51918e6b3c98a1d8479418',
     'Procédure de remplacement du filtre à huile :',
     $np_txt$<b>1.</b> # Filtres à huile pour voitures et cartouches de filtre à huile – Automobile – WIX Filters - FILTRES À HUILE The engine’s combustion chamber must remain clean, and therefore it also must be protected by a filter which prevents pollutants reaching the oil. The oil filter reduces the wear of close...<br><b>2.</b> ### Gaskets and Seals The primary function of a gasket is to create a tight seal between the filter and the engine block. This prevents engine oil from leaking out, which could starve the engine of lubrication and cause damage. While gaskets are designed to last for the life of the oil filter, they...<br><b>3.</b> ## Différentes opérations Ces deux structures différentes entraînent également des méthodes d’installation différentes. Pour installer le filtre à immersion, il faut d’abord appliquer de l’huile neuve sur le joint d’étanchéité. Ensuite, le filtre est vissé dans la base, en veillant à le serrer de...<br><b>4.</b> ## Intervalles corrigés Pour garantir son efficacité, le filtre à huile du moteur doit être remplacé régulièrement, aux intervalles spécifiés par les constructeurs automobiles. La plupart d’entre eux recommandent cette intervention tous les 15 000 kilomètres pour les moteurs à essence et tous les...$np_txt$),
    ('22', '7', 'S4_REPOSE', '7ae650bf4d81ed616fdf133b718874a4', 'fb660b7a0e0be0ee5c7c6023b67f1ec1',
     'Remontage d''un filtre à huile :',
     $np_txt$- Vérifiez que le <b>filtre à huile</b> neuf est identique à celui démonté.<br>- Remplacez les joints d'étanchéité du <b>filtre à huile</b>.<br>- Lubrifiez les joints neufs avec de l'huile avant de les remontés.<br>- Lubrifiez le <b>filtre à huile</b>.<br>- Mettre en place le <b>filtre à huile</b>.<br>- Dans le cas d'un <b>filtre à huile</b> vissé, serrez ce dernier au couple prescrit.<br>- Dans le cas d'un élément filtrant, mettre le <b>filtre à huile </b>dans son boîtier et serrez le couvercle au couple prescrit.<br>- Ouvrir le bouchon du remplissage d'huile moteur.<br>- Remplissez l'huile avec la quantité préconisée par le constructeur.<br>- Contrôlez le niveau d'huile avec la jauge d'huile.<br>- Rajoutez de l'huile si nécessaire.<br>- Recontrôler le niveau d'huile.<br>- Démarrez le moteur et le laissez tourner un peu au ralentie.<br>- Arrêtez le moteur et le laissez refroidir.<br>- Contrôlez de nouveau le niveau d'huile.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-a-huile">fiche technique Filtre à huile</a>.</p>$np_txt$),
    ('conseil-7-S5-1771371936739', '7', 'S5', 'e1d58f5804760f444eeb9a8d0b0a74b7', '528817c2aa882c0b5f312bf902c383c7',
     'Erreurs à éviter avec les filtre à huile :',
     $np_txt$<p>Le filtre à huile est remplacé à chaque vidange. Des erreurs simples peuvent pourtant compromettre la lubrification du moteur et générer des dommages coûteux.</p>
<ol>
  <li><strong>Oubli de lubrifier le joint torique avant le montage</strong> — un joint sec se déforme inégalement au serrage et peut fuir dès le démarrage → enduire légèrement le joint torique du filtre neuf avec de l'huile moteur propre avant le montage</li>
  <li><strong>Serrage excessif du filtre à la clé</strong> — le joint écrasé provoque une fuite difficile à stopper et peut rendre le filtre impossible à dévisser à la vidange suivante → visser jusqu'au contact du joint, puis serrer selon l'indication portée sur le filtre ou son emballage</li>
  <li><strong>Filtre non adapté à la spécification huile du moteur</strong> — sur les moteurs dont la vidange est longue durée (VW 502.00, BMW LL-01), un filtre standard n'a pas la tenue thermique requise → choisir un filtre certifié pour la spécification huile du constructeur</li>
  <li><strong>Démarrage immédiat sans vérification du niveau après la vidange</strong> — un circuit d'huile vide au démarrage peut causer une usure précoce sur arbres à cames et paliers → vérifier le niveau sur la jauge avant de démarrer et après une minute de fonctionnement</li>
  <li><strong>Mauvais type de filtre (vissable vs cartouche) commandé</strong> — les deux types ne sont pas interchangeables selon le moteur → identifier le type exact avant commande (filtre à visser ou cartouche dans boîtier)</li>
</ol>$np_txt$),
    ('conseil-7-S6-1771938637895', '7', 'S6', '40ab8da130a173cc95e1826593c3b6d2', '88c80c370d75ca0d6820298c2f4324e9',
     'Vérifications après remplacement du filtre à huile :',
     $np_txt$- <strong>Niveau d'huile à la jauge</strong> : vérifier le niveau 5 minutes après le premier démarrage — l'huile a rempli le filtre neuf et le niveau a baissé. Compléter si nécessaire entre les repères MIN et MAX.<br>- <strong>Étanchéité du filtre</strong> : inspecter sous le filtre et sous la vis de vidange après 2 minutes de ralenti — aucune goutte ne doit apparaître. Si suintement, faire contrôler le joint et le serrage par un professionnel.<br>- <strong>Étanchéité du joint torique</strong> : vérifier qu'aucune trace d'huile ne coule le long du bloc moteur au niveau du plan de joint. Cause fréquente : ancien joint resté collé sous le filtre neuf.<br>- <strong>Voyant huile éteint</strong> : après démarrage moteur, le voyant huile doit s'éteindre en moins de 5 secondes. S il reste allumé, couper le moteur immédiatement et vérifier le serrage du filtre et le niveau.<br>- <strong>Essai moteur au ralenti</strong> : laisser tourner 2-3 minutes au ralenti et écouter — aucun cliquetis ni bruit anormal ne doit apparaître. Un cliquetis indiquerait un problème de pression d'huile.<br>- <strong>Remise à zéro indicateur maintenance</strong> : sur véhicules équipés, réinitialiser le compteur de vidange selon la procédure constructeur — sinon le voyant reste allumé jusqu à la prochaine intervention.<br>- <strong>Essai route progressif</strong> : effectuer un trajet de 5-10 km en montant progressivement en régime. Revérifier le niveau d'huile à froid et inspecter le filtre une dernière fois.$np_txt$),
    ('conseil-7-S_GARAGE-1772504383540', '7', 'S_GARAGE', 'cda333dc02482bc1653b7902ad11f795', '94dda3890b56f36024031f1fbe039d6f',
     'Quand confier le remplacement du filtre à huile à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$np_txt$),
    ('conseil-7-S7-1771371936783', '7', 'S7', 'fd6dbfe478c76e10dc134fd4170c8e87', '75b2d2f119372cc279ab391c16db5496',
     'Pièces à contrôler et à remplacer avec les filtre à huile :',
     $np_txt$- <b><a href="/pieces/huile-moteur">huile moteur</a></b><br>- <b><a href="/pieces/joint-de-vidange-carter">joint de vidange carter</a></b><br>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/bouchon-de-vidange">bouchon de vidange</a></b>$np_txt$),
    ('conseil-7-S8-1771509122681', '7', 'S8', '3926b585d9366a518210cd860268034c', '2c9a899bc6f124d56c7bbb0832ce313c',
     'Questions fréquentes sur les filtre à huile :',
     $np_txt$<details><summary><b>Filtre à huile OE ou adaptable : que choisir ?</b></summary><p>Les filtres OES (Bosch) ou adaptables (Mann, Mahle) offrent une qualité équivalente à l'OE pour moins cher. Vérifiez le filetage et le diamètre du joint.</p></details>
<details><summary><b>Comment savoir si mon filtre à huile est bouché ?</b></summary><p>Voyant huile allumé, bruit de cliquetis moteur, huile noire et épaisse à la jauge, consommation d'huile excessive.</p></details>
<details><summary><b>Tous les combien changer le filtre à huile ?</b></summary><p>À chaque vidange, soit entre 15 000 et 30 000 km ou 1 an. Ne jamais réutiliser un ancien filtre même récent.</p></details>
<details><summary><b>Peut-on changer le filtre à huile soi-même ?</b></summary><p>Oui, opération simple lors de la vidange. Clé à filtre nécessaire. Graisser le joint neuf avec de l'huile. Visser jusqu'au contact du joint, puis serrer selon l'indication portée sur le filtre ou son emballage.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à huile ?</b></summary><p>Ne pas trop serrer (écrase le joint). Ne pas oublier de retirer l'ancien joint collé sur le bloc. Toujours pré-remplir le filtre si possible.</p></details>
<details><summary><b>Peut-on changer le filtre à huile sans faire la vidange ?</b></summary><p>Techniquement possible mais déconseillé. Retirer le filtre entraîne une perte d'huile. Le filtre neuf dans de l'huile usagée ne remplit pas pleinement son rôle.</p></details>
<details><summary><b>Le joint torique se change-t-il en même temps que le filtre ?</b></summary><p>Oui, systématiquement. Sur filtre cartouche, le joint torique est souvent fourni. Erreur fréquente — toujours vérifier que l'ancien joint n'est pas resté collé sur le bloc.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g7_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 12 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g7_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12 AND p.skp_pg_id = 7;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'f9811c8735fcb9e1f67b01e977c24e8c' THEN
    RAISE NOTICE 'mandat NP g7_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '1f5ee89af0ee378b2f19cc839bc4b28e' THEN
    RAISE EXCEPTION 'mandat NP g7_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '1f5ee89af0ee378b2f19cc839bc4b28e' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g7_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g7_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g7_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g7_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g7_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g7_retour)) THEN
    RAISE EXCEPTION 'mandat NP g7_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre à huile : symptômes, changement et prix'::text,
           'meta_description', 'Quand et comment changer votre filtre à huile ? Symptômes d''usure, étapes de remplacement et prix. Guide complet.'::text)
   WHERE p.skp_id = 12 AND p.skp_pg_id = 7
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '1f5ee89af0ee378b2f19cc839bc4b28e';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12) THEN
    RAISE EXCEPTION 'mandat NP g7_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g7_retour$;
