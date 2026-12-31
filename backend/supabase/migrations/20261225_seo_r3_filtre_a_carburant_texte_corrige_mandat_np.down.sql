-- =============================================================================
-- Retour de 20261225_seo_r3_filtre_a_carburant_texte_corrige_mandat_np.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_g9_retour$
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
  CREATE TEMP TABLE np_g9_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g9_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('28', '9', 'S1', '03e7d9de84b10acc3f9151a4521c326c', 'c19a16c2b0a17c81051a3c05efe67d3b',
     'Rôle et fonctionnement : filtre à carburant',
     $np_txt$<p>Le <b>filtre à carburant</b> a pour mission de retenir les impuretés, les particules métalliques et l'eau contenues dans le carburant avant qu'elles n'atteignent les organes d'injection. Il constitue la dernière barrière de protection entre le réservoir et les composants sensibles du circuit.</p>

<p>Sur un <b>moteur diesel</b>, le filtre gazole est positionné dans le compartiment moteur entre le réservoir et la <b><a href="/pieces/pompe-a-injection-3904.html">pompe à injection</a></b>. Il filtre les particules en suspension et intègre souvent un décanteur d'eau : l'eau, plus lourde que le gazole, se dépose au fond du bol et doit être purgée régulièrement (tous les 30 000 km ou selon le voyant dédié). Les moteurs diesel HDI et TDI modernes tolèrent des pressions d'injection supérieures à 2 000 bars — une contamination même minime des <b><a href="/pieces/injecteur #LinkGamme_3902#-3902.html">injecteurs</a></b> ou de la pompe haute pression provoque une usure catastrophique et des réparations dépassant 2 000 €.</p>

<p>Sur un <b>moteur essence</b>, le filtre est généralement situé sous le véhicule près du réservoir, ou intégré à l'ensemble <b><a href="/pieces/pompe-a-carburant-458.html">pompe à carburant #LinkGamme_458#</a></b>. Dans ce dernier cas (ensemble pompe-jauge-filtre), le filtre n'est pas remplaçable séparément et l'ensemble s'échange en une seule opération depuis l'accès sous la banquette arrière ou depuis le dessous du véhicule.</p>

<p>La fonction du filtre s'étend sur certains modèles à la <b>régulation de pression</b> : un régulateur intégré maintient la pression d'alimentation entre 3 et 5 bars selon le type d'injection. Une pression basse liée à un filtre colmaté se traduit par des à-coups, un démarrage difficile ou une perte de puissance en charge.</p>

<p>Le filtre à carburant est une <b>pièce de maintenance périodique</b> : son remplacement préventif tous les <b>20 000 à 30 000 km pour un diesel</b> et tous les <b>40 000 à 60 000 km pour un essence</b> est l'opération la moins coûteuse pour protéger l'intégralité du circuit d'injection d'une contamination progressive et irréversible.</p>

<a href="/reference-auto/filtre-a-carburant">En savoir plus : filtre à carburant — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-filtre-a-carburant">Filtre à carburant : symptômes et diagnostic express</a></p>$np_txt$),
    ('30', '9', 'S2', 'd3267c65550b036de36887118fcc2acf', '67e6aa71da3257493ac367536e79c320',
     'Quand changer les filtre à carburant :',
     $np_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Perte de puissance progressive<br>- À-coups à l'accélération<br>- Démarrage difficile ou laborieux<br>- Cliquetis ou ratés moteur<br>- Odeur de carburant autour du véhicule<br>- Plus de 60 000 km ou 4 ans depuis le remplacement$np_txt$),
    ('conseil-9-S2_DIAG-1774724297086', '9', 'S2_DIAG', '99415af07302e2465b3bf49de6e76dd3', 'a7a3f899ee330fe7a3c4a8b518cacd23',
     'Diagnostic rapide du filtre à carburant :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Perte de puissance progressive</td><td>remplacement préventif recommandé</td><td>Observer : perte de puissance progressive ?</td></tr><tr><td>À-coups à l'accélération</td><td>kilométrage élevé ou usure visible : remplacement préventif recommandé</td><td>Observer : à-coups à l'accélération ?</td></tr><tr><td>Démarrage difficile ou laborieux</td><td>Usure ou défaillance causant : perte de puissance progressive</td><td>Observer : démarrage difficile ou laborieux ?</td></tr><tr><td>Cliquetis ou ratés moteur</td><td>remplacement préventif recommandé</td><td>Observer : cliquetis ou ratés moteur ?</td></tr><tr><td>Odeur de carburant autour du véhicule</td><td>remplacement préventif recommandé</td><td>Observer : perte de puissance progressive ?</td></tr><tr><td>Plus de 60 000 km ou 4 ans depuis le remplacement</td><td>remplacement préventif recommandé</td><td>Observer : perte de puissance progressive ?</td></tr></tbody></table>$np_txt$),
    ('conseil-9-S3-1771439251882', '9', 'S3', '0049f8c9f7982e2a8396f69984652ef9', 'fc904dd5b43ad154a938bec3227f6a0f',
     'Comment choisir vos filtre à carburant :',
     $np_txt$<p>Le filtre à carburant retient les impuretés et l'eau présentes dans le carburant pour protéger les injecteurs et la pompe d'injection. Sur les moteurs diesel Common Rail haute pression, un filtre insuffisamment filtrant peut laisser passer des particules qui endommagent les injecteurs de façon irréversible.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence exacte garantit les raccords et le sens de montage</li>
  <li><strong>Motorisation</strong> — diesel Common Rail ou essence : les exigences de filtration sont très différentes (seuil de microns plus strict sur diesel haute pression)</li>
  <li><strong>Présence d'une purge d'eau</strong> — certains filtres diesel intègrent un décanteur avec purge : vérifier si votre filtre d'origine en dispose</li>
  <li><strong>Intervalle de remplacement</strong> — à vérifier dans le carnet d'entretien du véhicule, généralement tous les 30 000 à 60 000 km selon le constructeur</li>
  <li><strong>Choisir OE ou équivalent OE sur diesel haute pression</strong> — les filtres économiques à seuil de filtration insuffisant peuvent endommager les injecteurs</li>
  <li><strong>Ne pas confondre</strong> avec le filtre à air, le filtre à huile ou le filtre d'habitacle</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Mann Filter, Mahle/Knecht, Hengst — références de la filtration automobile, seuils documentés</li>
  <li><strong>Standard :</strong> Bosch, Purflux, WIX — équivalents OES fiables pour la grande majorité des applications</li>
  <li><strong>Budget :</strong> Ridex, Valeo — adaptables, déconseillé sur diesel Common Rail haute pression</li>
</ul>

<p><a href="/blog-pieces-auto/guide-achat/filtre-a-carburant">Consulter le guide d'achat filtre à carburant</a></p>$np_txt$),
    ('33', '9', 'S4_DEPOSE', '22f01d0fbd5aff6eadd91c217fbf2b21', 'f81e4d3863855d428e685c017b1073a3',
     'Procédure de remplacement du filtre à carburant :',
     $np_txt$<b>1.</b> ## Avantages des filtres à carburant -FILTER Les filtres à carburant se présentent sous différentes formes et fonctions, du filtre à carburant pur au filtre de séparation du carburant et de l'eau. Consultez le manuel d'utilisation de votre machine ou de votre moteur pour savoir quand changer votre...<br><b>2.</b> ### Filtres à carburant Inline Si vous cherchez un filtre à carburant Inline, vous êtes au bon endroit ! Nos modèles s'adaptent directement sur la ligne de carburant et sont disponibles dans un choix de matériaux variés, qu'il s'agisse de filtres à carburant en plastique ou en métal . Le...<br><b>3.</b> # Filtres à carburant pour automobiles – Automobile – WIX Filters - FILTRES À CARBURANT La propreté du carburant arrivant au moteur est très importante, parce qu'elle impacte l’usure des pièces du moteur tels que les pompes, les injecteurs, les soupapes qui régulent la pression de carburant. Une...<br><b>4.</b> Test fonctionnel** - Vérifier le bon fonctionnement$np_txt$),
    ('34', '9', 'S4_REPOSE', 'a6b8eb9891b258aed3bcc02b6374e641', '74250e6bfd7a32db4d2716b31b00b6df',
     'Repose et remontage : filtre à carburant',
     $np_txt$<h3>Remontage du filtre à carburant — procédure selon type de moteur</h3>
<p>Le remontage d'un filtre à carburant diffère significativement entre un moteur diesel et un moteur essence. Suivre la procédure adaptée à votre motorisation pour éviter tout risque de fuite ou d'introduction d'air dans le circuit d'injection.</p>

<h4>Filtre à carburant diesel (élément ou boîtier)</h4>
<ol>
<li><b>Vérification du filtre neuf</b> — Comparer visuellement le filtre neuf et l'ancien : diamètre, hauteur, position des raccords et type d'entrée/sortie doivent être identiques. Un mauvais sens de montage provoque une recirculation sans filtration.</li>
<li><b>Contrôle des pièces associées</b> — Avant remontage, contrôler l'état de la <b><a href="/pieces/pompe-a-injection-3904.html">pompe à injection</a></b> (présence de copeaux dans le carburant = pompe en fin de vie) et des <b><a href="/pieces/injecteur #LinkGamme_3902#-3902.html">injecteurs</a></b>. Un filtre colmaté indique parfois un carburant souillé qui a déjà atteint les injecteurs.</li>
<li><b>Remplacement du joint d'étanchéité</b> — Toujours remplacer le joint fourni avec le filtre neuf, jamais réutiliser l'ancien. Enduire légèrement le nouveau joint de carburant propre pour faciliter l'étanchéité à la première mise en pression.</li>
<li><b>Mise en place du filtre</b> — Pour un élément filtrant dans boîtier : vissez le couvercle à la main puis au couple indiqué par le constructeur. Pour un filtre cartouche métallique : clipser ou visser sur le support, serrer au couple indiqué par le constructeur.</li>
<li><b>Raccordement des canalisations carburant</b> — Reconnecter les durites côté arrivée et sortie. Les raccords rapides doivent s'encliqueter avec un clic franc. Tirer légèrement après clipsage pour vérifier qu'ils ne se déboîtent pas.</li>
<li><b>Amorçage du circuit diesel</b> — Actionner la pompe d'amorçage manuelle (si présente sur le filtre) jusqu'à ressentir une résistance ferme, indiquant que le circuit est plein. Sans pompe d'amorçage : actionner le contacteur d'allumage 3 à 4 fois sans démarrer pour lancer la pompe électrique avant le démarrage.</li>
<li><b>Contrôle d'étanchéité</b> — Démarrer le moteur et inspecter visuellement le filtre et ses raccords pendant 2 minutes. Toute trace de carburant indique une fuite à corriger immédiatement avant de continuer.</li>
</ol>

<h4>Filtre à carburant essence (sous caisse ou intégré pompe)</h4>
<ol>
<li><b>Filtre sous caisse</b> — Engager le filtre dans son support, côté marqué "IN" vers le réservoir. Serrer les colliers de durite selon les indications du constructeur. Ne jamais serrer à fond les colliers de carburant, risque d'écrasement de la durite.</li>
<li><b>Ensemble pompe-jauge-filtre intégré</b> — Replacer l'ensemble dans le réservoir, aligner le repère de rotation et visser la bague de verrouillage dans le sens horaire au couple constructeur. Rebrancher le connecteur électrique de pompe et la durite de retour.</li>
<li><b>Mise en pression et test</b> — Mettre le contact sans démarrer pour pressuriser le circuit (bourdonnement de la pompe pendant 2-3 secondes). Inspecter visuellement. Démarrer, contrôler l'absence de fuite pendant 5 minutes moteur tournant.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-a-carburant">fiche technique Filtre à carburant</a>.</p>$np_txt$),
    ('conseil-9-S5-1771439215509', '9', 'S5', '9779e1dc351c15b8d058075bec67ace7', '43ace0267fa08f097edccd571707ae71',
     'Erreurs à éviter avec les filtre à carburant :',
     $np_txt$<p>Le filtre à carburant est une pièce de révision périodique dont le mauvais remplacement peut endommager la pompe à carburant ou les injecteurs. Voici les erreurs les plus fréquentes.</p>
<ol>
  <li><strong>Montage du filtre dans le mauvais sens d'écoulement</strong> — un filtre monté à l'envers restreint le débit et peut décrocher la cartouche filtrante dans le circuit → toujours respecter le sens de la flèche inscrite sur le filtre</li>
  <li><strong>Oubli de purger l'air du circuit après remplacement</strong> — l'air dans le circuit de carburant provoque des démarrages difficiles voire impossibles sur diesel → purger le circuit via la vis de purge ou par actionnement de la pompe à amorçage</li>
  <li><strong>Réutilisation des joints torics anciens</strong> — les joints durcis ne s'écrasent plus correctement → remplacer tous les joints livrés avec le filtre neuf</li>
  <li><strong>Filtre de qualité insuffisante sur diesel Common Rail haute pression</strong> — un mauvais seuil de filtration laisse passer des particules qui abîment les injecteurs et la pompe HP → utiliser uniquement des filtres de qualité OE ou OES sur les moteurs diesel common rail</li>
  <li><strong>Couple de serrage excessif sur les raccords de filtre</strong> — un raccord trop serré écrase le joint et finit par fuir → serrer les raccords à la main puis selon les indications constructeur, pas plus</li>
</ol>$np_txt$),
    ('conseil-9-S6-20260301', '9', 'S6', '5b721aadacfd5b919f0fad3605c84918', 'e91d06688e177ecaa53618d7bb69813d',
     'Vérifications après remplacement — Filtre à carburant',
     $np_txt$<p>Après le remplacement du filtre à carburant, plusieurs vérifications permettent de s'assurer de l'absence de fuite et du retour à une pression d'alimentation correcte. Ces contrôles sont particulièrement importants car une fuite de carburant constitue un risque incendie immédiat.</p><ul><li><b>Contrôle visuel d'étanchéité — moteur tournant</b> — Démarrez le moteur et inspectez immédiatement les deux raccords du filtre (entrée et sortie) à la recherche de toute trace de carburant. Aucune goutte ni suintement ne doit être visible. Arrêtez immédiatement le moteur si une fuite est détectée.</li><li><b>Vérification du sens de montage</b> — Confirmez que la flèche de sens de circulation gravée sur le corps du filtre pointe bien vers la pompe à injection ou les injecteurs (direction moteur). Un filtre monté à l'envers n'alimente pas correctement le moteur et peut se saturer en quelques minutes.</li><li><b>Purge d'air dans le circuit — moteur diesel</b> — Sur moteur diesel, actionnez la pompe d'amorçage manuelle (si présente) jusqu'à sentir une résistance franche, puis démarrez. Les diesels peuvent nécessiter 2 à 3 tentatives de démarrage après un remplacement de filtre pour purger l'air dans la ligne.</li><li><b>Démarrage sans à-coups et ralenti stable</b> — Après purge, le moteur doit démarrer normalement et atteindre un ralenti stable en moins de 30 secondes. Des à-coups persistants au ralenti après 2 minutes de fonctionnement indiquent de l'air résiduel dans la ligne ou un problème de pression de pompe.</li><li><b>Disparition des symptômes de sous-alimentation</b> — La perte de puissance progressive, les à-coups à l'accélération et le démarrage difficile — symptômes du filtre colmaté — doivent avoir disparu dès les premiers kilomètres. Si ces symptômes persistent, vérifiez la pression de pompe à carburant #LinkGamme_458# (valeur cible : entre 3 et 6 bars selon le type d'alimentation).</li><li><b>Absence d'odeur de carburant après 10 minutes</b> — Après 10 minutes de fonctionnement à température normale, aucune odeur de carburant ne doit être perceptible autour du véhicule ni dans l'habitacle. Une odeur persistante impose une inspection immédiate des raccords et des durites adjacentes.</li><li><b>Contrôle des collets de serrage ou des clips de fixation</b> — Sur les filtres à fixation rapide (quick-connect), tirez légèrement sur chaque conduit pour vérifier qu'il est bien verrouillé. Une connexion non clipsée peut sembler étanche à l'arrêt mais fuir sous pression à haut régime.</li></ul>$np_txt$),
    ('conseil-9-S_GARAGE-1774724297086', '9', 'S_GARAGE', '1da8ab65b3006179f3b6ce0cef41519e', '56308e15b50febfd0638ed723365ba1d',
     'Quand confier le remplacement du filtre à carburant à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$np_txt$),
    ('conseil-9-S7-1771439215563', '9', 'S7', 'aa7ba3f0c685db82e584fe6b2b160b1e', '248214845e1ac61569dba00480cb6656',
     'Pièces à contrôler et à remplacer avec les filtre à carburant :',
     $np_txt$- <b><a href="/pieces/bougie-d-allumage">bougie d'allumage</a></b><br>- <b><a href="/pieces/bougie-de-prechauffage">bougie de préchauffage</a></b><br>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/pompe-a-carburant">pompe à carburant</a></b>$np_txt$),
    ('conseil-9-S8-1771439251944', '9', 'S8', '7ca712bca7159a8156eb487f53415351', '8e868f93eddedcca27217dab9d974af9',
     'Questions fréquentes sur les filtre à carburant :',
     $np_txt$<details><summary><b>Essence vs diesel : même fréquence ?</b></summary><p>Non. Diesels HDI/TDI : 20-30k km. Essences : jusqu'à 60k km. Le gazole contient plus d'impuretés.</p></details>
<details><summary><b>Comment savoir si mon filtre carburant est HS ?</b></summary><p>Symptômes : perte de puissance en montée, à-coups à l'accélération, démarrage laborieux.</p></details>
<details><summary><b>Faut-il purger le filtre diesel neuf ?</b></summary><p>Oui, après remplacement il faut amorcer le circuit. Pompez jusqu'à sentir une résistance.</p></details>
<details><summary><b>Filtre carburant ou injecteurs : comment distinguer ?</b></summary><p>Filtre = perte progressive. Injecteur = un cylindre mort (vibrations, fumée). La valise tranche.</p></details>
<details><summary><b>Diagnostic express : ma voiture a des à-coups</b></summary><p>1) À-coups accélération = filtre suspect. 2) À-coups ralenti = injecteur/bobine. Commencez par le filtre.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g9_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 262 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g9_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262 AND p.skp_pg_id = 9;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'bd2d6221bc1830317f90ddf99ffddaa8' THEN
    RAISE NOTICE 'mandat NP g9_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '95fac88c6ab21538ae4338219de10d84' THEN
    RAISE EXCEPTION 'mandat NP g9_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '95fac88c6ab21538ae4338219de10d84' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g9_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g9_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g9_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g9_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g9_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g9_retour)) THEN
    RAISE EXCEPTION 'mandat NP g9_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre à carburant : à-coups, purge diesel et remplacement'::text,
           'meta_description', 'À-coups à l''accélération, démarrage difficile, perte de puissance ? Diagnostiquez et remplacez le filtre carburant. Périodicité diesel/essence + purge.'::text)
   WHERE p.skp_id = 262 AND p.skp_pg_id = 9
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '95fac88c6ab21538ae4338219de10d84';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262) THEN
    RAISE EXCEPTION 'mandat NP g9_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g9_retour$;
