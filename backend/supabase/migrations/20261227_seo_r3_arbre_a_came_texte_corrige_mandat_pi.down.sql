-- =============================================================================
-- Retour de 20261227_seo_r3_arbre_a_came_texte_corrige_mandat_pi.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_arbre_a_came_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_arbre_a_came_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_arbre_a_came_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('405', '566', 'S1', 'd1e17e8485b0670ae1bd3b002bd75afd', '8843921027f3de9b52d1622762dc8c4e',
     'Rôle et fonction de l''arbre à came dans la distribution moteur',
     $pi_txt$<p>L'arbre à cames est l'organe central de la <strong>distribution moteur</strong> : il commande l'ouverture et la fermeture des <strong>soupapes d'admission et d'échappement</strong> en synchronisation précise avec le vilebrequin. Ses lobes (cames) actionnent mécaniquement les <strong>poussoirs de soupape</strong>, les <strong>culbuteurs</strong> ou les linguets selon la conception moteur.</p>
<p>Sur un moteur à simple arbre à cames (ACT simple), un seul arbre commande à la fois l'admission et l'échappement via des culbuteurs. Sur un moteur double arbre à cames (DACT), deux arbres distincts commandent séparément les soupapes d'admission et d'échappement, ce qui permet un remplissage cylindre optimisé et de meilleures performances. L'arbre est entraîné par la <strong>courroie de distribution</strong> ou la <strong>chaîne de distribution</strong>, avec un rapport 2:1 par rapport au vilebrequin.</p>
<p>Sur les moteurs modernes équipés d'un système de distribution variable (<strong>VVT, VANOS, VTEC</strong>), l'arbre à cames intègre un phaser électrohydraulique ou un actuateur permettant de décaler sa phase angulaire selon les conditions de conduite. Cette technologie améliore le couple à bas régime et la puissance à haut régime.</p>
<p>Lors d'une usure ou d'une défaillance de l'arbre à cames, les pièces connexes à contrôler systématiquement sont : la <strong>courroie ou chaîne de distribution</strong>, les <strong>poussoirs hydrauliques</strong>, la <strong>poulie d'arbre à came</strong>, le <strong>joint de couvre-culasse</strong> et l'huile moteur avec son filtre. L'arbre à cames est une pièce de haute précision — toute intervention requiert un outillage de calage spécifique et la consultation de la revue technique du véhicule.</p>$pi_txt$),
    ('406', '566', 'S2', '51a448991a65bff5901d823cd8b35a38', 'fa6d1f4af47c7b91d77a4beab3aaf02c',
     'Quand changer les arbre à came :',
     $pi_txt$<p>L'arbre à cames est une pièce de longévité variable selon la lubrification et les habitudes de conduite. Les signes de défaillance sont souvent auditifs avant d'être mécaniques, et nécessitent une inspection rapide pour éviter l'aggravation.</p>
<ul>
  <li><strong>Bruit de claquement en haut du moteur au démarrage à froid</strong> — usure des cames ou jeu hydraulique excessif des poussoirs → vérifier le niveau et la qualité de l'huile moteur avant toute conclusion</li>
  <li><strong>Claquement métallique persistant à chaud</strong> — came usée ou patin de came endommagé → contrôle de jeu soupape et mesure du profil de came recommandés</li>
  <li><strong>Voyant moteur allumé avec codes de calage variable</strong> — actionneur de calage défaillant ou came dégradée → lire les codes OBD (P0340, P0341) pour orienter le diagnostic</li>
  <li><strong>Perte de puissance progressive et surconsommation</strong> — profil de came trop usé, la levée de soupape est insuffisante → compression cylindre à mesurer pour confirmer</li>
  <li><strong>Fumées bleues à l'échappement</strong> — usure avancée des cames liée à un manque d'huile, l'huile pénètre dans les cylindres → inspecter aussi les joints de tige de soupape</li>
</ul>$pi_txt$),
    ('407', '566', 'S3', '07f6c66a969c71cb48f84975825bba4c', '54b795b98d9b24b2706cdf9e2b37e3a3',
     'Vérifier la compatibilité',
     $pi_txt$<ul>
<li><strong>Nombre de cames</strong> : admission seule (simple ACT) ou admission + échappement (double ACT). Ne pas confondre.</li>
<li><strong>Profil des cames</strong> : spécifique à chaque motorisation. Vérifiez la référence OEM exacte.</li>
<li><strong>Entraînement</strong> : par courroie ou chaîne. Le pignon/poulie de l'arbre doit correspondre au type d'entraînement.</li>
<li><strong>Capteur de position</strong> : certains arbres intègrent une cible pour le capteur d'arbre à cames. Vérifiez la compatibilité.</li>
<li><strong>Système de distribution variable (VVT)</strong> : si équipé, l'arbre intègre un phaser ou un actuateur. La référence est spécifique.</li>
</ul>$pi_txt$),
    ('408', '566', 'S4_DEPOSE', 'aec262c19becf31dcf306a6cb20e0b06', '97aceaa3635e3bfca9e5feab2c90d89a',
     'Démontage d''un arbre à cames :',
     $pi_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/arbre-a-came">fiche technique Arbre à came</a> pour connaître les spécifications.</p>
- Calez le véhicule.<br>- Débranchez la <b>batterie</b>.<br>- Démontez le cache moteur.<br>- Vidangez le liquide de refroidissement.<br>- Démontez la <b><a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoires</a></b>.<br>- Démontez la <b>courroie de distribution</b> ou la <b>chaîne de distribution </b>(suivant le type de distribution).<br>- Démontez la <b><a href="/pieces/vanne-egr-1145.html">vanne EGR</a></b>.<br>- Démontez le cache de protection supérieure du <b>collecteur d'échappement</b>.<br>- Démontez la vis de fixation de la <b>poulie d'arbre à cames</b>.<br>- Démontez la <b>poulie d'arbre à cames</b>.<br>- Démontez le carter arrière de protection de la <b>courroie de distribution</b> (suivant équipement).<br>- Démontez le <b><a href="/pieces/capteur-d-arbre-a-came-3946.html">capteur d'arbre à cames</a></b>.<br>- Démontez la <b><a href="/pieces/pompe-a-vide-de-freinage-387.html">pompe à vide de freinage</a></b>.<br>- Démontez le <b><a href="/pieces/filtre-a-carburant-9.html">filtre à carburant</a></b> pour moteur diesel.<br>- Démontez le support du <b>filtre à carburant</b> pour moteur diesel.<br>- Démontez les <b>injecteurs</b>.<br>- Démontez le carter des chapeaux de palier d'<b>arbres à cames</b>.<br>- Sur certain motorisation les <b>arbres à cames</b> sont entraînées par une petite chaîne dans ce cas il faudra démontez cette dernière.<br>- Démontez la fixation du tendeur de chaîne d'<b>arbres à cames</b>.<br>- Démontez les vis de palier d'<b>arbre à cames</b>.<br>- Démontez les <b>arbres à cames</b> et la <b><a href="/pieces/bagues-d-etancheite-moteur-3874.html">bague d'étanchéité</a></b>.$pi_txt$),
    ('409', '566', 'S4_REPOSE', '40291c48416da9624b43e28dc97db8cc', '9efdcbd293b9f449403e51de0a781972',
     'Repose et remontage : arbre à cames',
     $pi_txt$<p>Le remontage d'un arbre à cames est une opération de haute précision sur la distribution du moteur. Le calage des arbres à cames par rapport au vilebrequin conditionne directement le fonctionnement des soupapes. Une erreur de positionnement entraîne une perte de puissance, des claquements de soupapes ou, dans les cas graves, un contact entre pistons et soupapes. Consultez impérativement la revue technique de votre véhicule pour les ordres de serrage et les valeurs de calage.</p>
<ol>
<li>Vérifiez que l'<b>arbre à cames neuf</b> est identique à celui déposé : nombre et profil des cames, diamètre des paliers, position du crabot de synchronisation.</li>
<li>Lubrifiez généreusement les <b>paliers de l'arbre à cames</b>, le corps des poussoirs de soupape et les linguets de commande avec de l'huile moteur propre ou une huile d'assemblage dédiée.</li>
<li>Positionnez l'<b>arbre à cames</b> dans les chapeaux de palier en respectant le marquage de position (repère de came ou encoche d'alignement visible sur l'arbre).</li>
<li>Remontez les <b>bagues d'étanchéité</b> à l'aide d'un chasse-bague adapté — ne jamais les frapper directement. Appliquez un léger film d'huile sur la lèvre avant montage.</li>
<li>Serrez les <b>vis de palier d'arbre à cames</b> en plusieurs passes dans l'ordre prescrit par le constructeur (typiquement de l'intérieur vers l'extérieur), en respectant le couple de serrage (généralement 10 à 20 Nm selon motorisation).</li>
<li>Positionnez la <b>chaîne ou courroie de distribution</b> sur la poulie d'arbre à cames en alignant les repères de calage. Si présence d'une chaîne secondaire d'arbres à cames, respecter le nombre de tours indiqué dans la revue technique (souvent 40 tours) pour le calage final.</li>
<li>Remontez le <b>tendeur de chaîne</b> et vérifiez la tension. Remontez le <b>carter de palier</b> en appliquant un léger cordon de pâte d'étanchéité sur les zones prévues ; respectez l'ordre de serrage.</li>
<li>Remontez dans l'ordre inverse les éléments déposés : <b>capteur d'arbre à cames</b>, <b>pompe à vide</b>, <b>poulie d'arbre à cames</b> (couple de la vis de poulie selon constructeur, souvent 80 à 120 Nm), <b>vanne EGR</b>, <b>courroie d'accessoires</b>.</li>
<li>Remplissez le niveau de <b>liquide de refroidissement</b> et vérifiez le niveau d'huile moteur. Rebranchez la <b>batterie</b>.</li>
<li>Démarrez le moteur et laissez tourner au ralenti 2 à 3 minutes. Vérifiez l'absence de claquement, de voyant allumé et de fuite d'huile au niveau du carter. Effectuez une lecture de défauts avec l'outil de diagnostic pour confirmer l'absence de codes liés à la distribution.</li>
</ol>$pi_txt$),
    ('796', '566', 'S5', '5e6d0db3173fae73cfdf43379adb69fd', 'ad9f309409d7f476fef563ec2eb951b1',
     '6 erreurs à éviter lors du remplacement',
     $pi_txt$<ul>
<li><strong>Mauvais calage de distribution</strong> — un décalage d'une dent dégrade les performances. Plusieurs dents = destruction du moteur interférent.</li>
<li><strong>Desserrage brutal des chapeaux</strong> — l'arbre se déforme. Procédez par quarts de tour, en étoile, du centre vers l'extérieur.</li>
<li><strong>Démarrage sans lubrification</strong> — un palier neuf démarré à sec est rayé irréversiblement.</li>
<li><strong>Joint de couvre-culasse réutilisé</strong> — fuite d'huile garantie. Joint neuf obligatoire.</li>
<li><strong>Jeu aux soupapes non vérifié</strong> — un arbre neuf modifie le jeu. Réglez selon les spécifications constructeur.</li>
<li><strong>Rotation du vilebrequin sans calage</strong> — collision soupapes-pistons sur moteur interférent.</li>
</ul>$pi_txt$),
    ('797', '566', 'S6', '20fd2cfa44252c5f877e5363109c3da0', '758f2451b714650f593df4ed04d5f537',
     'Vérification finale',
     $pi_txt$<ul>
<li><strong>Calage de distribution</strong> : repères alignés PMH cylindre 1, piges en place.</li>
<li><strong>Rotation manuelle</strong> : 2 tours complets à la main sans résistance anormale.</li>
<li><strong>Pression d'huile</strong> : voyant d'huile éteint en moins de 5 secondes après démarrage.</li>
<li><strong>Ralenti stable</strong> : pas de claquement ni de raté, régime régulier.</li>
<li><strong>Absence de fuite</strong> : vérifiez le joint de couvre-culasse après 10 min moteur tournant.</li>
</ul>$pi_txt$),
    ('798', '566', 'S7', '2d75e35123e9575bfe0a2b6fa2b8fa09', 'e4aeff29c86bf4707f2fb1983e4d4294',
     'Pièces à contrôler et à remplacer avec l''arbre à cames',
     $pi_txt$<p>Remplacer un arbre à cames est une intervention lourde : il faut démonter la distribution et le haut du moteur. Profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/poussoir-de-soupape-1216.html">Poussoirs de soupape</a></strong> : Ils transmettent le mouvement de l'arbre à cames aux soupapes. Remplacez-les en même temps : un arbre neuf monté sur des poussoirs usés s'abîme plus vite.</li>
<li><strong><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache-culbuteurs</a></strong> : Il est retiré pour accéder à l'arbre à cames. Ne réutilisez jamais l'ancien : durci, il laisse fuir l'huile.</li>
<li><strong><a href="/pieces/courroie-de-distribution-306.html">Courroie ou chaîne de distribution</a></strong> : Elle entraîne l'arbre à cames, et son calage doit être refait. C'est le moment de remplacer la courroie si son intervalle approche, ou de contrôler la chaîne et son tendeur.</li>
<li><strong><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bague d'étanchéité d'arbre à cames</a></strong> : Remplacez-la pendant le démontage. Une fuite d'huile après le remontage salit la courroie et oblige à tout redémonter.</li>
<li><strong><a href="/pieces/filtre-a-huile-7.html">Filtre à huile et huile moteur</a></strong> : Faites la vidange et changez le filtre. L'huile usée contient des particules qui abîment les pièces neuves.</li>
<li><strong><span data-gamme-link="unresolved">Soupapes et guides de soupapes</span></strong> : Si l'arbre à cames a manqué d'huile, les soupapes et leurs guides aussi. Faites-les contrôler pendant le démontage.</li>
</ul>$pi_txt$),
    ('799', '566', 'S8', 'ab1f780370ee59b5a1e015e1f4f56d2f', '63c39ea8c094bab3364c6596cb9a7a9d',
     'Questions fréquentes sur les arbre à came :',
     $pi_txt$<details><summary><b>Comment choisir Arbre à came compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence exacte avant montage.</p></details>
<details><summary><b>Quand remplacer Arbre à came ?</b></summary><p>En cas de bruit moteur ou de dégradation mesurable, il faut contrôler rapidement avant panne secondaire.</p></details>
<details><summary><b>Puis-je monter Arbre à came sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références. En cas de doute, appliquez la procédure</p></details>$pi_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_arbre_a_came_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_arbre_a_came_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PI arbre_a_came_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_arbre_a_came_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_arbre_a_came_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_arbre_a_came_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_arbre_a_came_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_arbre_a_came_r3_retour$;
